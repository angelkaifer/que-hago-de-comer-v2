import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:nucleo/nucleo.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

/// Convierte lo que da el usuario (PDF, fotos, ficheros de texto o HTML) en
/// un [Documento] que el núcleo sabe leer.
///
/// Es un puerto: en la app lo implementa [LectorDispositivo] y en las
/// pruebas un doble.
abstract interface class LectorEntradas {
  /// Lee un fichero.
  ///
  /// Args:
  ///   ruta: ruta en el móvil.
  ///
  /// Returns:
  ///   El documento con sus líneas (y su geometría si la hay).
  ///
  /// Throws:
  ///   ErrorDominio: si el formato no se puede leer.
  Future<Documento> fichero(String ruta);

  /// Lee una o varias fotos como páginas de un mismo documento.
  ///
  /// Args:
  ///   rutas: fotos, en orden.
  ///
  /// Returns:
  ///   El documento, una página por foto.
  Future<Documento> fotos(List<String> rutas);
}

/// Extensiones que se leen como imagen.
const extensionesImagen = {'.jpg', '.jpeg', '.png', '.webp', '.heic', '.bmp'};

/// Extensiones admitidas al elegir un fichero.
const extensionesAdmitidas = [
  'pdf',
  'txt',
  'md',
  'html',
  'htm',
  'jpg',
  'jpeg',
  'png',
  'webp',
  'heic',
];

/// Lector del móvil: PDF con pdfium (pdfrx) y fotos con el reconocimiento de
/// texto de ML Kit, que funciona sin conexión y no envía nada fuera.
///
/// Las páginas de un PDF escaneado (sin capa de texto) se pasan a imagen y se
/// leen con OCR. Las fotos grandes de cada página del PDF se guardan como
/// candidatas a foto de la receta.
class LectorDispositivo implements LectorEntradas {
  /// Crea el lector.
  LectorDispositivo();

  TextRecognizer? _ocr;

  TextRecognizer get _reconocedor =>
      _ocr ??= TextRecognizer(script: TextRecognitionScript.latin);

  @override
  Future<Documento> fichero(String ruta) async {
    final nombre = ruta.split(Platform.pathSeparator).last;
    final ext = nombre.contains('.')
        ? '.${nombre.split('.').last.toLowerCase()}'
        : '';
    if (ext == '.pdf') return _pdf(ruta, nombre);
    if (extensionesImagen.contains(ext)) return fotos([ruta]);
    final String texto;
    try {
      texto = await File(ruta).readAsString();
    } on FileSystemException {
      throw const ErrorDominio('No puedo abrir este fichero.');
    } on FormatException {
      throw const ErrorDominio(
        'Este fichero no es de texto. Prueba con un PDF, una foto o un texto.',
      );
    }
    if (ext == '.html' || ext == '.htm' || texto.contains('<html')) {
      return documentoDeHtml(texto, origen: nombre);
    }
    return Documento.deTexto(texto, origen: nombre);
  }

  @override
  Future<Documento> fotos(List<String> rutas) async {
    final lineas = <Linea>[];
    for (final (i, ruta) in rutas.indexed) {
      lineas.addAll(await _leerImagen(ruta, i + 1));
    }
    return Documento(
      lineas,
      imagenes: [
        // Una foto sin apenas texto suele ser la del plato.
        for (final (i, ruta) in rutas.indexed)
          if (!lineas.any((l) => l.pagina == i + 1))
            ImagenDocumento(pagina: i + 1, ref: ruta, area: 1),
      ],
      origen: rutas.length == 1 ? 'Foto' : '${rutas.length} fotos',
    );
  }

  Future<List<Linea>> _leerImagen(String ruta, int pagina) async {
    final leido = await _reconocedor.processImage(
      InputImage.fromFilePath(ruta),
    );
    return [
      for (final bloque in leido.blocks)
        for (final l in bloque.lines)
          Linea(
            l.text,
            pagina: pagina,
            x: l.boundingBox.left,
            y: l.boundingBox.top,
            ancho: l.boundingBox.width,
            alto: l.boundingBox.height,
          ),
    ];
  }

