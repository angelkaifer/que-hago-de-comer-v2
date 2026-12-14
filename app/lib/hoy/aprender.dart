import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../ajustes/perfil.dart';
import '../ajustes/variedad.dart';
import '../comun/reloj.dart';
import '../comun/textos_dominio.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../l10n/app_localizations.dart';
import '../recetas/fotos.dart';
import '../recetas/nivel.dart';
import 'peticion.dart';

/// Clave de las respuestas de «Alimentar lo que la app aprende».
const claveAprenderRespuestas = 'aprender_respuestas';

/// Respuestas guardadas: id de pregunta → valor (texto, número o lista).
typedef RespuestasAprender = Map<String, Object?>;

/// Lee y guarda las respuestas, una a una: salir en cualquier punto
/// guarda lo hecho y volver otro día retoma donde iba.
class AprenderControlador extends AsyncNotifier<RespuestasAprender> {
  @override
  Future<RespuestasAprender> build() async {
    final guardado = await ref
        .read(repositorioAjustesProvider)
        .leer(claveAprenderRespuestas);
    if (guardado == null || guardado.isEmpty) return const {};
    try {
      return jsonDecode(guardado) as Map<String, Object?>;
    } on Object {
      return const {};
    }
  }

  Future<void> _guardar(RespuestasAprender respuestas) async {
    await ref
        .read(repositorioAjustesProvider)
        .escribir(claveAprenderRespuestas, jsonEncode(respuestas));
    state = AsyncData(respuestas);
  }

  /// Guarda una respuesta en el momento de tocarla.
  ///
  /// Args:
  ///   id: pregunta respondida.
  ///   valor: respuesta (texto, número o lista de textos).
  Future<void> responder(String id, Object valor) async {
    final actuales = await future;
    await _guardar({...actuales, id: valor});
  }

  /// Deshace una respuesta: manda lo que diga la usuaria.
  ///
  /// Args:
  ///   id: pregunta a borrar.
  Future<void> deshacer(String id) async {
    final actuales = await future;
    await _guardar({...actuales}..remove(id));
  }
}

/// Proveedor de las respuestas de aprendizaje.
final aprenderProvider =
    AsyncNotifierProvider<AprenderControlador, RespuestasAprender>(
      AprenderControlador.new,
    );

/// Lista de textos de una respuesta múltiple.
List<String> listaRespuesta(RespuestasAprender r, String id) => switch (r[id]) {
  final List<Object?> lista => [for (final v in lista) '$v'],
  _ => const [],
};

/// Texto de una respuesta simple.
String? textoRespuesta(RespuestasAprender r, String id) =>
    r[id] is String ? r[id]! as String : null;

/// Número de una respuesta con deslizador.
int? numeroRespuesta(RespuestasAprender r, String id) =>
    r[id] is num ? (r[id]! as num).round() : null;

/// Una opción tocable de una pregunta.
class OpcionAprender {
  /// Crea la opción.
  const OpcionAprender(this.valor, this.etiqueta, this.icono, {this.foto});

  /// Valor guardado.
  final String valor;

  /// Etiqueta en palabras de la casa.
  final String etiqueta;

  /// Icono de apoyo (nunca el único significado).
  final IconData icono;

  /// Palabra para buscar una foto de plato que la represente.
  final String? foto;
}

/// Tipo de pregunta: una acción por pantalla, sin gestos obligatorios.
enum TipoPregunta {
  /// Varias tarjetas con foto o icono, se pueden elegir varias.
  multiple,

  /// Esto o esto: dos tarjetas grandes con foto.
  estoOEsto,

  /// Una elección entre pastillas grandes.
  una,

  /// Deslizador con palabras en los extremos.
  deslizador,

  /// Enlace a lo que ya existe (alergias, comensales), sin duplicar.
  enlace,
}

/// Una pregunta del formulario conversacional.
class PreguntaAprender {
  /// Crea la pregunta.
  const PreguntaAprender({
    required this.id,
    required this.titulo,
    required this.ayuda,
    required this.tipo,
    this.opciones = const [],
    this.minimo = 0,
    this.maximo = 4,
    this.etiquetaMinimo = '',
    this.etiquetaMaximo = '',
    this.etiquetasDeslizador = const [],
    this.rutaEnlace,
    this.textoEnlace,
  });

  /// Identificador guardado.
  final String id;

  /// Pregunta en llano, en grande.
  final String titulo;

  /// Para qué sirve, en una frase.
  final String ayuda;

  /// Cómo se responde.
  final TipoPregunta tipo;

  /// Opciones tocables.
  final List<OpcionAprender> opciones;

  /// Extremos del deslizador.
  final int minimo;
  final int maximo;
  final String etiquetaMinimo;
  final String etiquetaMaximo;

  /// Palabra de cada punto del deslizador.
  final List<String> etiquetasDeslizador;

  /// Ruta de lo ya existente, para preguntas de enlace.
  final String? rutaEnlace;
  final String? textoEnlace;
}

/// Un bloque corto: unas 12 decisiones o un minuto, con final honesto.
class BloqueAprender {
  /// Crea el bloque.
  const BloqueAprender(this.titulo, this.descripcion, this.preguntas);

  /// Nombre del bloque.
  final String titulo;

  /// Qué se cuenta en él.
  final String descripcion;

  /// Sus preguntas, en orden.
  final List<PreguntaAprender> preguntas;
}

const _ingredientes = [
  OpcionAprender('pollo', 'Pollo', Icons.egg_outlined, foto: 'pollo'),
  OpcionAprender(
    'pescado',
    'Pescado',
    Icons.set_meal_outlined,
    foto: 'pescado',
  ),
  OpcionAprender('huevo', 'Huevo', Icons.egg_alt_outlined, foto: 'huevo'),
  OpcionAprender('queso', 'Queso', Icons.lunch_dining_outlined, foto: 'queso'),
  OpcionAprender('pasta', 'Pasta', Icons.ramen_dining_outlined, foto: 'pasta'),
  OpcionAprender('arroz', 'Arroz', Icons.rice_bowl_outlined, foto: 'arroz'),
  OpcionAprender(
    'legumbre',
    'Legumbre',
    Icons.soup_kitchen_outlined,
    foto: 'lentejas',
  ),
  OpcionAprender('verdura', 'Verdura', Icons.eco_outlined, foto: 'verdura'),
  OpcionAprender('patata', 'Patata', Icons.circle_outlined, foto: 'patatas'),
  OpcionAprender('setas', 'Setas', Icons.umbrella_outlined, foto: 'setas'),
];

