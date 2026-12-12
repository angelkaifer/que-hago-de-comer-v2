import 'package:meta/meta.dart';

/// Indicios de cansancio de las propuestas, cada uno de 0 a 1.
@immutable
class IndiciosCansancio {
  /// Crea los indicios.
  ///
  /// Args:
  ///   otrasTres: fracción de peticiones recientes con «otras tres».
  ///   primeraIgnorada: fracción en que no se eligió la primera propuesta.
  ///   hoyNo: «Hoy no» recientes, normalizado (3 o más = 1).
  ///   pocaVariedad: 1 − tipos de plato distintos en 14 días ÷ 6.
  ///   diasSinNovedad: días sin probar nada nuevo ÷ 30.
  ///   indecision: fracción de peticiones sin apuntar nada.
  const IndiciosCansancio({
    this.otrasTres = 0,
    this.primeraIgnorada = 0,
    this.hoyNo = 0,
    this.pocaVariedad = 0,
    this.diasSinNovedad = 0,
    this.indecision = 0,
  });

  /// Fracción con «otras tres».
  final double otrasTres;

  /// Fracción sin elegir la primera.
  final double primeraIgnorada;

  /// «Hoy no» recientes, normalizado.
  final double hoyNo;

  /// Falta de variedad.
  final double pocaVariedad;

  /// Tiempo sin novedades, normalizado.
  final double diasSinNovedad;

  /// Peticiones sin apuntar nada.
  final double indecision;
}

/// Termómetro de cansancio: decide cuándo la tercera propuesta pasa a ser
/// una receta «Para probar».
///
/// Las propuestas son siempre tres opciones reales; solo cuando hay indicios
/// de saturación se ofrece una novedad, como Spotify equilibra lo familiar y
/// el descubrimiento según la propensión de cada usuario.
abstract final class Termometro {
  /// Umbral base.
  static const umbralBase = 0.6;

  /// Peticiones mínimas entre dos novedades.
  static const espera = 3;

  /// Valor del termómetro de 0 a 1.
  ///
  /// Args:
  ///   i: indicios.
  ///
  /// Returns:
  ///   Suma ponderada de los indicios, recortada a [0, 1].
  static double valor(IndiciosCansancio i) {
    double c(double x) => x.clamp(0, 1).toDouble();
    return (0.30 * c(i.otrasTres) +
            0.15 * c(i.primeraIgnorada) +
            0.15 * c(i.hoyNo) +
            0.15 * c(i.pocaVariedad) +
            0.15 * c(i.diasSinNovedad) +
            0.10 * c(i.indecision))
        .clamp(0, 1)
        .toDouble();
  }

  /// Umbral para esta familia y este día.
  ///
  /// Args:
  ///   exitoNovedades: fracción de novedades que gustaron (null si ninguna).
  ///   finDeSemana: si es sábado o domingo (se prueba más).
  ///
  /// Returns:
  ///   Entre 0,35 y 0,8: baja si la familia es exploradora.
  static double umbral({double? exitoNovedades, bool finDeSemana = false}) {
    var u = umbralBase - 0.4 * ((exitoNovedades ?? 0.5) - 0.5);
    if (finDeSemana) u -= 0.1;
    return u.clamp(0.35, 0.8).toDouble();
  }

  /// Si la tercera propuesta debe ser «Para probar».
  ///
  /// Args:
  ///   indicios: indicios de cansancio.
  ///   peticionesDesdeNovedad: peticiones desde la última novedad mostrada.
  ///   exitoNovedades: fracción de novedades que gustaron.
  ///   finDeSemana: si es fin de semana.
  ///   sorprendeme: el usuario pulsó «Sorpréndeme».
  ///
  /// Returns:
  ///   true si toca proponer algo nuevo.
  static bool tocaProbar({
    required IndiciosCansancio indicios,
    required int peticionesDesdeNovedad,
    double? exitoNovedades,
    bool finDeSemana = false,
    bool sorprendeme = false,
  }) {
    if (sorprendeme) return true;
    if (peticionesDesdeNovedad < espera) return false;
    return valor(indicios) >=
        umbral(exitoNovedades: exitoNovedades, finDeSemana: finDeSemana);
  }
}
