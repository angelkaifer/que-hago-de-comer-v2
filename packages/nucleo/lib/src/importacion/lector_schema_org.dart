import 'dart:convert';

import '../dominio/grupo_plato.dart';
import '../dominio/ingrediente.dart';
import '../dominio/receta.dart';

/// Lee la primera receta schema.org (JSON-LD) de una página web.
///
/// Admite el objeto suelto, listas y `@graph`; instrucciones como texto,
/// `HowToStep` o `HowToSection`; y tiempos ISO 8601 (`PT1H20M`).
///
/// Args:
///   html: código de la página.
///   url: dirección de origen, que se guarda en la receta.
///
/// Returns:
///   Un borrador con id 0, origen importada y alérgenos sin revisar, o null si
///   la página no declara ninguna receta.
Receta? leerRecetaSchemaOrg(String html, Uri url) {
  final bloques = RegExp(
    r'''<script[^>]*type=["']application/ld\+json["'][^>]*>([\s\S]*?)</script>''',
    caseSensitive: false,
  ).allMatches(html);
  for (final bloque in bloques) {
    final Object? datos;
    try {
      datos = jsonDecode(bloque.group(1)!.trim());
    } on FormatException {
      continue;
    }
    final receta = _buscarReceta(datos);
    if (receta != null) return _convertir(receta, url);
  }
  return null;
}

/// Devuelve la foto que declara la receta schema.org de una página.
///
/// Acepta `image` como texto, lista o objeto `ImageObject`; si no hay,
/// usa la imagen de la página para redes sociales (`og:image`).
///
/// Args:
///   html: código de la página.
///
/// Returns:
///   La URL de la foto, o null.
String? fotoDePagina(String html) {
  final bloques = RegExp(
    r'''<script[^>]*type=["']application/ld\+json["'][^>]*>([\s\S]*?)</script>''',
    caseSensitive: false,
  ).allMatches(html);
  for (final bloque in bloques) {
    try {
      final receta = _buscarReceta(jsonDecode(bloque.group(1)!.trim()));
      final foto = _url(receta?['image']);
      if (foto != null) return foto;
    } on FormatException {
      continue;
    }
  }
  final og = RegExp(
    r'''<meta[^>]+property=["']og:image["'][^>]+content=["']([^"']+)["']''',
    caseSensitive: false,
  ).firstMatch(html);
  return og?.group(1);
}

String? _url(Object? valor) => switch (valor) {
  final String s when s.startsWith('http') => s,
  final List<Object?> l when l.isNotEmpty => _url(l.first),
  final Map<String, Object?> m => _url(m['url'] ?? m['contentUrl']),
  _ => null,
};

Map<String, Object?>? _buscarReceta(Object? nodo) {
  if (nodo is List) {
    for (final n in nodo) {
      final r = _buscarReceta(n);
      if (r != null) return r;
    }
  } else if (nodo is Map<String, Object?>) {
    final tipo = nodo['@type'];
    final tipos = tipo is List ? tipo : [tipo];
    if (tipos.contains('Recipe')) return nodo;
    return _buscarReceta(nodo['@graph']);
  }
  return null;
}

Receta? _convertir(Map<String, Object?> r, Uri url) {
  final titulo = _texto(r['name']);
  if (titulo.isEmpty) return null;
  final ingredientes = [
    for (final i in _lista(r['recipeIngredient'] ?? r['ingredients']))
      if (_texto(i).isNotEmpty) LineaIngrediente(texto: _texto(i)),
  ];
  final total = minutosIso8601(_texto(r['totalTime']));
  final suma =
      (minutosIso8601(_texto(r['prepTime'])) ?? 0) +
      (minutosIso8601(_texto(r['cookTime'])) ?? 0);
  return Receta(
    id: 0,
    titulo: titulo,
    grupo: adivinarGrupo('$titulo ${_texto(r['recipeCategory'])}'),
    minutos: total ?? (suma > 0 ? suma : 30),
    raciones: _raciones(r['recipeYield']),
    origen: OrigenReceta.importada,
    urlOrigen: url.toString(),
    alergenosRevisados: false,
    ingredientes: ingredientes,
    pasos: _pasos(r['recipeInstructions']),
  ).conFacetasDeducidas();
}

