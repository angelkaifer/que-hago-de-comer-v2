import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/reloj.dart';
import '../comun/textos_dominio.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../l10n/app_localizations.dart';
import 'aprendizaje_unico.dart';
import 'eleccion.dart';
import 'peticion.dart';

/// Clave de las comidas cocinadas pendientes de «¿os ha gustado?».
const claveHabeisComido = 'habeis_comido';

/// Una comida ya cocinada («¡Listo! Buen provecho») pendiente de
/// saber si gustó. Se pregunta después de comer, en «Ideas de hoy»,
/// nunca antes de probarla.
class ComidaPorValorar {
  /// Crea la comida pendiente.
  const ComidaPorValorar({
    required this.recetaId,
    required this.titulo,
    required this.dia,
    required this.momento,
    required this.paraIds,
    required this.paraNombres,
    this.preguntarDesde,
    this.posposiciones = 0,
  });

  /// Receta cocinada.
  final int recetaId;

  /// Título, para enseñarlo sin releer el recetario.
  final String titulo;

  /// Día en que se cocinó.
  final Dia dia;

  /// Comida o cena.
  final Momento momento;

  /// Quiénes comieron este plato.
  final List<int> paraIds;

  /// Sus nombres.
  final List<String> paraNombres;

  /// Desde cuándo se puede preguntar: nunca antes de comer. Al
  /// terminar de cocinar queda pendiente y aparece después, al
  /// volver a abrir o en el tramo siguiente.
  final DateTime? preguntarDesde;

  /// Veces que se dejó para después con «Ahora no».
  final int posposiciones;

  /// Si ya toca preguntar a esta hora.
  bool tocaPreguntar(DateTime ahora) =>
      preguntarDesde == null || !ahora.isBefore(preguntarDesde!);

  /// Datos para guardar.
  Map<String, Object?> aDatos() => {
    'receta': recetaId,
    'titulo': titulo,
    'dia': dia.iso,
    'momento': momento.name,
    'para': paraIds,
    'nombres': paraNombres,
    if (preguntarDesde != null) 'desde': preguntarDesde!.toIso8601String(),
    'posposiciones': posposiciones,
  };

  /// Lee una comida guardada, o null si no cuadra.
  static ComidaPorValorar? desde(Map<String, Object?> datos) {
    try {
      return ComidaPorValorar(
        recetaId: datos['receta']! as int,
        titulo: datos['titulo']! as String,
        dia: Dia.parse(datos['dia']! as String),
        momento: Momento.values.byName(datos['momento']! as String),
        paraIds: [for (final id in datos['para'] as List<Object?>) id! as int],
        paraNombres: [
          for (final n in datos['nombres'] as List<Object?>) n! as String,
        ],
        preguntarDesde: datos['desde'] is String
            ? DateTime.tryParse(datos['desde']! as String)
            : null,
        posposiciones: datos['posposiciones'] is int
            ? datos['posposiciones']! as int
            : 0,
      );
    } on Object {
      return null;
    }
  }
}

/// Cola de «Habéis comido»: una entrada por cada plato cocinado.
class HabeisComidoControlador extends AsyncNotifier<List<ComidaPorValorar>> {
  @override
  Future<List<ComidaPorValorar>> build() async {
    final guardado = await ref
        .read(repositorioAjustesProvider)
        .leer(claveHabeisComido);
    if (guardado == null || guardado.isEmpty) return const [];
    try {
      return [
        for (final e in jsonDecode(guardado) as List<Object?>)
          ?ComidaPorValorar.desde(e! as Map<String, Object?>),
      ];
    } on Object {
      return const [];
    }
  }

  Future<void> _guardar(List<ComidaPorValorar> cola) async {
    await ref
        .read(repositorioAjustesProvider)
        .escribir(
          claveHabeisComido,
          jsonEncode([for (final c in cola) c.aDatos()]),
        );
    state = AsyncData(cola);
  }

  /// Apunta un plato recién cocinado para preguntar si gustó.
  ///
  /// Args:
  ///   comida: plato, día, momento y quiénes lo comen.
  Future<void> anadir(ComidaPorValorar comida) async {
    final cola = await future;
    final sinRepetir = [
      for (final c in cola)
        if (!(c.recetaId == comida.recetaId &&
            c.dia == comida.dia &&
            c.momento == comida.momento))
          c,
    ];
    await _guardar([...sinRepetir, comida]);
  }

