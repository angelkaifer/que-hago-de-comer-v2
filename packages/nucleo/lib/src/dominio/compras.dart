/// Compras de la casa: tickets con precio, gasto por partida, mermas y la
/// lista de la compra.
///
/// El gasto cuenta la comida y lo que se usa para comer en la cocina
/// (servilletas, papel de cocina, film, sartenes, cubiertos…). La droguería
/// (limpieza, higiene) no se registra: no es gasto de comer.
library;

import 'package:meta/meta.dart';

import '../importacion/documento.dart';
import '../importacion/idiomas.dart';
import 'dia.dart';
import 'error_dominio.dart';
import 'ingrediente.dart';

/// Partida de gasto, que también es la sección del súper en la lista.
///
/// El orden es el de un recorrido típico de supermercado en España.
enum CategoriaGasto {
  /// Fruta y verdura.
  frutaVerdura,

  /// Pan y bollería.
  pan,

  /// Carne y charcutería.
  carne,

  /// Pescado y marisco.
  pescado,

  /// Leche, yogures, queso y huevos.
  lacteosHuevos,

  /// Legumbre, pasta, arroz, conservas, aceite y especias.
  despensa,

  /// Congelados.
  congelados,

  /// Agua, zumos y otras bebidas.
  bebidas,

  /// Menaje de cocina: servilletas, papel de cocina, film, sartenes,
  /// cubiertos.
  menaje,

  /// Comida que no encaja en las anteriores.
  otros,
}

/// Qué es una línea de ticket para el gasto.
enum DestinoLinea {
  /// Cuenta como gasto en su partida.
  gasto,

  /// Droguería o limpieza: no se registra.
  drogueria,

  /// No es un producto (total, IVA, forma de pago…).
  ninguno,
}

const _palabrasDrogueria = [
  'detergente',
  'lejia',
  'suavizante',
  'champu',
  'gel de ducha',
  'gel ducha',
  'gel bano',
  'desodorante',
  'dentifrico',
  'pasta dent',
  'cepillo dent',
  'friegasuelos',
  'lavavajillas',
  'limpiador',
  'limpia',
  'colonia',
  'compresa',
  'tampon',
  'panal',
  'papel higien',
  'higienico',
  'bolsa basura',
  'bolsas basura',
  'basura',
  'estropajo',
  'bayeta',
  'insecticida',
  'ambientador',
  'jabon',
  'maquinilla',
  'cuchilla',
  'toallitas',
  'quitagrasas',
  'amoniaco',
  'fregona',
];

const _palabrasMenaje = [
  'servilleta',
  'papel cocina',
  'rollo cocina',
  'papel de cocina',
  'film',
  'aluminio',
  'papel horno',
  'papel de horno',
  'bolsa congel',
  'bolsas congel',
  'bolsa zip',
  'vaso',
  'plato',
  'taza',
  'mantel',
  'sarten',
  'cazuela',
  'olla',
  'cazo',
  'cubierto',
  'cuchara',
  'tenedor',
  'cuchillo',
  'tupper',
  'fiambrera',
  'bandeja horno',
];

const _palabrasNoProducto = [
  // Otros idiomas: totales, impuestos, pago y despedida.
  'vat',
  'tax',
  'cash',
  'card',
  'change',
  'balance',
  'amount due',
  'thank',
  'mwst',
  'ust',
  'summe',
  'gesamt',
  'ruckgeld',
  'gegeben',
  'karte',
  'danke',
  'tva',
  'especes',
  'rendu',
  'montant',
  'merci',
  'totale',
  'contanti',
  'grazie',
  'scontrino',
  'troco',
  'dinheiro',
  'obrigad',
  'btw',
  'totaal',
  'wisselgeld',
  'contactless',
  'visa',
  'mastercard',
  'total',
  'subtotal',
  'iva',
  'base imp',
  'tarjeta',
  'efectivo',
  'entregado',
  'cambio',
  'importe',
  'factura',
  'nif',
  'cif',
  'gracias',
  'ticket',
  'operacion',
  'devolucion',
  'ahorro',
  'descuento',
  'cupon',
  'puntos',
];