/// Bloques en orden: primero gustos y vetos, después lo práctico y al
/// final lo sensible (presupuesto y formas de comer), sin marco
/// negativo para vegano, vegetariano o sin cerdo.
const bloquesAprender = <BloqueAprender>[
  BloqueAprender(
    'Gustos de la familia',
    'Lo que entra en casa y lo que más os gusta.',
    [
      PreguntaAprender(
        id: 'favoritos_ing',
        titulo: '¿Qué ingredientes gustan en casa?',
        ayuda: 'Toca los que gusten. Te propondremos más platos con ellos.',
        tipo: TipoPregunta.multiple,
        opciones: _ingredientes,
      ),
      PreguntaAprender(
        id: 'platos_casa',
        titulo: '¿Cuál te gusta más?',
        ayuda:
            'De estos dos, toca el que más os gusta. Si no os va '
            'ninguno, dilo con «Ninguno de los dos».',
        tipo: TipoPregunta.estoOEsto,
        opciones: [
          OpcionAprender(
            'cuchara',
            'Platos de cuchara',
            Icons.soup_kitchen_outlined,
            foto: 'lentejas',
          ),
          OpcionAprender(
            'fresco',
            'Ensaladas y platos frescos',
            Icons.eco_outlined,
            foto: 'ensalada',
          ),
        ],
      ),
      PreguntaAprender(
        id: 'texturas',
        titulo: '¿Qué texturas os gustan?',
        ayuda: 'Toca las que os apetezcan más.',
        tipo: TipoPregunta.multiple,
        opciones: [
          OpcionAprender(
            'crujiente',
            'Crujiente',
            Icons.bakery_dining_outlined,
            foto: 'croquetas',
          ),
          OpcionAprender(
            'cremoso',
            'Cremoso',
            Icons.icecream_outlined,
            foto: 'crema',
          ),
          OpcionAprender(
            'caldoso',
            'Caldoso, de cuchara',
            Icons.soup_kitchen_outlined,
            foto: 'sopa',
          ),
          OpcionAprender(
            'plancha',
            'A la plancha',
            Icons.outdoor_grill_outlined,
            foto: 'plancha',
          ),
        ],
      ),
      PreguntaAprender(
        id: 'sabores',
        titulo: '¿Qué sabores os van?',
        ayuda: 'Toca los que os gusten; no hay respuesta mala.',
        tipo: TipoPregunta.multiple,
        opciones: [
          OpcionAprender(
            'acido',
            'Ácido, con limón o vinagre',
            Icons.eco_outlined,
            foto: 'limón',
          ),
          OpcionAprender(
            'dulce',
            'Un toque dulce',
            Icons.cake_outlined,
            foto: 'miel',
          ),
          OpcionAprender(
            'salado',
            'Salado con carácter',
            Icons.waves_outlined,
            foto: 'anchoas',
          ),
          OpcionAprender(
            'umami',
            'Sabroso, de setas y queso',
            Icons.umbrella_outlined,
            foto: 'setas',
          ),
        ],
      ),
    ],
  ),
  BloqueAprender(
    'Lo que nunca entra',
    'Vetos y picante. Las alergias van aparte, por seguridad.',
    [
      PreguntaAprender(
        id: 'odiados_ing',
        titulo: '¿Qué no gusta nada en casa?',
        ayuda: 'Esto ya no te lo propondremos como plato principal.',
        tipo: TipoPregunta.multiple,
        opciones: _ingredientes,
      ),
      PreguntaAprender(
        id: 'vetos_platos',
        titulo: '¿Qué platos ni verlos?',
        ayuda: 'Los apartamos de las ideas.',
        tipo: TipoPregunta.multiple,
        opciones: [
          OpcionAprender(
            'sopas',
            'Sopas y caldos',
            Icons.soup_kitchen_outlined,
            foto: 'sopa',
          ),
          OpcionAprender(
            'ensaladas',
            'Ensaladas',
            Icons.eco_outlined,
            foto: 'ensalada',
          ),
          OpcionAprender(
            'pescado',
            'Pescado',
            Icons.set_meal_outlined,
            foto: 'pescado',
          ),
          OpcionAprender(
            'legumbre',
            'Legumbre',
            Icons.circle_outlined,
            foto: 'garbanzos',
          ),
          OpcionAprender(
            'fritos',
            'Fritos',
            Icons.fastfood_outlined,
            foto: 'frito',
          ),
          OpcionAprender(
            'casqueria',
            'Casquería',
            Icons.restaurant_outlined,
            foto: 'callos',
          ),
        ],
      ),
      PreguntaAprender(
        id: 'platos_no',
        titulo: '¿Cuál no os gusta?',
        ayuda:
            'De estos dos, toca el que menos os gusta. Si os van los '
            'dos, dilo con «Ninguno de los dos».',
        tipo: TipoPregunta.estoOEsto,
        opciones: [
          OpcionAprender(
            'sopas',
            'Sopas y caldos',
            Icons.soup_kitchen_outlined,
            foto: 'sopa',
          ),
          OpcionAprender(
            'fritos',
            'Fritos',
            Icons.fastfood_outlined,
            foto: 'frito',
          ),
        ],
      ),
      PreguntaAprender(
        id: 'picante',
        titulo: '¿Y el picante?',
        ayuda: 'Mueve el deslizador hasta donde os guste.',
        tipo: TipoPregunta.deslizador,
        etiquetaMinimo: 'Nada',
        etiquetaMaximo: 'Que pique de verdad',
        etiquetasDeslizador: [
          'Nada',
          'Un toque',
          'Normal',
          'Bastante',
          'Que pique de verdad',
        ],
      ),
      PreguntaAprender(
        id: 'alergias_aparte',
        titulo: 'Las alergias, aparte y por seguridad',
        ayuda:
            'Una alergia no es un gusto: se marca en la ficha de cada '
            'comensal y la app la respeta siempre, por encima de todo '
            'lo demás.',
        tipo: TipoPregunta.enlace,
        rutaEnlace: '/comensales',
        textoEnlace: 'Revisar alergias por comensal',
      ),
    ],
  ),
  BloqueAprender(
    'Quién come y cuándo',
    'Quién cocina, peques, invitados y manías de cada uno.',
    [
      PreguntaAprender(
        id: 'quien_cocina',
        titulo: '¿Quién suele cocinar?',
        ayuda: 'Le hablamos a esa persona y ajustamos el detalle de los pasos.',
        tipo: TipoPregunta.una,
      ),
      PreguntaAprender(
        id: 'ninos',
        titulo: '¿Comen peques en casa?',
        ayuda:
            'Si comen peques, la app propone platos sin picante, '
            'únicos y rápidos de hacer, para que coman lo mismo que '
            'el resto sin apartarles otro plato ni esperar mucho.',
        tipo: TipoPregunta.una,
        opciones: [
          OpcionAprender(
            'peques',
            'Sí, peques (hasta 6 años)',
            Icons.child_care_outlined,
          ),
          OpcionAprender(
            'mayores',
            'Niños ya mayores (de 7 a 12 años)',
            Icons.family_restroom_outlined,
          ),
          OpcionAprender('sin_ninos', 'Sin niños', Icons.person_outlined),
        ],
      ),
      PreguntaAprender(
        id: 'invitados',
        titulo: '¿Viene gente a comer?',
        ayuda: 'Si viene gente, guardamos ideas lucidas para esos días.',
        tipo: TipoPregunta.deslizador,
        etiquetaMinimo: 'Casi nunca',
        etiquetaMaximo: 'Muy a menudo',
        etiquetasDeslizador: [
          'Casi nunca',
          'De vez en cuando',
          'Algunos fines de semana',
          'A menudo',
          'Muy a menudo',
        ],
      ),
      PreguntaAprender(
        id: 'manias',
        titulo: 'Manías de la casa',
        ayuda:
            'Lo general se marca aquí; lo de cada persona, en su ficha '
            'de comensal, sin duplicar.',
        tipo: TipoPregunta.multiple,
        opciones: [
          OpcionAprender(
            'sin_cebolla',
            'Sin cebolla visible',
            Icons.no_food_outlined,
          ),
          OpcionAprender(
            'salsas_aparte',
            'Salsas aparte',
            Icons.soup_kitchen_outlined,
          ),
          OpcionAprender(
            'sin_mezclar',
            'Nada de comida mezclada',
            Icons.grid_view_outlined,
          ),
          OpcionAprender('sin_verde', 'Lo verde, poco', Icons.eco_outlined),
        ],
      ),
    ],
  ),
  BloqueAprender(
    'Tu cocina y tu tiempo',
    'Tiempo real, equipamiento, nivel y ganas de cocinar.',
    [
      PreguntaAprender(
        id: 'tiempo_semana',
        titulo: 'Entre semana, ¿cuánto tiempo tienes para cocinar?',
        ayuda: 'Se guarda en tu perfil: es el tiempo habitual de las ideas.',
        tipo: TipoPregunta.deslizador,
        minimo: 0,
        maximo: 5,
        etiquetaMinimo: '15 minutos',
        etiquetaMaximo: 'Sin prisa',
        etiquetasDeslizador: [
          '15 minutos',
          '20 minutos',
          '30 minutos',
          '40 minutos',
          '1 hora',
          'Sin prisa',
        ],
      ),
      PreguntaAprender(
        id: 'tiempo_finde',
        titulo: '¿Y el fin de semana?',
        ayuda: 'También se guarda en tu perfil.',
        tipo: TipoPregunta.deslizador,
        minimo: 0,
        maximo: 5,
        etiquetaMinimo: '15 minutos',
        etiquetaMaximo: 'Sin prisa',
        etiquetasDeslizador: [
          '15 minutos',
          '20 minutos',
          '30 minutos',
          '40 minutos',
          '1 hora',
          'Sin prisa',
        ],
      ),
      PreguntaAprender(
        id: 'equipamiento',
        titulo: '¿Qué tienes en la cocina?',
        ayuda: 'No te propondremos platos que pidan lo que no tienes.',
        tipo: TipoPregunta.multiple,
        opciones: [
          OpcionAprender('horno', 'Horno', Icons.kitchen_outlined),
          OpcionAprender(
            'freidora_aire',
            'Freidora de aire',
            Icons.air_outlined,
          ),
          OpcionAprender(
            'olla_presion',
            'Olla a presión',
            Icons.soup_kitchen_outlined,
          ),
          OpcionAprender('batidora', 'Batidora', Icons.blender_outlined),
          OpcionAprender('microondas', 'Microondas', Icons.microwave_outlined),
          OpcionAprender(
            'robot',
            'Robot de cocina',
            Icons.precision_manufacturing_outlined,
          ),
        ],
      ),
      PreguntaAprender(
        id: 'nivel',
        titulo: '¿Cómo te defiendes cocinando?',
        ayuda: 'Ajustamos el detalle de los pasos y lo exigente de las ideas.',
        tipo: TipoPregunta.una,
        opciones: [
          OpcionAprender('empiezo', 'Estoy empezando', Icons.school_outlined),
          OpcionAprender(
            'me_defiendo',
            'Me defiendo',
            Icons.restaurant_outlined,
          ),
          OpcionAprender(
            'se_me_da_bien',
            'Se me da bien',
            Icons.restaurant_menu_outlined,
          ),
        ],
      ),
      PreguntaAprender(
        id: 'ganas',
        titulo: '¿Ganas de cocinar, en general?',
        ayuda: 'Con pocas ganas, ideas cortas y sin complicar.',
        tipo: TipoPregunta.deslizador,
        etiquetaMinimo: 'Lo justo',
        etiquetaMaximo: 'Me encanta',
        etiquetasDeslizador: [
          'Lo justo',
          'Pocas',
          'Normal',
          'Bastantes',
          'Me encanta',
        ],
      ),
      PreguntaAprender(
        id: 'variedad',
        titulo: '¿Repetir lo que gusta o variar?',
        ayuda: 'Ajusta cada cuántos días puede volver un plato.',
        tipo: TipoPregunta.deslizador,
        etiquetaMinimo: 'Repetir lo de siempre',
        etiquetaMaximo: 'Variar mucho',
        etiquetasDeslizador: [
          'Repetir lo de siempre',
          'Repetir bastante',
          'Un equilibrio',
          'Variar',
          'Variar mucho',
        ],
      ),
    ],
  ),
  BloqueAprender(
    'Compra y restos',
    'Cómo compras y qué hacemos con lo que sobra.',
    [
      PreguntaAprender(
        id: 'compra',
        titulo: '¿Cómo haces la compra?',
        ayuda: 'Ordenamos las ideas según lo que sueles tener en casa.',
        tipo: TipoPregunta.una,
        opciones: [
          OpcionAprender(
            'diaria',
            'Casi cada día',
            Icons.shopping_basket_outlined,
          ),
          OpcionAprender(
            'semanal',
            'Una compra grande a la semana',
            Icons.shopping_cart_outlined,
          ),
          OpcionAprender(
            'congelados',
            'Tiro mucho de congelados',
            Icons.ac_unit_outlined,
          ),
        ],
      ),
      PreguntaAprender(
        id: 'restos',
        titulo: '¿Aprovechamos lo que sobra?',
        ayuda: 'Si sí, buscamos platos que aguantan bien para mañana.',
        tipo: TipoPregunta.una,
        opciones: [
          OpcionAprender(
            'aprovechar',
            'Sí, aprovechar',
            Icons.recycling_outlined,
          ),
          OpcionAprender(
            'justo',
            'Prefiero hacer lo justo',
            Icons.scale_outlined,
          ),
        ],
      ),
      PreguntaAprender(
        id: 'temporada',
        titulo: '¿Platos de temporada?',
        ayuda: 'Un gazpacho en verano y un caldo en invierno, por ejemplo.',
        tipo: TipoPregunta.una,
        opciones: [
          OpcionAprender(
            'temporada',
            'Sí, de temporada',
            Icons.wb_sunny_outlined,
          ),
          OpcionAprender(
            'da_igual',
            'Me da igual',
            Icons.calendar_month_outlined,
          ),
        ],
      ),
    ],
  ),
  BloqueAprender(
    'Forma de comer',
    'Platos de siempre y qué os apetece cocinar en casa.',
    [
      PreguntaAprender(
        id: 'infancia',
        titulo: 'Platos de siempre que no pueden faltar',
        ayuda: 'Los de la infancia y los de toda la vida, más a menudo.',
        tipo: TipoPregunta.multiple,
        opciones: [
          OpcionAprender(
            'tortilla',
            'Tortilla de patatas',
            Icons.egg_alt_outlined,
            foto: 'tortilla',
          ),
          OpcionAprender(
            'croquetas',
            'Croquetas',
            Icons.bakery_dining_outlined,
            foto: 'croquetas',
          ),
          OpcionAprender(
            'albondigas',
            'Albóndigas',
            Icons.circle_outlined,
            foto: 'albóndigas',
          ),
          OpcionAprender(
            'lentejas',
            'Lentejas de cuchara',
            Icons.soup_kitchen_outlined,
            foto: 'lentejas',
          ),
          OpcionAprender(
            'macarrones',
            'Macarrones',
            Icons.ramen_dining_outlined,
            foto: 'macarrones',
          ),
          OpcionAprender(
            'pollo_asado',
            'Pollo asado',
            Icons.restaurant_outlined,
            foto: 'pollo asado',
          ),
        ],
      ),
      PreguntaAprender(
        id: 'casa_fuera',
        titulo: '¿Qué os apetece más cuando cocináis en casa?',
        ayuda:
            'No es dónde coméis: es qué tipo de plato queréis que os '
            'proponga la app para hacer en casa.',
        tipo: TipoPregunta.estoOEsto,
        opciones: [
          OpcionAprender(
            'casa',
            'Lo de siempre, como en casa',
            Icons.home_outlined,
            foto: 'cocido',
          ),
          OpcionAprender(
            'fuera',
            'Algo distinto, como cuando salís a comer fuera',
            Icons.restaurant_menu_outlined,
            foto: 'curry',
          ),
        ],
      ),
      PreguntaAprender(
        id: 'comer_fuera',
        titulo: '¿Coméis fuera a menudo?',
        ayuda: 'Si coméis fuera, en casa ideas sencillas y ligeras de hacer.',
        tipo: TipoPregunta.deslizador,
        etiquetaMinimo: 'Casi nunca',
        etiquetaMaximo: 'Muy a menudo',
        etiquetasDeslizador: [
          'Casi nunca',
          'De vez en cuando',
          'Algunos fines de semana',
          'A menudo',
          'Muy a menudo',
        ],
      ),
    ],
  ),
];

