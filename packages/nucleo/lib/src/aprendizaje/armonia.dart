import 'dart:math' as math;

import '../dominio/dia.dart';

/// Comida ya hecha, vista desde la armonía de la mesa.
typedef ComidaHecha = ({Dia dia, int recetaId, Set<int> presentes});

/// Armonía del grupo: que todos disfruten a lo largo de los días.
///
/// Sigue la recomendación secuencial a grupos: cada comensal lleva la cuenta
/// de lo que ha disfrutado en los últimos días; quien va por detrás pesa más
/// hoy, y el peso de la peor afinidad (α) sube cuando la semana ha sido
/// desigual.
class Armonia {
  Armonia._(this.disfrute, this.alfa);

  /// Calcula la armonía a partir de las comidas recientes.
  ///
  /// Args:
  ///   comidas: comidas hechas (cualquier antigüedad; se filtra por [dias]).
  ///   afinidad: afinidad de un comensal con una receta.
  ///   comensales: comensales activos.
  ///   hoy: día de referencia.
  ///   dias: ventana de la cuenta de disfrute.
  ///
  /// Returns:
  ///   La armonía con disfrute por comensal y α.
  factory Armonia.calcular({
    required List<ComidaHecha> comidas,
    required double Function(int comensalId, int recetaId) afinidad,
    required List<int> comensales,
    required Dia hoy,
    int dias = 7,
  }) {
    final disfrute = <int, double>{};
    for (final c in comensales) {
      final suyas = [
        for (final m in comidas)
          if (m.presentes.contains(c) &&
              hoy.diasDesde(m.dia) >= 0 &&
              hoy.diasDesde(m.dia) < dias)
            afinidad(c, m.recetaId),
      ];
      if (suyas.isNotEmpty) {
        disfrute[c] = suyas.reduce((a, b) => a + b) / suyas.length;
      }
    }
    final valores = disfrute.values;
    final desacuerdo = valores.isEmpty
        ? 0.0
        : valores.reduce(math.max) - valores.reduce(math.min);
    return Armonia._(
      Map.unmodifiable(disfrute),
      (alfaMinimo + desacuerdo / 2).clamp(alfaMinimo, alfaMaximo),
    );
  }

  /// α mínimo: siempre se tiene algo en cuenta al que menos le gusta.
  static const alfaMinimo = 0.2;

  /// α máximo: nunca se ignora del todo la media.
  static const alfaMaximo = 0.7;

  /// Peso extra máximo para quien va por detrás.
  static const turnoMaximo = 0.5;

  /// Disfrute medio de cada comensal en la ventana (solo quien comió).
  final Map<int, double> disfrute;

  /// Peso de la peor afinidad en la puntuación.
  final double alfa;

  /// Índice de armonía: disfrute del que menos ha disfrutado.
  double? get indice =>
      disfrute.isEmpty ? null : disfrute.values.reduce(math.min);

  /// Peso de un comensal hoy: 1 más lo que va por detrás de la media.
  ///
  /// Args:
  ///   comensalId: comensal.
  ///
  /// Returns:
  ///   Entre 1 y 1 + [turnoMaximo].
  double peso(int comensalId) {
    final propio = disfrute[comensalId];
    if (propio == null || disfrute.isEmpty) return 1;
    final media = disfrute.values.reduce((a, b) => a + b) / disfrute.length;
    return 1 + (media - propio).clamp(0, turnoMaximo);
  }

  /// Puntuación de una receta para quienes comen hoy.
  ///
  /// Args:
  ///   afinidades: afinidad de cada presente con la receta.
  ///
  /// Returns:
  ///   (1 − α) × media ponderada por turno + α × peor afinidad.
  double puntuar(Map<int, double> afinidades) {
    if (afinidades.isEmpty) return 0;
    var suma = 0.0, pesos = 0.0;
    afinidades.forEach((c, a) {
      final w = peso(c);
      suma += w * a;
      pesos += w;
    });
    final peor = afinidades.values.reduce(math.min);
    return (1 - alfa) * suma / pesos + alfa * peor;
  }
}
