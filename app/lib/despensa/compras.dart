import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/reloj.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';

/// Todos los gastos apuntados.
final gastosProvider = FutureProvider<List<Gasto>>(
  (ref) => ref.watch(repositorioComprasProvider).gastos(),
);

/// Lista de la compra ordenada para la tienda.
final listaCompraProvider = FutureProvider<List<ArticuloLista>>(
  (ref) async =>
      ordenarParaTienda(await ref.watch(repositorioComprasProvider).lista()),
);

Dia _hoy(WidgetRef ref) => Dia.de(ref.read(relojProvider).ahora());

/// Interpreta un ticket leído con las correcciones que ya hizo la casa.
///
/// Args:
///   ref: acceso a los proveedores.
///   texto: texto del ticket.
///
/// Returns:
///   El ticket leído: productos, datos aparte, total, fecha y moneda.
Future<TicketLeido> interpretarTicket(WidgetRef ref, String texto) async {
  final compras = ref.read(repositorioComprasProvider);
  final catalogo = await ref.read(ingredientesBaseProvider.future);
  return analizarTicket(
    texto,
    catalogo,
    aprendido: await compras.aprendido(),
    hoy: _hoy(ref),
  );
}

/// Días hacia atrás que se aceptan como fecha de compra del ticket.
const diasFechaTicket = 90;

/// Día al que se apunta el gasto: el del ticket si es reciente; si no,
/// hoy.
///
/// Args:
///   fecha: fecha impresa en el ticket.
///   hoy: día de hoy.
///
/// Returns:
///   El día del gasto.
Dia diaDelGasto(Dia? fecha, Dia hoy) =>
    fecha != null &&
        fecha.compareTo(hoy) <= 0 &&
        hoy.diasDesde(fecha) <= diasFechaTicket
    ? fecha
    : hoy;

/// Guarda un ticket revisado: gasto, correcciones y entradas a la despensa.
///
/// Args:
///   ref: acceso a los proveedores.
///   originales: líneas como se propusieron.
///   revisadas: líneas tras las correcciones de la persona.
///   fecha: fecha de compra del ticket, si se leyó.
///   enEuros: los importes son en euros; si no, no se suman al gasto (la
///     compra sí entra en la despensa).
///
/// Returns:
///   Euros apuntados como gasto.
Future<double> guardarTicket(
  WidgetRef ref,
  List<LineaTicket> originales,
  List<LineaTicket> revisadas, {
  Dia? fecha,
  bool enEuros = true,
}) async {
  final compras = ref.read(repositorioComprasProvider);
  for (var i = 0; i < revisadas.length; i++) {
    final (o, r) = (originales[i], revisadas[i]);
    if (o.destino != r.destino || o.categoria != r.categoria) {
      await compras.aprender(claveTicket(r.texto), r.destino, r.categoria);
    }
  }
  final hoy = _hoy(ref);
  final gastos = enEuros
      ? gastosDeTicket(revisadas, diaDelGasto(fecha, hoy))
      : const <Gasto>[];
  await compras.anotarGastos(gastos);
  final comida = [
    for (final l in revisadas)
      if (l.destino == DestinoLinea.gasto && l.baseId != null) l.texto,
  ];
  if (comida.isNotEmpty) {
    await ref
        .read(gestionarDespensaProvider)
        .apuntarCompra(comida.join('\n'), hoy, ticket: true);
  }
  ref
    ..invalidate(gastosProvider)
    ..invalidate(despensaProvider);
  return gastos.fold<double>(0, (s, g) => s + g.importe);
}

/// Marca un ingrediente como estropeado: se acaba y, si se conoce su
/// precio, cuenta como merma.
///
/// Args:
///   ref: acceso a los proveedores.
///   base: ingrediente.
///
/// Returns:
///   La merma apuntada, o null si nunca se compró con ticket.
Future<Gasto?> seEstropeo(WidgetRef ref, IngredienteBase base) async {
  final hoy = _hoy(ref);
  await ref
      .read(gestionarDespensaProvider)
      .marcar([base.id], EstadoDespensa.noTengo, hoy);
  final compras = ref.read(repositorioComprasProvider);
  final merma = mermaDe(base, ultimosPrecios(await compras.gastos()), hoy);
  if (merma != null) await compras.anotarGastos([merma]);
  ref
    ..invalidate(gastosProvider)
    ..invalidate(despensaProvider);
  return merma;
}

