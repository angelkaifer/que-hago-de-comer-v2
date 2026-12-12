/// Fuente de la hora actual.
///
/// El núcleo nunca llama a `DateTime.now()`: recibe un [Reloj] para que las
/// pruebas puedan fijar el día y la hora.
abstract interface class Reloj {
  /// Devuelve la fecha y hora local actual del dispositivo.
  DateTime ahora();
}
