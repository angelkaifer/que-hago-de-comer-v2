import 'package:meta/meta.dart';

/// Una línea de texto leída de cualquier fuente: PDF, foto, web o texto.
///
/// La geometría es opcional: el texto pegado no la tiene; un PDF o una foto
/// leída con OCR sí. Cuando existe, ayuda a encontrar títulos (letra más
/// grande) y a ordenar páginas a dos columnas.
@immutable
class Linea {
  /// Crea una línea.
  ///
  /// Args:
  ///   texto: contenido, sin saltos de línea.
  ///   pagina: página de origen, desde 1.
  ///   x: borde izquierdo, en las unidades de la fuente.
  ///   y: borde superior, crece hacia abajo.
  ///   ancho: anchura de la línea.
  ///   alto: altura de la línea (aproxima el tamaño de letra).
  ///   negrita: si la fuente lo sabe, la línea está en negrita.
  const Linea(
    this.texto, {
    this.pagina = 1,
    this.x,
    this.y,
    this.ancho,
    this.alto,
    this.negrita = false,
  });

  /// Contenido.
  final String texto;

  /// Página, desde 1.
  final int pagina;

  /// Borde izquierdo, si se conoce.
  final double? x;

  /// Borde superior, si se conoce.
  final double? y;

  /// Anchura, si se conoce.
  final double? ancho;

  /// Altura, si se conoce.
  final double? alto;

  /// Negrita, si se conoce.
  final bool negrita;
}

/// Una imagen encontrada en el documento, candidata a foto de una receta.
@immutable
class ImagenDocumento {
  /// Crea la referencia a una imagen.
  ///
  /// Args:
  ///   pagina: página donde aparece.
  ///   ref: identificador que entiende la fuente (ruta, URL o índice).
  ///   area: superficie relativa en la página, de 0 a 1.
  const ImagenDocumento({
    required this.pagina,
    required this.ref,
    this.area = 0,
  });

  /// Página.
  final int pagina;

  /// Referencia que entiende la fuente.
  final String ref;

  /// Superficie relativa en la página.
  final double area;
}

/// Lo que se ha leído de una entrada, antes de buscar recetas en ello.
@immutable
class Documento {
  /// Crea un documento.
  ///
  /// Args:
  ///   lineas: líneas en orden de lectura o en el orden de la fuente.
  ///   imagenes: imágenes encontradas.
  ///   origen: nombre del fichero o URL, para mostrarlo.
  Documento(
    List<Linea> lineas, {
    List<ImagenDocumento> imagenes = const [],
    this.origen,
  }) : lineas = List.unmodifiable(lineas),
       imagenes = List.unmodifiable(imagenes);

  /// Crea un documento a partir de texto plano (pegado o de un fichero).
  ///
  /// Args:
  ///   texto: texto con saltos de línea.
  ///   origen: nombre que mostrar.
  ///
  /// Returns:
  ///   Un documento de una página, sin geometría. Una línea vacía se
  ///   conserva como separador.
  factory Documento.deTexto(String texto, {String? origen}) => Documento([
    for (final l in texto.replaceAll('\r', '').split('\n')) Linea(l.trim()),
  ], origen: origen);

  /// Líneas.
  final List<Linea> lineas;

  /// Imágenes.
  final List<ImagenDocumento> imagenes;

  /// Origen, para mostrarlo.
  final String? origen;

  /// Número de páginas.
  int get paginas => lineas.fold(0, (m, l) => l.pagina > m ? l.pagina : m);

  /// Devuelve las líneas en orden de lectura.
  ///
  /// Sin geometría, respeta el orden de la fuente. Con geometría ordena cada
  /// página de arriba abajo y, si detecta dos columnas, lee primero la
  /// izquierda y luego la derecha.
  ///
  /// Returns:
  ///   Las líneas ordenadas.
  List<Linea> enOrdenDeLectura() {
    if (lineas.any((l) => l.x == null || l.y == null)) return lineas;
    final porPagina = <int, List<Linea>>{};
    for (final l in lineas) {
      (porPagina[l.pagina] ??= []).add(l);
    }
    return [
      for (final p in porPagina.keys.toList()..sort())
        ..._ordenarPagina(porPagina[p]!),
    ];
  }

  static List<Linea> _ordenarPagina(List<Linea> ls) {
    int porY(Linea a, Linea b) =>
        a.y!.compareTo(b.y!) != 0 ? a.y!.compareTo(b.y!) : a.x!.compareTo(b.x!);
    final derecha = ls.fold(0.0, (m, l) {
      final fin = l.x! + (l.ancho ?? 0);
      return fin > m ? fin : m;
    });
    final izquierda = ls.fold(double.infinity, (m, l) => l.x! < m ? l.x! : m);
    final mitad = izquierda + (derecha - izquierda) / 2;
    final anchoUtil = derecha - izquierda;
    final estrechas = ls.where(
      (l) => l.ancho != null && l.ancho! < anchoUtil * 0.55,
    );
    final enDerecha = estrechas.where((l) => l.x! >= mitad - anchoUtil * 0.05);
    final dosColumnas =
        ls.length >= 6 &&
        enDerecha.length >= ls.length * 0.25 &&
        estrechas.length >= ls.length * 0.7;
    if (!dosColumnas) return [...ls]..sort(porY);
    final izq = [
      for (final l in ls)
        if (l.x! < mitad - anchoUtil * 0.05) l,
    ]..sort(porY);
    final der = [
      for (final l in ls)
        if (l.x! >= mitad - anchoUtil * 0.05) l,
    ]..sort(porY);
    return [...izq, ...der];
  }
}
