import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/reloj.dart';
import 'proveedores.dart';

/// Comensales activos, en orden de alta.
final comensalesProvider = FutureProvider<List<Comensal>>(
  (ref) => ref.watch(repositorioComensalesProvider).todos(),
);

/// Todos los comensales, también los que ya no comen en casa.
final comensalesTodosProvider = FutureProvider<List<Comensal>>(
  (ref) => ref.watch(repositorioComensalesProvider).todos(soloActivos: false),
);

/// Recetas no archivadas, por título.
final recetasProvider = FutureProvider<List<Receta>>(
  (ref) => ref.watch(repositorioRecetasProvider).todas(),
);

/// Una receta por id; null si no existe.
final recetaProvider = FutureProvider.family<Receta?, int>(
  (ref, id) => ref.watch(repositorioRecetasProvider).porId(id),
);

/// Catálogo de ingredientes base, por nombre.
final ingredientesBaseProvider = FutureProvider<List<IngredienteBase>>((
  ref,
) async {
  final lista = await ref.watch(repositorioRecetasProvider).ingredientesBase();
  return lista..sort((a, b) => a.nombre.compareTo(b.nombre));
});

/// Gustos por (comensal, receta).
final gustosRecetaProvider = FutureProvider<Map<(int, int), GustoReceta>>(
  (ref) => ref.watch(repositorioGustosProvider).porReceta(),
);

/// Gustos por (comensal, ingrediente base).
final gustosIngredienteProvider =
    FutureProvider<Map<(int, int), GustoIngrediente>>(
      (ref) => ref.watch(repositorioGustosProvider).porIngrediente(),
    );

/// Comida apuntada en el historial, con el título de su receta.
typedef ComidaConTitulo = ({Comida comida, String titulo});

/// Comidas de los últimos [dias] días (hoy incluido), de la más reciente a la
/// más antigua.
final historialProvider = FutureProvider.family<List<ComidaConTitulo>, int>((
  ref,
  dias,
) async {
  final hoy = Dia.de(ref.watch(relojProvider).ahora());
  final comidas = await ref
      .watch(repositorioComidasProvider)
      .entre(hoy.sumar(1 - dias), hoy);
  final recetas = await ref
      .watch(repositorioRecetasProvider)
      .todas(conArchivadas: true);
  final titulos = {for (final r in recetas) r.id: r.titulo};
  final ordenadas = [...comidas]
    ..sort((a, b) {
      final porDia = b.dia.compareTo(a.dia);
      return porDia != 0 ? porDia : b.momento.index - a.momento.index;
    });
  return [
    for (final c in ordenadas) (comida: c, titulo: titulos[c.recetaId] ?? '—'),
  ];
});

/// Días especiales de hoy en adelante.
final diasEspecialesProvider = FutureProvider<List<DiaEspecial>>((ref) {
  final hoy = Dia.de(ref.watch(relojProvider).ahora());
  return ref.watch(repositorioComidasProvider).diasEspecialesDesde(hoy);
});

/// Vuelve a leer todos los datos tras restaurar una copia o borrarlo todo.
///
/// Args:
///   ref: referencia de Riverpod de quien cambió los datos.
void refrescarTodo(WidgetRef ref) {
  ref
    ..invalidate(comensalesProvider)
    ..invalidate(comensalesTodosProvider)
    ..invalidate(recetasProvider)
    ..invalidate(recetaProvider)
    ..invalidate(ingredientesBaseProvider)
    ..invalidate(gustosRecetaProvider)
    ..invalidate(gustosIngredienteProvider)
    ..invalidate(historialProvider)
    ..invalidate(diasEspecialesProvider)
    ..invalidate(etiquetasProvider)
    ..invalidate(despensaProvider);
}

/// Etiquetas en uso, por orden alfabético.
final etiquetasProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(repositorioRecetasProvider).etiquetas(),
);

/// Lo que probablemente hay hoy en casa.
final despensaProvider = FutureProvider<EstadoDespensaHoy>(
  (ref) => ref
      .watch(gestionarDespensaProvider)
      .hoy(Dia.de(ref.watch(relojProvider).ahora())),
);

/// Última vez que se comió cada receta.
///
/// Depende del historial para recalcularse cuando se apunta o borra una
/// comida, sin tener que invalidarlo en cada sitio.
final ultimaVezProvider = FutureProvider<Map<int, Dia>>((ref) async {
  await ref.watch(historialProvider(1).future);
  return ref.watch(repositorioComidasProvider).ultimaVezPorReceta();
});

/// Lo aprendido de los gustos de la familia (señales y opiniones).
///
/// Depende del historial y de los gustos para recalcularse cuando cambian.
final aprendizajeProvider = FutureProvider<Aprendizaje>((ref) async {
  await ref.watch(historialProvider(1).future);
  final hoy = Dia.de(ref.watch(relojProvider).ahora());
  final desde = hoy.sumar(-PedirPropuestas.diasAprendizaje);
  final senales = ref.watch(repositorioSenalesProvider);
  return prepararAprendizaje(
    senales: await senales.senales(desde: desde),
    gustos: await ref.watch(gustosRecetaProvider.future),
    recetas: await ref.watch(recetasProvider.future),
    comensales: [
      for (final c in await ref.watch(comensalesTodosProvider.future)) c.id,
    ],
    comidas: await ref.watch(repositorioComidasProvider).entre(desde, hoy),
    hoy: hoy,
  );
});

/// Fichas del recetario: cada receta con gustos, alergias, última vez y
/// despensa.
final fichasRecetarioProvider = FutureProvider<List<FichaRecetario>>((
  ref,
) async {
  final despensa = await ref.watch(despensaProvider.future);
  return fichasRecetario(
    recetas: await ref.watch(recetasProvider.future),
    comensales: await ref.watch(comensalesProvider.future),
    gustos: await ref.watch(gustosRecetaProvider.future),
    ultimaVez: await ref.watch(ultimaVezProvider.future),
    despensa: despensa.probable,
    catalogo: despensa.catalogo.values,
    hoy: Dia.de(ref.watch(relojProvider).ahora()),
    aprendizaje: await ref.watch(aprendizajeProvider.future),
  );
});
