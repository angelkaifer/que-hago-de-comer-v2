/// Momento del día para el que se cocina.
enum Momento {
  /// Comida del mediodía.
  comida,

  /// Cena.
  cena;

  /// Minuto del día en que empieza la franja de la comida (04:00).
  static const int inicioComida = 4 * 60;

  /// Minuto del día en que empieza la franja de la cena (18:30).
  static const int inicioCena = 18 * 60 + 30;

  /// Devuelve el momento que corresponde a una hora local.
  ///
  /// Franjas fijas, sin selector: comida de 04:00 a 18:30 y cena de
  /// 18:30 a 04:00. A las 17:48 es comida, no cena.
  ///
  /// Args:
  ///   horaLocal: fecha y hora en la zona horaria del dispositivo.
  ///
  /// Returns:
  ///   [Momento.comida] o [Momento.cena].
  static Momento para(DateTime horaLocal) {
    final minutos = horaLocal.hour * 60 + horaLocal.minute;
    return minutos >= inicioComida && minutos < inicioCena
        ? Momento.comida
        : Momento.cena;
  }
}
