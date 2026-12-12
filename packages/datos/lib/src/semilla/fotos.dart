// Fotos del recetario inicial.
//
// Las fotos viven en la app como assets (`app/assets/recetas/<clave>.jpg`) y
// sus créditos en `app/assets/recetas/creditos.json`. Este conjunto dice qué
// recetas tienen foto; lo genera `tool/fotos_catalogo.py` junto con las
// imágenes, para que nunca apunte a un fichero que no existe.

import 'package:nucleo/nucleo.dart';

/// Claves de las recetas de serie que tienen foto.
const clavesConFoto = <String>{
  'ajoblanco',
  'albondigas-en-salsa',
  'alcachofas-con-jamon',
  'alubias-blancas-con-verduras',
  'arroz-a-la-cubana',
  'arroz-al-horno',
  'arroz-caldoso-de-marisco',
  'arroz-con-pollo',
  'arroz-con-verduras-y-huevo',
  'arroz-meloso-de-setas',
  'arroz-negro',
  'arroz-tres-delicias',
  'bacalao-a-la-vizcaina',
  'berenjenas-rellenas',
  'boniato-asado-con-verduras',
  'boquerones-en-vinagre',
  'brocoli-gratinado',
  'caballa-al-horno-con-patatas',
  'calabacines-rellenos',
  'calamares-en-su-tinta',
  'caldo-de-pollo-con-fideos',
  'carrillada-en-salsa',
  'champinones-al-ajillo',
  'cocido-madrileno',
  'coliflor-gratinada',
  'conejo-al-ajillo',
  'cordero-asado',
  'crema-de-calabacin',
  'crema-de-calabaza',
  'crema-de-puerros',
  'crema-de-zanahoria-y-jengibre',
  'croquetas-de-bacalao',
  'cuscus-con-verduras',
  'empanada-de-atun',
  'empanadillas-de-atun',
  'ensalada-de-arroz',
  'ensalada-de-garbanzos',
  'ensalada-de-lentejas',
  'ensalada-de-pasta',
  'ensalada-de-patata',
  'ensalada-mixta',
  'escalivada',
  'espaguetis-a-la-bolonesa',
  'espaguetis-carbonara',
  'espaguetis-con-almejas',
  'espinacas-a-la-catalana',
  'estofado-de-ternera-con-guisantes',
  'fabada-asturiana',
  'fajitas-de-pollo',
  'falafel-con-salsa-de-yogur',
  'fideua',
  'filetes-de-pollo-empanados',
  'garbanzos-con-espinacas',
  'garbanzos-con-langostinos',
  'gazpacho-andaluz',
  'hamburguesas-caseras-con-ensalada',
  'huevos-rellenos',
  'huevos-rotos-con-jamon',
  'hummus-con-crudites',
  'judias-pintas-con-arroz',
  'judias-verdes-con-patata',
  'lasana-de-carne',
  'lentejas-con-chorizo',
  'lentejas-estofadas',
  'lomo-a-la-plancha-con-pimientos',
  'macarrones-con-chorizo',
  'macarrones-con-tomate',
  'macarrones-gratinados-con-atun',
  'mejillones-al-vapor',
  'menestra-de-verduras',
  'merluza-a-la-gallega',
  'merluza-en-salsa-verde',
  'paella-de-verduras',
  'pasta-al-pesto',
  'pasta-con-verduras',
  'pavo-al-curry-con-arroz',
  'pechugas-de-pollo-rellenas',
  'pimientos-rellenos-de-carne',
  'pisto-con-huevo',
  'pizza-casera-de-verduras',
  'pollo-al-ajillo',
  'pollo-al-horno-con-patatas',
  'pollo-al-limon',
  'pollo-en-pepitoria',
  'potaje-de-garbanzos-con-calabaza',
  'potaje-de-vigilia',
  'pulpo-a-la-gallega',
  'quiche-de-verduras',
  'revuelto-de-setas-y-gambas',
  'risotto-de-champinones',
  'salmon-a-la-plancha-con-ensalada',
  'salmon-al-horno-con-verduras',
  'salmorejo',
  'sardinas-a-la-plancha-con-ensalada',
  'solomillo-de-cerdo-a-la-mostaza',
  'sopa-castellana',
  'sopa-de-fideos-con-pollo',
  'sopa-de-pescado',
  'tallarines-con-gambas-y-ajo',
  'ternera-guisada-con-patatas',
  'tofu-salteado-con-brocoli',
  'tortilla-de-atun-y-tomate',
  'tortilla-de-calabacin',
  'tortilla-de-espinacas',
  'tortilla-de-patatas',
  'tosta-de-aguacate-y-huevo',
  'trucha-a-la-navarra',
  'vichyssoise',
  'wok-de-verduras-y-tofu',
};

/// Clave de una receta para su foto: título sin tildes, en minúsculas y con
/// guiones («Lentejas estofadas» → `lentejas-estofadas`).
///
/// Args:
///   titulo: título de la receta.
///
/// Returns:
///   La clave.
String claveFoto(String titulo) =>
    normalizar(titulo)
        .replaceAll('ñ', 'n')
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');

/// Referencia a la foto de una receta de serie, o null si no tiene.
///
/// Args:
///   titulo: título de la receta.
///
/// Returns:
///   `asset:assets/recetas/<clave>.jpg` o null.
String? fotoSemilla(String titulo) {
  final clave = claveFoto(titulo);
  return clavesConFoto.contains(clave)
      ? 'asset:assets/recetas/$clave.jpg'
      : null;
}