/// Todas las preguntas, en orden.
List<PreguntaAprender> get preguntasAprender => [
  for (final bloque in bloquesAprender) ...bloque.preguntas,
];

/// Minutos de cada punto del deslizador de tiempo; 0 es sin límite.
const minutosDeslizador = [15, 20, 30, 40, 60, 0];

String _norm(String texto) => normalizar(texto);

bool _tiene(String texto, List<String> palabras) =>
    palabras.any((p) => texto.contains(_norm(p)));

const _palabrasIngrediente = <String, List<String>>{
  'pollo': ['pollo'],
  'pescado': [
    'pescado',
    'merluza',
    'salmón',
    'atún',
    'bacalao',
    'lubina',
    'dorada',
    'sardina',
    'boquerón',
    'rape',
    'gambas',
    'langostinos',
    'mejillones',
    'calamares',
    'pulpo',
  ],
  'huevo': ['huevo'],
  'queso': ['queso'],
  'pasta': [
    'pasta',
    'macarrones',
    'espaguetis',
    'fideos',
    'lasaña',
    'canelones',
    'ñoquis',
  ],
  'arroz': ['arroz'],
  'legumbre': [
    'lentejas',
    'garbanzos',
    'alubias',
    'judías',
    'habas',
    'guisantes',
  ],
  'verdura': [
    'verdura',
    'calabacín',
    'berenjena',
    'espinacas',
    'acelgas',
    'brócoli',
    'coliflor',
    'alcachofa',
    'pimiento',
    'zanahoria',
  ],
  'patata': ['patata'],
  'setas': ['setas', 'champiñones'],
};

const _palabrasPicante = [
  'guindilla',
  'cayena',
  'chile',
  'harissa',
  'tabasco',
  'jalapeño',
  'curry picante',
  'pimentón picante',
  'sriracha',
  'wasabi',
];