const _palabrasCategoria = <CategoriaGasto, List<String>>{
  CategoriaGasto.congelados: ['congelad', 'ultracong'],
  CategoriaGasto.pescado: [
    'merluza',
    'bacalao',
    'salmon',
    'atun fresco',
    'dorada',
    'lubina',
    'sardina',
    'boqueron',
    'gamba',
    'langostino',
    'mejillon',
    'almeja',
    'calamar',
    'sepia',
    'pulpo',
    'pescado',
    'rape',
    'emperador',
    'pescadilla',
  ],
  CategoriaGasto.carne: [
    'pollo',
    'pechuga',
    'muslo',
    'ternera',
    'cerdo',
    'lomo',
    'chuleta',
    'cordero',
    'pavo',
    'carne',
    'picada',
    'filete',
    'jamon',
    'chorizo',
    'salchich',
    'bacon',
    'beicon',
    'morcilla',
    'fuet',
    'salchichon',
    'costilla',
    'hamburguesa',
  ],
  CategoriaGasto.lacteosHuevos: [
    'leche',
    'yogur',
    'queso',
    'huevo',
    'nata',
    'mantequilla',
    'kefir',
    'cuajada',
    'natillas',
  ],
  CategoriaGasto.pan: [
    'pan ',
    'pan de',
    'barra',
    'baguette',
    'chapata',
    'bolleria',
    'magdalena',
    'croissant',
    'galleta',
    'tostada',
  ],
  CategoriaGasto.bebidas: [
    'agua',
    'zumo',
    'refresco',
    'cerveza',
    'vino',
    'cola',
    'gaseosa',
    'bebida',
  ],
  CategoriaGasto.frutaVerdura: [
    'manzana',
    'platano',
    'naranja',
    'mandarina',
    'pera',
    'uva',
    'fresa',
    'melon',
    'sandia',
    'kiwi',
    'limon',
    'tomate',
    'lechuga',
    'cebolla',
    'ajo',
    'patata',
    'zanahoria',
    'pimiento',
    'calabacin',
    'berenjena',
    'pepino',
    'judia verde',
    'espinaca',
    'brocoli',
    'coliflor',
    'puerro',
    'champinon',
    'seta',
    'aguacate',
    'fruta',
    'verdura',
    'ensalada',
    'calabaza',
    'acelga',
  ],
  CategoriaGasto.despensa: [
    'aceite',
    'arroz',
    'macarron',
    'espagueti',
    'fideo',
    'pasta',
    'lenteja',
    'garbanzo',
    'alubia',
    'judia',
    'harina',
    'azucar',
    'sal ',
    'atun',
    'conserva',
    'tomate frito',
    'caldo',
    'especia',
    'pimenton',
    'vinagre',
    'cafe',
    'cacao',
    'cereales',
    'aceituna',
    'legumbre',
  ],
};

/// Una línea de ticket ya interpretada.
@immutable
class LineaTicket {
  /// Crea la línea.
  ///
  /// Args:
  ///   texto: texto tal cual se leyó («LECHE ENT 1L»).
  ///   importe: precio en euros, si se leyó.
  ///   destino: si cuenta como gasto.
  ///   categoria: partida propuesta.
  ///   baseId: ingrediente reconocido, si lo hay.
  ///   unidades: unidades compradas («2 AGUA MINERAL» = 2).
  ///   revisar: no parece un producto (teléfono, fecha, total…); se
  ///     enseña aparte, sin contar, para que nada se pierda en silencio.
  ///   original: texto tal cual venía, si se tradujo o se corrigió.
  const LineaTicket({
    required this.texto,
    required this.importe,
    required this.destino,
    required this.categoria,
    this.baseId,
    this.unidades = 1,
    this.revisar = false,
    this.original,
  });

  /// Texto tal cual venía en el ticket, si [texto] es una traducción.
  final String? original;

  /// Unidades compradas.
  final int unidades;

  /// Línea dudosa que se enseña aparte para revisarla.
  final bool revisar;

  /// Texto leído.
  final String texto;

  /// Precio en euros, o null si no se leyó.
  final double? importe;

  /// Si cuenta como gasto.
  final DestinoLinea destino;

  /// Partida propuesta.
  final CategoriaGasto categoria;

  /// Ingrediente reconocido.
  final int? baseId;

  /// Copia con cambios (las correcciones de la persona).
  ///
  /// Args:
  ///   importe: precio corregido.
  ///   destino: destino corregido.
  ///   categoria: partida corregida.
  ///
  /// Returns:
  ///   La línea corregida.
  LineaTicket copiar({
    double? importe,
    DestinoLinea? destino,
    CategoriaGasto? categoria,
  }) => LineaTicket(
    texto: texto,
    importe: importe ?? this.importe,
    destino: destino ?? this.destino,
    categoria: categoria ?? this.categoria,
    baseId: baseId,
    unidades: unidades,
    revisar: revisar,
    original: original,
  );
}

/// Importe al final de la línea: «1,25», «-0,50», «£3.20», «3.20 A»,
/// «1.234,56 €».
final _precioFinal = RegExp(
  r'(-?)\s*(?:€|£|\$|eur|gbp|usd|chf)?\s*'
  r'(\d{1,3}(?:[.,]\d{3})*[.,]\d{2})'
  r'\s*(?:€|£|\$|eur|gbp|usd|chf)?\s*(?:[a-d*]|-)?\s*$',
);

/// Lee un importe con coma o punto decimal y separador de miles.
double _importe(String texto) {
  final decimal = texto[texto.length - 3];
  final miles = decimal == ',' ? '.' : ',';
  return double.parse(texto.replaceAll(miles, '').replaceAll(decimal, '.'));
}

/// Clave con la que se recuerda una corrección: el texto sin cifras ni
/// tildes, en minúsculas.
///
/// Args:
///   texto: texto de la línea.
///
/// Returns:
///   La clave.
String claveTicket(String texto) =>
    normalizar(texto.replaceAll(RegExp(r'[0-9.,€%*x]+'), ' '))
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