/// Ajuste: secciones que la casa eligió para textos que no se reconocían
/// (JSON clave del texto → nombre de la sección).
const claveSeccionesLista = 'secciones_lista';

Future<Map<String, CategoriaGasto>> _seccionesAprendidas(WidgetRef ref) async {
  final json = await ref
      .read(repositorioAjustesProvider)
      .leer(claveSeccionesLista);
  if (json == null || json.isEmpty) return const {};
  final mapa = jsonDecode(json) as Map<String, dynamic>;
  return {
    for (final MapEntry(:key, :value) in mapa.entries)
      key: ?CategoriaGasto.values.asNameMap()[value],
  };
}

/// Pone un artículo en otra sección y recuerda la elección para la
/// próxima vez que se escriba lo mismo.
///
/// Args:
///   ref: acceso a los proveedores.
///   articulo: artículo de la lista.
///   seccion: sección elegida.
Future<void> cambiarSeccion(
  WidgetRef ref,
  ArticuloLista articulo,
  CategoriaGasto seccion,
) async {
  await ref
      .read(repositorioComprasProvider)
      .guardarArticulo(
        ArticuloLista(
          id: articulo.id,
          texto: articulo.texto,
          seccion: seccion,
          origen: articulo.origen,
          comprado: articulo.comprado,
          baseId: articulo.baseId,
        ),
      );
  final aprendidas = {...await _seccionesAprendidas(ref)};
  aprendidas[claveTicket(articulo.texto)] = seccion;
  await ref
      .read(repositorioAjustesProvider)
      .escribir(
        claveSeccionesLista,
        jsonEncode({
          for (final MapEntry(:key, :value) in aprendidas.entries)
            key: value.name,
        }),
      );
  ref.invalidate(listaCompraProvider);
}

/// Añade textos a la lista de la compra sin repetir lo pendiente.
///
/// Args:
///   ref: acceso a los proveedores.
///   textos: lo que hay que comprar.
///   origen: por qué se añade.
///
/// Returns:
///   Cuántos artículos se añadieron.
Future<int> anadirALista(
  WidgetRef ref,
  Iterable<String> textos, {
  OrigenLista origen = OrigenLista.manual,
}) async {
  final compras = ref.read(repositorioComprasProvider);
  final catalogo = await ref.read(ingredientesBaseProvider.future);
  final aprendidas = await _seccionesAprendidas(ref);
  final nuevos = sinRepetir(await compras.lista(), [
    for (final t in textos)
      for (final parte in separarArticulos(t, catalogo))
        articuloDeTexto(
          parte,
          catalogo,
          origen: origen,
          aprendidas: aprendidas,
        ),
  ]);
  for (final a in nuevos) {
    await compras.guardarArticulo(a);
  }
  ref.invalidate(listaCompraProvider);
  return nuevos.length;
}

/// Añade a la lista lo que se sabe que se acabó en casa.
///
/// Args:
///   ref: acceso a los proveedores.
///
/// Returns:
///   Cuántos artículos se añadieron.
Future<int> anadirLoQueFalta(WidgetRef ref) async {
  final estado = await ref.read(despensaProvider.future);
  return anadirALista(ref, [
    for (final b in estado.con(Certeza.falta)) b.nombre,
  ], origen: OrigenLista.basico);
}

/// Añade a la lista lo que probablemente falta para una receta.
///
/// Args:
///   ref: acceso a los proveedores.
///   receta: receta que se quiere cocinar.
///
/// Returns:
///   Cuántos artículos se añadieron.
Future<int> anadirFaltaReceta(WidgetRef ref, Receta receta) async {
  final estado = await ref.read(despensaProvider.future);
  final faltan = estado.vacia
      ? [
          for (final l in receta.ingredientes)
            if (l.baseId != null) ?estado.catalogo[l.baseId]?.nombre,
        ]
      : [
          for (final id in estado.probable.faltan(receta))
            ?estado.catalogo[id]?.nombre,
        ];
  return anadirALista(ref, faltan, origen: OrigenLista.receta);
}

