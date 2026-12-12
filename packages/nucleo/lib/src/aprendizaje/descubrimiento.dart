import 'dart:math' as math;

import '../dominio/grupo_plato.dart';

/// Premio a la incertidumbre para elegir la receta «Para probar».
///
/// Es el término de exploración de UCB1: grande para lo nunca cocinado y
/// decreciente con cada vez que se cocina.
///
/// Args:
///   vecesCocinada: veces que la familia la ha cocinado.
///   comidasTotales: comidas apuntadas en total.
///   c: intensidad de la exploración.
///
/// Returns:
///   El premio, positivo.
double premioDescubrimiento(
  int vecesCocinada,
  int comidasTotales, {
  double c = 0.5,
}) =>
    c * math.sqrt(math.log(math.max(comidasTotales, 2)) / (vecesCocinada + 1));

/// Impulso por tipo de plato para que la semana se parezca a la mezcla
/// habitual de la familia (calibración, como en Netflix).
///
/// Args:
///   historia: veces de cada tipo en toda la historia.
///   recientes: veces de cada tipo en los últimos 14 días.
///   fuerza: cuánto se compensa la diferencia.
///
/// Returns:
///   Impulso (≥ 0) para los tipos que van por debajo de lo habitual.
Map<GrupoPlato, double> impulsoCalibracion(
  Map<GrupoPlato, int> historia,
  Map<GrupoPlato, int> recientes, {
  double fuerza = 0.5,
}) {
  final th = historia.values.fold(0, (a, b) => a + b);
  final tr = recientes.values.fold(0, (a, b) => a + b);
  if (th == 0) return const {};
  return {
    for (final g in historia.keys)
      g:
          fuerza *
          math.max(
            0,
            historia[g]! / th - (tr == 0 ? 0 : (recientes[g] ?? 0) / tr),
          ),
  };
}