/// Longitud de la palabra clave más larga que empieza una palabra del
/// texto, o 0 si no hay ninguna.
int _coincidencia(String texto, List<String> palabras) {
  final t = ' $texto ';
  var mejor = 0;
  for (final p in palabras) {
    if (p.length > mejor && t.contains(' $p')) mejor = p.length;
  }
  return mejor;
}

bool _contiene(String texto, List<String> palabras) =>
    _coincidencia(texto, palabras) > 0;

/// Destino y partida de un texto de producto por palabras clave.
///
/// Args:
///   texto: texto de la línea.
///   baseId: ingrediente reconocido, que hace que sea comida.
///
/// Returns:
///   El destino y la partida propuestos.
(DestinoLinea, CategoriaGasto) clasificarProducto(String texto, {int? baseId}) {
  final t = claveTicket(texto);
  if (t.isEmpty || _contiene(t, _palabrasNoProducto)) {
    return (DestinoLinea.ninguno, CategoriaGasto.otros);
  }
  if (_contiene(t, _palabrasMenaje)) {
    return (DestinoLinea.gasto, CategoriaGasto.menaje);
  }
  if (baseId == null && _contiene(t, _palabrasDrogueria)) {
    return (DestinoLinea.drogueria, CategoriaGasto.otros);
  }
  var categoria = CategoriaGasto.otros;
  var mejor = 0;
  for (final MapEntry(:key, :value) in _palabrasCategoria.entries) {
    final n = _coincidencia(t, value);
    if (n > mejor) (categoria, mejor) = (key, n);
  }
  return (DestinoLinea.gasto, categoria);
}

/// Lo que la casa ya corrigió de otros tickets.
typedef Aprendido = ({DestinoLinea destino, CategoriaGasto categoria});

/// Datos del ticket que no son productos: teléfono, fecha, hora, NIF/CIF,
/// dirección, web, caja u operación.
final _noEsProductoTicket = RegExp(
  r'\b(tel[eé]?f?o?n?o?|tlf|tfno|fecha|hora|caja|cajer[oa]|atendid[oa]|'
  r'op|oper|n[ºo°]\s*op|factura|simplificada|c/|calle|avda|avenida|plaza|'
  r'www|\.com|\.es|s\.?a\.?|s\.?l\.?|cp)\b'
  r'|\b(datum|date|data)\b'
  r'|\d{1,2}[/.-]\d{1,2}[/.-]\d{2,4}'
  r'|\b\d{1,2}:\d{2}\b'
  r'|\b[a-z]\d{7,8}[a-z0-9]?\b|\b\d{8}[a-z]\b'
  r'|\b\d{9}\b|\b\d{6,}\b',
  caseSensitive: false,
);

/// Cantidad al principio de una línea: «2 AGUA MINERAL», «1C COLOMBIA».
final _unidadesDelante = RegExp(r'^(\d{1,2})[a-zA-Z]?\s+(?=[a-zA-ZñÑ])');

/// Reconstruye los renglones de un ticket a partir de lo que leyó el OCR.
///
/// El reconocimiento de texto devuelve el ticket por bloques (la columna
/// de nombres, luego la de precios), no por renglones. Con la posición de
/// cada trozo se juntan los que están a la misma altura, de izquierda a
/// derecha: «2 AGUA MINERAL … 0,90» vuelve a ser un renglón. Sin posición,
/// se deja el orden que llegó.
///
/// Args:
///   lineas: trozos leídos, con su posición si se conoce.
///
/// Returns:
///   El texto del ticket, un renglón por línea.
String renglonesDeTicket(List<Linea> lineas) {
  final conPosicion = [
    for (final l in lineas)
      if (l.y != null && l.alto != null && l.x != null) l,
  ];
  if (conPosicion.length < lineas.length || conPosicion.isEmpty) {
    return lineas.map((l) => l.texto).join('\n');
  }
  double centro(Linea l) => l.y! + l.alto! / 2;
  final ordenadas = [...conPosicion]
    ..sort((a, b) => centro(a).compareTo(centro(b)));
  final renglones = <List<Linea>>[];
  for (final l in ordenadas) {
    final ultimo = renglones.isEmpty ? null : renglones.last;
    if (ultimo != null) {
      final medio =
          ultimo.fold<double>(0, (s, x) => s + centro(x)) / ultimo.length;
      final alto =
          ultimo.fold<double>(0, (s, x) => s + x.alto!) / ultimo.length;
      // Misma altura: el centro cae dentro de media línea del renglón.
      if ((centro(l) - medio).abs() <= alto * 0.5) {
        ultimo.add(l);
        continue;
      }
    }
    renglones.add([l]);
  }
  return [
    for (final r in renglones)
      ([...r]..sort((a, b) => a.x!.compareTo(b.x!)))
          .map((l) => l.texto.trim())
          .join(' '),
  ].join('\n');
}

/// Totales del pie del ticket en varios idiomas.
final _esTotal = RegExp(
  r'^\s*(total|importe total|total a pagar|a pagar|summe|gesamt|totale|'
  r'totaal|balance( due)?|amount due|montant|net a payer|total eur)\b',
  caseSensitive: false,
);

