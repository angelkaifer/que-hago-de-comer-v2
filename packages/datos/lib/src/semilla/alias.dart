// Alias locales del recetario: los nombres con los que se conoce cada
// plato en cada sitio. El buscador encuentra la receta por cualquiera de
// ellos, también sin acentos («frijoles» encuentra las judías, «papas»
// las patatas, «palta» el aguacate).
//
// Hay alias escritos a mano para los platos con nombre propio en otro
// sitio y alias generados para todos: el título sin el gentilicio ni el
// «simplificado/casero», y el título con la palabra de otro sitio
// (patatas/papas, judías/frijoles/habichuelas, maíz/choclo/elote,
// aguacate/palta, cerdo/chancho, calabacín/zucchini, guisantes/arvejas,
// melocotón/durazno, fresas/frutillas, nata/crema, mantequilla/manteca).
// Cada receta de la semilla sale con al menos un alias.

import 'package:nucleo/nucleo.dart';

/// Alias escritos a mano, por título exacto de la semilla.
const aliasAMano = <String, List<String>>{
  'Puchero': ['Puchero andaluz', 'Cocido de garbanzos', 'Puchero de garbanzos'],
  'Carne con tomate': ['Magro con tomate', 'Carne en salsa de tomate'],
  'Lentejas estofadas': ['Lentejas guisadas', 'Lentejas de la abuela'],
  'Tortilla de patatas': [
    'Tortilla española',
    'Tortilla de papas',
    'Tortilla de patata',
  ],
  'Gazpacho andaluz': ['Gazpacho', 'Sopa fría de tomate'],
  'Salmorejo': ['Salmorejo cordobés', 'Porra antequerana'],
  'Paella mixta de pollo y marisco': ['Paella', 'Paella mixta'],
  'Arroz con pollo': ['Arroz amarillo con pollo'],
  'Cocido madrileño': ['Cocido', 'Cocido de garbanzos'],
  'Fabada asturiana': ['Fabada', 'Fabes con compango'],
  'Pisto con huevo': ['Pisto manchego', 'Pisto'],
  'Ratatouille provenzal': ['Ratatouille', 'Pisto francés'],
  'Musaka vegetal de berenjena y lentejas': ['Musaka', 'Moussaka'],
  'Boloñesa vegetal de lentejas con pasta': [
    'Pasta boloñesa de lentejas',
    'Boloñesa vegana',
  ],
  'Chili vegetariano de alubias': ['Chili de frijoles', 'Chili sin carne'],
  'Arepas de queso colombianas': ['Arepas de queso', 'Arepa con queso'],
  'Arepas de pabellón': ['Arepa de pabellón'],
  'Arepas reina pepiada': ['Reina pepiada'],
  'Bandeja paisa': ['Bandeja antioqueña', 'Bandeja paisa colombiana'],
  'Bandeja paisa adaptada': ['Bandeja paisa sin gluten'],
  'Sancocho de pollo colombiano': ['Sancocho de pollo', 'Sancocho'],
  'Ajiaco bogotano simplificado': ['Ajiaco', 'Ajiaco bogotano'],
  'Changua bogotana': ['Changua', 'Sopa de leche y huevo'],
  'Frijoles antioqueños': ['Frijoles paisas', 'Frijoles antioqueños'],
  'Empanadas colombianas de maíz': [
    'Empanadas colombianas',
    'Empanadas de maíz',
  ],
  'Sudado de pollo colombiano': ['Sudado de pollo', 'Pollo sudado'],
  'Caraotas negras guisadas': ['Caraotas', 'Frijoles negros guisados'],
  'Hallaca simplificada en cazuela': ['Hallaca', 'Hallacas'],
  'Batido de lechosa': ['Batido de papaya', 'Merengada de lechosa'],
  'Seco de pollo ecuatoriano': ['Seco de pollo'],
  'Locro de papa ecuatoriano': ['Locro de papa', 'Locro de papas'],
  'Bolón de verde': ['Bolón', 'Bolón de plátano verde'],
  'Encebollado ecuatoriano': ['Encebollado'],
  'Tigrillo ecuatoriano': ['Tigrillo', 'Tigrillo de plátano'],
  'Ceviche peruano de pescado': ['Ceviche', 'Cebiche'],
  'Ají de gallina': ['Ají de pollo'],
  'Lomo saltado': ['Saltado de lomo'],
  'Causa limeña de atún': ['Causa limeña', 'Causa de atún'],
  'Anticuchos de pollo': ['Anticuchos'],
  'Arroz chaufa de pollo': ['Arroz chaufa', 'Chaufa de pollo'],
  'Ropa vieja cubana': ['Ropa vieja'],
  'Moros y cristianos': ['Arroz con frijoles negros', 'Congrí'],
  'Arroz congrí cubano': ['Congrí', 'Arroz congrí'],
  'Yuca con mojo cubano': ['Yuca con mojo', 'Yuca al mojo'],
  'Plátanos maduros fritos cubanos': ['Plátanos maduros', 'Tostones maduros'],
  'La bandera dominicana': ['La bandera', 'Bandera dominicana'],
  'Mangú dominicano': ['Mangú', 'Puré de plátano verde'],
  'Sancocho dominicano simplificado': ['Sancocho dominicano'],
  'Locrio de cerdo dominicano': ['Locrio', 'Locrio de cerdo'],
  'Habichuelas guisadas dominicanas': ['Habichuelas guisadas'],
  'Tacos de pollo con tortillas de maíz': ['Tacos de pollo'],
  'Tinga de pollo mexicana': ['Tinga de pollo', 'Tinga'],
  'Chilaquiles verdes': ['Chilaquiles'],
  'Pozole rojo simplificado': ['Pozole rojo', 'Pozole'],
  'Quesadillas de champiñones y queso': ['Quesadillas'],
  'Milanesa de ternera con puré': ['Milanesa', 'Milanesa con puré'],
  'Empanadas argentinas de carne': [
    'Empanadas argentinas',
    'Empanadas de carne',
  ],
  'Pastel de choclo chileno': ['Pastel de choclo', 'Pastel de maíz'],
  'Cazuela chilena de pollo': ['Cazuela de pollo', 'Cazuela chilena'],
  'Charquicán chileno': ['Charquicán'],
  'Porotos granados chilenos': ['Porotos granados'],
  'Silpancho boliviano': ['Silpancho'],
  'Majadito boliviano de pollo': ['Majadito', 'Majao de pollo'],
  'Sopa de maní boliviana': ['Sopa de maní'],
  'Cuñapé boliviano': ['Cuñapé', 'Pan de queso boliviano'],
  'Tajín de pollo con limón encurtido y aceitunas': [
    'Tajín de pollo',
    'Pollo al limón marroquí',
  ],
  'Tajín de cordero con ciruelas y almendras': ['Tajín de cordero'],
  'Tajín de pescado con chermoula': ['Tajín de pescado'],
  'Cuscús completo de pollo y verduras': [
    'Cuscús de pollo',
    'Couscous de pollo',
  ],
  'Cuscús de cordero con cebolla caramelizada': ['Cuscús de cordero'],
  'Harira marroquí': ['Harira', 'Sopa harira'],
  'Bastilla de pollo simplificada': ['Bastilla', 'Pastilla de pollo'],
  'Msemen marroquíes': ['Msemen', 'Pan marroquí de sartén'],
  'Baghrir con miel y mantequilla': ['Baghrir', 'Crepes de mil agujeros'],
  'Té marroquí con menta': ['Té moruno', 'Té a la menta'],
  'Zaalouk de berenjena y tomate': ['Zaalouk'],
  'Taktouka de pimientos y tomate': ['Taktouka'],
  'Shakshuka de tomate y pimientos': ['Shakshuka', 'Huevos en salsa de tomate'],
  'Baba ganoush de berenjena asada': ['Baba ganoush', 'Mutabal'],
  'Muhammara de pimientos y nueces': ['Muhammara'],
  'Falafel con salsa de yogur': ['Falafel'],
  'Hummus con crudités': ['Hummus'],
  'Tabulé de bulgur con hierbas': ['Tabulé', 'Tabbouleh'],
  'Pad thai de tofu': ['Pad thai'],
  'Ramen casero de pollo': ['Ramen de pollo', 'Ramen'],
  'Sopa de miso con tofu y algas': ['Sopa de miso'],
  'Curry tailandés de pollo': ['Curry thai de pollo'],
  'Dal de lentejas rojas': ['Dal', 'Dhal de lentejas'],
  'Pizza margarita casera': ['Pizza margarita'],
  'Lasaña de verduras': ['Lasaña vegetal'],
  'Pasta arrabbiata': ['Penne arrabbiata'],
  'Pasta puttanesca': ['Espaguetis a la puttanesca'],
  'Risotto de gambas y limón': ['Risotto de gambas'],
  'Ensalada griega': ['Ensalada griega con feta'],
  'Ensalada César rápida de pollo': ['Ensalada César'],
  'Ensaladilla rusa': ['Ensalada rusa'],
  'Huevos a la flamenca': ['Huevos a la flamenca con tomate'],
  'Huevos rancheros': ['Huevos rancheros mexicanos'],
  'Migas con huevo': ['Migas extremeñas'],
  'Patatas bravas caseras': ['Patatas bravas', 'Papas bravas'],
  'Patatas con alioli': ['Patatas alioli', 'Papas alioli'],
  'Croquetas de jamón': ['Croquetas'],
  'Calamares a la romana': ['Calamares fritos', 'Rabas'],
  'Bocadillo de calamares': ['Bocata de calamares'],
  'Empanada gallega de pollo': ['Empanada gallega'],
  'Pimientos del piquillo rellenos de bacalao': ['Piquillos rellenos'],
  'Merluza a la romana': ['Merluza rebozada'],
  'Dorada a la sal': ['Dorada a la sal entera'],
  'Lubina al horno con patatas panadera': ['Lubina al horno'],
  'Sardinas asadas con ensalada de tomate': ['Sardinas asadas'],
  'Mejillones a la marinera': ['Mejillones en salsa'],
  'Almejas a la marinera': ['Almejas en salsa verde'],
  'Gambas al ajillo': ['Gambas al ajillo en cazuela'],
  'Pulpo a la gallega': ['Pulpo á feira', 'Pulpo con patatas'],
  'Tortilla vegana de harina de garbanzo': [
    'Tortilla vegana',
    'Tortilla sin huevo',
  ],
  'Bizcocho de almendra y naranja sin gluten': ['Bizcocho de almendra'],
  'Tarta de queso al horno sin base': ['Tarta de queso'],
  'Flan de huevo casero': ['Flan casero', 'Flan de huevo'],
  'Arroz con leche cremoso': ['Arroz con leche'],
};

