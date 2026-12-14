import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/reloj.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import 'aprender.dart';
import 'que_comisteis.dart';

/// Clave de los aprendizajes deducidos que la familia borró: no
/// vuelven a aparecer ni a pesar.
const claveAprendizajeBorrados = 'aprendizaje_borrados';

/// Clave de los gustos inferidos («al resto sí» en «Habéis comido»):
/// pesan menos que un sí dicho y se corrigen en lo aprendido.
const claveGustosInferidos = 'gustos_inferidos';

/// Los cuatro grupos de «Tu casa de un vistazo».
enum GrupoAprendizaje {
  /// Lo que gusta en casa.
  gustos('Gustos', Icons.favorite_outline),

  /// Lo que no entra (sin alergias: esas van aparte, por seguridad).
  nunca('Lo que nunca entra', Icons.block_outlined),

  /// Cocina, tiempo y quién cocina.
  cocina('Cocina y tiempo', Icons.timer_outlined),

  /// Compra, restos y gasto.
  compra('Compra y gasto', Icons.shopping_basket_outlined);

  const GrupoAprendizaje(this.titulo, this.icono);

  /// Nombre del grupo en llano.
  final String titulo;

  /// Icono de apoyo (nunca el único significado).
  final IconData icono;
}

/// De dónde sale un aprendizaje.
enum TipoAprendizaje {
  /// Respuesta del formulario: aprobada por quien la contó.
  formulario,

  /// Gusto por plato marcado por la familia.
  gustoReceta,

  /// Gusto por ingrediente marcado por la familia.
  gustoIngrediente,

  /// Deducido del historial: «creo que», por aprobar, pesa poco.
  deducido,

  /// «Al resto sí» inferido: «creo que», pesa menos que un sí dicho.
  inferido,
}

/// Un aprendizaje en llano, con su origen y su estado.
///
/// Lo aprobado manda entero; lo deducido («creo que») pesa poco,
/// nunca toca alergias ni vetos y se aprueba, corrige o borra en un
/// toque. Nada de lo que usa la recomendación queda escondido.
class Aprendizaje {
  /// Crea el aprendizaje.
  const Aprendizaje({
    required this.id,
    required this.grupo,
    required this.frase,
    required this.origen,
    required this.efecto,
    required this.tipo,
    this.recetaId,
    this.comensalId,
    this.ingredienteId,
    this.preguntaId,
  });

  /// Identificador estable.
  final String id;

  /// Grupo de un vistazo.
  final GrupoAprendizaje grupo;

  /// Qué se ha aprendido, en una frase.
  final String frase;

  /// De dónde salió, en una frase honesta.
  final String origen;

  /// Qué cambia en las ideas, en llano.
  final String efecto;

  /// Origen y estado.
  final TipoAprendizaje tipo;

  /// Plato al que se refiere, si es de un plato.
  final int? recetaId;

  /// Persona a la que se refiere, si es de una persona.
  final int? comensalId;

  /// Ingrediente al que se refiere, si es de un ingrediente.
  final int? ingredienteId;

  /// Pregunta del formulario, si vino de ahí.
  final String? preguntaId;

  /// Si está por aprobar («creo que»).
  bool get porAprobar =>
      tipo == TipoAprendizaje.deducido || tipo == TipoAprendizaje.inferido;
}

/// Un «sí» inferido para una persona y un plato.
class GustoInferido {
  /// Crea el gusto inferido.
  const GustoInferido({
    required this.comensalId,
    required this.recetaId,
    required this.titulo,
    required this.nombre,
  });

  /// Persona a la que se le supone que gustó.
  final int comensalId;

  /// Plato que comió.
  final int recetaId;

  /// Título del plato.
  final String titulo;

  /// Nombre de la persona.
  final String nombre;

  /// Identificador estable.
  String get id => 'inferido:$comensalId:$recetaId';

  /// Datos para guardar.
  Map<String, Object?> aDatos() => {
    'c': comensalId,
    'r': recetaId,
    'titulo': titulo,
    'nombre': nombre,
  };

  /// Lee uno guardado, o null si no cuadra.
  static GustoInferido? desde(Map<String, Object?> datos) {
    try {
      return GustoInferido(
        comensalId: datos['c']! as int,
        recetaId: datos['r']! as int,
        titulo: datos['titulo']! as String,
        nombre: datos['nombre']! as String,
      );
    } on Object {
      return null;
    }
  }
}

/// Deducidos borrados por la familia.
class AprendizajeBorradosControlador extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final guardado = await ref
        .read(repositorioAjustesProvider)
        .leer(claveAprendizajeBorrados);
    if (guardado == null || guardado.isEmpty) return const {};
    try {
      return {for (final e in jsonDecode(guardado) as List<Object?>) '$e'};
    } on Object {
      return const {};
    }
  }

  Future<void> _guardar(Set<String> ids) async {
    await ref
        .read(repositorioAjustesProvider)
        .escribir(claveAprendizajeBorrados, jsonEncode(ids.toList()));
    state = AsyncData(ids);
  }

  /// Borra un deducido: deja de pesar y de aparecer.
  Future<void> borrar(String id) async => _guardar({...await future, id});

  /// Deshace el borrado.
  Future<void> deshacer(String id) async =>
      _guardar({...await future}..remove(id));
}

