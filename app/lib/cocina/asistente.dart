import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../datos/proveedores.dart';

/// Clave de ajustes del ritmo personal en la cocina.
const claveRitmo = 'ritmo_cocina';

/// Clave de ajustes de la hora de comer (`HH:MM`).
const claveHoraComida = 'hora_comida';

/// Clave de ajustes de la hora de cenar (`HH:MM`).
const claveHoraCena = 'hora_cena';

/// Hora habitual de comer en España si no se ha dicho otra.
const horaComidaPorDefecto = (14, 0);

/// Hora habitual de cenar en España si no se ha dicho otra.
const horaCenaPorDefecto = (21, 0);

/// Ritmo personal: cuánto tarda quien cocina en las tareas que el asistente
/// estima (1 = lo previsto). Se aprende al terminar cada receta.
final ritmoProvider = FutureProvider<double>((ref) async {
  final texto = await ref.watch(repositorioAjustesProvider).leer(claveRitmo);
  return double.tryParse(texto ?? '') ?? 1;
});

/// Ajusta el ritmo con una sesión terminada.
///
/// Se mezcla poco a poco (una sesión pesa un 30 %) y se acota entre 0,7 y
/// 1,6 para que una tarde con interrupciones no lo desbarate.
///
/// Args:
///   ref: acceso a los proveedores.
///   previsto: minutos del plan.
///   real: minutos que se tardó de verdad.
Future<void> aprenderRitmo(WidgetRef ref, int previsto, int real) async {
  if (previsto <= 0 || real <= 0) return;
  final actual = await ref.read(ritmoProvider.future);
  final sesion = (real / previsto).clamp(0.7, 1.6);
  final nuevo = (actual * 0.7 + sesion * 0.3).clamp(0.7, 1.6);
  await ref
      .read(repositorioAjustesProvider)
      .escribir(claveRitmo, nuevo.toStringAsFixed(2));
  ref.invalidate(ritmoProvider);
}

/// Hora a la que se come o se cena, guardada o la habitual.
final horaObjetivoProvider = FutureProvider.family<(int, int), Momento>((
  ref,
  momento,
) async {
  final clave = momento == Momento.comida ? claveHoraComida : claveHoraCena;
  final texto = await ref.watch(repositorioAjustesProvider).leer(clave);
  final partes = (texto ?? '').split(':');
  final h = partes.length == 2 ? int.tryParse(partes[0]) : null;
  final m = partes.length == 2 ? int.tryParse(partes[1]) : null;
  if (h != null && m != null && h >= 0 && h < 24 && m >= 0 && m < 60) {
    return (h, m);
  }
  return momento == Momento.comida ? horaComidaPorDefecto : horaCenaPorDefecto;
});

/// Guarda la hora de comer o cenar.
///
/// Args:
///   ref: acceso a los proveedores.
///   momento: comida o cena.
///   hora: hora y minuto.
Future<void> guardarHoraObjetivo(
  WidgetRef ref,
  Momento momento,
  (int, int) hora,
) async {
  final (h, m) = hora;
  await ref
      .read(repositorioAjustesProvider)
      .escribir(
        momento == Momento.comida ? claveHoraComida : claveHoraCena,
        '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}',
      );
  ref.invalidate(horaObjetivoProvider(momento));
}

/// Plan de tiempos de una receta con guion, al ritmo de quien cocina; null
/// si la receta no tiene guion.
///
/// Args:
///   receta: receta a cocinar.
///   ritmo: ritmo personal.
///   cocina: fuegos y horno; mientras algo hornea se sigue con otros pasos.
///
/// Returns:
///   El plan, o null.
PlanCocina? planDe(
  Receta receta,
  double ritmo, {
  Cocina cocina = const Cocina(),
}) => switch (receta.guion) {
  final g? => planEnCocina(g, planificar(g, ritmo: ritmo), cocina: cocina),
  null => null,
};

/// Pasos del modo cocina en el orden del plan, con la fase solo cuando cambia
/// y los avisos de seguridad de cada paso añadidos a sus críticos.
///
/// Args:
///   visibles: pasos del guion por nivel, uno por paso del guion.
///   plan: plan de tiempos.
///   seguridad: avisos de seguridad de la receta.
///
/// Returns:
///   Los pasos ordenados y la tarea de cada uno.
List<(PasoVisible, TareaPlan?)> pasosDelPlan(
  List<PasoVisible> visibles,
  PlanCocina? plan,
  List<AvisoSeguridad> seguridad,
) {
  List<String> criticosDe(int paso, PasoVisible v) => [
    ...v.criticos,
    for (final a in seguridad)
      if (a.momento == MomentoSeguridad.enPaso && a.paso == paso) a.texto,
  ];
  if (plan == null || visibles.isEmpty) {
    return [for (final v in visibles) (v, null)];
  }
  String? faseAnterior;
  return [
    for (final t in plan.tareas)
      if (t.paso < visibles.length)
        (
          _conFase(
            visibles[t.paso],
            criticosDe(t.paso, visibles[t.paso]),
            t.fase == faseAnterior ? null : (faseAnterior = t.fase),
            // «Enciende el horno» pasó a un aviso en el paso justo.
            sinHorno: t.paso == plan.hornoMovido,
          ),
          t,
        ),
  ];
}

PasoVisible _conFase(
  PasoVisible v,
  List<String> criticos,
  String? fase, {
  bool sinHorno = false,
}) => PasoVisible(
  texto: sinHorno ? sinEncenderHorno(v.texto) : v.texto,
  fase: fase,
  minutos: v.minutos,
  fuego: v.fuego,
  listoCuando: v.listoCuando,
  porque: v.porque,
  error: v.error,
  mientras: v.mientras,
  tecnica: v.tecnica,
  higiene: v.higiene,
  criticos: criticos,
  ingredientes: v.ingredientes,
  esPrevio: v.esPrevio,
);