List<Object?> _lista(Object? valor) => switch (valor) {
  null => const [],
  final List<Object?> l => l,
  _ => [valor],
};

String _texto(Object? valor) {
  final crudo = switch (valor) {
    final String s => s,
    final num n => '$n',
    final List<Object?> l when l.isNotEmpty => _texto(l.first),
    final Map<String, Object?> m => _texto(m['text'] ?? m['name']),
    _ => '',
  };
  return _limpiar(crudo);
}

String _limpiar(String texto) => texto
    .replaceAll(RegExp('<[^>]+>'), ' ')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&amp;', '&')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

List<String> _pasos(Object? instrucciones) {
  if (instrucciones is String) {
    return instrucciones
        .split(RegExp(r'<br\s*/?>|</p>|</li>|\n'))
        .map(_limpiar)
        .where((p) => p.isNotEmpty)
        .toList();
  }
  return [
    for (final paso in _lista(instrucciones))
      if (paso is Map<String, Object?> && paso['itemListElement'] != null)
        ..._pasos(paso['itemListElement'])
      else if (_texto(paso).isNotEmpty)
        _texto(paso),
  ];
}

int _raciones(Object? valor) {
  final numero = RegExp(r'\d+').firstMatch(_texto(valor))?.group(0);
  final n = int.tryParse(numero ?? '') ?? 4;
  return n > 0 ? n : 4;
}

/// Convierte una duración ISO 8601 a minutos.
///
/// Args:
///   duracion: texto como `PT45M`, `PT1H30M` o `P0DT2H`.
///
/// Returns:
///   Los minutos redondeados hacia arriba, o null si no es válida o es cero.
int? minutosIso8601(String duracion) {
  final m = RegExp(
    r'^P(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?$',
    caseSensitive: false,
  ).firstMatch(duracion.trim());
  if (m == null) return null;
  int parte(int i) => int.tryParse(m.group(i) ?? '') ?? 0;
  final minutos =
      parte(1) * 1440 + parte(2) * 60 + parte(3) + (parte(4) + 59) ~/ 60;
  return minutos > 0 ? minutos : null;
}

const _pistasGrupo = <GrupoPlato, List<String>>{
  GrupoPlato.legumbre: [
    'lenteja',
    'garbanzo',
    'alubia',
    'judion',
    'fabada',
    'cocido',
    'hummus',
  ],
  GrupoPlato.arroz: ['arroz', 'paella', 'risotto'],
  GrupoPlato.pasta: [
    'pasta',
    'macarron',
    'espagueti',
    'spaghetti',
    'lasaña',
    'fideo',
    'fideua',
    'tallarin',
    'canelon',
    'raviol',
    'noqui',
  ],
  GrupoPlato.sopa: ['sopa', 'crema', 'pure', 'caldo', 'gazpacho', 'salmorejo'],
  GrupoPlato.pescado: [
    'merluza',
    'bacalao',
    'salmon',
    'atun',
    'sardina',
    'dorada',
    'lubina',
    'pescado',
    'gamba',
    'calamar',
    'mejillon',
    'pulpo',
    'boqueron',
  ],
  GrupoPlato.carne: [
    'pollo',
    'ternera',
    'cerdo',
    'lomo',
    'albondiga',
    'filete',
    'cordero',
    'carne',
    'hamburguesa',
    'pavo',
    'costilla',
    'solomillo',
    'chuleta',
  ],
  GrupoPlato.huevo: ['tortilla', 'huevo', 'revuelto'],
  GrupoPlato.verdura: [
    'verdura',
    'ensalada',
    'pisto',
    'menestra',
    'berenjena',
    'calabacin',
    'espinaca',
    'acelga',
    'brocoli',
    'coliflor',
    'judias verdes',
  ],
};

/// Adivina el tipo de plato por palabras del título o la categoría.
///
/// Args:
///   texto: título y, si la hay, categoría.
///
/// Returns:
///   El grupo de la primera pista que aparezca, por orden de prioridad, u
///   [GrupoPlato.otro].
GrupoPlato adivinarGrupo(String texto) {
  final t = normalizar(texto);
  for (final MapEntry(key: grupo, value: pistas) in _pistasGrupo.entries) {
    if (pistas.any(t.contains)) return grupo;
  }
  return GrupoPlato.otro;
}
