/// Momento del día para el que se cocina.
enum Momento {
  /// Comida del mediodía.
  comida,

  /// Cena.
  cena;

  /// Hora local (0-23) a partir de la cual se propone la cena.
  static const int horaCorte = 17;

  /// Devuelve el momento que corresponde a una hora local.
  ///
  /// Antes de las [horaCorte] se propone la comida; desde esa hora, la cena.
  ///
  /// Args:
  ///   horaLocal: fecha y hora en la zona horaria del dispositivo.
  ///
  /// Returns:
  ///   [Momento.comida] o [Momento.cena].
  static Momento para(DateTime horaLocal) =>
      horaLocal.hour < horaCorte ? Momento.comida : Momento.cena;
}