/// Proveedor de deducidos borrados.
final aprendizajeBorradosProvider =
    AsyncNotifierProvider<AprendizajeBorradosControlador, Set<String>>(
      AprendizajeBorradosControlador.new,
    );

/// Gustos inferidos («al resto sí»), por aprobar.
class GustosInferidosControlador extends AsyncNotifier<List<GustoInferido>> {
  @override
  Future<List<GustoInferido>> build() async {
    final guardado = await ref
        .read(repositorioAjustesProvider)
        .leer(claveGustosInferidos);
    if (guardado == null || guardado.isEmpty) return const [];
    try {
      return [
        for (final e in jsonDecode(guardado) as List<Object?>)
          ?GustoInferido.desde(e! as Map<String, Object?>),
      ];
    } on Object {
      return const [];
    }
  }

  Future<void> _guardar(List<GustoInferido> lista) async {
    await ref
        .read(repositorioAjustesProvider)
        .escribir(
          claveGustosInferidos,
          jsonEncode([for (final g in lista) g.aDatos()]),
        );
    state = AsyncData(lista);
  }

  /// Apunta un «sí» inferido.
  Future<void> anadir(GustoInferido gusto) async {
    final lista = await future;
    await _guardar([
      for (final g in lista)
        if (g.id != gusto.id) g,
      gusto,
    ]);
  }

  /// Quita un inferido (aprobado, corregido o borrado).
  Future<void> quitar(String id) async {
    final lista = await future;
    await _guardar([
      for (final g in lista)
        if (g.id != id) g,
    ]);
  }
}

/// Proveedor de gustos inferidos.
final gustosInferidosProvider =
    AsyncNotifierProvider<GustosInferidosControlador, List<GustoInferido>>(
      GustosInferidosControlador.new,
    );

GrupoAprendizaje _grupoDePregunta(String id) => switch (id) {
  'odiados_ing' || 'vetos_platos' => GrupoAprendizaje.nunca,
  'tiempo_semana' ||
  'tiempo_finde' ||
  'equipamiento' ||
  'nivel' ||
  'ganas' ||
  'variedad' ||
  'quien_cocina' => GrupoAprendizaje.cocina,
  'compra' ||
  'restos' ||
  'temporada' ||
  'presupuesto' ||
  'comer_fuera' => GrupoAprendizaje.compra,
  _ => GrupoAprendizaje.gustos,
};

String _valorLegible(PreguntaAprender pregunta, Object valor) {
  String etiqueta(String v) =>
      pregunta.opciones.where((o) => o.valor == v).firstOrNull?.etiqueta ?? v;
  return switch (valor) {
    final List<Object?> lista => lista.map((v) => etiqueta('$v')).join(', '),
    final num n
        when pregunta.etiquetasDeslizador.isNotEmpty &&
            n.round() < pregunta.etiquetasDeslizador.length =>
      pregunta.etiquetasDeslizador[n.round()],
    _ => etiqueta('$valor'),
  };
}

