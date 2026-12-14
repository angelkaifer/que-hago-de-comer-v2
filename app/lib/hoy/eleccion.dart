import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/reloj.dart';
import '../comun/textos_dominio.dart';
import '../datos/proveedores.dart';
import '../l10n/app_localizations.dart';
import '../pantallas/modo_cocina_pantalla.dart' show DatosCocina;

/// Clave de la elección de platos de hoy (JSON de [EleccionPlatos]).
const claveEleccionPlatos = 'eleccion_platos';

/// Un plato de la elección: el común o un plato aparte especial.
class PlatoElegido {
  /// Crea el plato elegido.
  const PlatoElegido({
    required this.recetaId,
    required this.titulo,
    required this.paraIds,
    required this.paraNombres,
    this.especial = false,
  });

  /// Receta elegida.
  final int recetaId;

  /// Título, para enseñarlo sin releer el recetario.
  final String titulo;

  /// Para quiénes es este plato.
  final List<int> paraIds;

  /// Sus nombres.
  final List<String> paraNombres;

  /// Es el plato aparte de un caso especial, no el común.
  final bool especial;

  /// Datos para guardar.
  Map<String, Object?> aDatos() => {
    'receta': recetaId,
    'titulo': titulo,
    'para': paraIds,
    'nombres': paraNombres,
    'especial': especial,
  };

  /// Lee un plato guardado, o null si no cuadra.
  static PlatoElegido? desde(Map<String, Object?> datos) {
    try {
      return PlatoElegido(
        recetaId: datos['receta']! as int,
        titulo: datos['titulo']! as String,
        paraIds: [for (final id in datos['para'] as List<Object?>) id! as int],
        paraNombres: [
          for (final n in datos['nombres'] as List<Object?>) n! as String,
        ],
        especial: datos['especial'] == true,
      );
    } on Object {
      return null;
    }
  }
}

/// Los platos elegidos para un día y momento: el común y los apartes.
///
/// El sistema sabe cuáles son los especiales y para quién es cada uno,
/// para cocinar varios a la vez sin que nadie se quede sin su plato.
class EleccionPlatos {
  /// Crea la elección.
  const EleccionPlatos({
    required this.dia,
    required this.momento,
    this.platos = const [],
  });

  /// Día de la elección.
  final Dia dia;

  /// Comida o cena.
  final Momento momento;

  /// Platos en orden de elección: primero el común, luego los apartes.
  final List<PlatoElegido> platos;

  /// Platos especiales (apartes) de la elección.
  List<PlatoElegido> get especiales => [
    for (final p in platos)
      if (p.especial) p,
  ];

  /// Datos para guardar.
  Map<String, Object?> aDatos() => {
    'dia': dia.iso,
    'momento': momento.name,
    'platos': [for (final p in platos) p.aDatos()],
  };

  /// Lee la elección guardada, o null si no hay o no cuadra.
  static EleccionPlatos? desde(String? guardado) {
    if (guardado == null || guardado.isEmpty) return null;
    try {
      final datos = jsonDecode(guardado) as Map<String, Object?>;
      return EleccionPlatos(
        dia: Dia.parse(datos['dia']! as String),
        momento: Momento.values.byName(datos['momento']! as String),
        platos: [
          for (final p in datos['platos'] as List<Object?>)
            ?PlatoElegido.desde(p! as Map<String, Object?>),
        ],
      );
    } on Object {
      return null;
    }
  }
}

/// Ordinal en llano para decir «segundo plato», «tercer plato»…
String ordinalPlato(int posicion) => switch (posicion) {
  1 => 'primer',
  2 => 'segundo',
  3 => 'tercer',
  4 => 'cuarto',
  5 => 'quinto',
  _ => '$posicion.º',
};

/// Controlador de la elección: añade apartes sin pasar del límite.
class EleccionControlador extends AsyncNotifier<EleccionPlatos?> {
  @override
  Future<EleccionPlatos?> build() async {
    final eleccion = EleccionPlatos.desde(
      await ref.read(repositorioAjustesProvider).leer(claveEleccionPlatos),
    );
    final hoy = Dia.de(ref.read(relojProvider).ahora());
    // La elección de otro día ya no manda: hoy se elige de nuevo.
    return eleccion?.dia == hoy ? eleccion : null;
  }

