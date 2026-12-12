import 'dart:typed_data';

/// Por qué no se pudo descargar una dirección.
enum MotivoDescarga {
  /// El nombre de la web no existe o no se puede resolver (también sin
  /// conexión, que el sistema no distingue de un dominio inexistente).
  noEncontrada,

  /// No hay conexión o se cortó.
  sinConexion,

  /// La web tardó demasiado en responder.
  tiempo,

  /// La web respondió con un error HTTP (ver [ErrorDescarga.codigo]).
  respuesta,

  /// La respuesta supera el tamaño máximo.
  demasiadoGrande,

  /// La dirección no es una página web sino un fichero (PDF o imagen).
  noEsPagina,
}

/// Fallo al descargar una dirección, con su causa.
class ErrorDescarga implements Exception {
  /// Crea el error.
  ///
  /// Args:
  ///   motivo: causa del fallo.
  ///   codigo: código HTTP, si la web respondió con error.
  ///   tipo: tipo MIME de la respuesta, si no era una página.
  const ErrorDescarga(this.motivo, {this.codigo, this.tipo});

  /// Causa del fallo.
  final MotivoDescarga motivo;

  /// Código HTTP de la respuesta.
  final int? codigo;

  /// Tipo MIME de la respuesta.
  final String? tipo;

  /// Mensaje para el usuario, en su idioma.
  String get mensaje => switch (motivo) {
    MotivoDescarga.noEncontrada =>
      'No encuentro esa dirección. Revisa que esté bien escrita y que '
          'tengas conexión.',
    MotivoDescarga.sinConexion =>
      'No hay conexión a internet. Pruébalo cuando vuelvas a tenerla.',
    MotivoDescarga.tiempo =>
      'La página tarda demasiado en responder. Prueba más tarde.',
    MotivoDescarga.demasiadoGrande =>
      'La página es demasiado grande para leerla.',
    MotivoDescarga.noEsPagina => 'Ese enlace es un fichero, no una página web.',
    MotivoDescarga.respuesta => switch (codigo) {
      404 || 410 => 'Esa página no existe (error $codigo). Revisa el enlace.',
      401 || 403 => 'La web no deja leer esa página desde fuera.',
      final c? when c >= 500 =>
        'La web tiene un problema ahora mismo (error $c). Prueba más tarde.',
      _ => 'La web no ha devuelto la página (error $codigo).',
    },
  };

  @override
  String toString() => 'ErrorDescarga($motivo, $codigo, $tipo)';
}

/// Descarga páginas web y ficheros; la app lo implementa con HTTP.
abstract interface class ClienteWeb {
  /// Descarga el HTML de una página.
  ///
  /// Args:
  ///   url: dirección http o https.
  ///
  /// Returns:
  ///   El cuerpo de la respuesta como texto.
  ///
  /// Throws:
  ///   ErrorDescarga: con la causa (sin conexión, 404, no es una página…).
  ///   FormatException: si la dirección no es http ni https.
  Future<String> descargar(Uri url);

  /// Descarga un fichero (un PDF o una imagen enlazados directamente).
  ///
  /// Args:
  ///   url: dirección http o https.
  ///
  /// Returns:
  ///   Los bytes del fichero.
  ///
  /// Throws:
  ///   ErrorDescarga: con la causa del fallo.
  Future<Uint8List> descargarFichero(Uri url);
}
