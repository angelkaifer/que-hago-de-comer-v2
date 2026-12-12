import '../dominio/ingrediente.dart';
import 'documento.dart';

/// Qué parece una línea, mirada sola.
enum TipoLinea {
  /// Separador.
  vacia,

  /// Número de página, cabecera repetida, enlace suelto…
  ruido,

  /// «Ingredientes», «Necesitas»…
  cabeceraIngredientes,

  /// «Preparación», «Elaboración», «Pasos»…
  cabeceraPasos,

  /// «Consejo», «Nota», «Truco»…
  cabeceraNotas,

  /// Raciones, tiempo o dificultad.
  meta,

  /// Cantidad + ingrediente, o ingrediente corto.
  ingrediente,

  /// Instrucción de cocina.
  paso,

  /// Cualquier otra cosa: títulos, introducciones, prosa.
  texto,
}

/// Una línea con lo que se ha deducido de ella.
class LineaAnalizada {
  LineaAnalizada._(
    this.linea,
    this.texto,
    this.norm,
    this.tipo,
    this.numero,
    this.vineta,
  );

  /// Analiza una línea.
  ///
  /// Args:
  ///   linea: línea de la fuente.
  ///
  /// Returns:
  ///   La línea con su tipo, el texto sin viñeta y, si es un paso
  ///   numerado, su número.
  factory LineaAnalizada.de(Linea linea) {
    final crudo = linea.texto.trim();
    final numerado = _numeroPaso.firstMatch(crudo);
    final vineta = _vineta.hasMatch(crudo);
    final texto = crudo
        .replaceFirst(_numeroPaso, '')
        .replaceFirst(_vineta, '')
        .trim()
        // El OCR lee a menudo el «1» inicial como «l», «I» o «|».
        .replaceFirst(RegExp(r'^[lI|](?=\s+[a-záéíóúñ])'), '1');
    final n = normalizar(texto);
    final numero = numerado == null ? null : int.tryParse(numerado.group(1)!);
    return LineaAnalizada._(
      linea,
      texto,
      n,
      _tipo(texto, n, numerado: numero != null),
      numero,
      vineta,
    );
  }

  /// Línea original.
  final Linea linea;

  /// Texto sin viñeta ni número de paso.
  final String texto;

  /// Texto normalizado (minúsculas, sin tildes).
  final String norm;

  /// Tipo deducido.
  TipoLinea tipo;

  /// Número de paso, si la línea empezaba por «1.», «2)», «Paso 3»…
  final int? numero;

  /// La línea empezaba por una viñeta (-, •, *…).
  final bool vineta;

  /// Número de palabras.
  int get palabras => texto.isEmpty ? 0 : texto.split(RegExp(r'\s+')).length;

  /// Termina como termina una frase.
  bool get cierraFrase => RegExp(r'[.!?:;)]$').hasMatch(texto);

  /// Puede ser un título: corto, sin punto final, sin cantidad y sin verbo
  /// de cocina, empezando por mayúscula o número romano.
  bool get pareceTitulo =>
      tipo == TipoLinea.texto &&
      palabras >= 1 &&
      palabras <= 10 &&
      texto.length <= 70 &&
      !RegExp(r'[.,;:]$').hasMatch(texto) &&
      RegExp(r'^[A-ZÁÉÍÓÚÑ¡¿"«0-9]').hasMatch(texto) &&
      !(empiezaConVerbo(norm) && palabras >= 3);
}

final _numeroPaso = RegExp(
  r'^(?:paso\s*)?(\d{1,2})\s*(?:[.)º°-]|:)\s+',
  caseSensitive: false,
);
final _vineta = RegExp(r'^[-–—•·*▪◦●○■□✓✔>]+\s*');

const _cabIngredientes = [
  'ingredientes',
  'ingrediente',
  'necesitas',
  'que necesitas',
  'lo que necesitas',
  'para la receta',
];
const _cabPasos = [
  'preparacion',
  'elaboracion',
  'pasos',
  'modo de preparacion',
  'modo de hacerlo',
  'como se hace',
  'como hacerlo',
  'instrucciones',
  'procedimiento',
  'receta paso a paso',
];
const _cabNotas = ['consejo', 'consejos', 'nota', 'notas', 'truco', 'trucos'];

bool _esCabecera(String n, List<String> claves) {
  final limpio = n.replaceAll(RegExp(r'[:.\s]+$'), '');
  return claves.any(
    (c) =>
        limpio == c ||
        (limpio.startsWith('$c ') && limpio.split(' ').length <= 5) ||
        limpio.startsWith('$c:'),
  );
}

