/// Ayudas para cocinar una receta paso a paso, deducidas solo del texto.
///
/// No cambian el modelo de datos: tiempos, cantidades e ingredientes de cada
/// paso se sacan de lo que ya está escrito en la receta.
library;

/// Unidades que pueden seguir a la cantidad de un ingrediente.
const _unidades = [
  'kg',
  'g',
  'gr',
  'mg',
  'l',
  'dl',
  'cl',
  'ml',
  'cucharadas?',
  'cucharaditas?',
  'cdas?',
  'cditas?',
  'cdtas?',
  'cabezas?',
  'vasos?',
  'tazas?',
  'dientes?',
  'pizcas?',
  'latas?',
  'botes?',
  'sobres?',
  'rodajas?',
  'lonchas?',
  'ramas?',
  'ramitas?',
  'hojas?',
  'puñados?',
  'chorritos?',
  'chorros?',
  'tacos?',
  'trozos?',
  'filetes?',
  'piezas?',
  'unidades?',
];

final _cantidad = RegExp(
  r'^\s*((?:\d+\s*/\s*\d+|\d*[½¼¾⅓⅔]|\d+(?:[.,]\d+)?)'
  '(?:\\s*(?:${_unidades.join('|')})\\b\\.?)?)'
  r'(?:\s+de\b)?\s*',
  caseSensitive: false,
);

/// Separa la cantidad del nombre en una línea de ingrediente.
///
/// Args:
///   linea: texto del ingrediente, p. ej. «700 g de patatas».
///
/// Returns:
///   La cantidad con su unidad («700 g»; vacía si no hay) y el resto
///   («patatas»).
({String cantidad, String nombre}) separarCantidad(String linea) {
  final m = _cantidad.firstMatch(linea);
  if (m == null || m.end >= linea.length) {
    return (cantidad: '', nombre: linea.trim());
  }
  return (cantidad: m.group(1)!.trim(), nombre: linea.substring(m.end).trim());
}

const _numeros = {
  'un': 1,
  'una': 1,
  'dos': 2,
  'tres': 3,
  'cuatro': 4,
  'cinco': 5,
  'seis': 6,
  'siete': 7,
  'ocho': 8,
  'nueve': 9,
  'diez': 10,
  'quince': 15,
  'veinte': 20,
  'treinta': 30,
};

final _tiempo = RegExp(
  r'\b(\d+(?:[.,]\d+)?|'
  '${_numeros.keys.join('|')}'
  r')(?:\s*(?:-|a|o|y)\s*(\d+(?:[.,]\d+)?))?\s*'
  r'(horas?|h|minutos?|mins?|segundos?|seg)\b'
  r'(\s+y\s+media)?',
  caseSensitive: false,
);

final _mediaHora = RegExp(r'\bmedia\s+hora\b', caseSensitive: false);

/// Primer tiempo de espera que menciona un paso, para ofrecer temporizador.
///
/// Entiende «20 minutos», «5 min», «15-20 minutos» (toma el mayor),
/// «una hora», «1 hora y media», «media hora» y «30 segundos».
///
/// Args:
///   paso: texto del paso.
///
/// Returns:
///   La duración, o null si el paso no menciona ninguna.
Duration? duracionEnPaso(String paso) {
  final m = _tiempo.firstMatch(paso);
  if (m == null) {
    return _mediaHora.hasMatch(paso) ? const Duration(minutes: 30) : null;
  }
  double leer(String t) =>
      _numeros[t.toLowerCase()]?.toDouble() ??
      double.parse(t.replaceAll(',', '.'));
  final valor = leer(m.group(2) ?? m.group(1)!);
  final unidad = m.group(3)!.toLowerCase();
  final segundos = switch (unidad[0]) {
    'h' => valor * 3600 + (m.group(4) != null ? 1800 : 0),
    'm' => valor * 60,
    _ => valor,
  };
  return segundos <= 0 ? null : Duration(seconds: segundos.round());
}

/// Palabras que no identifican un ingrediente.
const _vacias = {
  'de',
  'del',
  'la',
  'el',
  'los',
  'las',
  'un',
  'una',
  'y',
  'o',
  'con',
  'sin',
  'al',
  'para',
  'en',
  'gusto',
  'opcional',
  'grande',
  'grandes',
  'mediano',
  'mediana',
  'medianos',
  'medianas',
  'pequeño',
  'pequeña',
  'fresco',
  'fresca',
  'virgen',
  'extra',
};

String _normalizar(String texto) {
  const con = 'áéíóúüñ';
  const sin = 'aeiouun';
  final b = StringBuffer();
  for (final c in texto.toLowerCase().split('')) {
    final i = con.indexOf(c);
    b.write(i < 0 ? c : sin[i]);
  }
  return b.toString();
}

String _raiz(String palabra) {
  if (palabra.length > 4 && palabra.endsWith('es')) {
    return palabra.substring(0, palabra.length - 2);
  }
  if (palabra.length > 3 && palabra.endsWith('s')) {
    return palabra.substring(0, palabra.length - 1);
  }
  return palabra;
}

/// Palabra clave de un ingrediente: la primera con significado del nombre.
String? _clave(String linea) {
  final nombre = _normalizar(separarCantidad(linea).nombre)
      .replaceAll(RegExp(r'\([^)]*\)'), ' ');
  for (final p in nombre.split(RegExp('[^a-z]+'))) {
    if (p.length >= 3 && !_vacias.contains(p)) return _raiz(p);
  }
  return null;
}

/// Ingredientes que nombra un paso.
///
/// Compara la palabra principal de cada ingrediente («patatas», «aceite»)
/// con el texto del paso, sin tildes y admitiendo singular y plural.
///
/// Args:
///   paso: texto del paso.
///   ingredientes: líneas de ingrediente de la receta, en orden.
///
/// Returns:
///   Las posiciones de los ingredientes nombrados, en orden.
List<int> ingredientesDelPaso(String paso, List<String> ingredientes) {
  final texto = _normalizar(paso);
  return [
    for (final (i, linea) in ingredientes.indexed)
      if (_clave(linea) case final clave?)
        if (RegExp('\\b${RegExp.escape(clave)}(s|es)?\\b').hasMatch(texto)) i,
  ];
}