/// Ajuste por receta de todo lo contado: puntos y porqué en llano.
///
/// Cada respuesta mueve de verdad el orden de las ideas y del menú;
/// el porqué positivo más fuerte se enseña en la propuesta.
///
/// Args:
///   respuestas: respuestas guardadas del formulario.
///   recetas: recetas a ajustar.
///   hoy: día de hoy, para la temporada.
///
/// Returns:
///   Mapa receta → (puntos, porqué), solo con ajuste distinto de cero.
Map<int, (double, String)> calcularAjustesContados(
  RespuestasAprender respuestas,
  List<Receta> recetas,
  Dia hoy,
) {
  final ajustes = <int, (double, String)>{};
  void sumar(Receta receta, double puntos, String porque) {
    final actual = ajustes[receta.id];
    final total = ((actual?.$1 ?? 0) + puntos).clamp(-8.0, 8.0).toDouble();
    final motivo = puntos > 0 && (actual == null || puntos >= 2)
        ? porque
        : (actual?.$2 ?? porque);
    ajustes[receta.id] = (total, motivo);
  }

  final favoritos = listaRespuesta(respuestas, 'favoritos_ing');
  final odiados = listaRespuesta(respuestas, 'odiados_ing');
  final vetos = listaRespuesta(respuestas, 'vetos_platos');
  final texturas = listaRespuesta(respuestas, 'texturas');
  final sabores = listaRespuesta(respuestas, 'sabores');
  final manias = listaRespuesta(respuestas, 'manias');
  final infancia = listaRespuesta(respuestas, 'infancia');
  final equipamiento = listaRespuesta(respuestas, 'equipamiento');
  final picante = numeroRespuesta(respuestas, 'picante');
  final ganas = numeroRespuesta(respuestas, 'ganas');
  final invitados = numeroRespuesta(respuestas, 'invitados');
  final comerFuera = numeroRespuesta(respuestas, 'comer_fuera');
  final temporadaActual = Temporada.delMes(hoy.mes);

  for (final receta in recetas) {
    final texto = _norm(
      '${receta.titulo} '
      '${receta.ingredientes.map((i) => i.texto).join(' ')} '
      '${receta.pasos.join(' ')}',
    );
    final titulo = _norm(receta.titulo);
    for (final favorito in favoritos) {
      if (_tiene(texto, _palabrasIngrediente[favorito] ?? [favorito])) {
        sumar(
          receta,
          2,
          'Porque en casa gusta: ${_etiquetaIngrediente(favorito)}.',
        );
      }
    }
    for (final odiado in odiados) {
      if (_tiene(texto, _palabrasIngrediente[odiado] ?? [odiado])) {
        sumar(receta, -5, 'En casa no entra: ${_etiquetaIngrediente(odiado)}.');
      }
    }
    for (final veto in vetos) {
      final vetado = switch (veto) {
        'sopas' => receta.grupo == GrupoPlato.sopa,
        'ensaladas' => titulo.contains('ensalada'),
        'pescado' => receta.grupo == GrupoPlato.pescado,
        'legumbre' => receta.grupo == GrupoPlato.legumbre,
        'fritos' =>
          receta.tecnica == Tecnica.frito ||
              _tiene(texto, ['freír', 'frito', 'rebozado']),
        'casqueria' => _tiene(texto, [
          'callos',
          'hígado',
          'riñones',
          'mollejas',
          'sesos',
          'lengua',
        ]),
        _ => false,
      };
      if (vetado) sumar(receta, -5, 'Es de los platos que ni verlos en casa.');
    }
    if (picante != null && _tiene(texto, _palabrasPicante)) {
      sumar(
        receta,
        switch (picante) {
          0 => -6,
          1 => -2.5,
          2 => 0.5,
          3 => 2.5,
          _ => 4,
        },
        picante >= 3
            ? 'Porque en casa os gusta el picante.'
            : 'Lleva picante y en casa no va.',
      );
    }
    if (textoRespuesta(respuestas, 'platos_casa') == 'cuchara' &&
        (receta.grupo == GrupoPlato.legumbre ||
            receta.grupo == GrupoPlato.sopa ||
            receta.tecnica == Tecnica.guisado)) {
      sumar(receta, 2, 'Porque en casa entra la cuchara.');
    }
    if (textoRespuesta(respuestas, 'platos_no') == 'sopas' &&
        receta.grupo == GrupoPlato.sopa) {
      sumar(receta, -3, 'Es de los platos que no os gustan.');
    }
    if (textoRespuesta(respuestas, 'platos_no') == 'fritos' &&
        receta.tecnica == Tecnica.frito) {
      sumar(receta, -3, 'Es de los platos que no os gustan.');
    }
    if (textoRespuesta(respuestas, 'platos_casa') == 'fresco' &&
        (titulo.contains('ensalada') || receta.tecnica == Tecnica.crudo)) {
      sumar(receta, 2, 'Porque en casa van los platos frescos.');
    }
    for (final textura in texturas) {
      final encaja = switch (textura) {
        'crujiente' =>
          receta.tecnica == Tecnica.frito ||
              _tiene(texto, ['crujiente', 'dorado', 'rebozado', 'empanado']),
        'cremoso' => _tiene(texto, [
          'crema',
          'cremoso',
          'bechamel',
          'queso fundido',
        ]),
        'caldoso' =>
          receta.grupo == GrupoPlato.sopa || receta.tecnica == Tecnica.guisado,
        'plancha' => receta.tecnica == Tecnica.plancha,
        _ => false,
      };
      if (encaja) sumar(receta, 1.5, 'Porque os gusta esa textura.');
    }
    for (final sabor in sabores) {
      final palabras = switch (sabor) {
        'acido' => ['limón', 'vinagre', 'lima', 'encurtido'],
        'dulce' => ['miel', 'caramel', 'azúcar', 'pasas', 'dátiles'],
        'salado' => [
          'anchoa',
          'jamón',
          'queso curado',
          'aceitunas',
          'alcaparras',
        ],
        'umami' => [
          'setas',
          'champiñones',
          'soja',
          'parmesano',
          'tomate concentrado',
        ],
        _ => const <String>[],
      };
      if (_tiene(texto, palabras)) {
        sumar(receta, 1.5, 'Porque os va ese sabor.');
      }
    }
    for (final plato in infancia) {
      final palabras = switch (plato) {
        'tortilla' => ['tortilla de patatas', 'tortilla española'],
        'croquetas' => ['croquetas'],
        'albondigas' => ['albóndigas'],
        'lentejas' => ['lentejas'],
        'macarrones' => ['macarrones'],
        'pollo_asado' => ['pollo asado', 'pollo al horno'],
        _ => const <String>[],
      };
      if (_tiene(titulo, palabras)) {
        sumar(receta, 3, 'Es de los platos de siempre de tu casa.');
      }
    }
    if (textoRespuesta(respuestas, 'casa_fuera') == 'casa' &&
        (receta.tecnica == Tecnica.guisado ||
            receta.grupo == GrupoPlato.legumbre ||
            receta.grupo == GrupoPlato.sopa)) {
      sumar(receta, 1.5, 'Comida de casa, de la de siempre.');
    }
    if (textoRespuesta(respuestas, 'casa_fuera') == 'fuera' &&
        receta.cultura != null &&
        receta.cultura != Cultura.espana) {
      sumar(receta, 2, 'Algo distinto, como cuando coméis fuera.');
    }
    if (textoRespuesta(respuestas, 'ninos') == 'peques') {
      if (_tiene(texto, _palabrasPicante)) {
        sumar(receta, -3, 'Con peques, mejor sin picante.');
      }
      if (receta.minutos <= 40 && receta.formato == Formato.unico) {
        sumar(receta, 1.5, 'Plato único y rápido, pensado para peques.');
      }
    }
    if (invitados != null && invitados >= 3) {
      if (receta.raciones >= 6 || receta.formato == Formato.unico) {
        sumar(receta, 1.5, 'Lucido y cunde si viene gente.');
      }
    }
    for (final mania in manias) {
      final penaliza = switch (mania) {
        'sin_cebolla' => _tiene(texto, ['cebolla']),
        'salsas_aparte' => _tiene(titulo, ['salsa']),
        'sin_mezclar' => receta.tecnica == Tecnica.guisado,
        'sin_verde' => _tiene(texto, [
          'espinacas',
          'acelgas',
          'brócoli',
          'guisantes',
        ]),
        _ => false,
      };
      if (penaliza) sumar(receta, -2.5, 'Choca con una manía de la casa.');
    }
    // Equipamiento: lo que no hay, no se propone como si lo hubiera.
    if (equipamiento.isNotEmpty) {
      if (!equipamiento.contains('freidora_aire') &&
          _tiene(texto, ['freidora de aire'])) {
        sumar(receta, -6, 'Pide freidora de aire y no tenéis.');
      }
      if (!equipamiento.contains('olla_presion') &&
          _tiene(texto, ['olla a presión', 'olla exprés', 'olla rápida'])) {
        sumar(receta, -6, 'Pide olla a presión y no tenéis.');
      }
      if (!equipamiento.contains('batidora') &&
          _tiene(texto, ['batidora', 'tritura con'])) {
        sumar(receta, -4, 'Pide batidora y no tenéis.');
      }
      if (!equipamiento.contains('microondas') &&
          _tiene(texto, ['microondas'])) {
        sumar(receta, -4, 'Pide microondas y no tenéis.');
      }
    }
    if (textoRespuesta(respuestas, 'nivel') == 'empiezo' &&
        (receta.minutos > 60 || receta.pasos.length > 12)) {
      sumar(receta, -3, 'Largo para estar empezando.');
    }
    if (ganas != null) {
      if (ganas <= 1 && receta.minutos > 45) {
        sumar(receta, -3, 'Con pocas ganas, mejor algo corto.');
      }
      if (ganas >= 3 && receta.minutos >= 60) {
        sumar(receta, 1.5, 'Para cuando hay ganas de cocinar con calma.');
      }
    }
    switch (textoRespuesta(respuestas, 'compra')) {
      case 'semanal':
        if ({
          GrupoPlato.legumbre,
          GrupoPlato.arroz,
          GrupoPlato.pasta,
        }.contains(receta.grupo)) {
          sumar(receta, 1.5, 'De despensa: aguanta la compra semanal.');
        }
      case 'diaria':
        if (receta.grupo == GrupoPlato.pescado ||
            receta.grupo == GrupoPlato.verdura) {
          sumar(receta, 1.5, 'Fresco, de compra del día.');
        }
      case 'congelados':
        if (_tiene(texto, ['congelad'])) {
          sumar(receta, 2, 'Tira de congelados, como en tu casa.');
        }
    }
    if (textoRespuesta(respuestas, 'restos') == 'aprovechar' &&
        (receta.grupo == GrupoPlato.legumbre ||
            receta.grupo == GrupoPlato.sopa ||
            receta.tecnica == Tecnica.guisado)) {
      sumar(receta, 1.5, 'Aguanta bien para mañana si sobra.');
    }
    if (textoRespuesta(respuestas, 'restos') == 'justo' &&
        receta.raciones > 6) {
      sumar(receta, -1.5, 'Cunde mucho y prefieres hacer lo justo.');
    }
    if (textoRespuesta(respuestas, 'temporada') == 'temporada' &&
        receta.temporada == temporadaActual) {
      sumar(receta, 2, 'Es plato de esta época del año.');
    }
    if (comerFuera != null) {
      if (comerFuera >= 3 && receta.minutos <= 30) {
        sumar(receta, 1.5, 'Sencillo en casa, que ya coméis fuera.');
      }
      if (comerFuera == 0 && receta.minutos >= 50) {
        sumar(receta, 1, 'Con calma en casa, que no coméis fuera.');
      }
    }
  }
  ajustes.removeWhere((_, ajuste) => ajuste.$1 == 0);
  return ajustes;
}