/// Renglón de peso: «0,456 kg x 2,99 €/kg» (con o sin importe al final).
final _renglonPeso = RegExp(
  r'^\s*(\d+[.,]\d{1,3})\s*(kg|g|lb)\s*[x@*×]\s*(?:€|£|\$)?\s*'
  r'\d+[.,]\d{2}\s*(?:€|£|\$|eur)?\s*/\s*(?:kg|lb)',
  caseSensitive: false,
);

/// Descuentos y ofertas en varios idiomas.
final _esDescuento = RegExp(
  r'\b(dto|descuento|desc|ahorro|promo|oferta|2a ud|discount|saving|'
  r'savings|offer|rabatt|reduction|remise|sconto|desconto|korting)\b',
  caseSensitive: false,
);

/// Fechas: «22/03/2022», «22.03.22», «2022-03-22».
final _fechaTicket = RegExp(
  r'\b(\d{1,2})[/.-](\d{1,2})[/.-](\d{2,4})\b|\b(\d{4})-(\d{2})-(\d{2})\b',
);

/// Lo que se leyó de un ticket.
@immutable
class TicketLeido {
  /// Crea el resultado.
  const TicketLeido({
    required this.lineas,
    required this.datos,
    required this.idioma,
    required this.moneda,
    this.total,
    this.fecha,
    this.tienda,
  });

  /// Productos y, al final, las líneas dudosas para revisar.
  final List<LineaTicket> lineas;

  /// Renglones que no son compras (tienda, NIF, pago, IVA…): se enseñan
  /// aparte y no se guardan, pero no desaparecen.
  final List<String> datos;

  /// Idioma del ticket.
  final Idioma idioma;

  /// Moneda: EUR, GBP, USD, CHF…
  final String moneda;

  /// TOTAL impreso en el ticket, si se leyó.
  final double? total;

  /// Fecha de compra impresa, si se leyó.
  final Dia? fecha;

  /// Nombre de la tienda (primer renglón con letras).
  final String? tienda;

  /// Suma de los importes de los productos (sin las dudosas).
  double get suma => lineas
      .where((l) => !l.revisar && l.importe != null)
      .fold<double>(0, (s, l) => s + l.importe!);

  /// Diferencia entre el TOTAL y la suma (positiva si falta algo), o null
  /// si no hay TOTAL.
  double? get diferencia {
    final t = total;
    if (t == null) return null;
    return ((t - suma) * 100).roundToDouble() / 100;
  }

  /// La suma cuadra con el TOTAL (con dos céntimos de margen).
  bool get cuadra => (diferencia ?? 0).abs() <= 0.02;
}

/// Moneda por los símbolos del ticket.
String _monedaDe(String texto) {
  final t = texto.toLowerCase();
  if (t.contains('£') || RegExp(r'\bgbp\b').hasMatch(t)) return 'GBP';
  if (RegExp(r'\bchf\b').hasMatch(t)) return 'CHF';
  if (t.contains(r'$') || RegExp(r'\busd\b').hasMatch(t)) return 'USD';
  if (RegExp(r'\bpln\b|zł').hasMatch(t)) return 'PLN';
  if (RegExp(r'\b(sek|dkk|nok)\b').hasMatch(t)) return 'SEK';
  return 'EUR';
}

/// Primera fecha válida del ticket que no sea futura.
Dia? _fechaDe(String texto, Dia? hoy, {required bool mesPrimero}) {
  for (final m in _fechaTicket.allMatches(texto)) {
    int a;
    int b;
    int anio;
    if (m.group(4) != null) {
      anio = int.parse(m.group(4)!);
      b = int.parse(m.group(5)!);
      a = int.parse(m.group(6)!);
    } else {
      a = int.parse(m.group(1)!);
      b = int.parse(m.group(2)!);
      anio = int.parse(m.group(3)!);
      if (anio < 100) anio += 2000;
      if (mesPrimero) (a, b) = (b, a);
    }
    if (b < 1 || b > 12 || a < 1 || a > 31) continue;
    final fecha = DateTime(anio, b, a);
    if (fecha.month != b) continue;
    final dia = Dia.de(fecha);
    if (hoy != null && dia.compareTo(hoy) > 0) continue;
    return dia;
  }
  return null;
}

/// Interpreta el texto de un ticket: cada línea con su precio, destino y
/// partida.
///
/// Las líneas sin letras (solo cifras) se descartan. Si un precio quedó en
/// una línea suelta, se asigna al producto anterior que no tenía (el
/// reconocimiento de texto a veces separa columnas). Las correcciones
/// anteriores de la casa mandan sobre las palabras clave. Lo que no parece
/// un producto (teléfono, fecha, totales…) no se pierde: va marcado para
/// revisar, sin contar como gasto.
///
/// Args:
///   texto: texto leído del ticket, una línea por renglón.
///   catalogo: ingredientes base.
///   aprendido: correcciones por [claveTicket].
///
/// Returns:
///   Las líneas: primero los productos y al final las que hay que revisar.
List<LineaTicket> leerTicket(
  String texto,
  Iterable<IngredienteBase> catalogo, {
  Map<String, Aprendido> aprendido = const {},
}) => [...analizarTicket(texto, catalogo, aprendido: aprendido).lineas];

