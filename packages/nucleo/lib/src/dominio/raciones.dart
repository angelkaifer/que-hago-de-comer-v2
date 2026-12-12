/// Ajusta la cantidad de una línea de ingrediente a otras raciones.
///
/// Escala el primer número del principio de la línea: entero («400 g»),
/// decimal con coma o punto («1,5 kg»), fracción («1/2 vaso») o fracción
/// unicode («½»). Las líneas sin cantidad («Sal», «Aceite») no cambian.
///
/// El resultado se escribe como se diría en una cocina:
/// - piezas y medidas caseras, en cuartos y tercios («½ cebolla»,
///   «1¼ vasos»);
/// - menos de 1 kg o 1 l pasa a gramos o mililitros («800 ml de agua»);
/// - el nombre que sigue a la cantidad pasa a singular o plural cuando
///   cruza la unidad («1 patata mediana», «2 cebollas»);
/// - el peso entre paréntesis se escala con ella («1 patata (200 g)»).
///
/// Args:
///   linea: texto del ingrediente.
///   factor: raciones deseadas entre raciones de la receta (> 0).
///
/// Returns:
///   La línea con la cantidad escalada.
String escalarIngrediente(String linea, double factor) {
  if (factor == 1) return linea;
  final m = RegExp(r'^(\s*)(\d+\s*/\s*\d+|\d*[½¼¾⅓⅔]|\d+(?:[.,]\d+)?)')
      .firstMatch(linea);
  if (m == null) return linea;
  final original = _leer(m.group(2)!);
  if (original == null) return linea;
  var resto = linea.substring(m.end);
  var valor = original * factor;

  final unidad = RegExp(
    r'^\s*(kg|g|l|ml|cl|dl)\b',
    caseSensitive: false,
  ).firstMatch(resto);
  if (unidad != null) {
    final u = unidad.group(1)!.toLowerCase();
    if (valor < 1 && (u == 'kg' || u == 'l')) {
      valor *= 1000;
      resto = resto.replaceFirstMapped(
        RegExp(r'^(\s*)(kg|l)\b', caseSensitive: false),
        (u2) => '${u2.group(1)}${u == 'kg' ? 'g' : 'ml'}',
      );
      return '${m.group(1)}${_redondearMetrico(valor)}$resto';
    }
    if (u == 'g' || u == 'ml') {
      return '${m.group(1)}${_redondearMetrico(valor)}$resto';
    }
    return '${m.group(1)}${_decimal(valor)}$resto';
  }

  final texto = _casero(valor);
  final antes = original <= 1;
  final despues = _comoValor(texto) <= 1;
  if (antes != despues) {
    resto = _cambiarNumero(resto, plural: !despues);
  }
  // El peso entre paréntesis acompaña a la cantidad: «2 patatas (400 g)».
  resto = resto.replaceFirstMapped(
    RegExp(r'\((\d+(?:[.,]\d+)?\s*(?:kg|g|ml|l)(?:\s+de\s+[^)]*)?)\)'),
    (p) => '(${escalarIngrediente(p.group(1)!, factor)})',
  );
  return '${m.group(1)}$texto$resto';
}

const _unicode = {'½': 0.5, '¼': 0.25, '¾': 0.75, '⅓': 1 / 3, '⅔': 2 / 3};

double? _leer(String texto) {
  final mixto = RegExp(r'^(\d*)([½¼¾⅓⅔])$').firstMatch(texto);
  if (mixto != null) {
    final entero = mixto.group(1)!.isEmpty ? 0 : int.parse(mixto.group(1)!);
    return entero + _unicode[mixto.group(2)]!;
  }
  if (texto.contains('/')) {
    final [a, b] = texto.split('/').map((p) => int.parse(p.trim())).toList();
    return b == 0 ? null : a / b;
  }
  return double.parse(texto.replaceAll(',', '.'));
}