/// Todos los aprendizajes que usa la app, en llano y agrupados.
///
/// Args:
///   respuestas: respuestas del formulario (aprobadas).
///   gustosReceta: gustos por plato marcados (aprobados).
///   gustosIngrediente: gustos por ingrediente marcados (aprobados).
///   comensales: familia, para nombrar a cada persona.
///   titulosReceta: título por id de plato.
///   nombresIngrediente: nombre por id de ingrediente base.
///   conteos: veces comido cada plato en el historial reciente.
///   borrados: deducidos borrados por la familia.
///   inferidos: «sí» inferidos por aprobar.
///
/// Returns:
///   Aprendizajes aprobados y «creo que», sin esconder ninguno.
List<Aprendizaje> aprendizajesDe({
  required RespuestasAprender respuestas,
  required Map<(int, int), GustoReceta> gustosReceta,
  required Map<(int, int), GustoIngrediente> gustosIngrediente,
  required List<Comensal> comensales,
  required Map<int, String> titulosReceta,
  required Map<int, String> nombresIngrediente,
  required Map<int, int> conteos,
  required Set<String> borrados,
  required List<GustoInferido> inferidos,
}) {
  final nombres = {for (final c in comensales) c.id: c.nombre};
  final lista = <Aprendizaje>[];
  final chips = {
    for (final (id, frase) in chipsAprendido(respuestas)) id: frase,
  };
  for (final pregunta in preguntasAprender) {
    final valor = respuestas[pregunta.id];
    if (valor == null) continue;
    lista.add(
      Aprendizaje(
        id: 'formulario:${pregunta.id}',
        grupo: _grupoDePregunta(pregunta.id),
        frase:
            chips[pregunta.id] ??
            '${pregunta.titulo} ${_valorLegible(pregunta, valor)}',
        origen: 'Me lo contaste en «Alimentar lo que la app aprende».',
        efecto: efectoRespuesta(pregunta.id, valor),
        tipo: TipoAprendizaje.formulario,
        preguntaId: pregunta.id,
      ),
    );
  }
  for (final entrada in gustosReceta.entries) {
    final (comensalId, recetaId) = entrada.key;
    final gusto = entrada.value;
    lista.add(
      Aprendizaje(
        id: 'gusto-receta:$comensalId:$recetaId',
        grupo: gusto == GustoReceta.noLeGusta
            ? GrupoAprendizaje.nunca
            : GrupoAprendizaje.gustos,
        frase:
            'A ${nombres[comensalId] ?? 'alguien'} '
            '${switch (gusto) {
              GustoReceta.leEncanta => 'le encanta',
              GustoReceta.leGusta => 'le gusta',
              GustoReceta.noLeGusta => 'no le gusta',
            }}: ${titulosReceta[recetaId] ?? 'un plato'}',
        origen: 'Lo dijiste tú: es un gusto guardado, no una deducción.',
        efecto: gusto == GustoReceta.noLeGusta
            ? 'Ese plato baja en las ideas para esa persona; no es un '
                  'veto para siempre y se puede corregir aquí.'
            : 'Ese plato sube en las ideas cuando come esa persona.',
        tipo: TipoAprendizaje.gustoReceta,
        recetaId: recetaId,
        comensalId: comensalId,
      ),
    );
  }
  for (final entrada in gustosIngrediente.entries) {
    final (comensalId, ingredienteId) = entrada.key;
    final gusto = entrada.value;
    lista.add(
      Aprendizaje(
        id: 'gusto-ingrediente:$comensalId:$ingredienteId',
        grupo: gusto == GustoIngrediente.leGusta
            ? GrupoAprendizaje.gustos
            : GrupoAprendizaje.nunca,
        frase:
            'A ${nombres[comensalId] ?? 'alguien'} '
            '${switch (gusto) {
              GustoIngrediente.leGusta => 'le gusta',
              GustoIngrediente.noLeGusta => 'no le gusta',
              GustoIngrediente.noLoCome => 'ni probarlo',
            }}: ${nombresIngrediente[ingredienteId] ?? 'un ingrediente'}',
        origen: 'Lo dijiste tú: es un gusto guardado, no una deducción.',
        efecto: gusto == GustoIngrediente.leGusta
            ? 'Los platos con eso suben un poco en las ideas.'
            : 'Los platos con eso bajan o quedan apartados para esa '
                  'persona, según lo marcado.',
        tipo: TipoAprendizaje.gustoIngrediente,
        comensalId: comensalId,
        ingredienteId: ingredienteId,
      ),
    );
  }
  // Deducidos del historial: plato comido 3 o más veces sin gusto
  // marcado. Pesan poco y nunca tocan alergias ni vetos.
  final conGusto = {for (final k in gustosReceta.keys) k.$2};
  for (final entrada in conteos.entries) {
    final recetaId = entrada.key;
    final veces = entrada.value;
    final id = 'deducido:$recetaId';
    if (veces < 3 || conGusto.contains(recetaId) || borrados.contains(id)) {
      continue;
    }
    lista.add(
      Aprendizaje(
        id: id,
        grupo: GrupoAprendizaje.gustos,
        frase:
            'Creo que en casa gusta: ${titulosReceta[recetaId] ?? 'un plato'}',
        origen: 'Lo deduje porque lo habéis comido $veces veces.',
        efecto:
            'Ahora suma solo un poco en las ideas. Si dices «Es '
            'verdad», contará entero como gusto de la familia.',
        tipo: TipoAprendizaje.deducido,
        recetaId: recetaId,
      ),
    );
  }
  for (final inferido in inferidos) {
    if (gustosReceta.containsKey((inferido.comensalId, inferido.recetaId))) {
      continue;
    }
    lista.add(
      Aprendizaje(
        id: inferido.id,
        grupo: GrupoAprendizaje.gustos,
        frase: 'Creo que a ${inferido.nombre} le gustó: ${inferido.titulo}',
        origen:
            'Lo supuse en «Habéis comido»: marcaste a quién no le '
            'gustó y al resto le guardamos que sí, sin preguntar.',
        efecto:
            'Pesa menos que un sí dicho. Si es verdad, apruébalo y '
            'contará entero; si no, corrígelo o bórralo.',
        tipo: TipoAprendizaje.inferido,
        recetaId: inferido.recetaId,
        comensalId: inferido.comensalId,
      ),
    );
  }
  return lista;
}

