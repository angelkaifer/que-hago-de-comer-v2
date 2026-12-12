import 'documento.dart';

/// Convierte el HTML de una página en un documento de texto.
///
/// Quita scripts, estilos, navegación y pies; cada bloque (párrafo, título,
/// elemento de lista, fila) pasa a ser una línea. Los títulos (h1-h3) se
/// marcan con más altura para que el lector los reconozca.
///
/// Args:
///   html: código de la página.
///   origen: URL, para mostrarla.
///
/// Returns:
///   El documento, sin geometría salvo la altura de los títulos.
Documento documentoDeHtml(String html, {String? origen}) {
  var t = html
      .replaceAll(
        RegExp(
          r'<(script|style|noscript|svg|nav|footer|header|aside|form|iframe)\b[\s\S]*?</\1>',
          caseSensitive: false,
        ),
        ' ',
      )
      .replaceAll(RegExp(r'<!--[\s\S]*?-->'), ' ');
  final principal = RegExp(
    r'<(article|main)\b[^>]*>([\s\S]*?)</\1>',
    caseSensitive: false,
  ).firstMatch(t);
  if (principal != null && principal.group(2)!.length > 200) {
    t = principal.group(2)!;
  }
  t = t
      .replaceAllMapped(
        RegExp(r'<h([1-3])\b[^>]*>([\s\S]*?)</h\1>', caseSensitive: false),
        (m) => '\n\u0001${m.group(2)}\n',
      )
      .replaceAll(
        RegExp(
          r'<(br|/p|/li|/div|/tr|/h[4-6]|/dt|/dd|/section|/ul|/ol)\b[^>]*>',
          caseSensitive: false,
        ),
        '\n',
      )
      .replaceAll(RegExp(r'<li\b[^>]*>', caseSensitive: false), '\n- ')
      .replaceAll(RegExp('<[^>]+>'), ' ');
  final lineas = <Linea>[];
  for (final crudo in _entidades(t).split('\n')) {
    final titulo = crudo.contains('\u0001');
    final texto = crudo
        .replaceAll('\u0001', '')
        .replaceAll(RegExp(r'[ \t ]+'), ' ')
        .trim();
    if (texto.isEmpty && (lineas.isEmpty || lineas.last.texto.isEmpty)) {
      continue;
    }
    lineas.add(Linea(texto, alto: titulo ? 2 : 1));
  }
  return Documento(lineas, origen: origen);
}

String _entidades(String t) => t
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&amp;', '&')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&apos;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&frac12;', '½')
    .replaceAll('&frac14;', '¼')
    .replaceAll('&frac34;', '¾')
    .replaceAllMapped(
      RegExp('&#(\\d+);'),
      (m) => String.fromCharCode(int.parse(m.group(1)!)),
    )
    .replaceAllMapped(
      RegExp('&#x([0-9a-fA-F]+);'),
      (m) => String.fromCharCode(int.parse(m.group(1)!, radix: 16)),
    )
    .replaceAllMapped(RegExp('&([a-z])(acute|tilde|uml);'), (m) {
      const tildes = {
        'aacute': 'á',
        'eacute': 'é',
        'iacute': 'í',
        'oacute': 'ó',
        'uacute': 'ú',
        'ntilde': 'ñ',
        'uuml': 'ü',
        'Aacute': 'Á',
        'Eacute': 'É',
        'Iacute': 'Í',
        'Oacute': 'Ó',
        'Uacute': 'Ú',
        'Ntilde': 'Ñ',
      };
      return tildes['${m.group(1)}${m.group(2)}'] ?? m.group(0)!;
    });