/// Lee un ticket entero en cualquier idioma de escritura latina.
///
/// Cada renglón se clasifica: producto (con unidades, peso, precio y
/// descuento), dato del ticket (tienda, NIF, pago, IVA, totales…) o dudoso
/// para revisar. Los productos de un ticket extranjero se pasan al español
/// con el vocabulario de alimentos, guardando el texto original. Se lee
/// también el TOTAL (para comprobar la suma), la fecha de compra y la
/// moneda.
///
/// Args:
///   texto: texto leído del ticket, una línea por renglón.
///   catalogo: ingredientes base.
///   aprendido: correcciones por [claveTicket].
///   hoy: día de hoy, para descartar fechas futuras.
///
/// Returns:
///   El ticket leído.
TicketLeido analizarTicket(
  String texto,
  Iterable<IngredienteBase> catalogo, {
  Map<String, Aprendido> aprendido = const {},
  Dia? hoy,
}) {
  final idioma = detectarIdioma(texto).idioma;
  final moneda = _monedaDe(texto);
  final lineas = <LineaTicket>[];
  final dudosas = <LineaTicket>[];
  final datos = <String>[];
  double? total;
  String? tienda;
  for (final bruta in texto.split('\n')) {
    final linea = bruta.trim();
    if (linea.isEmpty) continue;
    final minus = linea.toLowerCase();
    final precio = _precioFinal.firstMatch(minus);
    var importe = precio == null ? null : _importe(precio.group(2)!);
    if (importe != null && precio!.group(1) == '-') importe = -importe;
    var nombre = precio == null
        ? linea
        : linea.substring(0, precio.start).trim();
    // Renglón de peso: su importe es el del producto de encima.
    if (_renglonPeso.hasMatch(linea)) {
      final i = lineas.length - 1;
      if (i >= 0 && importe != null) {
        lineas[i] = _conImporte(lineas[i], importe);
      } else if (i < 0) {
        datos.add(linea);
      }
      continue;
    }
    if (!RegExp('[a-zA-ZñÑáéíóúÀ-ÿ]{2,}').hasMatch(nombre)) {
      // Precio suelto: para el último producto sin precio.
      final i = lineas.lastIndexWhere((l) => l.importe == null);
      if (importe != null && i >= 0) {
        lineas[i] = _conImporte(lineas[i], importe);
      } else {
        datos.add(linea);
      }
      continue;
    }
    // Descuento: se resta del producto de encima.
    if (_esDescuento.hasMatch(nombre) && importe != null && lineas.isNotEmpty) {
      final anterior = lineas.last;
      final rebaja = -importe.abs();
      lineas[lineas.length - 1] = _conImporte(
        anterior,
        ((anterior.importe ?? 0) + rebaja) < 0
            ? anterior.importe
            : (anterior.importe ?? 0) + rebaja,
      );
      continue;
    }
    if (_esTotal.hasMatch(nombre) && importe != null) {
      total ??= importe;
      datos.add(linea);
      continue;
    }
    final previo = aprendido[claveTicket(nombre)];
    final traducida = traducirLinea(nombre, idioma);
    final enEspanol = traducida.texto;
    if (previo == null &&
        (_noEsProductoTicket.hasMatch(linea) ||
            clasificarProducto(nombre).$1 == DestinoLinea.ninguno)) {
      // Antes del primer producto, el primer renglón con letras es la
      // tienda.
      if (lineas.isEmpty && tienda == null && !RegExp(r'\d').hasMatch(linea)) {
        tienda = linea;
      }
      datos.add(linea);
      continue;
    }
    if (lineas.isEmpty &&
        tienda == null &&
        importe == null &&
        !RegExp(r'\d').hasMatch(linea) &&
        reconocerIngrediente(enEspanol, catalogo) == null) {
      // Cabecera sin precio antes de cualquier producto: la tienda.
      tienda = linea;
      datos.add(linea);
      continue;
    }
    var unidades = 1;
    var nombreEs = enEspanol;
    if (_unidadesDelante.firstMatch(nombreEs) case final m?) {
      unidades = int.parse(m.group(1)!);
      nombreEs = nombreEs.substring(m.end).trim();
    }
    if (_unidadesDelante.firstMatch(nombre) case final m?) {
      nombre = nombre.substring(m.end).trim();
    }
    final baseId = reconocerIngrediente(nombreEs, catalogo);
    final (destino, categoria) = previo == null
        ? clasificarProducto(nombreEs, baseId: baseId)
        : (previo.destino, previo.categoria);
    // Lo que la casa ya dijo que no es un producto, no se vuelve a enseñar.
    if (destino == DestinoLinea.ninguno) continue;
    final producto = LineaTicket(
      texto: nombreEs,
      importe: importe,
      destino: destino,
      categoria: categoria,
      baseId: destino == DestinoLinea.gasto ? baseId : null,
      unidades: unidades < 1 ? 1 : unidades,
      original: nombreEs == nombre ? null : nombre,
    );
    // Sin nada reconocible en un ticket extranjero: a revisar, nunca
    // inventado ni perdido.
    if (idioma != Idioma.es &&
        baseId == null &&
        previo == null &&
        traducida.sinTraducir > 0 &&
        !traducida.traducida) {
      dudosas.add(_aRevisar(producto));
      continue;
    }
    lineas.add(producto);
  }
  return TicketLeido(
    lineas: [...lineas, ...dudosas],
    datos: datos,
    idioma: idioma,
    moneda: moneda,
    total: total,
    fecha: _fechaDe(texto, hoy, mesPrimero: moneda == 'USD'),
    tienda: tienda,
  );
}

