import '../dominio/alergeno.dart';
import '../dominio/dieta.dart';
import '../dominio/ingrediente.dart';
import '../dominio/receta.dart';

/// Palabras que delatan cada alérgeno en una línea de ingrediente.
///
/// Es una sugerencia: la receta se guarda con los alérgenos sin revisar
/// hasta que alguien los confirma.
const _pistasAlergeno = <Alergeno, List<String>>{
  Alergeno.gluten: [
    'harina',
    'pan',
    'pan rallado',
    'pasta',
    'macarron',
    'espagueti',
    'spaghetti',
    'fideo',
    'cuscus',
    'couscous',
    'cebada',
    'centeno',
    'trigo',
    'galleta',
    'bizcocho',
    'masa quebrada',
    'hojaldre',
    'cerveza',
    'seitan',
    'lasaña',
    'placa de lasaña',
    'canelon',
    'tallarin',
    'picatoste',
    'tostada',
    'semola',
    'bulgur',
    'espelta',
    'avena',
    'obleas',
    'empanadilla',
    'pan de molde',
    'tortilla de trigo',
    'tortitas de trigo',
    'panecillo',
    'masa de pizza',
    'masa de empanada',
    'noqui',
    'ravioli',
    'tortellini',
    'croissant',
    'brioche',
    'muffin',
    'churro',
    'magdalena',
    'rosquilla',
    'noodle',
    'ramen',
    'udon',
    'levadura de cerveza',
  ],
  Alergeno.huevo: ['huevo', 'yema', 'clara', 'mayonesa', 'alioli', 'merengue'],
  Alergeno.lacteos: [
    'leche',
    'queso',
    'nata',
    'mantequilla',
    'yogur',
    'requeson',
    'bechamel',
    'mascarpone',
    'mozzarella',
    'parmesano',
    'ghee',
    'kefir',
    'cuajada',
    'quesito',
    'crema fresca',
    'burrata',
    'feta',
    'halloumi',
    'emmental',
    'cheddar',
    'gorgonzola',
    'roquefort',
    'ricotta',
    'skyr',
    'labneh',
    'paneer',
    'dulce de leche',
  ],
  Alergeno.pescado: [
    'merluza',
    'bacalao',
    'salmon',
    'atun',
    'sardina',
    'dorada',
    'lubina',
    'boqueron',
    'anchoa',
    'rape',
    'caballa',
    'bonito',
    'emperador',
    'pescado',
    'trucha',
    'rodaballo',
    'lenguado',
    'pescadilla',
    'mero',
    'corvina',
    'surimi',
    'salsa de pescado',
  ],
  Alergeno.crustaceos: [
    'gamba',
    'langostino',
    'cigala',
    'cangrejo',
    'bogavante',
    'langosta',
    'carabinero',
    'necora',
    'camaron',
    'quisquilla',
  ],
  Alergeno.moluscos: [
    'mejillon',
    'almeja',
    'calamar',
    'sepia',
    'pulpo',
    'chipiron',
    'berberecho',
    'navaja',
    'vieira',
    'ostra',
    'caracol',
    'choco',
  ],
  Alergeno.frutosCascara: [
    'almendra',
    'nuez',
    'nueces',
    'avellana',
    'anacardo',
    'pistacho',
    'piñon',
    'macadamia',
    'pecana',
    'praline',
  ],
  Alergeno.cacahuete: ['cacahuete', 'mani', 'crema de cacahuete'],
  Alergeno.soja: ['soja', 'tofu', 'tempeh', 'edamame', 'miso', 'tamari'],
  Alergeno.apio: ['apio', 'apionabo'],
  Alergeno.mostaza: ['mostaza', 'dijon'],
  // El hummus lleva tahini según su receta habitual: se sugiere
  // sésamo y quien revisa los alérgenos lo confirma o lo quita.
  Alergeno.sesamo: [
    'sesamo',
    'tahini',
    'tahin',
    'ajonjoli',
    'gomasio',
    'hummus',
  ],
  Alergeno.sulfitos: [
    'vino',
    'vinagre',
    'pasas',
    'orejones',
    'brandy',
    'cava',
    'sidra',
    'vermut',
    'jerez',
  ],
  Alergeno.altramuces: ['altramuz', 'altramuces'],
};

/// Excepciones: «harina de maíz» no lleva gluten; «leche de coco» no es
/// láctea; «pan» no se busca dentro de «panceta» porque se compara por
/// palabras.
const _excepciones = <Alergeno, List<String>>{
  Alergeno.gluten: [
    'harina de maiz',
    'harina de arroz',
    'harina de garbanzo',
    'harina de almendra',
    'sin gluten',
    'pan sin gluten',
    'pasta sin gluten',
    'harina fina de maiz',
    'fideos de arroz',
    'pasta de arroz',
    'noodles de arroz',
    'pan de maiz',
  ],
  Alergeno.lacteos: [
    'leche de coco',
    'leche de almendra',
    'leche de soja',
    'leche de avena',
    'leche de arroz',
    'sin lactosa',
    'nata vegetal',
    'nata de soja',
    'queso vegano',
    'mantequilla vegana',
  ],
  Alergeno.cacahuete: ['manitas'],
  // La nuez moscada es una especia, no un fruto de cáscara.
  Alergeno.frutosCascara: ['nuez moscada'],
};