String _etiquetaIngrediente(String valor) =>
    _ingredientes.where((o) => o.valor == valor).firstOrNull?.etiqueta ?? valor;

/// Frases de «qué aprendió» para enseñar y poder corregir.
List<(String, String)> chipsAprendido(RespuestasAprender respuestas) {
  final chips = <(String, String)>[];
  void anadir(String id, String frase) {
    if (respuestas.containsKey(id)) chips.add((id, frase));
  }

  final favoritos = listaRespuesta(respuestas, 'favoritos_ing');
  if (favoritos.isNotEmpty) {
    anadir(
      'favoritos_ing',
      'En casa gusta: ${favoritos.map(_etiquetaIngrediente).join(', ')}',
    );
  }
  final odiados = listaRespuesta(respuestas, 'odiados_ing');
  if (odiados.isNotEmpty) {
    anadir(
      'odiados_ing',
      'No entra: ${odiados.map(_etiquetaIngrediente).join(', ')}',
    );
  }
  anadir(
    'platos_casa',
    textoRespuesta(respuestas, 'platos_casa') == 'cuchara'
        ? 'Entra más la cuchara'
        : 'Entran más los platos frescos',
  );
  if (listaRespuesta(respuestas, 'texturas').isNotEmpty) {
    anadir(
      'texturas',
      'Texturas: ${listaRespuesta(respuestas, 'texturas').join(', ')}',
    );
  }
  if (listaRespuesta(respuestas, 'sabores').isNotEmpty) {
    anadir(
      'sabores',
      'Sabores: ${listaRespuesta(respuestas, 'sabores').join(', ')}',
    );
  }
  if (listaRespuesta(respuestas, 'vetos_platos').isNotEmpty) {
    anadir(
      'vetos_platos',
      'Ni verlos: ${listaRespuesta(respuestas, 'vetos_platos').join(', ')}',
    );
  }
  final picante = numeroRespuesta(respuestas, 'picante');
  if (picante != null) {
    anadir(
      'picante',
      'Picante: ${['nada', 'un toque', 'normal', 'bastante', 'que pique'][picante.clamp(0, 4)]}',
    );
  }
  anadir('ninos', switch (textoRespuesta(respuestas, 'ninos')) {
    'peques' => 'Comen peques en casa',
    'mayores' => 'Niños ya mayores',
    _ => 'Sin niños en casa',
  });
  if (listaRespuesta(respuestas, 'manias').isNotEmpty) {
    anadir(
      'manias',
      'Manías: ${listaRespuesta(respuestas, 'manias').join(', ')}',
    );
  }
  for (final (id, nombre) in [
    ('tiempo_semana', 'Tiempo entre semana'),
    ('tiempo_finde', 'Tiempo el finde'),
  ]) {
    final valor = numeroRespuesta(respuestas, id);
    if (valor != null) {
      final minutos = minutosDeslizador[valor.clamp(0, 5)];
      anadir(id, '$nombre: ${minutos == 0 ? 'sin prisa' : '$minutos min'}');
    }
  }
  if (listaRespuesta(respuestas, 'equipamiento').isNotEmpty) {
    anadir(
      'equipamiento',
      'En la cocina hay: ${listaRespuesta(respuestas, 'equipamiento').join(', ')}',
    );
  }
  anadir('nivel', 'Nivel cocinando: ${textoRespuesta(respuestas, 'nivel')}');
  final variedad = numeroRespuesta(respuestas, 'variedad');
  if (variedad != null) {
    anadir(
      'variedad',
      'Variedad: ${['repetir lo de siempre', 'repetir bastante', 'equilibrio', 'variar', 'variar mucho'][variedad.clamp(0, 4)]}',
    );
  }
  anadir('compra', 'Compra: ${textoRespuesta(respuestas, 'compra')}');
  anadir(
    'restos',
    textoRespuesta(respuestas, 'restos') == 'aprovechar'
        ? 'Aprovechamos lo que sobra'
        : 'Hacer lo justo, sin sobras',
  );
  anadir(
    'temporada',
    textoRespuesta(respuestas, 'temporada') == 'temporada'
        ? 'Platos de temporada'
        : 'Temporada: da igual',
  );
  if (listaRespuesta(respuestas, 'infancia').isNotEmpty) {
    anadir(
      'infancia',
      'De siempre: ${listaRespuesta(respuestas, 'infancia').join(', ')}',
    );
  }
  anadir(
    'platos_no',
    textoRespuesta(respuestas, 'platos_no') == 'ninguno'
        ? 'Sopas y fritos: os van los dos'
        : 'No os gusta: ${textoRespuesta(respuestas, 'platos_no')}',
  );
  anadir('casa_fuera', switch (textoRespuesta(respuestas, 'casa_fuera')) {
    'casa' => 'En casa, lo de siempre',
    'fuera' => 'En casa, algo distinto, como fuera',
    _ => 'En casa, de todo un poco',
  });
  return chips;
}

/// Aplica una respuesta a lo que ya existe, sin duplicar perfil ni
/// comensales: tiempo, presupuesto y horno van al perfil; la variedad
/// a su ajuste; quién cocina y su nivel, a su ficha.
///
/// Args:
///   ref: acceso a los proveedores.
///   id: pregunta respondida.
///   valor: respuesta guardada.
///   alcanceIds: comensales a los que aplicar gustos (todos o uno).
Future<void> aplicarRespuestaAprender(
  WidgetRef ref,
  String id,
  Object valor, {
  List<int> alcanceIds = const [],
}) async {
  final ajustes = ref.read(repositorioAjustesProvider);
  switch (id) {
    case 'tiempo_semana' || 'tiempo_finde':
      final minutos = minutosDeslizador[(valor as num).round().clamp(0, 5)];
      await ajustes.escribir(
        id == 'tiempo_semana'
            ? clavePerfilTiempoSemana
            : clavePerfilTiempoFinde,
        '$minutos',
      );
      ref.invalidate(perfilProvider);
    case 'equipamiento':
      final lista = [for (final v in valor as List<Object?>) '$v'];
      await ajustes.escribir(
        clavePerfilHorno,
        lista.contains('horno') ? '1' : '0',
      );
      ref.invalidate(perfilProvider);
    case 'variedad':
      final nivel = (valor as num).round().clamp(0, 4);
      await ref.read(variedadProvider.notifier).guardar((
        plato: [2, 4, 7, 10, 14][nivel],
        grupo: [0, 1, 2, 3, 4][nivel],
      ));
    case 'quien_cocina':
      final comensalId = int.tryParse('$valor');
      if (comensalId != null) {
        await ref.read(cocineroProvider.notifier).elegir(comensalId);
      }
    case 'nivel':
      final quien = ref.read(quienCocinaProvider);
      if (quien != null) {
        await ref
            .read(repositorioComensalesProvider)
            .guardar(
              quien.copiar(
                nivelCocina: switch (valor) {
                  'empiezo' => NivelCocina.pasoAPaso,
                  'se_me_da_bien' => NivelCocina.recordatorio,
                  _ => NivelCocina.normal,
                },
              ),
            );
        ref.invalidate(comensalesProvider);
        ref.invalidate(comensalesTodosProvider);
      }
    case 'favoritos_ing' || 'odiados_ing':
      // Gustos por ingrediente de verdad, para el alcance elegido.
      final catalogo = await ref.read(ingredientesBaseProvider.future);
      final valorar = ref.read(valorarProvider);
      for (final ingrediente in [
        for (final v in valor as List<Object?>) '$v',
      ]) {
        final palabras = _palabrasIngrediente[ingrediente] ?? [ingrediente];
        for (final base in catalogo) {
          if (_tiene(_norm(base.nombre), palabras)) {
            for (final comensalId in alcanceIds) {
              await valorar.ingrediente(
                comensalId,
                base.id,
                id == 'favoritos_ing'
                    ? GustoIngrediente.leGusta
                    : GustoIngrediente.noLeGusta,
              );
            }
          }
        }
      }
      ref.invalidate(gustosIngredienteProvider);
  }
}