const _unidades =
    r'(?:g|gr|grs|gramos?|kg|kilos?|mg|ml|cl|dl|l|litros?|cc|'
    r'cucharad(?:a|as|ita|itas)|cdas?|cdtas?|cda\.|cdta\.|c/s|'
    r'tazas?|vasos?|copas?|pizcas?|chorr(?:o|os|ito|itos)|dientes?|ramas?|'
    r'ramitas?|hojas?|latas?|botes?|sobres?|paquetes?|unidad(?:es)?|uds?|'
    r'pu[nñ]ados?|manojos?|lonchas?|lonchas?|rodajas?|filetes?|trozos?|'
    r'tarr(?:o|ina)s?|bolsas?|tiras?|cabezas?|piezas?|onzas?|nueces?)';

final _cantidadInicial = RegExp(
  r'^(?:\d+(?:[.,/]\d+)?|[½¼¾⅓⅔⅛]|un|una|unos|unas|medio|media|dos|tres|'
  r'cuatro|cinco|seis|siete|ocho|nueve|diez|doce|unas?\s+cuantas?)'
  r'(?:\s*[-–a]\s*\d+)?(?:\s|$|'
  '$_unidades'
  r'\b)',
);
final _cantidadConUnidad = RegExp(
  r'(?:^|\s)(?:\d+(?:[.,/]\d+)?|[½¼¾⅓⅔])\s*'
  '$_unidades'
  r'(?:\.|\b)',
);
final _alGusto = RegExp(
  r'\b(al gusto|c/s|cantidad necesaria|cantidad suficiente|opcional|'
  r'para decorar|para servir)\b',
);

const _verbos = [
  'añad',
  'agreg',
  'incorpor',
  'mezcl',
  'bate',
  'bati',
  'cort',
  'pica',
  'pique',
  'pela',
  'pele',
  'lava',
  'sofri',
  'sofrie',
  'frie',
  'frei',
  'dora',
  'dore',
  'hornea',
  'hornee',
  'cuec',
  'coce',
  'coci',
  'hierv',
  'herv',
  'saltea',
  'rehog',
  'pocha',
  'escurr',
  'reserv',
  'calienta',
  'precalient',
  'sirve',
  'servi',
  'emplat',
  'remuev',
  'remov',
  'retira',
  'coloca',
  'pon ',
  'poner',
  'deja',
  'dejar',
  'tritur',
  'licu',
  'ralla',
  'unta',
  'espolvor',
  'sazon',
  'salpiment',
  'cubre',
  'cubri',
  'tapa ',
  'tapar',
  'destap',
  'enfri',
  'refrigera',
  'mete',
  'saca',
  'amasa',
  'estira',
  'enharin',
  'reboz',
  'macera',
  'marina',
  'asa ',
  'asar',
  'gratin',
  'monta',
  'tamiz',
  'disuelv',
  'derrit',
  'funde',
  'fundi',
  'vierte',
  'verter',
  'lleva a ebull',
  'llevar a ebull',
  'lleva al ',
  'llevar al ',
  'baja ',
  'bajar',
  'sube ',
  'rectific',
  'decora',
  'adorna',
  'limpia',
  'trocea',
  'lamina',
  'filetea',
  'aplasta',
  'machaca',
  'remoja',
  'pasa ',
  'pasar',
  'rellena',
  'enrolla',
  'forma ',
  'formar',
  'divide',
  'repart',
  'cocina',
  'cocinar',
  'prepara',
  'preparar',
  'se añade',
  'se cuece',
  'se deja',
  'se pone',
  'se sirve',
  'se mezcla',
  'se corta',
  'escald',
  'blanque',
  'glasea',
  'pinta',
  'abre ',
  'abrir',
  'cuaja',
  'cuajar',
  'remueve',
  'escurre',
  'acompaña',
  'echa ',
  'echar',
  'parte',
  'parti',
  'vacia',
  'vacie',
  'haz ',
  'hazl',
  'calent',
  'espes',
  'aliña',
  'alin',
  'bañ',
  'envuelv',
  'hidrat',
  'sumerg',
  'tuest',
  'ase ',
  'congel',
  'descongel',
  'desmold',
  'sella',
  'tritura',
  'licua',
  'se hornea',
  'se frie',
  'se sofrie',
  'se bate',
  'se incorpora',
  // Otros idiomas, para leer los pasos que el traductor no ha pasado.
  'add ', 'mix', 'stir', 'cook', 'bake', 'boil', 'fry ', 'chop', 'slice',
  'heat', 'whisk', 'pour', 'simmer', 'season', 'serve', 'preheat',
  'drain', 'roast', 'grill', 'peel', 'combine', 'place', 'bring',
  'ajout', 'melang', 'cuire', 'faites', 'coupe', 'verse', 'eplu',
  'prechauff', 'servez', 'gebe', 'geben', 'schneid', 'koch', 'brat',
  'back', 'ruhr', 'misch', 'aggiung', 'mescol', 'cuoc', 'tagli', 'versa',
  'frigg', 'inforn', 'adicion', 'mistur', 'cozinh', 'junte', 'refog',
];