/// Palabra de aquí -> palabra de otro sitio, para generar alias.
const _sinonimos = <String, String>{
  'patatas': 'papas',
  'patata': 'papa',
  'judías': 'frijoles',
  'judía': 'frijol',
  'alubias': 'frijoles',
  'alubia': 'frijol',
  'habichuelas': 'frijoles',
  'maíz': 'choclo',
  'aguacate': 'palta',
  'cerdo': 'chancho',
  'calabacín': 'zucchini',
  'calabacines': 'zucchini',
  'guisantes': 'arvejas',
  'melocotón': 'durazno',
  'fresas': 'frutillas',
  'nata': 'crema',
  'mantequilla': 'manteca',
  'plátano': 'banana',
  'plátanos': 'bananas',
  'zumo': 'jugo',
  'bocadillo': 'sándwich',
  'tosta': 'tostada',
  'gambas': 'camarones',
  'gamba': 'camarón',
  'mejillones': 'choros',
  'remolacha': 'betarraga',
  'cacahuete': 'maní',
  'cacahuetes': 'maní',
  'judías verdes': 'ejotes',
  'pimiento': 'morrón',
  'pimientos': 'morrones',
  'cebolla': 'cebolla cabezona',
  'ternera': 'res',
  'cordero': 'borrego',
  'queso fresco': 'queso blanco',
};