/// Ajustes de lo deducido e inferido: poco peso hasta aprobar.
///
/// Args:
///   conteos: veces comido cada plato en el historial reciente.
///   gustosReceta: gustos marcados; con gusto ya no se deduce.
///   borrados: deducidos borrados por la familia.
///   inferidos: «sí» inferidos por aprobar.
///   titulosReceta: título por id, para el porqué.
///
/// Returns:
///   Mapa plato → (puntos, porqué): deducido +1, inferido +0,5.
Map<int, (double, String)> ajustesDeducidos({
  required Map<int, int> conteos,
  required Map<(int, int), GustoReceta> gustosReceta,
  required Set<String> borrados,
  required List<GustoInferido> inferidos,
  required Map<int, String> titulosReceta,
}) {
  final ajustes = <int, (double, String)>{};
  final conGusto = {for (final k in gustosReceta.keys) k.$2};
  for (final entrada in conteos.entries) {
    if (entrada.value < 3 ||
        conGusto.contains(entrada.key) ||
        borrados.contains('deducido:${entrada.key}')) {
      continue;
    }
    ajustes[entrada.key] = (
      1,
      'Creo que os gusta: lo habéis comido ${entrada.value} veces.',
    );
  }
  for (final inferido in inferidos) {
    if (gustosReceta.containsKey((inferido.comensalId, inferido.recetaId))) {
      continue;
    }
    final actual = ajustes[inferido.recetaId];
    ajustes[inferido.recetaId] = (
      (actual?.$1 ?? 0) + 0.5,
      actual?.$2 ??
          'Creo que a ${inferido.nombre} le gustó ${inferido.titulo}.',
    );
  }
  return ajustes;
}

/// Suma dos mapas de ajustes conservando el porqué más fuerte.
Map<int, (double, String)> fusionarAjustes(
  Map<int, (double, String)> a,
  Map<int, (double, String)> b,
) {
  final fusion = {...a};
  for (final entrada in b.entries) {
    final actual = fusion[entrada.key];
    fusion[entrada.key] = actual == null
        ? entrada.value
        : (
            (actual.$1 + entrada.value.$1).clamp(-8.0, 8.0).toDouble(),
            entrada.value.$1.abs() > actual.$1.abs()
                ? entrada.value.$2
                : actual.$2,
          );
  }
  fusion.removeWhere((_, ajuste) => ajuste.$1 == 0);
  return fusion;
}

/// Ajustes deducidos e inferidos leídos de los proveedores, para
/// sumarlos a lo contado en ideas y menú.
Future<Map<int, (double, String)>> ajustesDeducidosDe(Ref ref) async {
  final hoy = Dia.de(ref.read(relojProvider).ahora());
  final comidas = await ref
      .read(repositorioComidasProvider)
      .entre(hoy.sumar(-90), hoy);
  if (!ref.mounted) return const {};
  final conteos = <int, int>{};
  for (final comida in comidas) {
    conteos[comida.recetaId] = (conteos[comida.recetaId] ?? 0) + 1;
  }
  final recetas = await ref.read(recetasProvider.future);
  if (!ref.mounted) return const {};
  return ajustesDeducidos(
    conteos: conteos,
    gustosReceta: await ref.read(gustosRecetaProvider.future),
    borrados: await ref.read(aprendizajeBorradosProvider.future),
    inferidos: await ref.read(gustosInferidosProvider.future),
    titulosReceta: {for (final r in recetas) r.id: r.titulo},
  );
}

