/// Idiomas de lo que entra en el lector: detectarlo y pasarlo al español.
///
/// Sin red ni modelos de IA: el idioma se detecta por palabras muy
/// frecuentes y la traducción es de vocabulario (alimentos, medidas y
/// cabeceras), nunca de frases. Lo que no se sabe traducir se deja como
/// está y se cuenta, para que quien llama sepa si falta algo.
library;

import 'package:meta/meta.dart';

import '../dominio/ingrediente.dart';
import 'vocabulario_alimentos.dart';

/// Idioma de una entrada.
enum Idioma {
  /// Español.
  es('español'),

  /// Inglés.
  en('inglés'),

  /// Francés.
  fr('francés'),

  /// Alemán.
  de('alemán'),

  /// Italiano.
  it('italiano'),

  /// Portugués.
  pt('portugués'),

  /// Catalán.
  ca('catalán'),

  /// Neerlandés.
  nl('neerlandés'),

  /// Otro idioma de escritura latina: se traducen los alimentos.
  otroLatino('otro idioma'),

  /// Otro alfabeto: no se puede traducir sin conexión.
  otroAlfabeto('otro alfabeto');

  const Idioma(this.nombre);

  /// Nombre en español, para los avisos.
  final String nombre;

  /// Código BCP-47, o null si no se sabe cuál es.
  String? get codigo => switch (this) {
    Idioma.otroLatino || Idioma.otroAlfabeto => null,
    _ => name,
  };
}

/// Qué es lo que ha entrado en el lector.
enum TipoEntrada {
  /// Una o varias recetas.
  receta,

  /// Un ticket de compra.
  ticket,

  /// Una lista de la compra.
  lista,

  /// Otra cosa: no se guarda nada, pero se dice.
  otra,
}

final _importeAlFinal = RegExp(r'\d+[.,]\d{2}\s*(?:€|£|\$|eur|[a-d*])?\s*$');
final _pieTicket = RegExp(
  r'\b(total|summe|totale|totaal|subtotal|iva|vat|mwst|tva|btw|efectivo|'
  r'tarjeta|cambio|cash|card|change|bar|ruckgeld|especes|contanti|troco)\b',
  caseSensitive: false,
);

/// Clasifica una entrada que no ha dado ninguna receta.
///
/// Un ticket tiene muchos renglones que acaban en un importe y palabras de
/// pie (TOTAL, IVA, efectivo…). Una lista son renglones cortos sin
/// importes. Lo demás es otra cosa.
///
/// Args:
///   texto: texto leído, una línea por renglón.
///   hayRecetas: el lector de recetas encontró alguna.
///
/// Returns:
///   El tipo de entrada.
TipoEntrada tipoDeEntrada(String texto, {bool hayRecetas = false}) {
  if (hayRecetas) return TipoEntrada.receta;
  final lineas = [
    for (final l in texto.split('\n'))
      if (l.trim().isNotEmpty) l.trim(),
  ];
  if (lineas.isEmpty) return TipoEntrada.otra;
  final conImporte = lineas.where(_importeAlFinal.hasMatch).length;
  final pie = lineas.where(_pieTicket.hasMatch).length;
  if (conImporte >= 3 && (pie > 0 || conImporte * 2 >= lineas.length)) {
    return TipoEntrada.ticket;
  }
  final cortas = lineas
      .where(
        (l) =>
            l.split(RegExp(r'\s+')).length <= 5 &&
            !RegExp(r'[.!?]$').hasMatch(l),
      )
      .length;
  if (lineas.length >= 2 &&
      lineas.length <= 80 &&
      conImporte == 0 &&
      cortas * 10 >= lineas.length * 8) {
    return TipoEntrada.lista;
  }
  return TipoEntrada.otra;
}