  /// Responde «¿os ha gustado?» y guarda los gustos de cada uno.
  ///
  /// Args:
  ///   comida: comida valorada.
  ///   noGustaron: ids de quienes no les gustó.
  ///   comieron: ids de quienes comieron de verdad; por defecto,
  ///     todos los de la comida. Quien no comió no recibe gusto.
  ///   inferirResto: con «A algunos no», el resto sí se guarda como
  ///     inferido («creo que», pesa menos y corregible en lo
  ///     aprendido), no como sí dicho. Con «Sí» todos, es firme.
  Future<void> responder(
    ComidaPorValorar comida, {
    required Set<int> noGustaron,
    Set<int>? comieron,
    bool inferirResto = false,
  }) async {
    final valorar = ref.read(valorarProvider);
    final quienesComieron = comieron ?? comida.paraIds.toSet();
    for (final id in comida.paraIds) {
      if (!quienesComieron.contains(id)) continue;
      if (noGustaron.contains(id)) {
        // «No» a este plato: baja su peso, sin veto al ingrediente
        // ni para siempre; se corrige en lo aprendido.
        await valorar.receta(id, comida.recetaId, GustoReceta.noLeGusta);
      } else if (inferirResto) {
        final indice = comida.paraIds.indexOf(id);
        await ref
            .read(gustosInferidosProvider.notifier)
            .anadir(
              GustoInferido(
                comensalId: id,
                recetaId: comida.recetaId,
                titulo: comida.titulo,
                nombre: indice < comida.paraNombres.length
                    ? comida.paraNombres[indice]
                    : 'Comensal',
              ),
            );
      } else {
        await valorar.receta(id, comida.recetaId, GustoReceta.leGusta);
      }
    }
    ref.invalidate(gustosRecetaProvider);
    final cola = await future;
    await _guardar([
      for (final c in cola)
        if (!(c.recetaId == comida.recetaId &&
            c.dia == comida.dia &&
            c.momento == comida.momento))
          c,
    ]);
  }

  /// Deja la pregunta para después, sin insistir en la misma comida
  /// y sin guardar ningún gusto. A la segunda, se olvida.
  ///
  /// Args:
  ///   comida: comida que se deja para después.
  ///   ahora: hora actual.
  Future<void> posponer(ComidaPorValorar comida, DateTime ahora) async {
    if (comida.posposiciones >= 1) {
      await olvidar(comida);
      return;
    }
    final cola = await future;
    await _guardar([
      for (final c in cola)
        if (c.recetaId == comida.recetaId &&
            c.dia == comida.dia &&
            c.momento == comida.momento)
          ComidaPorValorar(
            recetaId: c.recetaId,
            titulo: c.titulo,
            dia: c.dia,
            momento: c.momento,
            paraIds: c.paraIds,
            paraNombres: c.paraNombres,
            preguntarDesde: ahora.add(const Duration(hours: 3)),
            posposiciones: c.posposiciones + 1,
          )
        else
          c,
    ]);
  }

  /// Quita la pregunta sin guardar ningún gusto.
  ///
  /// Args:
  ///   comida: comida que ya no se pregunta.
  Future<void> olvidar(ComidaPorValorar comida) async {
    final cola = await future;
    await _guardar([
      for (final c in cola)
        if (!(c.recetaId == comida.recetaId &&
            c.dia == comida.dia &&
            c.momento == comida.momento))
          c,
    ]);
  }
}

/// Proveedor de «Habéis comido».
final habeisComidoProvider =
    AsyncNotifierProvider<HabeisComidoControlador, List<ComidaPorValorar>>(
      HabeisComidoControlador.new,
    );

/// Vista «Habéis comido:» en «Ideas de hoy», una tarjeta por comida
/// cocinada pendiente de valorar.
class TarjetaHabeisComido extends ConsumerWidget {
  /// Crea la vista; sin comidas pendientes no se enseña.
  const TarjetaHabeisComido({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // La tarjeta del plato cocinado se ve desde que se cocina; el
    // «¿os ha gustado?» solo cuando ya toca preguntar, nunca antes
    // de comer.
    final cola =
        ref.watch(habeisComidoProvider).value ?? const <ComidaPorValorar>[];
    if (cola.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final comida in cola) _TarjetaComida(comida: comida)],
    );
  }
}

class _TarjetaComida extends ConsumerStatefulWidget {
  const _TarjetaComida({required this.comida});

  final ComidaPorValorar comida;

  @override
  ConsumerState<_TarjetaComida> createState() => _TarjetaComidaState();
}