LineaTicket _conImporte(LineaTicket l, double? importe) => LineaTicket(
  texto: l.texto,
  importe: importe,
  destino: l.destino,
  categoria: l.categoria,
  baseId: l.baseId,
  unidades: l.unidades,
  revisar: l.revisar,
  original: l.original,
);

LineaTicket _aRevisar(LineaTicket l) => LineaTicket(
  texto: l.texto,
  importe: l.importe,
  destino: DestinoLinea.ninguno,
  categoria: l.categoria,
  unidades: l.unidades,
  revisar: true,
  original: l.original,
);

/// Tipo de movimiento de gasto.
enum TipoGasto {
  /// Compra (entrada).
  compra,

  /// Se estropeó y se tiró (merma), valorada al último precio.
  merma,
}

/// Un apunte de gasto.
@immutable
class Gasto {
  /// Crea el apunte.
  ///
  /// Args:
  ///   id: identificador (0 si es nuevo).
  ///   dia: día de la compra o de la merma.
  ///   texto: producto.
  ///   categoria: partida.
  ///   importe: euros, cero o más.
  ///   tipo: compra o merma.
  ///   baseId: ingrediente, si se reconoció.
  ///
  /// Throws:
  ///   ErrorDominio: si el importe es negativo o el texto está vacío.
  Gasto({
    required this.id,
    required this.dia,
    required String texto,
    required this.categoria,
    required this.importe,
    this.tipo = TipoGasto.compra,
    this.baseId,
  }) : texto = textoObligatorio(texto, 'El producto') {
    exigir(importe >= 0, 'El importe no puede ser negativo.');
  }

  /// Identificador.
  final int id;

  /// Día.
  final Dia dia;

  /// Producto.
  final String texto;

  /// Partida.
  final CategoriaGasto categoria;

  /// Euros.
  final double importe;

  /// Compra o merma.
  final TipoGasto tipo;

  /// Ingrediente.
  final int? baseId;
}

/// Gastos de las líneas confirmadas de un ticket.
///
/// Args:
///   lineas: líneas revisadas por la persona.
///   dia: día de la compra.
///
/// Returns:
///   Un gasto por línea que cuenta y tiene precio.
List<Gasto> gastosDeTicket(Iterable<LineaTicket> lineas, Dia dia) => [
  for (final l in lineas)
    if (l.destino == DestinoLinea.gasto && l.importe != null && l.importe! > 0)
      Gasto(
        id: 0,
        dia: dia,
        texto: l.texto,
        categoria: l.categoria,
        importe: l.importe!,
        baseId: l.baseId,
      ),
];

/// Último precio pagado por cada ingrediente.
///
/// Args:
///   gastos: gastos, en cualquier orden.
///
/// Returns:
///   Euros por ingrediente base.
Map<int, double> ultimosPrecios(Iterable<Gasto> gastos) {
  final ordenados = [
    for (final g in gastos)
      if (g.tipo == TipoGasto.compra && g.baseId != null) g,
  ]..sort((a, b) => a.dia.compareTo(b.dia));
  return {for (final g in ordenados) g.baseId!: g.importe};
}

/// Merma de un ingrediente que se estropeó, valorada a su último precio.
///
/// Args:
///   base: ingrediente.
///   precios: últimos precios.
///   dia: día en que se tiró.
///
/// Returns:
///   El gasto de merma, o null si nunca se compró con ticket.
Gasto? mermaDe(IngredienteBase base, Map<int, double> precios, Dia dia) {
  final precio = precios[base.id];
  if (precio == null) return null;
  final (_, categoria) = clasificarProducto(base.nombre, baseId: base.id);
  return Gasto(
    id: 0,
    dia: dia,
    texto: base.nombre,
    categoria: categoria,
    importe: precio,
    tipo: TipoGasto.merma,
    baseId: base.id,
  );
}

/// Gasto de un mes.
@immutable
class ResumenGasto {
  /// Crea el resumen.
  const ResumenGasto({
    required this.porCategoria,
    required this.total,
    required this.totalAnterior,
    required this.mermas,
  });

  /// Compras por partida, de mayor a menor.
  final Map<CategoriaGasto, double> porCategoria;

  /// Total de compras del mes.
  final double total;

  /// Total de compras del mes anterior.
  final double totalAnterior;

  /// Euros de lo que se estropeó.
  final double mermas;

  /// Variación respecto al mes anterior, en tanto por uno; null si el mes
  /// anterior no hubo gasto apuntado.
  double? get variacion =>
      totalAnterior == 0 ? null : (total - totalAnterior) / totalAnterior;
}