  Future<Documento> _pdf(String ruta, String nombre) async {
    final PdfDocument doc;
    try {
      doc = await PdfDocument.openFile(ruta);
    } on Object {
      throw const ErrorDominio(
        'No puedo abrir este PDF. Si tiene contraseña, quítasela antes.',
      );
    }
    final temporal = await getTemporaryDirectory();
    final lineas = <Linea>[];
    final imagenes = <ImagenDocumento>[];
    try {
      for (final page in doc.pages) {
        final texto = await page.loadStructuredText();
        if (texto.fullText.trim().length >= 20) {
          lineas.addAll(_lineasPdf(texto, page.height, page.pageNumber));
        } else {
          final png = await _renderizar(page, temporal);
          if (png != null) {
            lineas.addAll(await _leerImagen(png, page.pageNumber));
          }
        }
        imagenes.addAll(await _fotosPdf(page, temporal));
      }
    } finally {
      await doc.dispose();
    }
    return Documento(lineas, imagenes: imagenes, origen: nombre);
  }

  /// Agrupa los caracteres del PDF en líneas con su caja.
  List<Linea> _lineasPdf(PdfPageText texto, double altoPagina, int pagina) {
    final salida = <Linea>[];
    var inicio = 0;
    final t = texto.fullText;
    for (var i = 0; i <= t.length; i++) {
      if (i < t.length && t[i] != '\n') continue;
      final linea = t.substring(inicio, i).trim();
      if (linea.isNotEmpty && i <= texto.charRects.length) {
        final cajas = texto.charRects.sublist(inicio, i);
        final izquierda = cajas.map((c) => c.left).reduce(_min);
        final derecha = cajas.map((c) => c.right).reduce(_max);
        final arriba = cajas.map((c) => c.top).reduce(_max);
        final abajo = cajas.map((c) => c.bottom).reduce(_min);
        salida.add(
          Linea(
            linea,
            pagina: pagina,
            x: izquierda,
            y: altoPagina - arriba,
            ancho: derecha - izquierda,
            alto: arriba - abajo,
          ),
        );
      } else if (linea.isEmpty) {
        salida.add(Linea('', pagina: pagina));
      }
      inicio = i + 1;
    }
    // Las líneas vacías no tienen caja: se quitan para poder ordenar.
    return salida.where((l) => l.texto.isNotEmpty).toList();
  }

  static double _min(double a, double b) => a < b ? a : b;

  static double _max(double a, double b) => a > b ? a : b;

  Future<String?> _renderizar(PdfPage page, Directory temporal) async {
    final imagen = await page.render(
      fullWidth: page.width * 2,
      fullHeight: page.height * 2,
      backgroundColor: 0xffffffff,
    );
    if (imagen == null) return null;
    try {
      return await _guardarPng(
        await imagen.createImage(),
        '${temporal.path}/pdf_pagina_${page.pageNumber}.png',
      );
    } finally {
      imagen.dispose();
    }
  }

  Future<List<ImagenDocumento>> _fotosPdf(
    PdfPage page,
    Directory temporal,
  ) async {
    final salida = <ImagenDocumento>[];
    final superficie = page.width * page.height;
    for (final (i, objeto) in (await page.loadImages()).indexed) {
      final b = objeto.bounds;
      final area = ((b.right - b.left) * (b.top - b.bottom)).abs() / superficie;
      if (area < 0.04 || objeto.width < 200) continue;
      final raw = await objeto.loadImage();
      if (raw == null) continue;
      try {
        final ruta = await _guardarPng(
          await raw.createImage(),
          '${temporal.path}/pdf_${page.pageNumber}_$i.png',
        );
        salida.add(
          ImagenDocumento(pagina: page.pageNumber, ref: ruta, area: area),
        );
      } finally {
        raw.dispose();
      }
    }
    return salida;
  }

  Future<String> _guardarPng(ui.Image imagen, String ruta) async {
    final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
    imagen.dispose();
    await File(ruta).writeAsBytes(datos!.buffer.asUint8List());
    return ruta;
  }

  /// Libera el reconocedor de texto.
  Future<void> cerrar() async => _ocr?.close();
}

/// Lector de entradas de la app.
final lectorEntradasProvider = Provider<LectorEntradas>((ref) {
  final lector = LectorDispositivo();
  ref.onDispose(lector.cerrar);
  return lector;
});