/// «Tu casa de un vistazo»: arriba lo pendiente, debajo 4 grupos con
/// conteo y resumen en una línea, y el botón de alimentar. El detalle
/// —origen, aprobar, corregir, borrar— vive a un toque.
class VistaAprendizajeUnico extends ConsumerWidget {
  /// Crea la vista.
  const VistaAprendizajeUnico({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final respuestas = ref.watch(aprenderProvider).value ?? const {};
    final comensales = ref.watch(comensalesTodosProvider).value ?? const [];
    final recetas = ref.watch(recetasProvider).value ?? const [];
    final bases = ref.watch(ingredientesBaseProvider).value ?? const [];
    final historial = ref.watch(historialProvider(90)).value ?? const [];
    final conteos = <int, int>{};
    for (final entrada in historial) {
      conteos[entrada.comida.recetaId] =
          (conteos[entrada.comida.recetaId] ?? 0) + 1;
    }
    final aprendizajes = aprendizajesDe(
      respuestas: respuestas,
      gustosReceta: ref.watch(gustosRecetaProvider).value ?? const {},
      gustosIngrediente: ref.watch(gustosIngredienteProvider).value ?? const {},
      comensales: comensales,
      titulosReceta: {for (final r in recetas) r.id: r.titulo},
      nombresIngrediente: {for (final b in bases) b.id: b.nombre},
      conteos: conteos,
      borrados: ref.watch(aprendizajeBorradosProvider).value ?? const {},
      inferidos: ref.watch(gustosInferidosProvider).value ?? const [],
    );
    final pendientes = [
      for (final a in aprendizajes)
        if (a.porAprobar) a,
    ];
    final conAlergias = [
      for (final c in comensales)
        if (c.alergenos.isNotEmpty) c,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Semantics(
          header: true,
          child: Text(
            'Tu casa de un vistazo',
            style: tema.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Todo lo que la app usa para proponerte ideas está aquí. '
          'Manda lo que digas tú: aprobar, corregir o borrar es un '
          'toque, y nunca es obligatorio para seguir usando la app.',
        ),
        if (pendientes.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            color: tema.brightness == Brightness.dark
                ? const Color(0xFF4A3A12)
                : const Color(0xFFFFF3D6),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    pendientes.length == 1
                        ? '1 cosa que creo · ¿la revisamos?'
                        : '${pendientes.length} cosas que creo · '
                              '¿las revisamos?',
                    style: tema.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Lo deducido pesa poco hasta que digas que es '
                    'verdad. Revisamos de 5 en 5, una a una, y '
                    'puedes saltar o parar cuando quieras.',
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            _RevisionPendientes(pendientes: pendientes),
                      ),
                    ),
                    child: const Text('Revisar lo que creo'),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const AlimentarModeloPantalla(),
            ),
          ),
          icon: const Icon(Icons.favorite_outline),
          label: const Text('Alimentar lo que la app aprende'),
        ),

        const SizedBox(height: 16),
        for (final grupo in GrupoAprendizaje.values) ...[
          Builder(
            builder: (context) {
              final delGrupo = [
                for (final a in aprendizajes)
                  if (a.grupo == grupo) a,
              ];
              final resumen = delGrupo.isEmpty
                  ? 'Todavía nada aquí.'
                  : delGrupo.take(2).map((a) => a.frase).join(' · ');
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  minTileHeight: 72,
                  leading: Icon(grupo.icono, size: 32),
                  title: Text(
                    '${grupo.titulo} · ${delGrupo.length}',
                    style: tema.textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    resumen,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _GrupoPantalla(grupo: grupo),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            minTileHeight: 72,
            leading: const Icon(Icons.health_and_safety_outlined, size: 32),
            title: const Text('Alergias, aparte y por seguridad'),
            subtitle: Text(
              conAlergias.isEmpty
                  ? 'Sin alergias marcadas. Nunca se deducen: solo '
                        'valen si las marcas tú.'
                  : [
                      for (final c in conAlergias)
                        '${c.nombre}: ${listaAlergenosTextos(c.alergenos)}',
                    ].join(' · '),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/comensales'),
          ),
        ),
      ],
    );
  }
}

/// Lista de alergias en llano sin depender de textos localizados.
String listaAlergenosTextos(Set<Alergeno> alergenos) => [
  for (final a in Alergeno.values)
    if (alergenos.contains(a)) a.etiqueta.toLowerCase(),
].join(', ');

/// Un grupo abierto: pastillas tocables, una por aprendizaje.
class _GrupoPantalla extends ConsumerWidget {
  const _GrupoPantalla({required this.grupo});