/// Palabras muy frecuentes (y de ticket) de cada idioma, ya normalizadas.
const _frecuentes = <Idioma, Set<String>>{
  Idioma.es: {
    'el',
    'la',
    'los',
    'las',
    'de',
    'del',
    'y',
    'con',
    'para',
    'en',
    'un',
    'una',
    'al',
    'se',
    'que',
    'por',
    'hasta',
    'cucharada',
    'pizca',
    'ingredientes',
    'elaboracion',
    'preparacion',
    'iva',
    'efectivo',
    'tarjeta',
    'cambio',
    'importe',
    'factura',
    'unidad',
    'uds',
  },
  Idioma.en: {
    'the',
    'and',
    'of',
    'with',
    'to',
    'into',
    'for',
    'until',
    'add',
    'or',
    'cup',
    'cups',
    'tbsp',
    'tsp',
    'ounce',
    'ounces',
    'oz',
    'lb',
    'lbs',
    'ingredients',
    'method',
    'directions',
    'instructions',
    'serves',
    'vat',
    'tax',
    'cash',
    'card',
    'change',
    'subtotal',
    'balance',
    'due',
    'thank',
    'whole',
    'fresh',
    'organic',
    'large',
    'pack',
    'loaf',
    'skimmed',
    'dozen',
    'you',
    'your',
    'receipt',
    'item',
    'items',
    'each',
  },
  Idioma.fr: {
    'le',
    'les',
    'et',
    'des',
    'du',
    'avec',
    'pour',
    'dans',
    'au',
    'aux',
    'une',
    'est',
    'jusqu',
    'cuillere',
    'soupe',
    'ingredients',
    'preparation',
    'tva',
    'especes',
    'rendu',
    'merci',
    'montant',
    'ticket',
    'cb',
    'carte',
    'pincee',
  },
  Idioma.de: {
    'der',
    'die',
    'das',
    'und',
    'mit',
    'fur',
    'ein',
    'eine',
    'den',
    'dem',
    'zu',
    'auf',
    'bis',
    'el',
    'tl',
    'prise',
    'zutaten',
    'zubereitung',
    'mwst',
    'summe',
    'bar',
    'ruckgeld',
    'karte',
    'gegeben',
    'zuruck',
    'vielen',
    'dank',
    'stk',
    'stuck',
    'betrag',
  },
  Idioma.it: {
    'il',
    'lo',
    'gli',
    'della',
    'delle',
    'con',
    'per',
    'nel',
    'nella',
    'di',
    'e',
    'una',
    'cucchiaio',
    'cucchiaino',
    'ingredienti',
    'procedimento',
    'preparazione',
    'totale',
    'contanti',
    'resto',
    'scontrino',
    'grazie',
    'pezzi',
    'pz',
  },
  Idioma.pt: {
    'o',
    'os',
    'da',
    'do',
    'das',
    'dos',
    'com',
    'para',
    'em',
    'uma',
    'ate',
    'colher',
    'sopa',
    'cha',
    'xicara',
    'ingredientes',
    'preparo',
    'modo',
    'troco',
    'dinheiro',
    'cartao',
    'obrigado',
    'obrigada',
  },
  Idioma.ca: {
    'el',
    'la',
    'els',
    'les',
    'de',
    'amb',
    'per',
    'i',
    'una',
    'fins',
    'cullerada',
    'ingredients',
    'elaboracio',
    'preparacio',
    'efectiu',
    'targeta',
    'canvi',
    'gracies',
  },
  Idioma.nl: {
    'de',
    'het',
    'en',
    'van',
    'met',
    'voor',
    'een',
    'tot',
    'op',
    'eetlepel',
    'theelepel',
    'ingredienten',
    'bereiding',
    'btw',
    'totaal',
    'contant',
    'wisselgeld',
    'pinnen',
    'bedankt',
  },
};

/// Palabras de los nombres en español del vocabulario: si aparecen, no
/// son pista de otro idioma.
final Set<String> _palabrasEspanolas = {
  for (final v in vocabularioAlimentos.values)
    ...claveVocabulario(v).split(' '),
};

/// Idioma detectado y lo seguro que es (0-1).
typedef IdiomaDetectado = ({Idioma idioma, double confianza});

final _letras = RegExp(r'[a-zA-ZÀ-ɏ]');
final _otroAlfabeto = RegExp(r'[Ͱ-ϿЀ-ӿ֐-׿؀-ۿऀ-ॿ぀-ヿ一-鿿가-힯]');