/// Indica si un texto normalizado contiene un verbo típico de una receta.
///
/// Args:
///   norm: texto normalizado.
///
/// Returns:
///   true si alguna palabra empieza como un verbo de cocina.
bool tieneVerboCocina(String norm) {
  final t = ' ${norm.replaceAll(RegExp(r'[^a-zñ ]'), ' ')} ';
  return _verbos.any((v) => t.contains(' $v'));
}

/// Indica si un texto normalizado empieza por un verbo de cocina.
///
/// Args:
///   norm: texto normalizado.
///
/// Returns:
///   true si la primera palabra (o «se» + verbo) es un verbo de cocina.
bool empiezaConVerbo(String norm) {
  final t = '${norm.replaceAll(RegExp(r'[^a-zñ ]'), ' ').trim()} ';
  final primera = t.split(' ').first;
  return _verbos.any(
    (v) =>
        t.startsWith(v) &&
        (v.endsWith(' ') ||
            v.contains(' ') ||
            primera.length <= v.length + 4 &&
                !RegExp(r'(ada|ado|adas|ados|era|ero|ante|ita|ito)$')
                    .hasMatch(primera)),
  );
}

/// Raciones mencionadas en un texto («para 4 personas», «Raciones: 6»).
///
/// Args:
///   norm: texto normalizado.
///
/// Returns:
///   El número de raciones, o null.
int? racionesEn(String norm) {
  final m =
      RegExp(
        r'(\d{1,2})\s*(?:personas?|raciones?|comensales?|pax|porciones?|'
        r'servicios?|unidades?)\b',
      ).firstMatch(norm) ??
      RegExp(
        r'(?:raciones?|comensales?|porciones?|personas?|rinde|para)\s*:?\s*(\d{1,2})\b',
      ).firstMatch(norm);
  final n = int.tryParse(m?.group(1) ?? '');
  return n != null && n > 0 && n <= 40 ? n : null;
}

/// Duración en minutos mencionada en un texto («45 min», «1 h 15 min»).
///
/// Args:
///   norm: texto normalizado.
///
/// Returns:
///   Los minutos, o null.
int? minutosEn(String norm) {
  final h = RegExp(
    r'(\d+(?:[.,]\d+)?)\s*(?:h|hr|hrs|horas?)\b(?:\s*(?:y\s*)?(\d+)\s*(?:min|minutos?|m)\b)?',
  ).firstMatch(norm);
  if (h != null) {
    final horas = double.parse(h.group(1)!.replaceAll(',', '.'));
    return (horas * 60).round() + (int.tryParse(h.group(2) ?? '') ?? 0);
  }
  final m = RegExp(r"(\d+)\s*(?:minutos?\b|mins?\b|')").firstMatch(norm);
  return int.tryParse(m?.group(1) ?? '');
}

/// Indica si un texto parece una línea de ingrediente.
///
/// Args:
///   texto: texto original (sin viñeta).
///   norm: texto normalizado.
///
/// Returns:
///   true si empieza por una cantidad, lleva cantidad con unidad o «al
///   gusto», y no parece una instrucción larga.
bool pareceIngrediente(String texto, String norm) {
  final palabras = norm.split(' ').length;
  if (palabras > 20) return false;
  final verbo = tieneVerboCocina(norm);
  if (RegExp(r'^[\d½¼¾⅓⅔⅛]').hasMatch(norm) &&
      _cantidadInicial.hasMatch(norm)) {
    return !verbo || palabras <= 6;
  }
  if (_cantidadInicial.hasMatch(norm)) {
    return palabras <= 7 && !verbo && !texto.trim().endsWith('.');
  }
  if (_cantidadConUnidad.hasMatch(norm) && palabras <= 8 && !verbo) return true;
  if (_alGusto.hasMatch(norm) && palabras <= 8 && !verbo) return true;
  // «Salsa: 1 cebolla, 1 zanahoria…», «Para el relleno: 200 g de atún».
  final dosPuntos = norm.indexOf(':');
  if (dosPuntos > 0 && dosPuntos < 25 && !verbo) {
    final antes = norm.substring(0, dosPuntos);
    final resto = norm.substring(dosPuntos + 1).trim();
    final esMeta = RegExp(
      r'tiempo|racion|persona|comensal|dificultad|coccion|preparacion|'
      r'total|horno|reposo',
    ).hasMatch(antes);
    if (!esMeta &&
        antes.split(' ').length <= 4 &&
        resto.split(' ').length >= 2 &&
        _cantidadInicial.hasMatch(resto)) {
      return true;
    }
  }
  return false;
}