/// Añade a la lista lo que probablemente falta para todo el menú.
///
/// Sin datos de despensa se añaden los ingredientes reconocidos de
/// los platos no saltados; con despensa, solo lo que probablemente
/// falta. Lo repetido entre platos entra una sola vez en la lista:
/// las cantidades las decide la familia en la tienda, no la app.
///
/// Args:
///   ref: acceso a los proveedores.
///   menu: menú propuesto o fijado.
///   recetas: recetas por id.
///
/// Returns:
///   Cuántos artículos se añadieron.
Future<int> anadirFaltaMenu(
  WidgetRef ref,
  MenuPropuesto menu,
  Map<int, Receta> recetas,
) async {
  final estado = await ref.read(despensaProvider.future);
  final faltan = <String>{};
  for (final hueco in menu.huecos) {
    if (hueco.saltado || hueco.recetaId == null) continue;
    final receta = recetas[hueco.recetaId];
    if (receta == null) continue;
    if (estado.vacia) {
      for (final l in receta.ingredientes) {
        if (l.baseId != null) {
          final nombre = estado.catalogo[l.baseId]?.nombre;
          if (nombre != null) faltan.add(nombre);
        }
      }
    } else {
      for (final id in estado.probable.faltan(receta)) {
        final nombre = estado.catalogo[id]?.nombre;
        if (nombre != null) faltan.add(nombre);
      }
    }
  }
  return anadirALista(ref, faltan, origen: OrigenLista.receta);
}

/// Marca o desmarca un artículo como metido en el carro.
///
/// Args:
///   ref: acceso a los proveedores.
///   articulo: artículo.
Future<void> alternarComprado(WidgetRef ref, ArticuloLista articulo) async {
  await ref
      .read(repositorioComprasProvider)
      .guardarArticulo(articulo.marcar(comprado: !articulo.comprado));
  ref.invalidate(listaCompraProvider);
}

/// Marca varios artículos como comprados y termina la compra.
///
/// Args:
///   ref: acceso a los proveedores.
///   articulos: artículos elegidos.
///
/// Returns:
///   Cuántos artículos entraron en la despensa.
Future<int> terminarCompraDe(
  WidgetRef ref,
  Iterable<ArticuloLista> articulos,
) async {
  final compras = ref.read(repositorioComprasProvider);
  for (final a in articulos) {
    if (!a.comprado) await compras.guardarArticulo(a.marcar(comprado: true));
  }
  return terminarCompra(ref);
}

/// Borra varios artículos de la lista.
///
/// Args:
///   ref: acceso a los proveedores.
///   articulos: artículos elegidos.
Future<void> borrarVariosDeLista(
  WidgetRef ref,
  Iterable<ArticuloLista> articulos,
) async {
  final compras = ref.read(repositorioComprasProvider);
  for (final a in articulos) {
    await compras.borrarArticulo(a.id);
  }
  ref.invalidate(listaCompraProvider);
}

/// Vuelve a poner en la lista artículos borrados (para «Deshacer»).
///
/// Args:
///   ref: acceso a los proveedores.
///   articulos: artículos borrados.
Future<void> recuperarEnLista(
  WidgetRef ref,
  Iterable<ArticuloLista> articulos,
) async {
  final compras = ref.read(repositorioComprasProvider);
  for (final a in articulos) {
    await compras.guardarArticulo(
      ArticuloLista(
        id: 0,
        texto: a.texto,
        seccion: a.seccion,
        origen: a.origen,
        comprado: a.comprado,
        baseId: a.baseId,
      ),
    );
  }
  ref.invalidate(listaCompraProvider);
}

/// Borra un artículo de la lista.
///
/// Args:
///   ref: acceso a los proveedores.
///   articulo: artículo.
Future<void> borrarDeLista(WidgetRef ref, ArticuloLista articulo) async {
  await ref.read(repositorioComprasProvider).borrarArticulo(articulo.id);
  ref.invalidate(listaCompraProvider);
}

/// Termina la compra: lo que está en el carro entra en la despensa y sale
/// de la lista. El precio llega después con el ticket.
///
/// Args:
///   ref: acceso a los proveedores.
///
/// Returns:
///   Cuántos artículos se compraron.
Future<int> terminarCompra(WidgetRef ref) async {
  final compras = ref.read(repositorioComprasProvider);
  final comprados = [
    for (final a in await compras.lista())
      if (a.comprado) a,
  ];
  if (comprados.isEmpty) return 0;
  await ref
      .read(gestionarDespensaProvider)
      .apuntarCompra(comprados.map((a) => a.texto).join('\n'), _hoy(ref));
  for (final a in comprados) {
    await compras.borrarArticulo(a.id);
  }
  ref
    ..invalidate(listaCompraProvider)
    ..invalidate(despensaProvider);
  return comprados.length;
}