/// Texto de recompensa inmediata al responder: qué cambia ya.
String efectoRespuesta(String id, Object valor) => switch (id) {
  'favoritos_ing' => 'Guardado: te propondremos más platos con eso.',
  'odiados_ing' => 'Guardado: eso ya no te lo propondremos.',
  'vetos_platos' => 'Guardado: esos platos quedan apartados.',
  'picante' => 'Guardado: el picante de las ideas ya es el vuestro.',
  'tiempo_semana' ||
  'tiempo_finde' => 'Guardado en tu perfil: las ideas caben en ese tiempo.',
  'equipamiento' => 'Guardado: nada de pedir lo que no tienes.',
  'variedad' => 'Guardado: así repetiremos o variaremos.',
  'quien_cocina' => 'Guardado: le hablamos a quien cocina.',
  'nivel' => 'Guardado: pasos con el detalle que te va.',
  _ => 'Guardado: esto ya cambia tus ideas.',
};

/// Centro de bloques: progreso honesto con lo ya sabido contado como
/// hecho, parar y seguir otro día sin perder nada.
class CentroAprender extends ConsumerWidget {
  /// Crea el centro.
  const CentroAprender({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final respuestas = ref.watch(aprenderProvider).value ?? const {};
    final comensales = ref.watch(comensalesProvider).value ?? const [];
    final gustos = ref.watch(gustosRecetaProvider).value ?? const {};
    final perfil = ref.watch(perfilProvider).value;
    // Progreso dotado real: lo que la app ya sabe cuenta como hecho.
    final yaSabia =
        (perfil != null && perfil.nombre.isNotEmpty ? 3 : 0) +
        comensales.length +
        gustos.length.clamp(0, 10);
    final respondidas = preguntasAprender
        .where((p) => respuestas.containsKey(p.id))
        .length;
    final total = yaSabia + preguntasAprender.length;
    final progreso = total == 0 ? 0.0 : (yaSabia + respondidas) / total;
    final chips = chipsAprendido(respuestas);
    int hechas(BloqueAprender bloque) =>
        bloque.preguntas.where((p) => respuestas.containsKey(p.id)).length;
    final siguienteBloque = bloquesAprender.indexWhere(
      (b) => hechas(b) < b.preguntas.length,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Cuéntanos de tu casa, a tu ritmo',
          style: tema.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Una conversación corta que paga al instante: cada respuesta '
          'cambia tus ideas y se guarda al tocarla. Puedes parar '
          'cuando quieras y seguir otro día; nada bloquea usar la app.',
          style: tema.textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        Semantics(
          label:
              'Progreso: ya sabemos $yaSabia cosas de tu casa y has '
              'contado $respondidas de ${preguntasAprender.length}',
          child: LinearProgressIndicator(
            value: progreso,
            minHeight: 12,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Ya sé ${yaSabia + respondidas} cosas de tu casa'
          '${respondidas > 0 ? ' · has contado $respondidas de ${preguntasAprender.length}' : ''}.',
          style: tema.textTheme.titleMedium,
        ),
        if (siguienteBloque >= 0) ...[
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(64),
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BloqueAprenderPantalla(bloque: siguienteBloque),
              ),
            ),
            child: Text(
              respondidas == 0
                  ? 'Empezar: ${bloquesAprender[siguienteBloque].titulo} '
                        '(1 minuto)'
                  : 'Seguir donde lo dejé: '
                        '${bloquesAprender[siguienteBloque].titulo}',
            ),
          ),
        ],
        const SizedBox(height: 20),
        for (var i = 0; i < bloquesAprender.length; i++)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              minTileHeight: 72,
              leading: Icon(
                hechas(bloquesAprender[i]) ==
                        bloquesAprender[i].preguntas.length
                    ? Icons.check_circle
                    : Icons.circle_outlined,
                size: 32,
              ),
              title: Text(
                'Bloque ${i + 1} de ${bloquesAprender.length}: '
                '${bloquesAprender[i].titulo}',
                style: tema.textTheme.titleMedium,
              ),
              subtitle: Text(
                '${bloquesAprender[i].descripcion}\n'
                '${hechas(bloquesAprender[i])} de '
                '${bloquesAprender[i].preguntas.length} · 1 minuto',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BloqueAprenderPantalla(bloque: i),
                ),
              ),
            ),
          ),
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            minTileHeight: 72,
            leading: const Icon(Icons.visibility_outlined, size: 32),
            title: const Text('Lo que ha aprendido de tu familia'),
            subtitle: const Text(
              'Tu casa de un vistazo: lo que creo, por aprobar, y lo '
              'aprobado por ti. Corregir o borrar es un toque.',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/aprendido'),
          ),
        ),
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            minTileHeight: 72,
            leading: const Icon(Icons.health_and_safety_outlined, size: 32),
            title: const Text('Alergias, aparte y por seguridad'),
            subtitle: const Text(
              'Se marcan por comensal y mandan siempre sobre los gustos.',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/comensales'),
          ),
        ),
        if (chips.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            'Esto es lo que sé de tu casa',
            style: tema.textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          const Text(
            'Manda lo que digas tú: toca una pastilla para corregirla.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (id, frase) in chips)
                ActionChip(
                  label: Text(frase),
                  onPressed: () {
                    final bloque = bloquesAprender.indexWhere(
                      (b) => b.preguntas.any((p) => p.id == id),
                    );
                    if (bloque < 0) return;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BloqueAprenderPantalla(
                          bloque: bloque,
                          preguntaId: id,
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Un bloque pregunta a pregunta: una acción por pantalla, letra y
/// objetivos grandes, «Saltar» siempre y sin culpa.
class BloqueAprenderPantalla extends ConsumerStatefulWidget {
  /// Crea la pantalla del bloque.
  ///
  /// Args:
  ///   bloque: índice del bloque.
  ///   preguntaId: pregunta concreta a corregir, si se viene de una
  ///     pastilla del resumen.
  const BloqueAprenderPantalla({
    required this.bloque,
    this.preguntaId,
    super.key,
  });

  /// Índice del bloque.
  final int bloque;

  /// Pregunta a la que ir directamente.
  final String? preguntaId;

  @override
  ConsumerState<BloqueAprenderPantalla> createState() => _BloqueAprenderState();
}

class _BloqueAprenderState extends ConsumerState<BloqueAprenderPantalla> {
  late int _indice;
  bool _cerrando = false;

  /// Saltadas en esta sesión: no reaparecen hasta otro día.
  final Set<String> _saltadas = {};

  /// Comensales activos para los gustos: null es todos marcados.
  /// Se pueden activar y desactivar uno a uno, marcar todos o
  /// desmarcar todos, sin salir de la pantalla de las tarjetas.
  Set<int>? _alcance;

  /// Tarjetas ya vistas o resueltas por pregunta: al pulsar una
  /// desaparece y entra otra, hasta que la usuaria dé a Siguiente.
  final Map<String, Set<String>> _vistas = {};
  String? _efecto;
  String? _ultimaRespondida;

  BloqueAprender get _bloque => bloquesAprender[widget.bloque];

  @override
  void initState() {
    super.initState();
    _indice = widget.preguntaId == null
        ? 0
        : _bloque.preguntas
              .indexWhere((p) => p.id == widget.preguntaId)
              .clamp(0, _bloque.preguntas.length - 1);
  }

  void _siguiente() {
    var siguiente = _indice + 1;
    while (siguiente < _bloque.preguntas.length &&
        _saltadas.contains(_bloque.preguntas[siguiente].id)) {
      siguiente++;
    }
    setState(() {
      _efecto = null;
      if (siguiente >= _bloque.preguntas.length) {
        _cerrando = true;
      } else {
        _indice = siguiente;
      }
    });
  }

  Future<void> _responder(PreguntaAprender pregunta, Object valor) async {
    await ref.read(aprenderProvider.notifier).responder(pregunta.id, valor);
    final comensales = ref.read(comensalesProvider).value ?? const [];
    await aplicarRespuestaAprender(
      ref,
      pregunta.id,
      valor,
      alcanceIds: _alcance == null
          ? [for (final c in comensales) c.id]
          : _alcance!.toList(),
    );
    if (mounted) {
      setState(() {
        _efecto = efectoRespuesta(pregunta.id, valor);
        _ultimaRespondida = pregunta.id;
      });
    }
  }

  /// Guarda una tarjeta renovable aplicando solo esa al alcance
  /// activo: cambiar los comensales entre tarjetas no re-siembra
  /// las anteriores a quien no estaba activo entonces.
  Future<void> _responderTarjeta(
    PreguntaAprender pregunta,
    String valor,
    List<String> elegidas,
  ) async {
    await ref.read(aprenderProvider.notifier).responder(pregunta.id, elegidas);
    final comensales = ref.read(comensalesProvider).value ?? const [];
    await aplicarRespuestaAprender(
      ref,
      pregunta.id,
      [valor],
      alcanceIds: _alcance == null
          ? [for (final c in comensales) c.id]
          : _alcance!.toList(),
    );
    if (mounted) {
      setState(() {
        _efecto = efectoRespuesta(pregunta.id, elegidas);
        _ultimaRespondida = pregunta.id;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    if (_cerrando) {
      return _CierreBloque(
        bloque: widget.bloque,
        alSeguir: widget.bloque + 1 < bloquesAprender.length
            ? () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      BloqueAprenderPantalla(bloque: widget.bloque + 1),
                ),
              )
            : null,
      );
    }
    final pregunta = _bloque.preguntas[_indice];
    final respuestas = ref.watch(aprenderProvider).value ?? const {};
    final comensales = ref.watch(comensalesProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Bloque ${widget.bloque + 1} de ${bloquesAprender.length} · '
          '${_bloque.titulo}',
        ),
      ),
      // Siguiente y Saltar siempre visibles, sin buscarlos al final
      // de la lista: saltar sin culpa es un toque.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(64),
                ),
                onPressed: _siguiente,
                child: Text(
                  _indice + 1 >= _bloque.preguntas.length
                      ? 'Ver qué ha cambiado'
                      : 'Siguiente',
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: _indice + 1 >= _bloque.preguntas.length
                    ? () => Navigator.of(context).pop()
                    : () {
                        _saltadas.add(pregunta.id);
                        _siguiente();
                      },
                child: Text(
                  _indice + 1 >= _bloque.preguntas.length
                      ? 'Guardar y seguir otro día'
                      : 'Saltar y lo hacemos otro día',
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            LinearProgressIndicator(
              value: (_indice + 1) / _bloque.preguntas.length,
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
            ),
            const SizedBox(height: 8),
            Text(
              'Pregunta ${_indice + 1} de ${_bloque.preguntas.length} · '
              'te queda menos de 1 minuto de bloque',
              style: tema.textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            Semantics(
              header: true,
              child: Text(
                pregunta.titulo,
                style: tema.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(pregunta.ayuda, style: tema.textTheme.bodyLarge),
            if (pregunta.id == 'favoritos_ing' ||
                pregunta.id == 'odiados_ing') ...[
              const SizedBox(height: 16),
              const Text('¿Para quién? Activa o desactiva a cada uno:'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in comensales)
                    FilterChip(
                      label: Text(c.nombre),
                      selected: _alcance == null || _alcance!.contains(c.id),
                      onSelected: (activo) => setState(() {
                        final actuales =
                            _alcance ?? {for (final x in comensales) x.id};
                        activo ? actuales.add(c.id) : actuales.remove(c.id);
                        _alcance = actuales;
                      }),
                    ),
                  ActionChip(
                    label: const Text('Marcar todos'),
                    onPressed: () => setState(() => _alcance = null),
                  ),
                  ActionChip(
                    label: const Text('Desmarcar todos'),
                    onPressed: () => setState(() => _alcance = {}),
                  ),
                ],
              ),
              if (_alcance != null && _alcance!.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Nadie activo: marca a alguien para guardar gustos.',
                  ),
                ),
            ],
            const SizedBox(height: 20),
            _cuerpoPregunta(pregunta, respuestas, comensales),
            if (_efecto case final efecto?) ...[
              const SizedBox(height: 20),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.check_circle_outline),
                  title: Text(efecto),
                  trailing: TextButton(
                    onPressed: () async {
                      final id = _ultimaRespondida;
                      if (id != null) {
                        await ref.read(aprenderProvider.notifier).deshacer(id);
                      }
                      if (mounted) {
                        setState(() {
                          _efecto = null;
                          _ultimaRespondida = null;
                        });
                      }
                    },
                    child: const Text('Deshacer'),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _cuerpoPregunta(
    PreguntaAprender pregunta,
    RespuestasAprender respuestas,
    List<Comensal> comensales,
  ) {
    final tema = Theme.of(context);
    switch (pregunta.tipo) {
      case TipoPregunta.enlace:
        return OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(64),
          ),
          onPressed: () async {
            // Causa raíz del bloque 2 que nunca se completaba: esta
            // pregunta de enlace no guardaba respuesta, así que el
            // bloque contaba siempre una pregunta sin hacer. Al
            // abrirla queda contada como revisada.
            await _responder(pregunta, 'revisado');
            if (mounted) await context.push(pregunta.rutaEnlace!);
          },
          icon: const Icon(Icons.health_and_safety_outlined),
          label: Text(pregunta.textoEnlace ?? 'Abrir'),
        );
      case TipoPregunta.deslizador:
        final valor =
            numeroRespuesta(respuestas, pregunta.id) ??
            (pregunta.minimo + pregunta.maximo) ~/ 2;
        final caritas = switch (pregunta.id) {
          'picante' => ['😐', '🙂', '😋', '🥵', '🔥'],
          'invitados' => ['🏠', '👋', '🧑‍🤝‍🧑', '🎉', '🥳'],
          'ganas' => ['😩', '😐', '🙂', '😄', '🤩'],
          'variedad' => ['🔁', '🔂', '⚖️', '🔀', '🎲'],
          'comer_fuera' => ['🏠', '🙂', '😋', '🎉', '🥳'],
          _ => const <String>[],
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (caritas.length == pregunta.maximo - pregunta.minimo + 1) ...[
              Row(
                children: [
                  for (var i = 0; i < caritas.length; i++)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: valor == pregunta.minimo + i,
                        label: pregunta.etiquetasDeslizador[i],
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () =>
                              _responder(pregunta, pregunta.minimo + i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: valor == pregunta.minimo + i
                                  ? tema.colorScheme.secondaryContainer
                                  : null,
                              border: Border.all(
                                color: valor == pregunta.minimo + i
                                    ? tema.colorScheme.primary
                                    : tema.colorScheme.outlineVariant,
                                width: valor == pregunta.minimo + i ? 2 : 1,
                              ),
                            ),
                            child: Text(
                              caritas[i],
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 28),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            Semantics(
              label:
                  '${pregunta.titulo} ${pregunta.etiquetasDeslizador[valor.clamp(pregunta.minimo, pregunta.maximo) - pregunta.minimo]}',
              child: Slider(
                value: valor.toDouble(),
                min: pregunta.minimo.toDouble(),
                max: pregunta.maximo.toDouble(),
                divisions: pregunta.maximo - pregunta.minimo,
                label:
                    pregunta.etiquetasDeslizador[valor.clamp(
                          pregunta.minimo,
                          pregunta.maximo,
                        ) -
                        pregunta.minimo],
                onChanged: (v) => _responder(pregunta, v.round()),
              ),
            ),
            // Sin textos pegados a los extremos: el de la derecha se
            // leía como la penúltima posición. La palabra de la
            // posición elegida va centrada, bajo su carita.
            const SizedBox(height: 4),
            Text(
              pregunta.etiquetasDeslizador[valor.clamp(
                    pregunta.minimo,
                    pregunta.maximo,
                  ) -
                  pregunta.minimo],
              textAlign: TextAlign.center,
              style: tema.textTheme.headlineSmall,
            ),
          ],
        );
      case TipoPregunta.estoOEsto:
        final elegida = textoRespuesta(respuestas, pregunta.id);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final opcion in pregunta.opciones)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _TarjetaOpcion(
                        opcion: opcion,
                        elegida: elegida == opcion.valor,
                        alTocar: () => _responder(pregunta, opcion.valor),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: elegida == 'ninguno'
                    ? tema.colorScheme.secondaryContainer
                    : null,
              ),
              onPressed: () => _responder(pregunta, 'ninguno'),
              child: const Text('Ninguno de los dos'),
            ),
          ],
        );
      case TipoPregunta.una:
        final opciones = pregunta.id == 'quien_cocina'
            ? [
                for (final c in comensales)
                  OpcionAprender('${c.id}', c.nombre, Icons.person_outlined),
              ]
            : pregunta.opciones;
        final elegida = textoRespuesta(respuestas, pregunta.id);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final opcion in opciones)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                    alignment: Alignment.centerLeft,
                    backgroundColor: elegida == opcion.valor
                        ? tema.colorScheme.secondaryContainer
                        : null,
                  ),
                  onPressed: () => _responder(pregunta, opcion.valor),
                  icon: Icon(
                    elegida == opcion.valor ? Icons.check_circle : opcion.icono,
                    size: 28,
                  ),
                  label: Text(
                    opcion.etiqueta,
                    style: tema.textTheme.titleMedium,
                  ),
                ),
              ),
          ],
        );
      case TipoPregunta.multiple:
        final elegidas = listaRespuesta(respuestas, pregunta.id).toSet();
        const renovables = {
          'favoritos_ing',
          'texturas',
          'sabores',
          'odiados_ing',
          'vetos_platos',
          'infancia',
        };
        if (!renovables.contains(pregunta.id)) {
          return GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.0,
            children: [
              for (final opcion in pregunta.opciones)
                _TarjetaOpcion(
                  opcion: opcion,
                  elegida: elegidas.contains(opcion.valor),
                  alTocar: () {
                    final nuevas = {...elegidas};
                    if (!nuevas.remove(opcion.valor)) {
                      nuevas.add(opcion.valor);
                    }
                    _responder(pregunta, nuevas.toList());
                  },
                ),
            ],
          );
        }
        // Cuatro tarjetas visibles junto a los comensales: al pulsar
        // una se guarda, desaparece y entra otra, hasta Siguiente.
        final vistas = _vistas.putIfAbsent(pregunta.id, () => {});
        final visibles = [
          for (final opcion in pregunta.opciones)
            if (!vistas.contains(opcion.valor) &&
                !elegidas.contains(opcion.valor))
              opcion,
        ].take(4).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (elegidas.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Ya has elegido: '
                  '${[for (final o in pregunta.opciones)
                    if (elegidas.contains(o.valor)) o.etiqueta].join(', ')}',
                  style: tema.textTheme.bodyLarge,
                ),
              ),
            if (visibles.isEmpty)
              const Text(
                'Ya no quedan tarjetas en esta pregunta. '
                'Pulsa Siguiente cuando quieras.',
              )
            else
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.15,
                children: [
                  for (final opcion in visibles)
                    _TarjetaOpcion(
                      opcion: opcion,
                      elegida: false,
                      alTocar: () {
                        setState(() => vistas.add(opcion.valor));
                        _responderTarjeta(
                          pregunta,
                          opcion.valor,
                          {...elegidas, opcion.valor}.toList(),
                        );
                      },
                    ),
                ],
              ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: visibles.isEmpty
                  ? null
                  : () => setState(
                      () => vistas.addAll(visibles.map((o) => o.valor)),
                    ),
              child: const Text('Ninguna de estas, trae otras'),
            ),
          ],
        );
    }
  }
}