/// Número con una cifra decimal como mucho y coma decimal.
String _decimal(double valor) {
  if (valor >= 10) return valor.round().toString();
  final redondeado = (valor * 10).round() / 10;
  if (redondeado == redondeado.roundToDouble()) {
    return redondeado.round().toString();
  }
  return redondeado.toString().replaceAll('.', ',');
}

/// Gramos o mililitros redondeados a una cifra cómoda de pesar.
String _redondearMetrico(double valor) {
  if (valor < 10) return _decimal(valor);
  final paso = valor < 100 ? 5 : 10;
  return ((valor / paso).round() * paso).toString();
}

/// Piezas y medidas caseras en cuartos o tercios, desde ¼.
String _casero(double valor) {
  if (valor >= 10) return valor.round().toString();
  final entero = valor.floor();
  final parte = valor - entero;
  final opciones = <double, String>{
    0.0: '',
    0.25: '¼',
    1 / 3: '⅓',
    0.5: '½',
    2 / 3: '⅔',
    0.75: '¾',
    1.0: '',
  };
  var mejor = 0.0;
  for (final o in opciones.keys) {
    if ((parte - o).abs() < (parte - mejor).abs()) mejor = o;
  }
  final n = mejor == 1.0 ? entero + 1 : entero;
  final fraccion = opciones[mejor]!;
  if (n == 0 && fraccion.isEmpty) return '¼';
  return n == 0 ? fraccion : '$n$fraccion';
}

double _comoValor(String texto) {
  final m = RegExp(r'^(\d*)([½¼¾⅓⅔]?)$').firstMatch(texto)!;
  final entero = m.group(1)!.isEmpty ? 0 : int.parse(m.group(1)!);
  final fraccion = m.group(2)!.isEmpty ? 0.0 : _unicode[m.group(2)]!;
  return entero + fraccion;
}

const _enlaces = {'de', 'del', 'con', 'para', 'en', 'sin', 'y', 'o'};

/// Pasa a singular o plural las palabras que siguen a la cantidad, hasta
/// un enlace («de», «con»…) o un paréntesis. Las abreviaturas («cdas.»)
/// no cambian.
String _cambiarNumero(String resto, {required bool plural}) {
  final palabras = RegExp(r'(\s+)([^\s(]+)').allMatches(resto).toList();
  final salida = StringBuffer();
  var fin = 0;
  for (final p in palabras.take(3)) {
    final palabra = p.group(2)!;
    if (p.start != fin ||
        _enlaces.contains(palabra.toLowerCase()) ||
        !RegExp(r'^[a-záéíóúñü]+$', caseSensitive: false).hasMatch(palabra)) {
      break;
    }
    salida
      ..write(p.group(1))
      ..write(plural ? _plural(palabra) : _singular(palabra));
    fin = p.end;
  }
  return '$salida${resto.substring(fin)}';
}

String _singular(String palabra) {
  if (palabra.length < 4) return palabra;
  if (palabra.endsWith('ones')) {
    return '${palabra.substring(0, palabra.length - 4)}ón';
  }
  if (palabra.endsWith('ines')) {
    return '${palabra.substring(0, palabra.length - 4)}ín';
  }
  if (palabra.endsWith('ces')) {
    return '${palabra.substring(0, palabra.length - 3)}z';
  }
  if (RegExp(r'[rln]es$').hasMatch(palabra)) {
    return palabra.substring(0, palabra.length - 2);
  }
  if (palabra.endsWith('s')) return palabra.substring(0, palabra.length - 1);
  return palabra;
}

String _plural(String palabra) {
  if (palabra.endsWith('s')) return palabra;
  if (RegExp(r'[aeiouáéó]$').hasMatch(palabra)) return '${palabra}s';
  if (palabra.endsWith('z')) {
    return '${palabra.substring(0, palabra.length - 1)}ces';
  }
  const tildes = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u'};
  final ultima = RegExp(r'[áéíóú](?=[nrls]$)').firstMatch(palabra);
  if (ultima != null) {
    return '${palabra.substring(0, ultima.start)}'
        '${tildes[ultima.group(0)]}${palabra.substring(ultima.end)}es';
  }
  return '${palabra}es';
}
