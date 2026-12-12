import '../dominio/error_dominio.dart';
import '../dominio/receta.dart';
import '../importacion/html.dart';
import '../importacion/lector_schema_org.dart';
import '../puertos/cliente_web.dart';
import '../puertos/repositorios.dart';
import 'leer_documento.dart';

/// Resultado de importar: receta ya guardada o borrador para revisar.
sealed class Importacion {
  const Importacion();
}

/// La dirección ya estaba importada.
final class YaImportada extends Importacion {
  /// Crea el resultado.
  const YaImportada(this.receta);

  /// Receta guardada con esa dirección.
  final Receta receta;
}

/// Receta leída de la página, sin guardar.
final class Borrador extends Importacion {
  /// Crea el resultado.
  ///
  /// Args:
  ///   receta: borrador con id 0 y alérgenos sin revisar.
  ///   foto: URL de la foto de la receta, si la página la declara.
  const Borrador(this.receta, {this.foto});

  /// Borrador con id 0 y alérgenos sin revisar.
  final Receta receta;

  /// URL de la foto, si la hay.
  final String? foto;
}

/// La página trae varias recetas (por ejemplo, un menú o un recopilatorio).
final class Varias extends Importacion {
  /// Crea el resultado.
  ///
  /// Args:
  ///   recetas: recetas encontradas, para revisar en lote.
  const Varias(this.recetas);

  /// Recetas encontradas.
  final List<RecetaEncontrada> recetas;
}

/// El enlace apunta a un fichero (PDF o imagen), no a una página: la app
/// lo descarga con [ClienteWeb.descargarFichero] y lo lee como un fichero.
final class EnlaceAFichero extends Importacion {
  /// Crea el resultado.
  ///
  /// Args:
  ///   url: dirección del fichero.
  ///   extension: extensión con punto (`.pdf`, `.jpg`…).
  const EnlaceAFichero(this.url, this.extension);

  /// Dirección del fichero.
  final Uri url;

  /// Extensión con punto, en minúsculas.
  final String extension;
}

/// Extensiones de fichero que se leen desde un enlace directo.
const extensionesEnlace = {'.pdf', '.jpg', '.jpeg', '.png', '.webp', '.heic'};

/// Extensión que corresponde a un tipo MIME de PDF o imagen.
///
/// Args:
///   tipo: tipo MIME de la respuesta (`application/pdf`, `image/png`…).
///
/// Returns:
///   La extensión con punto, o null si no es un fichero que se sepa leer.
String? extensionDeTipo(String? tipo) {
  final t = (tipo ?? '').split(';').first.trim().toLowerCase();
  return switch (t) {
    'application/pdf' => '.pdf',
    'image/jpeg' || 'image/jpg' => '.jpg',
    'image/png' => '.png',
    'image/webp' => '.webp',
    'image/heic' || 'image/heif' => '.heic',
    _ => null,
  };
}

/// Importa recetas desde un enlace.
///
/// Primero busca los datos estructurados (schema.org Recipe), que es lo que
/// publican la mayoría de webs de recetas. Si no los hay, lee el texto de la
/// página con el mismo lector que los PDF y las fotos.
class ImportarReceta {
  /// Crea el caso de uso.
  const ImportarReceta({required this.web, required this.recetas});

  /// Descarga de páginas.
  final ClienteWeb web;

  /// Recetas, para no duplicar enlaces.
  final RepositorioRecetas recetas;

  /// Extrae la primera dirección http(s) de un texto compartido.
  ///
  /// Args:
  ///   texto: texto libre («Mira esta receta https://…»).
  ///
  /// Returns:
  ///   La dirección, o null si no hay ninguna.
  static Uri? enlaceEn(String texto) {
    final m = RegExp(
      r'https?://[^\s<>"]+|\bwww\.[^\s<>"]+\.[^\s<>"]+',
      caseSensitive: false,
    ).firstMatch(texto);
    if (m == null) return null;
    var enlace = m.group(0)!.replaceFirst(RegExp(r'[.,;:)»]+$'), '');
    // «www.recetas.com/…» sin esquema: se completa con https.
    if (!enlace.toLowerCase().startsWith('http')) enlace = 'https://$enlace';
    final url = Uri.tryParse(enlace);
    return url == null || url.host.isEmpty ? null : url;
  }

  /// Importa la receta del enlace que haya en [texto].
  ///
  /// Args:
  ///   texto: enlace o texto que lo contiene.
  ///
  /// Returns:
  ///   [YaImportada] si el enlace ya existe, un [Borrador] si la página trae
  ///   una receta, [Varias] si trae más de una, o [EnlaceAFichero] si el
  ///   enlace es un PDF o una imagen.
  ///
  /// Throws:
  ///   ErrorDominio: si no hay enlace, no se puede descargar (con la causa)
  ///   o la página no tiene ninguna receta.
  Future<Importacion> call(String texto) async {
    final url = enlaceEn(texto);
    if (url == null) throw const ErrorDominio('No encuentro ningún enlace.');
    final existente = await recetas.porUrl(url.toString());
    if (existente != null) return YaImportada(existente);
    final ruta = url.path.toLowerCase();
    for (final e in extensionesEnlace) {
      if (ruta.endsWith(e)) {
        return EnlaceAFichero(url, e == '.jpeg' ? '.jpg' : e);
      }
    }
    final String html;
    try {
      html = await web.descargar(url);
    } on ErrorDescarga catch (e) {
      if (e.motivo == MotivoDescarga.noEsPagina) {
        final extension = extensionDeTipo(e.tipo);
        if (extension != null) return EnlaceAFichero(url, extension);
        throw const ErrorDominio(
          'Ese enlace no es una página ni un PDF o una foto que sepa leer.',
        );
      }
      throw ErrorDominio(e.mensaje);
    } on Exception {
      throw const ErrorDominio(
        'No he podido abrir la página. Revisa la conexión y el enlace.',
      );
    }
    final foto = fotoDePagina(html);
    final receta = leerRecetaSchemaOrg(html, url);
    if (receta != null) return Borrador(receta, foto: foto);
    final encontradas = await LeerDocumento(recetas)(
      documentoDeHtml(html, origen: url.toString()),
      url: url.toString(),
    );
    return switch (encontradas) {
      [] => throw const ErrorDominio(
        'No encuentro ninguna receta en esta página. '
        'Puedes copiar el texto y pegarlo en «Importar».',
      ),
      [final unica] => Borrador(unica.receta, foto: foto),
      _ => Varias(encontradas),
    };
  }
}
