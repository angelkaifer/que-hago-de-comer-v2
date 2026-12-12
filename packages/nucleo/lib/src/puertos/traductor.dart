/// Traducción de frases en el propio móvil.
///
/// Es un puerto: en la app lo implementa ML Kit (sin enviar el texto
/// fuera; solo descarga una vez el modelo de cada idioma) y en las pruebas
/// un doble. Sin traductor, la app sigue funcionando con el vocabulario.
abstract interface class Traductor {
  /// Identifica el idioma de un texto.
  ///
  /// Args:
  ///   texto: texto a identificar.
  ///
  /// Returns:
  ///   El código BCP-47 («en», «pl»…), o null si no se sabe.
  Future<String?> identificar(String texto);

  /// Traduce frases de un idioma a otro.
  ///
  /// Args:
  ///   frases: frases a traducir, en orden.
  ///   de: código del idioma de origen.
  ///   a: código del idioma de destino (el de la app).
  ///
  /// Returns:
  ///   Las frases traducidas en el mismo orden, o null si no se puede
  ///   (idioma no admitido o modelo sin descargar y sin conexión).
  Future<List<String>?> traducir(
    List<String> frases, {
    required String de,
    required String a,
  });
}