/// Restos de una web o un libro que no son receta: migas de pan, autor,
/// botones de compartir, comentarios…
final _ruidoWeb = RegExp(
  r'(^(inicio|home|portada)\s*[»>/|])|»|(^publicad[oa]\b)|(^por\s+\S+\s*\|)|'
  r'(\b\d+\s+comentarios?$)|(^deja (un|tu) comentario)|(^comentarios?$)|'
  r'(compartel|compartir|comparte\b|suscrib|newsletter|siguenos|'
  r'te ha gustado|valora (esta|la) receta|imprimir receta|guardar receta|'
  r'^leer mas$|^ver receta$|publicidad|cookies)|(^\S+ dice:)',
);

/// Marcas tras las que una web ya no sigue con la receta.
final finDeContenido = RegExp(
  r'^(recetas relacionadas|tambien te (puede|pueden) (interesar|gustar)|'
  r'te puede interesar|otras recetas|mas recetas|deja (un|tu) comentario)\b|'
  r'^comentarios?$',
);

TipoLinea _tipo(String texto, String n, {required bool numerado}) {
  if (texto.isEmpty) return TipoLinea.vacia;
  final mayusculas =
      RegExp('[A-ZÑ]').hasMatch(texto) && texto == texto.toUpperCase();
  if (_ruidoWeb.hasMatch(n) ||
      finDeContenido.hasMatch(n) ||
      // Cabecera o pie de libro con el número de página: «54 COCINA FÁCIL».
      (mayusculas &&
          RegExp(r'^(\d{1,3}\s+[a-zñ][a-zñ ]{3,}|[a-zñ][a-zñ ]{3,}\s+\d{1,3})$')
              .hasMatch(n) &&
          racionesEn(n) == null)) {
    return TipoLinea.ruido;
  }
  if (RegExp(r'^(pagina|pag\.?|p\.)?\s*\d{1,4}$').hasMatch(n) ||
      RegExp(r'^https?://\S+$').hasMatch(n) ||
      RegExp(r'^[-–—_=*·.\s]+$').hasMatch(n) ||
      RegExp(r'^(©|\(c\)|copyright)').hasMatch(n)) {
    return TipoLinea.ruido;
  }
  if (_esCabecera(n, _cabIngredientes)) return TipoLinea.cabeceraIngredientes;
  if (_esCabecera(n, _cabPasos)) return TipoLinea.cabeceraPasos;
  if (_esCabecera(n, _cabNotas)) return TipoLinea.cabeceraNotas;
  final palabras = n.split(' ').length;
  if (palabras <= 7 &&
      (RegExp(
            r'^(raciones|comensales|porciones|personas|tiempo|dificultad|'
            r'coccion|preparacion|total|calorias|kcal)\b',
          ).hasMatch(n) ||
          (racionesEn(n) != null && !pareceIngrediente(texto, n)) ||
          RegExp(r'^\d+\s*(min|minutos|h|horas)\b').hasMatch(n))) {
    return TipoLinea.meta;
  }
  if (numerado && palabras >= 3) return TipoLinea.paso;
  // Una línea toda en mayúsculas es un rótulo, no una instrucción.
  if (mayusculas) return TipoLinea.texto;
  // «Para la masa:», «Para el relleno:»: apartado de la lista.
  if (RegExp(r'^para (el|la|los|las|un|una)\s+[a-zñ ]{2,30}:$').hasMatch(n)) {
    return TipoLinea.ingrediente;
  }
  if (pareceIngrediente(texto, n)) return TipoLinea.ingrediente;
  if (tieneVerboCocina(n) && palabras >= 6) return TipoLinea.paso;
  if (empiezaConVerbo(n) && palabras >= 2) return TipoLinea.paso;
  if (palabras >= 12 && RegExp(r'[.!]$').hasMatch(texto)) return TipoLinea.paso;
  return TipoLinea.texto;
}