  final GrupoAprendizaje grupo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final aprendizajes = _aprendizajesActuales(ref)
        .where((a) => a.grupo == grupo)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(grupo.titulo)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const Text(
            'Toca una pastilla para ver de dónde salió y aprobarla, '
            'corregirla o borrarla.',
          ),
          const SizedBox(height: 16),
          if (aprendizajes.isEmpty)
            const Text(
              'Todavía nada aquí. Cuenta cosas en «Alimentar lo que '
              'la app aprende» y aparecerán como aprobadas por ti.',
            ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final aprendizaje in aprendizajes)
                Semantics(
                  button: true,
                  label:
                      '${aprendizaje.frase}. '
                      '${aprendizaje.porAprobar ? 'Creo que, por aprobar' : 'Aprobado por ti'}',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => _detalle(context, ref, aprendizaje),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 56),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: aprendizaje.porAprobar
                            ? (tema.brightness == Brightness.dark
                                  ? const Color(0xFF4A3A12)
                                  : const Color(0xFFFFF3D6))
                            : tema.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: tema.colorScheme.outline),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            aprendizaje.porAprobar
                                ? Icons.help_outline
                                : Icons.check_circle_outline,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Flexible(child: Text(aprendizaje.frase)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Revisión de pendientes una a una, en tandas de 5 con Saltar.
class _RevisionPendientes extends ConsumerStatefulWidget {
  const _RevisionPendientes({required this.pendientes});

  final List<Aprendizaje> pendientes;

  @override
  ConsumerState<_RevisionPendientes> createState() =>
      _RevisionPendientesState();
}

class _RevisionPendientesState extends ConsumerState<_RevisionPendientes> {
  late final List<Aprendizaje> _tanda = widget.pendientes.take(5).toList();
  int _indice = 0;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final quedanFuera = widget.pendientes.length - _tanda.length;
    if (_indice >= _tanda.length) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lo que creo')),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Ya está por hoy', style: tema.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                quedanFuera > 0
                    ? 'Quedan $quedanFuera cosas que creo para otro '
                          'día. Sin prisa: pesan poco hasta que las '
                          'apruebes.'
                    : 'No queda nada por aprobar. Lo que la app sabe '
                          'de tu casa lo has dicho o aprobado tú.',
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Volver'),
              ),
            ],
          ),
        ),
      );
    }
    final aprendizaje = _tanda[_indice];
    return Scaffold(
      appBar: AppBar(title: const Text('Lo que creo')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            '${_indice + 1} de ${_tanda.length} · creo que, por aprobar',
            style: tema.textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          Card(
            color: tema.brightness == Brightness.dark
                ? const Color(0xFF4A3A12)
                : const Color(0xFFFFF3D6),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(aprendizaje.frase, style: tema.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(aprendizaje.origen),
                  const SizedBox(height: 8),
                  Text(aprendizaje.efecto),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(64),
            ),
            onPressed: () async {
              await _aprobar(context, ref, aprendizaje);
              if (mounted) setState(() => _indice++);
            },
            child: const Text('Es verdad'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: () async {
              final hecho = await _corregir(context, ref, aprendizaje);
              if (mounted && hecho) setState(() => _indice++);
            },
            child: const Text('Corregir'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: () async {
              await _borrar(context, ref, aprendizaje);
              if (mounted) setState(() => _indice++);
            },
            child: const Text('Borrar'),
          ),
          const SizedBox(height: 8),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            onPressed: () => setState(() => _indice++),
            child: const Text('Saltar, sin culpa'),
          ),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Parar por hoy'),
          ),
        ],
      ),
    );
  }
}

List<Aprendizaje> _aprendizajesActuales(WidgetRef ref) {
  final historial = ref.watch(historialProvider(90)).value ?? const [];
  final conteos = <int, int>{};
  for (final entrada in historial) {
    conteos[entrada.comida.recetaId] =
        (conteos[entrada.comida.recetaId] ?? 0) + 1;
  }
  return aprendizajesDe(
    respuestas: ref.watch(aprenderProvider).value ?? const {},
    gustosReceta: ref.watch(gustosRecetaProvider).value ?? const {},
    gustosIngrediente: ref.watch(gustosIngredienteProvider).value ?? const {},
    comensales: ref.watch(comensalesTodosProvider).value ?? const [],
    titulosReceta: {
      for (final r in ref.watch(recetasProvider).value ?? const <Receta>[])
        r.id: r.titulo,
    },
    nombresIngrediente: {
      for (final b
          in ref.watch(ingredientesBaseProvider).value ??
              const <IngredienteBase>[])
        b.id: b.nombre,
    },
    conteos: conteos,
    borrados: ref.watch(aprendizajeBorradosProvider).value ?? const {},
    inferidos: ref.watch(gustosInferidosProvider).value ?? const [],
  );
}

void _avisar(BuildContext context, String texto, {VoidCallback? deshacer}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(texto),
        action: deshacer == null
            ? null
            : SnackBarAction(label: 'Deshacer', onPressed: deshacer),
      ),
    );
}

Future<void> _aprobar(
  BuildContext context,
  WidgetRef ref,
  Aprendizaje aprendizaje,
) async {
  final valorar = ref.read(valorarProvider);
  if (aprendizaje.tipo == TipoAprendizaje.inferido) {
    await valorar.receta(
      aprendizaje.comensalId!,
      aprendizaje.recetaId!,
      GustoReceta.leGusta,
    );
    await ref.read(gustosInferidosProvider.notifier).quitar(aprendizaje.id);
    ref.invalidate(gustosRecetaProvider);
    if (context.mounted) {
      _avisar(
        context,
        'Aprobado: ahora cuenta entero en las ideas.',
        deshacer: () async {
          await valorar.receta(
            aprendizaje.comensalId!,
            aprendizaje.recetaId!,
            null,
          );
          ref.invalidate(gustosRecetaProvider);
        },
      );
    }
    return;
  }
  // Deducido de la casa: pasa a gusto de la familia activa.
  final comensales = ref.read(comensalesProvider).value ?? const [];
  for (final comensal in comensales) {
    await valorar.receta(
      comensal.id,
      aprendizaje.recetaId!,
      GustoReceta.leGusta,
    );
  }
  ref.invalidate(gustosRecetaProvider);
  if (context.mounted) {
    _avisar(
      context,
      'Aprobado: ahora cuenta entero como gusto de la familia.',
      deshacer: () async {
        for (final comensal in comensales) {
          await valorar.receta(comensal.id, aprendizaje.recetaId!, null);
        }
        ref.invalidate(gustosRecetaProvider);
      },
    );
  }
}