/// Resume el gasto de un mes.
///
/// Args:
///   gastos: todos los gastos.
///   anio: año.
///   mes: mes (1-12).
///
/// Returns:
///   El resumen del mes con la comparación con el anterior.
ResumenGasto resumirGasto(Iterable<Gasto> gastos, int anio, int mes) {
  final anterior = mes == 1 ? (anio - 1, 12) : (anio, mes - 1);
  final porCategoria = <CategoriaGasto, double>{};
  var total = 0.0;
  var totalAnterior = 0.0;
  var mermas = 0.0;
  for (final g in gastos) {
    final esteMes = g.dia.anio == anio && g.dia.mes == mes;
    final mesAnterior = (g.dia.anio, g.dia.mes) == anterior;
    if (g.tipo == TipoGasto.merma) {
      if (esteMes) mermas += g.importe;
      continue;
    }
    if (esteMes) {
      total += g.importe;
      porCategoria[g.categoria] = (porCategoria[g.categoria] ?? 0) + g.importe;
    } else if (mesAnterior) {
      totalAnterior += g.importe;
    }
  }
  final ordenado = porCategoria.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return ResumenGasto(
    porCategoria: Map.fromEntries(ordenado),
    total: total,
    totalAnterior: totalAnterior,
    mermas: mermas,
  );
}

/// Por qué está algo en la lista de la compra.
enum OrigenLista {
  /// Lo apuntó la persona.
  manual,

  /// Es básico de la casa y probablemente se acabó.
  basico,

  /// Falta para una receta que se quiere cocinar.
  receta,
}

/// Un artículo de la lista de la compra.
@immutable
class ArticuloLista {
  /// Crea el artículo.
  ///
  /// Args:
  ///   id: identificador (0 si es nuevo).
  ///   texto: lo que hay que comprar.
  ///   seccion: sección del súper.
  ///   origen: por qué está en la lista.
  ///   comprado: ya está en el carro.
  ///   baseId: ingrediente, si se reconoce.
  ///
  /// Throws:
  ///   ErrorDominio: si el texto está vacío.
  ArticuloLista({
    required this.id,
    required String texto,
    required this.seccion,
    this.origen = OrigenLista.manual,
    this.comprado = false,
    this.baseId,
  }) : texto = textoObligatorio(texto, 'El artículo');

  /// Identificador.
  final int id;

  /// Lo que hay que comprar.
  final String texto;

  /// Sección del súper.
  final CategoriaGasto seccion;

  /// Por qué está.
  final OrigenLista origen;

  /// En el carro.
  final bool comprado;

  /// Ingrediente.
  final int? baseId;

  /// Copia marcada o desmarcada.
  ///
  /// Args:
  ///   comprado: nuevo estado.
  ///
  /// Returns:
  ///   El artículo cambiado.
  ArticuloLista marcar({required bool comprado}) => ArticuloLista(
    id: id,
    texto: texto,
    seccion: seccion,
    origen: origen,
    comprado: comprado,
    baseId: baseId,
  );
}

/// Crea un artículo de la lista a partir de lo que se escribe.
///
/// Args:
///   texto: «tomates», «leche».
///   catalogo: ingredientes base.
///   origen: por qué se añade.
///   aprendidas: secciones que la casa eligió antes, por [claveTicket].
///
/// Returns:
///   El artículo con su sección y su ingrediente.
ArticuloLista articuloDeTexto(
  String texto,
  Iterable<IngredienteBase> catalogo, {
  OrigenLista origen = OrigenLista.manual,
  Map<String, CategoriaGasto> aprendidas = const {},
}) {
  final baseId = reconocerIngrediente(texto, catalogo);
  final palabras = texto.trim().split(RegExp(r'\s+')).length;
  // La sección se pone sola solo si la casa ya la eligió o si el texto es
  // corto y contiene un producto conocido; si no, va a «Sin sección».
  final seccion =
      aprendidas[claveTicket(texto)] ??
      (palabras > 3
          ? CategoriaGasto.otros
          : clasificarProducto(texto, baseId: baseId).$2);
  return ArticuloLista(
    id: 0,
    texto: texto.trim(),
    seccion: seccion,
    origen: origen,
    baseId: baseId,
  );
}

/// Añade artículos a la lista sin repetir lo que ya está por comprar.
///
/// Args:
///   lista: lista actual.
///   nuevos: artículos a añadir.
///
/// Returns:
///   Solo los nuevos que no estaban ya (por ingrediente o por texto).
List<ArticuloLista> sinRepetir(
  Iterable<ArticuloLista> lista,
  Iterable<ArticuloLista> nuevos,
) {
  final ids = {
    for (final a in lista)
      if (!a.comprado && a.baseId != null) a.baseId,
  };
  final textos = {
    for (final a in lista)
      if (!a.comprado) normalizar(a.texto),
  };
  final salida = <ArticuloLista>[];
  for (final n in nuevos) {
    final clave = normalizar(n.texto);
    if ((n.baseId != null && ids.contains(n.baseId)) ||
        textos.contains(clave)) {
      continue;
    }
    if (n.baseId != null) ids.add(n.baseId);
    textos.add(clave);
    salida.add(n);
  }
  return salida;
}