  Future<void> _guardar(EleccionPlatos eleccion) async {
    await ref
        .read(repositorioAjustesProvider)
        .escribir(claveEleccionPlatos, jsonEncode(eleccion.aDatos()));
    state = AsyncData(eleccion);
  }

  /// Añade un plato a la elección de ese día y momento.
  ///
  /// Args:
  ///   dia: día de la comida.
  ///   momento: comida o cena.
  ///   plato: plato a añadir (común o aparte especial).
  ///   limite: máximo de platos a la vez en esta casa.
  ///
  /// Returns:
  ///   La posición que ocupa (1, 2, 3…), o null si ya estaba o se ha
  ///   llegado al límite.
  Future<int?> anadir({
    required Dia dia,
    required Momento momento,
    required PlatoElegido plato,
    required int limite,
  }) async {
    final actual = await future;
    final base =
        actual != null && actual.dia == dia && actual.momento == momento
        ? actual
        : EleccionPlatos(dia: dia, momento: momento);
    final yaEsta = base.platos.indexWhere((p) => p.recetaId == plato.recetaId);
    if (yaEsta >= 0) return yaEsta + 1;
    if (base.platos.length >= limite) return null;
    final nueva = EleccionPlatos(
      dia: dia,
      momento: momento,
      platos: [...base.platos, plato],
    );
    await _guardar(nueva);
    return nueva.platos.length;
  }

  /// Quita un plato de la elección.
  Future<void> quitar(int recetaId) async {
    final actual = await future;
    if (actual == null) return;
    await _guardar(
      EleccionPlatos(
        dia: actual.dia,
        momento: actual.momento,
        platos: [
          for (final p in actual.platos)
            if (p.recetaId != recetaId) p,
        ],
      ),
    );
  }
}

/// Proveedor de la elección de platos de hoy.
final eleccionProvider =
    AsyncNotifierProvider<EleccionControlador, EleccionPlatos?>(
      EleccionControlador.new,
    );

/// Resultado de confirmar un apunte que deja a alguien fuera.
typedef ConfirmacionApunte = ({Set<int> pueden, bool anadirOtro});

/// Avisa por nombre de quién no podría comer un plato antes de
/// apuntarlo, y recuerda añadir su plato aparte.
///
/// Apuntar un plato con gluten (o que rompe una decisión estricta) está
/// permitido: lo que no vale es que quien no puede comerlo se quede
/// olvidado. Si todos pueden, no pregunta nada.
///
/// Args:
///   context: contexto de la pantalla.
///   receta: plato que se quiere apuntar.
///   presentes: quienes comen.
///   dia: día de la comida.
///   dietasPropias: dietas creadas por la familia.
///
/// Returns:
///   Quiénes pueden comerlo y si se quiere añadir otro plato para quien
///   no puede, o null si se cancela el apunte.
Future<ConfirmacionApunte?> confirmarApunte(
  BuildContext context, {
  required Receta receta,
  required List<Comensal> presentes,
  required Dia dia,
  List<DietaPropia> dietasPropias = const [],
  Map<int, PatronAlimentario> patronesPorComensal = const {},
  Set<int> yaConPlato = const {},
}) async {
  final textos = Textos.of(context);
  // Quien ya tiene su plato aparte elegido no vuelve a salir en el
  // aviso: no está olvidado, tiene su segundo plato.
  final fuera = quienesNoPuedenComer(
    receta,
    presentes,
    dia,
    dietasPropias: dietasPropias,
    patronesPorComensal: patronesPorComensal,
  );
  final pueden = {
    for (final c in presentes)
      if (!fuera.any((f) => f.$1.id == c.id)) c.id,
  };
  final fueraSinPlato = [
    for (final f in fuera)
      if (!yaConPlato.contains(f.$1.id)) f,
  ];
  if (fueraSinPlato.isEmpty) return (pueden: pueden, anadirOtro: false);
  final nombres = unirLista([
    for (final f in fueraSinPlato) f.$1.nombre,
  ], textos.y);
  final motivos = [
    for (final (comensal, motivo) in fueraSinPlato)
      '${comensal.nombre} $motivo',
  ].join('; ');
  final anadirOtro = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Ojo: $nombres no podría comerlo'),
      content: Text(
        '«${receta.titulo}» se puede apuntar, pero $motivos. '
        'Recuerda añadir un segundo plato para $nombres, '
        'para que nadie se quede sin comer.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(textos.cancelar),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Apuntarlo así'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('Añadir un plato para $nombres'),
        ),
      ],
    ),
  );
  if (anadirOtro == null) return null;
  return (pueden: pueden, anadirOtro: anadirOtro);
}