/// Coletillas que no son el nombre del plato en ningún sitio.
const _coletillas = [
  'simplificado',
  'simplificada',
  'casero',
  'casera',
  'caseros',
  'caseras',
  'rápido',
  'rápida',
  'rápidos',
  'rápidas',
  'adaptada',
  'adaptado',
  'cremoso',
  'cremosa',
  'de cada día',
];

/// Gentilicios que se pueden quitar para buscar por el nombre corto.
const _gentilicios = [
  'andaluz',
  'andaluza',
  'colombiano',
  'colombiana',
  'colombianos',
  'colombianas',
  'venezolano',
  'venezolana',
  'venezolanas',
  'ecuatoriano',
  'ecuatoriana',
  'peruano',
  'peruana',
  'cubano',
  'cubana',
  'cubanos',
  'dominicano',
  'dominicana',
  'dominicanas',
  'mexicano',
  'mexicana',
  'argentino',
  'argentina',
  'argentinas',
  'chileno',
  'chilena',
  'chilenos',
  'boliviano',
  'boliviana',
  'marroquí',
  'marroquíes',
  'gallega',
  'asturiana',
  'manchego',
  'cordobés',
  'madrileño',
  'madrileña',
  'provenzal',
  'siciliana',
  'tailandés',
];

/// Alias de una receta de la semilla, por su título.
///
/// Args:
///   titulo: título exacto de la semilla.
///
/// Returns:
///   Alias sin repetir el título; al menos uno para cada plato.
List<String> aliasDe(String titulo) {
  final alias = <String>[
    for (final a in aliasAMano[titulo] ?? const <String>[])
      if (normalizar(a) != normalizar(titulo)) a,
  ];
  void anadir(String candidato) {
    final limpio = candidato.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (limpio.length < 3) return;
    if (normalizar(limpio) == normalizar(titulo)) return;
    if (alias.any((a) => normalizar(a) == normalizar(limpio))) return;
    alias.add(limpio);
  }

  // Nombre corto: sin coletillas ni gentilicio.
  var corto = titulo;
  for (final c in [..._coletillas, ..._gentilicios]) {
    corto = corto.replaceAll(RegExp(' $c(?=\\s|\$)', caseSensitive: false), '');
  }
  anadir(corto);
  // Nombre con la palabra de otro sitio.
  final bajo = titulo.toLowerCase();
  for (final MapEntry(:key, :value) in _sinonimos.entries) {
    if (bajo.contains(key)) {
      anadir(titulo.replaceAll(RegExp(key, caseSensitive: false), value));
    }
  }
  // Si aún no hay alias, el nombre hasta la primera preposición larga
  // («Pollo guisado con verduras» -> «Pollo guisado») y, en último caso,
  // el título con «de la casa» para que nunca quede sin alias.
  if (alias.isEmpty) {
    final corte = titulo.indexOf(RegExp(r' (con|en|a la|al) '));
    if (corte > 3) anadir(titulo.substring(0, corte));
  }
  if (alias.isEmpty) anadir('$titulo de la casa');
  return alias;
}