/// Lista ordenada para la tienda: primero lo pendiente por secciones y al
/// final lo que ya está en el carro.
///
/// Args:
///   lista: artículos.
///
/// Returns:
///   La lista ordenada.
List<ArticuloLista> ordenarParaTienda(Iterable<ArticuloLista> lista) =>
    lista.toList()..sort((a, b) {
      if (a.comprado != b.comprado) return a.comprado ? 1 : -1;
      final s = a.seccion.index.compareTo(b.seccion.index);
      return s != 0 ? s : normalizar(a.texto).compareTo(normalizar(b.texto));
    });

/// Palabras que unen un nombre compuesto («carne de cerdo», «papel para
/// horno»): si aparecen, el trozo no se parte.
const _enlaces = {'de', 'del', 'con', 'para', 'al', 'a', 'en', 'sin', 'la'};

/// El trozo entero es un producto conocido: un ingrediente del catálogo
/// (o su plural) o, si es una sola palabra, una palabra clave del súper.
bool _productoEntero(
  List<String> palabras,
  Iterable<IngredienteBase> catalogo,
) {
  final texto = normalizar(palabras.join(' '));
  for (final b in catalogo) {
    for (final t in [b.nombre, ...b.sinonimos.map(normalizar)]) {
      if (texto == t || texto == '${t}s' || texto == '${t}es') return true;
    }
  }
  if (palabras.length > 1) return false;
  final (destino, categoria) = clasificarProducto(texto);
  return destino == DestinoLinea.drogueria ||
      (destino == DestinoLinea.gasto && categoria != CategoriaGasto.otros);
}

/// Parte una secuencia de palabras en productos conocidos y trozos sin
/// reconocer, sin perder ninguna palabra.
///
/// Prefiere los nombres más largos. Un trozo desconocido de una palabra
/// tras un producto lo completa («leche entera»); uno que empieza o acaba
/// en palabra de enlace une los productos vecinos («pechuga de pollo»).
/// Los demás trozos desconocidos quedan como artículos aparte, para que
/// nada se clasifique a ciegas.
///
/// Returns:
///   Los trozos en orden, o null si no hay ningún producto conocido.
List<String>? _partirEnProductos(
  List<String> palabras,
  Iterable<IngredienteBase> catalogo,
) {
  // Trozos: (palabras, es producto).
  final trozos = <(List<String>, bool)>[];
  var i = 0;
  while (i < palabras.length) {
    final maximo = palabras.length - i < 3 ? palabras.length - i : 3;
    var n = maximo;
    while (n >= 1 && !_productoEntero(palabras.sublist(i, i + n), catalogo)) {
      n--;
    }
    if (n == 0) {
      if (trozos.isNotEmpty && !trozos.last.$2) {
        trozos.last.$1.add(palabras[i]);
      } else {
        trozos.add(([palabras[i]], false));
      }
      i++;
    } else {
      trozos.add(([...palabras.sublist(i, i + n)], true));
      i += n;
    }
  }
  if (!trozos.any((t) => t.$2)) return null;
  bool enlace(String p) => _enlaces.contains(normalizar(p));
  final salida = <List<String>>[];
  var unirSiguiente = false;
  var anteriorProducto = false;
  for (final (trozo, producto) in trozos) {
    if (unirSiguiente && salida.isNotEmpty) {
      salida.last.addAll(trozo);
      unirSiguiente = !producto && enlace(trozo.last);
      anteriorProducto = producto;
      continue;
    }
    if (!producto &&
        anteriorProducto &&
        (trozo.length == 1 || enlace(trozo.first))) {
      salida.last.addAll(trozo);
      unirSiguiente = enlace(trozo.last);
      anteriorProducto = false;
      continue;
    }
    salida.add([...trozo]);
    unirSiguiente = !producto && enlace(trozo.last);
    anteriorProducto = producto;
  }
  return [for (final t in salida) t.join(' ')];
}

/// Separa lo dictado o escrito para la lista de la compra en artículos.
///
/// Corta por comas, saltos de línea, punto y coma e «y». Un trozo sin
/// comas como «carne servilletas turbo» se parte en los productos que se
/// reconocen y deja lo que no como artículo aparte («turbo»), para no
/// clasificarlo a ciegas. Si lleva cifras («2 kg patatas») o no hay ningún
/// producto conocido, se deja entero.
///
/// Args:
///   texto: lo escrito o dictado.
///   catalogo: ingredientes base.
///
/// Returns:
///   Los artículos, en el orden en que se dijeron.
List<String> separarArticulos(
  String texto,
  Iterable<IngredienteBase> catalogo,
) {
  final salida = <String>[];
  for (final trozo in texto.split(RegExp(r'[,;\n]|\s+[ye]\s+'))) {
    final t = trozo.trim();
    if (t.isEmpty) continue;
    final palabras = t.split(RegExp(r'\s+'));
    final conCifras = palabras.any((p) => RegExp(r'\d').hasMatch(p));
    final partes = palabras.length < 2 || conCifras
        ? null
        : _partirEnProductos(palabras, catalogo);
    if (partes == null || partes.length < 2) {
      salida.add(t);
    } else {
      salida.addAll(partes);
    }
  }
  return salida;
}