/// Cuántos comen un plato concreto, para escalar sus ingredientes.
///
/// El común es para quienes pueden comerlo y el aparte solo para quien
/// lo tiene: las cantidades no se escalan por toda la familia si el
/// plato es de una persona. Si el plato ya está en la elección, manda
/// para quién se guardó; si no, cuentan los presentes que pueden
/// comerlo según lo apuntado.
///
/// Args:
///   receta: plato a cocinar.
///   presentes: quienes comen hoy en ese momento.
///   eleccion: elección guardada de hoy, si la hay.
///   dia: día de la comida.
///   dietasPropias: dietas creadas por la familia.
///   patronesPorComensal: dieta que sigue cada comensal.
///
/// Returns:
///   Número de comensales del plato, al menos uno.
int comensalesDelPlato(
  Receta receta, {
  required List<Comensal> presentes,
  EleccionPlatos? eleccion,
  required Dia dia,
  List<DietaPropia> dietasPropias = const [],
  Map<int, PatronAlimentario> patronesPorComensal = const {},
}) {
  final elegido = eleccion?.platos
      .where((p) => p.recetaId == receta.id)
      .firstOrNull;
  if (elegido != null && elegido.paraIds.isNotEmpty) {
    return elegido.paraIds.length;
  }
  final fuera = quienesNoPuedenComer(
    receta,
    presentes,
    dia,
    dietasPropias: dietasPropias,
    patronesPorComensal: patronesPorComensal,
  );
  // Sin nadie marcado no hay comensales del plato: la ficha usa
  // entonces las raciones de la receta.
  return presentes.length - fuera.length;
}

/// Tarjeta con la elección de hoy: el común y los especiales, para
/// cocinar varios platos sabiendo cuál es de quién.
class TarjetaEleccion extends ConsumerWidget {
  /// Crea la tarjeta; sin elección de hoy no se enseña.
  const TarjetaEleccion({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eleccion = ref.watch(eleccionProvider).value;
    if (eleccion == null || eleccion.platos.isEmpty) {
      return const SizedBox.shrink();
    }
    final tema = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              eleccion.platos.length == 1
                  ? 'A cocinar hoy'
                  : 'A cocinar hoy: ${eleccion.platos.length} platos',
              style: tema.textTheme.titleMedium,
            ),
            for (var i = 0; i < eleccion.platos.length; i++) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  eleccion.platos[i].especial
                      ? Icons.star_outline
                      : Icons.restaurant_outlined,
                ),
                title: Text(eleccion.platos[i].titulo),
                subtitle: Text(
                  eleccion.platos[i].especial
                      ? 'Plato aparte para '
                            '${eleccion.platos[i].paraNombres.join(' y ')}'
                      : 'Plato común para '
                            '${eleccion.platos[i].paraNombres.join(' y ')}',
                ),
                trailing: IconButton(
                  tooltip: 'Quitar de la elección',
                  icon: const Icon(Icons.close),
                  onPressed: () => ref
                      .read(eleccionProvider.notifier)
                      .quitar(eleccion.platos[i].recetaId),
                ),
              ),
              FilledButton.tonal(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: () => context.push(
                  '/receta/${eleccion.platos[i].recetaId}/cocinar',
                  extra: DatosCocina(
                    raciones: eleccion.platos[i].paraIds.length,
                    yaApuntada: true,
                    otro: eleccion.platos.length > 1
                        ? eleccion.platos
                              .firstWhere(
                                (p) =>
                                    p.recetaId != eleccion.platos[i].recetaId,
                              )
                              .recetaId
                        : null,
                    racionesOtro: eleccion.platos.length > 1
                        ? eleccion.platos
                              .firstWhere(
                                (p) =>
                                    p.recetaId != eleccion.platos[i].recetaId,
                              )
                              .paraIds
                              .length
                        : null,
                  ),
                ),
                child: const Text('Cocinar'),
              ),
            ],
            if (eleccion.platos.length > 1)
              const Text(
                'Cocina cada plato con su botón: el sistema sabe cuál es '
                'el común y cuál es el aparte de cada uno.',
              ),
          ],
        ),
      ),
    );
  }
}
