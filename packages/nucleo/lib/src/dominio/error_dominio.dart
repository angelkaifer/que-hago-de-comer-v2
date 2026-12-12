/// Error de una regla de negocio: el dato o la operación no es válida.
class ErrorDominio implements Exception {
  /// Crea el error con un mensaje para mostrar al usuario.
  const ErrorDominio(this.mensaje);

  /// Explicación en lenguaje llano.
  final String mensaje;

  @override
  String toString() => 'ErrorDominio: $mensaje';
}

/// Lanza [ErrorDominio] si [condicion] es falsa.
///
/// Args:
///   condicion: lo que debe cumplirse.
///   mensaje: explicación si no se cumple.
///
/// Throws:
///   ErrorDominio: si [condicion] es falsa.
void exigir(bool condicion, String mensaje) {
  if (!condicion) throw ErrorDominio(mensaje);
}

/// Devuelve [texto] sin espacios sobrantes o lanza si queda vacío.
///
/// Args:
///   texto: valor introducido por el usuario.
///   campo: nombre del campo para el mensaje de error.
///
/// Returns:
///   El texto recortado.
///
/// Throws:
///   ErrorDominio: si el texto está vacío.
String textoObligatorio(String texto, String campo) {
  final limpio = texto.trim();
  exigir(limpio.isNotEmpty, '$campo no puede estar vacío.');
  return limpio;
}