class _TarjetaComidaState extends ConsumerState<_TarjetaComida> {
  bool _eligiendo = false;
  final Set<int> _noGustaron = {};
  // Quiénes comieron de verdad; por defecto, todos los marcados.
  final Set<int> _noComieron = {};

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final comida = widget.comida;
    // Si no se sabe quién comió, se pregunta a quienes están marcados
    // hoy; si tampoco, a la familia activa.
    final todos = ref.watch(comensalesTodosProvider).value ?? const [];
    final presentes = ref.watch(presentesProvider);
    final quienes = comida.paraIds.isNotEmpty
        ? [
            for (var i = 0; i < comida.paraIds.length; i++)
              (
                comida.paraIds[i],
                i < comida.paraNombres.length
                    ? comida.paraNombres[i]
                    : 'Comensal',
              ),
          ]
        : [
            for (final c in todos)
              if (presentes.isEmpty ? c.activo : presentes.contains(c.id))
                (c.id, c.nombre),
          ];
    final efectiva = ComidaPorValorar(
      recetaId: comida.recetaId,
      titulo: comida.titulo,
      dia: comida.dia,
      momento: comida.momento,
      paraIds: [for (final q in quienes) q.$1],
      paraNombres: [for (final q in quienes) q.$2],
      preguntarDesde: comida.preguntarDesde,
      posposiciones: comida.posposiciones,
    );
    final comieron = {
      for (final q in quienes)
        if (!_noComieron.contains(q.$1)) q.$1,
    };
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Habéis comido: ${comida.titulo}',
                style: tema.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 4),
            if (!comida.tocaPreguntar(ref.watch(relojProvider).ahora()))
              const Text(
                'Cuando hayáis comido, aquí podréis contar si os ha '
                'gustado, cada uno lo suyo.',
              )
            else
              Text('¿Os ha gustado?', style: tema.textTheme.titleSmall),
            if (comida.tocaPreguntar(ref.watch(relojProvider).ahora())) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(88, 56),
                    ),
                    onPressed: () async {
                      await ref
                          .read(habeisComidoProvider.notifier)
                          .responder(
                            efectiva,
                            noGustaron: const {},
                            comieron: comieron,
                          );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Guardado: os gustó a todos. La app lo '
                              'tendrá en cuenta.',
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text('Sí'),
                  ),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(88, 56),
                    ),
                    onPressed: () => setState(() => _eligiendo = !_eligiendo),
                    child: const Text('A algunos no'),
                  ),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(88, 56),
                    ),
                    onPressed: () async {
                      await ref
                          .read(habeisComidoProvider.notifier)
                          .responder(
                            efectiva,
                            noGustaron: comieron,
                            comieron: comieron,
                          );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Guardado: no os gustó. La app lo '
                              'tendrá en cuenta.',
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text('No'),
                  ),
                ],
              ),
              if (_eligiendo) ...[
                const SizedBox(height: 12),
                const Text(
                  '¿A quién no le ha gustado? Al resto le guardamos '
                  'que sí le gustó, como «creo que»: pesa menos que '
                  'un sí dicho y se corrige en «Lo que ha aprendido».',
                ),
                for (final (id, nombre) in quienes)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text('A $nombre no le gustó'),
                    value: _noGustaron.contains(id),
                    onChanged: (si) => setState(() {
                      if (si ?? false) {
                        _noGustaron.add(id);
                      } else {
                        _noGustaron.remove(id);
                      }
                    }),
                  ),
                const SizedBox(height: 8),
                const Text('¿Comieron todos? Desmarca a quien no comió:'),
                for (final (id, nombre) in quienes)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text('$nombre comió'),
                    value: !_noComieron.contains(id),
                    onChanged: (si) => setState(() {
                      if (si ?? false) {
                        _noComieron.remove(id);
                      } else {
                        _noComieron.add(id);
                        _noGustaron.remove(id);
                      }
                    }),
                  ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: _noGustaron.isEmpty
                      ? null
                      : () async {
                          await ref
                              .read(habeisComidoProvider.notifier)
                              .responder(
                                efectiva,
                                noGustaron: _noGustaron,
                                comieron: comieron,
                                inferirResto: true,
                              );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Guardado: a '
                                  '${unirLista([for (final q in quienes)
                                    if (_noGustaron.contains(q.$1)) q.$2], textos.y)} '
                                  'no le gustó y al resto sí.',
                                ),
                              ),
                            );
                          }
                        },
                  child: const Text('Guardar'),
                ),
              ],
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => ref
                      .read(habeisComidoProvider.notifier)
                      .posponer(comida, ref.read(relojProvider).ahora()),
                  child: Text(textos.ahoraNo),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Apunta en «Habéis comido» los platos recién cocinados y retira la
/// elección ya cocinada de «Ideas de hoy».
///
/// Args:
///   ref: acceso a los proveedores.
///   platos: recetas cocinadas, con quién come cada una.
Future<void> registrarCocinados(
  WidgetRef ref,
  List<({Receta receta, List<int> paraIds, List<String> paraNombres})> platos,
) async {
  final ahora = ref.read(relojProvider).ahora();
  final dia = Dia.delMomento(ahora);
  final momento = ref.read(peticionProvider).momentoEn(ahora);
  for (final plato in platos) {
    // Historial: cada plato cocinado queda registrado, también el
    // segundo; añadir no borra el otro plato del mismo hueco.
    if (plato.paraIds.isNotEmpty) {
      await ref
          .read(repositorioComidasProvider)
          .anadir(
            Comida(
              dia: dia,
              momento: momento,
              recetaId: plato.receta.id,
              comensales: plato.paraIds.toSet(),
            ),
          );
    }
    // Ya cocinado: sale de «A cocinar hoy» y entra en «Habéis comido».
    await ref.read(eleccionProvider.notifier).quitar(plato.receta.id);
    await ref
        .read(habeisComidoProvider.notifier)
        .anadir(
          ComidaPorValorar(
            recetaId: plato.receta.id,
            titulo: plato.receta.titulo,
            dia: dia,
            momento: momento,
            paraIds: plato.paraIds,
            paraNombres: plato.paraNombres,
            // Nunca antes de comer: queda pendiente y aparece
            // después, al volver a abrir o en el tramo siguiente.
            preguntarDesde: ahora.add(const Duration(minutes: 45)),
          ),
        );
  }
  ref.invalidate(historialProvider);
}