/// Tarjeta visual con foto de plato y nombre, objetivo grande y
/// etiqueta completa para lector de pantalla.
class _TarjetaOpcion extends ConsumerWidget {
  const _TarjetaOpcion({
    required this.opcion,
    required this.elegida,
    required this.alTocar,
  });

  final OpcionAprender opcion;
  final bool elegida;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final recetas = ref.watch(recetasProvider).value ?? const <Receta>[];
    final foto = opcion.foto == null
        ? null
        : recetas
              .where(
                (r) =>
                    r.foto != null &&
                    _norm(
                      '${r.titulo} ${r.ingredientes.map((i) => i.texto).join(' ')}',
                    ).contains(_norm(opcion.foto!)),
              )
              .firstOrNull
              ?.foto;
    return Semantics(
      button: true,
      selected: elegida,
      excludeSemantics: true,
      label: '${opcion.etiqueta}${elegida ? ', elegido' : ''}',
      child: InkWell(
        onTap: alTocar,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 96),
          decoration: BoxDecoration(
            border: Border.all(
              color: elegida
                  ? tema.colorScheme.primary
                  : tema.colorScheme.outlineVariant,
              width: elegida ? 3 : 1,
            ),
            borderRadius: BorderRadius.circular(16),
            color: elegida ? tema.colorScheme.secondaryContainer : null,
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (foto != null)
                FotoReceta(foto, alto: 48, radio: 12)
              else
                Icon(opcion.icono, size: 40),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (elegida) const Icon(Icons.check_circle, size: 20),
                  if (elegida) const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      opcion.etiqueta,
                      textAlign: TextAlign.center,
                      style: tema.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cierre de bloque: chips de lo aprendido y tres ideas recalculadas
/// con el porqué en llano. Recompensa y salida digna.
class _CierreBloque extends ConsumerWidget {
  const _CierreBloque({required this.bloque, required this.alSeguir});

  final int bloque;
  final VoidCallback? alSeguir;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final respuestas = ref.watch(aprenderProvider).value ?? const {};
    final idsBloque = bloquesAprender[bloque].preguntas
        .map((p) => p.id)
        .toSet();
    final chips = [
      for (final chip in chipsAprendido(respuestas))
        if (idsBloque.contains(chip.$1)) chip.$2,
    ];
    final comensales = ref.watch(comensalesProvider).value ?? const [];
    final presentes = ref.watch(presentesProvider);
    final quienes = presentes.isEmpty
        ? {for (final c in comensales) c.id}
        : presentes;
    final perfil = ref.watch(perfilProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Con lo que nos has contado…')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Text(
              'Con esto ya acierto más.',
              style: tema.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            if (chips.isEmpty)
              const Text(
                'No has contado nada en este bloque y no pasa nada: '
                'seguimos como estábamos.',
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final chip in chips) Chip(label: Text(chip))],
              ),
            const SizedBox(height: 20),
            Text(
              'Tus tres ideas, recalculadas',
              style: tema.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (quienes.isEmpty)
              const Text(
                'Cuando haya comensales, aquí verás tus ideas con el '
                'porqué de cada una.',
              )
            else
              FutureBuilder<ResultadoPropuestas>(
                future: () async {
                  final recetas = await ref.read(recetasProvider.future);
                  final hoy = Dia.de(ref.read(relojProvider).ahora());
                  return ref
                      .read(pedirPropuestasProvider)
                      .call(
                        presentes: quienes,
                        ajustesContados: calcularAjustesContados(
                          respuestas,
                          recetas,
                          hoy,
                        ),
                        presupuesto:
                            perfil?.presupuesto.paraPropuestas ??
                            PresupuestoCompra.normal,
                        sinHorno: !(perfil?.horno ?? true),
                      );
                }(),
                builder: (context, snap) {
                  final resultado = snap.data;
                  if (resultado == null) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final propuesta in resultado.propuestas)
                        Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            minTileHeight: 72,
                            title: Text(
                              propuesta.receta.titulo,
                              style: tema.textTheme.titleMedium,
                            ),
                            subtitle: Text(
                              propuesta.motivos.isEmpty
                                  ? '${propuesta.receta.minutos} minutos'
                                  : propuesta.motivos
                                        .map((m) => textoMotivo(textos, m))
                                        .join(' · '),
                            ),
                            onTap: () =>
                                context.push('/receta/${propuesta.receta.id}'),
                          ),
                        ),
                    ],
                  );
                },
              ),
            const SizedBox(height: 16),
            if (alSeguir != null)
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(64),
                ),
                onPressed: alSeguir,
                child: Text(
                  'Seguir contando cosas '
                  '(bloque ${bloque + 2} de ${bloquesAprender.length})',
                ),
              ),
            const SizedBox(height: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(64),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Parar por hoy, seguimos otro día'),
            ),
            const SizedBox(height: 8),
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () => context.go('/hoy'),
              child: const Text('Ver mis ideas de hoy'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Manda lo que digas tú: todo esto se corrige cuando '
              'quieras en «Esto es lo que sé de tu casa».',
            ),
          ],
        ),
      ),
    );
  }
}