Future<bool> _corregir(
  BuildContext context,
  WidgetRef ref,
  Aprendizaje aprendizaje,
) async {
  final valorar = ref.read(valorarProvider);
  switch (aprendizaje.tipo) {
    case TipoAprendizaje.formulario:
      final bloque = bloquesAprender.indexWhere(
        (b) => b.preguntas.any((p) => p.id == aprendizaje.preguntaId),
      );
      if (bloque < 0) return false;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => BloqueAprenderPantalla(
            bloque: bloque,
            preguntaId: aprendizaje.preguntaId,
          ),
        ),
      );
      return true;
    case TipoAprendizaje.gustoReceta:
      final elegido = await _elegir(context, '¿Cómo queda?', [
        ('Le encanta', GustoReceta.leEncanta),
        ('Le gusta', GustoReceta.leGusta),
        ('No le gusta', GustoReceta.noLeGusta),
      ]);
      if (elegido == null) return false;
      await valorar.receta(
        aprendizaje.comensalId!,
        aprendizaje.recetaId!,
        elegido,
      );
      ref.invalidate(gustosRecetaProvider);
      if (!context.mounted) return true;
      _avisar(context, 'Corregido: manda lo que digas tú.');
      return true;
    case TipoAprendizaje.gustoIngrediente:
      final elegido = await _elegir(context, '¿Cómo queda?', [
        ('Le gusta', GustoIngrediente.leGusta),
        ('No le gusta', GustoIngrediente.noLeGusta),
        ('Ni probarlo', GustoIngrediente.noLoCome),
      ]);
      if (elegido == null) return false;
      await valorar.ingrediente(
        aprendizaje.comensalId!,
        aprendizaje.ingredienteId!,
        elegido,
      );
      ref.invalidate(gustosIngredienteProvider);
      if (!context.mounted) return true;
      _avisar(context, 'Corregido: manda lo que digas tú.');
      return true;
    case TipoAprendizaje.deducido:
      final elegido = await _elegir(context, '¿Cómo es de verdad?', [
        ('Nos gusta', 'gusta'),
        ('No nos gusta', 'no'),
        ('No es verdad, bórralo', 'borrar'),
      ]);
      if (elegido == null) return false;
      if (elegido == 'borrar') {
        if (!context.mounted) return true;
        await _borrar(context, ref, aprendizaje);
        return true;
      }
      final comensales = ref.read(comensalesProvider).value ?? const [];
      for (final comensal in comensales) {
        await valorar.receta(
          comensal.id,
          aprendizaje.recetaId!,
          elegido == 'gusta' ? GustoReceta.leGusta : GustoReceta.noLeGusta,
        );
      }
      ref.invalidate(gustosRecetaProvider);
      if (!context.mounted) return true;
      _avisar(context, 'Corregido: manda lo que digas tú.');
      return true;
    case TipoAprendizaje.inferido:
      final elegido = await _elegir(context, '¿Cómo es de verdad?', [
        ('Sí le gustó', 'gusta'),
        ('No le gustó', 'no'),
        ('No es verdad, bórralo', 'borrar'),
      ]);
      if (elegido == null) return false;
      if (elegido == 'borrar') {
        if (!context.mounted) return true;
        await _borrar(context, ref, aprendizaje);
        return true;
      }
      await valorar.receta(
        aprendizaje.comensalId!,
        aprendizaje.recetaId!,
        elegido == 'gusta' ? GustoReceta.leGusta : GustoReceta.noLeGusta,
      );
      await ref.read(gustosInferidosProvider.notifier).quitar(aprendizaje.id);
      ref.invalidate(gustosRecetaProvider);
      if (!context.mounted) return true;
      _avisar(context, 'Corregido: manda lo que digas tú.');
      return true;
  }
}

Future<T?> _elegir<T>(
  BuildContext context,
  String titulo,
  List<(String, T)> opciones,
) => showModalBottomSheet<T>(
  context: context,
  builder: (context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(titulo, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final (etiqueta, valor) in opciones) ...[
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(64),
              ),
              onPressed: () => Navigator.of(context).pop(valor),
              child: Text(etiqueta),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    ),
  ),
);