/// Detecta el idioma de un texto por sus palabras más frecuentes.
///
/// Args:
///   texto: texto leído (receta, ticket o lista).
///
/// Returns:
///   El idioma con más palabras frecuentes y su confianza; español si no
///   hay pistas (la app es española y lo más probable es que lo sea).
IdiomaDetectado detectarIdioma(String texto) {
  final otros = _otroAlfabeto.allMatches(texto).length;
  final latinas = _letras.allMatches(texto).length;
  if (otros > latinas) return (idioma: Idioma.otroAlfabeto, confianza: 1);
  final palabras = claveVocabulario(texto)
      .split(RegExp('[^a-z]+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (palabras.isEmpty) return (idioma: Idioma.es, confianza: 0);
  final cuentas = <Idioma, int>{
    for (final MapEntry(:key, :value) in _frecuentes.entries)
      key: palabras.where(value.contains).length,
  };
  final orden = cuentas.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final mejor = orden.first;
  final total = cuentas.values.fold<int>(0, (s, n) => s + n);
  // Alimentos que no son palabras españolas: pista de otro idioma.
  final ajenas = palabras
      .where(
        (p) =>
            p.length > 2 &&
            vocabularioAlimentos.containsKey(p) &&
            !_palabrasEspanolas.contains(p),
      )
      .length;
  if (mejor.value == 0) {
    // Sin palabras frecuentes conocidas: si muchas son alimentos de otro
    // idioma, es otro idioma latino; si no, se supone español.
    return ajenas >= 2 && ajenas * 3 >= palabras.length
        ? (idioma: Idioma.otroLatino, confianza: 0.5)
        : (idioma: Idioma.es, confianza: 0);
  }
  // Una pista del idioma y varios alimentos extranjeros: ese idioma.
  if (mejor.key != Idioma.es &&
      mejor.value == 1 &&
      ajenas >= 2 &&
      cuentas[Idioma.es] == 0) {
    return (idioma: mejor.key, confianza: 0.5);
  }
  // Una sola pista o empate con el español: gana el español.
  if (mejor.key != Idioma.es &&
      (mejor.value < 2 || cuentas[Idioma.es] == mejor.value)) {
    return (idioma: Idioma.es, confianza: mejor.value / total);
  }
  return (idioma: mejor.key, confianza: mejor.value / total);
}

/// Letras con marcas de otros idiomas → letra sin marca, como en la
/// tabla generada (tool/vocabulario_off.py).
const _sinMarcas = <String, String>{
  'ß': 'ss',
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'æ': 'ae',
  'ç': 'c',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ð': 'd',
  'ñ': 'n',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ø': 'o',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ý': 'y',
  'þ': 'th',
  'ÿ': 'y',
  'ā': 'a',
  'ă': 'a',
  'ą': 'a',
  'ć': 'c',
  'ĉ': 'c',
  'ċ': 'c',
  'č': 'c',
  'ď': 'd',
  'đ': 'd',
  'ē': 'e',
  'ĕ': 'e',
  'ė': 'e',
  'ę': 'e',
  'ě': 'e',
  'ĝ': 'g',
  'ğ': 'g',
  'ġ': 'g',
  'ģ': 'g',
  'ĥ': 'h',
  'ĩ': 'i',
  'ī': 'i',
  'ĭ': 'i',
  'į': 'i',
  'ı': 'i',
  'ĵ': 'j',
  'ķ': 'k',
  'ĺ': 'l',
  'ļ': 'l',
  'ľ': 'l',
  'ł': 'l',
  'ń': 'n',
  'ņ': 'n',
  'ň': 'n',
  'ō': 'o',
  'ŏ': 'o',
  'ő': 'o',
  'œ': 'oe',
  'ŕ': 'r',
  'ŗ': 'r',
  'ř': 'r',
  'ś': 's',
  'ŝ': 's',
  'ş': 's',
  'š': 's',
  'ţ': 't',
  'ť': 't',
  'ũ': 'u',
  'ū': 'u',
  'ŭ': 'u',
  'ů': 'u',
  'ű': 'u',
  'ų': 'u',
  'ŵ': 'w',
  'ŷ': 'y',
  'ź': 'z',
  'ż': 'z',
  'ž': 'z',
  'ơ': 'o',
  'ư': 'u',
  'ǎ': 'a',
  'ǐ': 'i',
  'ǒ': 'o',
  'ǔ': 'u',
  'ǖ': 'u',
  'ǘ': 'u',
  'ǚ': 'u',
  'ǜ': 'u',
  'ǟ': 'a',
  'ǡ': 'a',
  'ǧ': 'g',
  'ǩ': 'k',
  'ǫ': 'o',
  'ǭ': 'o',
  'ǰ': 'j',
  'ǵ': 'g',
  'ǹ': 'n',
  'ǻ': 'a',
  'ȁ': 'a',
  'ȃ': 'a',
  'ȅ': 'e',
  'ȇ': 'e',
  'ȉ': 'i',
  'ȋ': 'i',
  'ȍ': 'o',
  'ȏ': 'o',
  'ȑ': 'r',
  'ȓ': 'r',
  'ȕ': 'u',
  'ȗ': 'u',
  'ș': 's',
  'ț': 't',
  'ȟ': 'h',
  'ȧ': 'a',
  'ȩ': 'e',
  'ȫ': 'o',
  'ȭ': 'o',
  'ȯ': 'o',
  'ȱ': 'o',
  'ȳ': 'y',
};

/// Clave de búsqueda en el vocabulario: minúsculas, sin marcas y sin
/// signos, igual que al generarlo.
///
/// Args:
///   texto: palabra o frase.
///
/// Returns:
///   La clave.
String claveVocabulario(String texto) {
  final b = StringBuffer();
  for (final c in texto.toLowerCase().split('')) {
    b.write(_sinMarcas[c] ?? c);
  }
  return b.toString().replaceAll(RegExp('[^a-z0-9]+'), ' ').trim();
}

/// Una línea pasada al español.
@immutable
class LineaTraducida {
  /// Crea la línea.
  const LineaTraducida({
    required this.original,
    required this.texto,
    required this.sinTraducir,
  });

  /// Texto tal cual llegó.
  final String original;

  /// Texto en español (lo que se pudo).
  final String texto;

  /// Palabras con letras que se quedaron en el idioma original.
  final int sinTraducir;

  /// Se ha cambiado algo.
  bool get traducida => texto != original;
}

/// Cabeceras de receta en otros idiomas → cabecera en español.
const _cabeceras = <String, String>{
  'ingredients': 'Ingredientes',
  'ingredienti': 'Ingredientes',
  'ingredientes': 'Ingredientes',
  'zutaten': 'Ingredientes',
  'ingredienten': 'Ingredientes',
  'you will need': 'Ingredientes',
  'method': 'Elaboración',
  'directions': 'Elaboración',
  'instructions': 'Elaboración',
  'preparation': 'Elaboración',
  'steps': 'Elaboración',
  'procedimento': 'Elaboración',
  'preparazione': 'Elaboración',
  'zubereitung': 'Elaboración',
  'anleitung': 'Elaboración',
  'modo de preparo': 'Elaboración',
  'modo de preparacao': 'Elaboración',
  'bereiding': 'Elaboración',
  'elaboracio': 'Elaboración',
  'preparacio': 'Elaboración',
  'notes': 'Notas',
  'tips': 'Notas',
  'note': 'Notas',
  'astuces': 'Notas',
  'consigli': 'Notas',
  'tipps': 'Notas',
  'dicas': 'Notas',
};

/// Medidas de otros idiomas: (expresión, factor, unidad española).
///
/// Si la unidad española es una medida casera («cda.», «cdta.», «pizca»,
/// «diente») la cantidad se deja igual; si es métrica se multiplica.
final _medidas = <(RegExp, double, String)>[
  (RegExp(r'^fl\.?\s*oz\.?$|^fluid ounces?$'), 29.57, 'ml'),
  (
    RegExp(r'^cups?$|^c\.$|^tasses?$|^tazz[ae]$|^x[ií]caras?$|^tassen?$'),
    240,
    'ml',
  ),
  (
    RegExp(
      r'^tbsps?\.?$|^tablespoons?$|^tbs\.?$|^T$|^EL$|^essl[öo]ffel$|'
      r'^c\.?\s*[àa]\s*soupe$|^cuill[eè]res?\s*[àa]\s*soupe$|'
      r'^cucchiai[oi]?$|^colher(es)?\s*de\s*sopa$|^eetlepels?$|'
      r'^cullerad(a|es)$',
    ),
    1,
    'cda.',
  ),
  (
    RegExp(
      r'^tsps?\.?$|^teaspoons?$|^t$|^TL$|^teel[öo]ffel$|'
      r'^c\.?\s*[àa]\s*(caf[ée]|th[ée])$|^cuill[eè]res?\s*[àa]\s*caf[ée]$|'
      r'^cucchiain[oi]$|^colher(es)?\s*de\s*ch[áa]$|^theelepels?$|'
      r'^culleradet(a|es)$',
    ),
    1,
    'cdta.',
  ),
  (RegExp(r'^oz\.?$|^ounces?$|^onzas?$'), 28.35, 'g'),
  (RegExp(r'^lbs?\.?$|^pounds?$'), 453.6, 'g'),
  (RegExp(r'^pints?$|^pt$'), 473, 'ml'),
  (RegExp(r'^quarts?$|^qt$'), 946, 'ml'),
  (RegExp(r'^sticks?$'), 113, 'g'),
  (
    RegExp(
      r'^pinch(es)?$|^pinc[ée]es?$|^prisen?$|^pizzic[oh]i?$|'
      r'^pitadas?$|^snufjes?$',
    ),
    1,
    'pizca',
  ),
  (
    RegExp(
      r'^cloves?$|^gousses?$|^zehen?$|^spicchi[oi]?$|^dentes?$|'
      r'^teentjes?$',
    ),
    1,
    'diente',
  ),
];

/// Palabras de enlace de otros idiomas en listas de ingredientes.
const _enlaces = <String, String>{
  'and': 'y',
  'or': 'o',
  'of': 'de',
  'with': 'con',
  'et': 'y',
  'ou': 'o',
  'avec': 'con',
  'und': 'y',
  'oder': 'o',
  'mit': 'con',
  'ed': 'y',
  'oppure': 'o',
  'com': 'con',
  'met': 'con',
  'amb': 'con',
};

final _fraccion = <String, double>{
  '½': 0.5,
  '¼': 0.25,
  '¾': 0.75,
  '⅓': 1 / 3,
  '⅔': 2 / 3,
  '⅛': 0.125,
};

/// Lee una cantidad «1», «1.5», «1 1/2», «½», «1½».
double? _cantidad(String texto) {
  final t = texto.trim();
  final mixto = RegExp(r'^(\d+)\s+(\d+)/(\d+)$').firstMatch(t);
  if (mixto != null) {
    return int.parse(mixto.group(1)!) +
        int.parse(mixto.group(2)!) / int.parse(mixto.group(3)!);
  }
  final quebrado = RegExp(r'^(\d+)/(\d+)$').firstMatch(t);
  if (quebrado != null) {
    return int.parse(quebrado.group(1)!) / int.parse(quebrado.group(2)!);
  }
  final conUnicode = RegExp(r'^(\d*)([½¼¾⅓⅔⅛])$').firstMatch(t);
  if (conUnicode != null) {
    final entero = conUnicode.group(1)!;
    return (entero.isEmpty ? 0 : int.parse(entero)) +
        _fraccion[conUnicode.group(2)]!;
  }
  return double.tryParse(t.replaceAll(',', '.'));
}

String _numero(double n) {
  if (n >= 100) return ((n / 5).round() * 5).toString();
  if (n >= 10 || n == n.roundToDouble()) return n.round().toString();
  return n.toStringAsFixed(1).replaceAll('.', ',');
}

final _cantidadYUnidad = RegExp(
  r'^\s*((?:\d+\s+\d+/\d+)|(?:\d+/\d+)|(?:\d*[½¼¾⅓⅔⅛])|(?:\d+(?:[.,]\d+)?))'
  r'\s*(?:-\s*\d+(?:[.,]\d+)?\s*)?'
  r'((?:fl\.?\s*oz\.?)|(?:c\.?\s*[àa]\s*(?:soupe|caf[ée]|th[ée]))|'
  r'(?:cuill[eè]res?\s*[àa]\s*(?:soupe|caf[ée]))|'
  r'(?:colher(?:es)?\s*de\s*(?:sopa|ch[áa]))|(?:fluid ounces?)|'
  r'[A-Za-zÀ-ÿ.]+)?\s*(?:of\s+|de\s+|d\x27)?',
);

final _fahrenheit = RegExp(r'(\d{3})\s*°?\s*F\b');

/// Cambia los grados Fahrenheit por centígrados, redondeados a 5.
///
/// Args:
///   texto: texto con «350°F» o «350 F».
///
/// Returns:
///   El texto con «175 °C».
String aCelsius(String texto) => texto.replaceAllMapped(_fahrenheit, (m) {
  final c = ((int.parse(m.group(1)!) - 32) * 5 / 9 / 5).round() * 5;
  return '$c °C';
});

/// Pasa una línea al español con el vocabulario: cabeceras, medidas con
/// su conversión, grados Fahrenheit, alimentos y palabras de enlace.
///
/// Nunca traduce frases: lo que no conoce lo deja como está y lo cuenta
/// en [LineaTraducida.sinTraducir].
///
/// Args:
///   linea: línea tal cual llegó.
///   idioma: idioma de la entrada; en español no se toca.
///
/// Returns:
///   La línea traducida con el original.
LineaTraducida traducirLinea(String linea, Idioma idioma) {
  if (idioma == Idioma.es || idioma == Idioma.otroAlfabeto) {
    return LineaTraducida(original: linea, texto: linea, sinTraducir: 0);
  }
  final limpia = linea.trim();
  final clave = normalizar(limpia.replaceAll(RegExp(r'[:.\s]+$'), ''));
  if (_cabeceras[clave] case final cabecera?) {
    return LineaTraducida(original: linea, texto: cabecera, sinTraducir: 0);
  }
  var resto = aCelsius(limpia);
  var cabeza = '';
  final m = _cantidadYUnidad.firstMatch(resto);
  if (m != null && m.group(1) != null) {
    final cantidad = _cantidad(m.group(1)!);
    final unidad = m.group(2)?.trim();
    (RegExp, double, String)? medida;
    if (unidad != null) {
      for (final x in _medidas) {
        if (x.$1.hasMatch(unidad)) {
          medida = x;
          break;
        }
      }
    }
    if (cantidad != null && medida != null) {
      final (_, factor, es) = medida;
      final metrica = es == 'ml' || es == 'g';
      var valor = metrica ? cantidad * factor : cantidad;
      var nombre = es;
      if (es == 'ml' && valor >= 1000) {
        valor /= 1000;
        nombre = 'l';
      }
      final plural = es == 'diente' && valor > 1 ? 's' : '';
      final de = es == 'diente' ? 'de ' : '';
      cabeza = '${_numero(valor)} $nombre$plural $de';
      resto = resto.substring(m.end);
    } else if (cantidad != null) {
      cabeza = '${m.group(1)!.trim()} ';
      resto = resto.substring(m.group(1)!.length).trimLeft();
    }
  }
  final (traducido, sinTraducir) = _traducirAlimentos(resto, idioma);
  return LineaTraducida(
    original: linea,
    texto: '$cabeza$traducido'.trim(),
    sinTraducir: sinTraducir,
  );
}

/// Cambia alimentos (de tres palabras a una) y enlaces por su nombre en
/// español; devuelve el texto y cuántas palabras quedaron sin traducir.
(String, int) _traducirAlimentos(String texto, Idioma idioma) {
  final frecuentes = _frecuentes[idioma] ?? const <String>{};
  final trozos = texto.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
  final palabras = trozos.toList();
  final salida = <String>[];
  var sinTraducir = 0;
  var i = 0;
  while (i < palabras.length) {
    var hecho = false;
    for (var n = 3; n >= 1 && !hecho; n--) {
      if (i + n > palabras.length) continue;
      final frase = claveVocabulario(palabras.sublist(i, i + n).join(' '));
      if (frase.isEmpty) continue;
      // «and» es «pato» en danés: las palabras corrientes del idioma de
      // la entrada no se buscan como alimento.
      if (n == 1 &&
          (frecuentes.contains(frase) || _enlaces.containsKey(frase))) {
        continue;
      }
      final es = vocabularioAlimentos[frase] ?? _singular(frase);
      if (es != null) {
        salida.add(es);
        i += n;
        hecho = true;
      }
    }
    if (hecho) continue;
    final palabra = palabras[i];
    final enlace = _enlaces[normalizar(palabra)];
    if (enlace != null) {
      salida.add(enlace);
    } else {
      salida.add(palabra);
      if (RegExp('[a-zA-ZÀ-ÿ]{3,}').hasMatch(palabra)) sinTraducir++;
    }
    i++;
  }
  return (salida.join(' '), sinTraducir);
}

/// Prueba el singular de un plural inglés o francés corriente.
String? _singular(String frase) {
  if (frase.length < 4) return null;
  for (final (fin, cambio) in [
    ('ies', 'y'),
    ('es', ''),
    ('s', ''),
    ('x', ''),
  ]) {
    if (frase.endsWith(fin)) {
      final s = '${frase.substring(0, frase.length - fin.length)}$cambio';
      if (vocabularioAlimentos[s] case final es?) return es;
    }
  }
  return null;
}

/// Pasa al español todas las líneas de un texto.
///
/// Args:
///   texto: texto con una línea por renglón.
///   idioma: idioma detectado.
///
/// Returns:
///   Las líneas traducidas, en el mismo orden.
List<LineaTraducida> traducirTexto(String texto, Idioma idioma) => [
  for (final l in texto.split('\n')) traducirLinea(l, idioma),
];