const _carne = [
  'pollo',
  'ternera',
  'cerdo',
  'lomo',
  'jamon',
  'chorizo',
  'bacon',
  'beicon',
  'panceta',
  'cordero',
  'pavo',
  'conejo',
  'carne',
  'salchicha',
  'morcilla',
  'costilla',
  'solomillo',
  'hamburguesa',
  'albondiga',
  'pechuga',
  'muslo',
  'contramuslo',
  'chuleta',
  'secreto',
  'presa',
  'codillo',
  'tocino',
  'lacon',
  'sobrasada',
  'fuet',
  'salchichon',
  'butifarra',
  'cabrito',
  'pato',
  'higado',
  'caldo de pollo',
  'caldo de carne',
  'gelatina',
  'manteca de cerdo',
  'magro',
  'cecina',
  'rabo',
  'carrillada',
  'manitas',
  'oreja',
  'pancetta',
  'mortadela',
  'chistorra',
  'longaniza',
  'guanciale',
  'prosciutto',
  'pepperoni',
  'salami',
];
const _cerdo = [
  'cerdo',
  'lomo',
  'jamon',
  'chorizo',
  'bacon',
  'beicon',
  'panceta',
  'salchicha',
  'morcilla',
  'secreto',
  'presa',
  'codillo',
  'tocino',
  'lacon',
  'sobrasada',
  'fuet',
  'salchichon',
  'butifarra',
  'manteca de cerdo',
  'magro',
  'carrillada',
  'manitas',
  'oreja',
  'pancetta',
  'mortadela',
  'chistorra',
  'longaniza',
  'guanciale',
  'prosciutto',
  'pepperoni',
  'salami',
];

bool _contiene(String norm, String pista) =>
    RegExp('(^|[^a-zñ])${RegExp.escape(pista)}(s|es)?(\$|[^a-zñ])')
        .hasMatch(norm);

bool _algunaEn(Iterable<String> lineas, List<String> pistas) =>
    lineas.any((l) => pistas.any((p) => _contiene(l, p)));

/// Sugiere los alérgenos de una receta a partir de sus ingredientes.
///
/// Args:
///   ingredientes: líneas de ingrediente, tal cual.
///
/// Returns:
///   Los alérgenos cuyas pistas aparecen, sin contar las excepciones
///   conocidas («harina de maíz», «leche de coco»…).
Set<Alergeno> sugerirAlergenos(Iterable<String> ingredientes) {
  final lineas = ingredientes.map(normalizar).toList();
  return {
    for (final MapEntry(key: a, value: pistas) in _pistasAlergeno.entries)
      if (lineas.any((l) {
        var resto = l;
        for (final e in _excepciones[a] ?? const <String>[]) {
          resto = resto.replaceAll(e, ' ');
        }
        return pistas.any((p) => _contiene(resto, p));
      }))
        a,
  };
}

/// Sugiere las dietas que cumple una receta.
///
/// Args:
///   ingredientes: líneas de ingrediente.
///   alergenos: alérgenos (sugeridos o revisados).
///
/// Returns:
///   Las dietas que cumple con lo que se sabe.
Set<TipoDieta> sugerirDietas(
  Iterable<String> ingredientes,
  Set<Alergeno> alergenos,
) {
  final lineas = ingredientes.map(normalizar).toList();
  final carne = _algunaEn(lineas, _carne);
  final mar = alergenos.any(
    (a) =>
        {Alergeno.pescado, Alergeno.crustaceos, Alergeno.moluscos}.contains(a),
  );
  final vegetariana = !carne && !mar;
  return {
    if (vegetariana) TipoDieta.vegetariana,
    if (vegetariana &&
        !alergenos.contains(Alergeno.huevo) &&
        !alergenos.contains(Alergeno.lacteos) &&
        !_algunaEn(lineas, const ['miel']))
      TipoDieta.vegana,
    if (!_algunaEn(lineas, _cerdo)) TipoDieta.sinCerdo,
    if (!alergenos.contains(Alergeno.gluten)) TipoDieta.sinGluten,
    if (!alergenos.contains(Alergeno.lacteos)) TipoDieta.sinLactosa,
  };
}

const _deCalor = [
  'gazpacho',
  'salmorejo',
  'ajoblanco',
  'ensalada',
  'pipirrana',
  'esqueixada',
  'sandia',
  'melon',
  'helado',
  'granizado',
  'sopa fria',
  'crema fria',
  'vichyssoise',
  'tartar',
  'ceviche',
  'poke',
];

const _deFrio = [
  'cocido',
  'fabada',
  'potaje',
  'puchero',
  'olla',
  'estofad',
  'guiso',
  'caldo',
  'sopa castellana',
  'sopa de ajo',
  'crema de calabaza',
  'castaña',
  'callos',
  'lacon',
  'caldereta',
  'marmitako',
  'garbanzos con',
  'alubias con',
  'judias con',
];

/// Temporada en la que apetece un plato, por su título y sus ingredientes.
///
/// Solo se sugiere cuando es clara (gazpacho → calor; cocido → frío); lo
/// demás es de todo el año.
///
/// Args:
///   titulo: título de la receta.
///   ingredientes: líneas de ingredientes.
///
/// Returns:
///   La temporada sugerida.
Temporada temporadaSugerida(String titulo, Iterable<String> ingredientes) {
  final t = ' ${normalizar(titulo)}';
  bool hay(String clave) => t.contains(' $clave');
  if (_deCalor.any(hay)) return Temporada.calor;
  if (_deFrio.any(hay)) return Temporada.frio;
  return Temporada.todoElAno;
}