Future<void> _borrar(
  BuildContext context,
  WidgetRef ref,
  Aprendizaje aprendizaje,
) async {
  final valorar = ref.read(valorarProvider);
  switch (aprendizaje.tipo) {
    case TipoAprendizaje.formulario:
      final respuestas = ref.read(aprenderProvider).value ?? const {};
      final anterior = respuestas[aprendizaje.preguntaId];
      await ref
          .read(aprenderProvider.notifier)
          .deshacer(aprendizaje.preguntaId!);
      if (context.mounted) {
        _avisar(
          context,
          'Borrado: ya no cambia tus ideas.',
          deshacer: anterior == null
              ? null
              : () => ref
                    .read(aprenderProvider.notifier)
                    .responder(aprendizaje.preguntaId!, anterior),
        );
      }
    case TipoAprendizaje.gustoReceta:
      final anterior =
          (ref.read(gustosRecetaProvider).value ?? const {})[(
            aprendizaje.comensalId!,
            aprendizaje.recetaId!,
          )];
      await valorar.receta(
        aprendizaje.comensalId!,
        aprendizaje.recetaId!,
        null,
      );
      ref.invalidate(gustosRecetaProvider);
      if (context.mounted) {
        _avisar(
          context,
          'Borrado: ese gusto ya no manda.',
          deshacer: anterior == null
              ? null
              : () async {
                  await valorar.receta(
                    aprendizaje.comensalId!,
                    aprendizaje.recetaId!,
                    anterior,
                  );
                  ref.invalidate(gustosRecetaProvider);
                },
        );
      }
    case TipoAprendizaje.gustoIngrediente:
      final anterior =
          (ref.read(gustosIngredienteProvider).value ?? const {})[(
            aprendizaje.comensalId!,
            aprendizaje.ingredienteId!,
          )];
      await valorar.ingrediente(
        aprendizaje.comensalId!,
        aprendizaje.ingredienteId!,
        null,
      );
      ref.invalidate(gustosIngredienteProvider);
      if (context.mounted) {
        _avisar(
          context,
          'Borrado: ese gusto ya no manda.',
          deshacer: anterior == null
              ? null
              : () async {
                  await valorar.ingrediente(
                    aprendizaje.comensalId!,
                    aprendizaje.ingredienteId!,
                    anterior,
                  );
                  ref.invalidate(gustosIngredienteProvider);
                },
        );
      }
    case TipoAprendizaje.deducido:
      await ref
          .read(aprendizajeBorradosProvider.notifier)
          .borrar(aprendizaje.id);
      if (context.mounted) {
        _avisar(
          context,
          'Borrado: ya no lo creo ni pesa en las ideas.',
          deshacer: () => ref
              .read(aprendizajeBorradosProvider.notifier)
              .deshacer(aprendizaje.id),
        );
      }
    case TipoAprendizaje.inferido:
      final inferido = (ref.read(gustosInferidosProvider).value ?? const [])
          .where((g) => g.id == aprendizaje.id)
          .firstOrNull;
      await ref.read(gustosInferidosProvider.notifier).quitar(aprendizaje.id);
      if (context.mounted) {
        _avisar(
          context,
          'Borrado: ya no supongo ese sí.',
          deshacer: inferido == null
              ? null
              : () =>
                    ref.read(gustosInferidosProvider.notifier).anadir(inferido),
        );
      }
  }
}

void _detalle(BuildContext context, WidgetRef ref, Aprendizaje aprendizaje) {
  final tema = Theme.of(context);
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (contextoHoja) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              aprendizaje.porAprobar
                  ? 'Creo que… · por aprobar'
                  : '✓ Aprobado por ti',
              style: tema.textTheme.titleMedium?.copyWith(
                color: aprendizaje.porAprobar
                    ? tema.colorScheme.tertiary
                    : tema.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(aprendizaje.frase, style: tema.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Origen: ${aprendizaje.origen}'),
            const SizedBox(height: 8),
            Text('Efecto: ${aprendizaje.efecto}'),
            const SizedBox(height: 16),
            if (aprendizaje.porAprobar) ...[
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(64),
                ),
                onPressed: () async {
                  Navigator.of(contextoHoja).pop();
                  await _aprobar(context, ref, aprendizaje);
                },
                child: const Text('Es verdad'),
              ),
              const SizedBox(height: 8),
            ],
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () async {
                Navigator.of(contextoHoja).pop();
                await _corregir(context, ref, aprendizaje);
              },
              child: const Text('Corregir'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () async {
                Navigator.of(contextoHoja).pop();
                await _borrar(context, ref, aprendizaje);
              },
              child: const Text('Borrar'),
            ),
            const SizedBox(height: 8),
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () {
                Navigator.of(contextoHoja).pop();
                showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Ver efecto'),
                    content: Text(
                      '${aprendizaje.efecto}\n\nLo verás en el porqué '
                      'de las ideas de hoy y en cómo se hace el menú '
                      'de la semana.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Entendido'),
                      ),
                      FilledButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          context.go('/hoy');
                        },
                        child: const Text('Ver mis ideas de hoy'),
                      ),
                    ],
                  ),
                );
              },
              child: const Text('Ver efecto'),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Ajustes deducidos como proveedor: ideas y menú los suman a lo
/// contado sin duplicar la lectura.
final ajustesDeducidosProvider =
    FutureProvider.autoDispose<Map<int, (double, String)>>(
      (ref) => ajustesDeducidosDe(ref),
    );
