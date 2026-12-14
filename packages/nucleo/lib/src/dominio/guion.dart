/// Recetas escritas por fases y pasos estructurados, y su lectura por nivel.
///
/// Un guion guarda, para cada paso, la acción y todo lo que la acompaña
/// (fuego, tiempo, cómo saber que está, por qué, error típico, qué hacer
/// mientras, técnica e higiene). Cada nivel de cocina muestra una parte:
/// quien sabe cocinar ve un recordatorio por fases; quien empieza, todo.
library;

import 'dart:convert';

import 'package:meta/meta.dart';

import 'alergeno.dart';
import 'error_dominio.dart';

/// Cuánto detalle quiere quien cocina.
enum NivelCocina {
  /// Una línea por fase: para quien ya sabe hacer el plato.
  recordatorio('Recordatorio', 'Una línea por fase, para quien ya lo sabe'),

  /// Cada paso con fuego, tiempo y cómo saber que está.
  normal('Normal', 'Cada paso con fuego, tiempo y cuándo está listo'),

  /// Todo: por qué, errores típicos, técnica e higiene.
  pasoAPaso('Paso a paso', 'Con el porqué, errores típicos y técnicas');

  const NivelCocina(this.etiqueta, this.descripcion);

  /// Nombre visible.
  final String etiqueta;

  /// Explicación corta para elegirlo.
  final String descripcion;
}

/// Paso de un guion con todo su detalle.
@immutable
class PasoGuiado {
  /// Crea un paso.
  ///
  /// Args:
  ///   accion: qué hacer, en imperativo y sin ambigüedad.
  ///   ingredientes: cantidades que se usan en este paso.
  ///   fuego: intensidad del fuego u horno, si aplica.
  ///   minutos: duración que merece temporizador.
  ///   listoCuando: señal para saber que está en su punto.
  ///   porque: razón del paso.
  ///   error: error típico y cómo evitarlo.
  ///   mientras: qué adelantar durante la espera.
  ///   tecnica: nombre de la técnica del glosario.
  ///   higiene: buena práctica de higiene (solo paso a paso).
  ///   higieneCritica: aviso de seguridad que sale en todos los niveles.
  ///
  /// Throws:
  ///   ErrorDominio: si la acción está vacía o los minutos no son positivos.
  PasoGuiado({
    required String accion,
    List<String> ingredientes = const [],
    this.fuego,
    this.minutos,
    this.listoCuando,
    this.porque,
    this.error,
    this.mientras,
    this.tecnica,
    this.higiene,
    this.higieneCritica,
  }) : accion = textoObligatorio(accion, 'La acción del paso'),
       ingredientes = List.unmodifiable(ingredientes) {
    exigir(minutos == null || minutos! > 0, 'Los minutos deben ser positivos.');
  }

  /// Lee un paso en el formato compacto del guion.
  ///
  /// Args:
  ///   j: mapa con las claves a, i, f, m, c, w, e, p, t, h y hc.
  ///
  /// Returns:
  ///   El paso.
  ///
  /// Throws:
  ///   ErrorDominio: si falta la acción o un valor no tiene el tipo esperado.
  factory PasoGuiado.desdeJson(Map<String, Object?> j) => PasoGuiado(
    accion: _texto(j, 'a') ?? '',
    ingredientes: [for (final i in _lista(j, 'i')) '$i'],
    fuego: _texto(j, 'f'),
    minutos: _entero(j, 'm'),
    listoCuando: _texto(j, 'c'),
    porque: _texto(j, 'w'),
    error: _texto(j, 'e'),
    mientras: _texto(j, 'p'),
    tecnica: _texto(j, 't'),
    higiene: _texto(j, 'h'),
    higieneCritica: _texto(j, 'hc'),
  );

  /// Qué hacer.
  final String accion;

  /// Cantidades que se usan en este paso.
  final List<String> ingredientes;

  /// Intensidad del fuego u horno.
  final String? fuego;

  /// Duración con temporizador.
  final int? minutos;

  /// Señal de que está en su punto.
  final String? listoCuando;

  /// Por qué se hace así.
  final String? porque;

  /// Error típico.
  final String? error;

  /// Qué adelantar mientras tanto.
  final String? mientras;

  /// Técnica del glosario.
  final String? tecnica;

  /// Buena práctica de higiene.
  final String? higiene;

  /// Aviso de seguridad que se muestra siempre.
  final String? higieneCritica;

  /// Formato compacto, sin claves vacías.
  Map<String, Object> aJson() => {
    'a': accion,
    if (ingredientes.isNotEmpty) 'i': ingredientes,
    'f': ?fuego,
    'm': ?minutos,
    'c': ?listoCuando,
    'w': ?porque,
    'e': ?error,
    'p': ?mientras,
    't': ?tecnica,
    'h': ?higiene,
    'hc': ?higieneCritica,
  };
}

/// Fase de un guion: un bloque de pasos con su resumen.
@immutable
class FaseGuion {
  /// Crea una fase.
  ///
  /// Args:
  ///   titulo: nombre corto («Confitar»).
  ///   tiempo: duración orientativa en texto («25 min»).
  ///   resumen: la fase en una línea, para el recordatorio.
  ///   pasos: pasos de la fase, al menos uno.
  ///
  /// Throws:
  ///   ErrorDominio: si falta el título, el resumen o los pasos.
  FaseGuion({
    required String titulo,
    required this.tiempo,
    required String resumen,
    required List<PasoGuiado> pasos,
  }) : titulo = textoObligatorio(titulo, 'El título de la fase'),
       resumen = textoObligatorio(resumen, 'El resumen de la fase'),
       pasos = List.unmodifiable(pasos) {
    exigir(pasos.isNotEmpty, 'Cada fase necesita al menos un paso.');
  }

  /// Lee una fase en el formato compacto.
  ///
  /// Args:
  ///   j: mapa con las claves n, d, r y p.
  ///
  /// Returns:
  ///   La fase.
  ///
  /// Throws:
  ///   ErrorDominio: si el formato no es válido.
  factory FaseGuion.desdeJson(Map<String, Object?> j) => FaseGuion(
    titulo: _texto(j, 'n') ?? '',
    tiempo: _texto(j, 'd') ?? '',
    resumen: _texto(j, 'r') ?? '',
    pasos: [
      for (final p in _lista(j, 'p')) PasoGuiado.desdeJson(_mapa(p, 'paso')),
    ],
  );

  /// Nombre corto.
  final String titulo;

  /// Duración orientativa.
  final String tiempo;

  /// La fase en una línea.
  final String resumen;

  /// Pasos.
  final List<PasoGuiado> pasos;

  /// Formato compacto.
  Map<String, Object> aJson() => {
    'n': titulo,
    'd': tiempo,
    'r': resumen,
    'p': [for (final p in pasos) p.aJson()],
  };
}

/// Receta escrita por fases y pasos estructurados.
@immutable
class GuionReceta {
  /// Crea un guion.
  ///
  /// Args:
  ///   utensilios: lo que hay que tener a mano.
  ///   clave: el secreto del plato en una frase.
  ///   fases: fases en orden, al menos una.
  ///
  /// Throws:
  ///   ErrorDominio: si no hay fases.
  GuionReceta({this.utensilios, this.clave, required List<FaseGuion> fases})
    : fases = List.unmodifiable(fases) {
    exigir(fases.isNotEmpty, 'El guion necesita al menos una fase.');
  }

  /// Lee un guion guardado como JSON.
  ///
  /// Args:
  ///   texto: JSON con las claves u, o y f.
  ///
  /// Returns:
  ///   El guion.
  ///
  /// Throws:
  ///   ErrorDominio: si el texto no es un guion válido.
  factory GuionReceta.desdeTexto(String texto) {
    final Object? j;
    try {
      j = jsonDecode(texto);
    } on FormatException {
      throw const ErrorDominio('El guion de la receta no es JSON válido.');
    }
    final m = _mapa(j, 'guion');
    return GuionReceta(
      utensilios: _texto(m, 'u'),
      clave: _texto(m, 'o'),
      fases: [
        for (final f in _lista(m, 'f')) FaseGuion.desdeJson(_mapa(f, 'fase')),
      ],
    );
  }

  /// Utensilios.
  final String? utensilios;

  /// El secreto del plato.
  final String? clave;

  /// Fases en orden.
  final List<FaseGuion> fases;

  /// Todos los pasos, en orden.
  Iterable<PasoGuiado> get pasos => fases.expand((f) => f.pasos);

  /// Técnicas que usa, sin repetir.
  Set<String> get tecnicas => {for (final p in pasos) ?p.tecnica};

  /// Pasos como texto plano (nivel normal), para la lista simple de pasos.
  List<String> get pasosPlanos => [
    for (final p in pasos)
      p.minutos == null ? p.accion : '${p.accion} (${p.minutos} min)',
  ];

  /// Guion como JSON compacto.
  String aTexto() => jsonEncode({
    'u': ?utensilios,
    'o': ?clave,
    'f': [for (final f in fases) f.aJson()],
  });
}

/// Paso tal como se muestra a quien cocina, según su nivel.
@immutable
class PasoVisible {
  /// Crea un paso visible.
  const PasoVisible({
    required this.texto,
    this.fase,
    this.minutos,
    this.fuego,
    this.listoCuando,
    this.porque,
    this.error,
    this.mientras,
    this.tecnica,
    this.higiene,
    this.criticos = const [],
    this.ingredientes = const [],
    this.esPrevio = false,
  });

  /// Lo que hay que hacer.
  final String texto;

  /// Fase a la que pertenece, en el primer paso de cada fase.
  final String? fase;

  /// Duración con temporizador.
  final int? minutos;

  /// Fuego u horno.
  final String? fuego;

  /// Cuándo está listo.
  final String? listoCuando;

  /// Por qué.
  final String? porque;

  /// Error típico.
  final String? error;

  /// Qué hacer mientras.
  final String? mientras;

  /// Técnica del glosario.
  final String? tecnica;

  /// Buena práctica de higiene.
  final String? higiene;

  /// Avisos de seguridad, que se muestran en todos los niveles.
  final List<String> criticos;

  /// Cantidades de este paso.
  final List<String> ingredientes;

  /// Paso previo a la receta (aviso de alergias): no es un paso de
  /// ningún plato, no lleva ingredientes y no se numera como paso.
  final bool esPrevio;

  /// Duración como [Duration], si tiene.
  Duration? get duracion =>
      minutos == null ? null : Duration(minutes: minutos!);
}

/// Consejos sobre guardar lo que sobra («Si sobra, a la nevera…»).
final _deSobras = RegExp(r'^\s*si sobra', caseSensitive: false);

/// Pasos de un guion para un nivel de cocina.
///
/// En recordatorio sale una línea por fase con sus avisos de seguridad; en
/// normal, cada paso con fuego, tiempo y cuándo está listo; en paso a paso,
/// además el porqué, el error típico, qué adelantar, la técnica y la higiene.
/// Los avisos críticos salen siempre.
///
/// Args:
///   guion: receta estructurada.
///   nivel: nivel de quien cocina.
///
/// Returns:
///   Los pasos a mostrar, en orden.
List<PasoVisible> pasosParaNivel(GuionReceta guion, NivelCocina nivel) {
  // Cómo guardar lo que sobra no va en los pasos: se cuenta al terminar,
  // en «Recuerda», cuando ya se ha servido.
  String? sinSobras(String? t) => t != null && _deSobras.hasMatch(t) ? null : t;
  if (nivel == NivelCocina.recordatorio) {
    return [
      for (final f in guion.fases)
        PasoVisible(
          texto: f.resumen,
          fase: f.titulo,
          criticos: [for (final p in f.pasos) ?sinSobras(p.higieneCritica)],
        ),
    ];
  }
  final completo = nivel == NivelCocina.pasoAPaso;
  return [
    for (final f in guion.fases)
      for (final (i, p) in f.pasos.indexed)
        PasoVisible(
          texto: p.accion,
          fase: i == 0 ? f.titulo : null,
          minutos: p.minutos,
          fuego: p.fuego,
          listoCuando: p.listoCuando,
          porque: completo ? p.porque : null,
          error: completo ? p.error : null,
          mientras: completo ? p.mientras : null,
          tecnica: completo ? p.tecnica : null,
          higiene: completo ? sinSobras(p.higiene) : null,
          criticos: [?sinSobras(p.higieneCritica)],
          ingredientes: p.ingredientes,
        ),
  ];
}

/// Pasos de una receta sin guion: el texto tal cual.
///
/// Args:
///   pasos: pasos en texto.
///
/// Returns:
///   Un paso visible por línea.
List<PasoVisible> pasosSencillos(List<String> pasos) => [
  for (final p in pasos) PasoVisible(texto: p),
];

/// Paso previo cuando en la mesa hay alergias.
///
/// Cocinar para un alérgico exige evitar la contaminación cruzada aunque la
/// receta no lleve el alérgeno: superficies y utensilios limpios, su ración
/// primero y aparte, y nada de aceite o agua reutilizados.
///
/// Args:
///   alergenos: alergias de quienes comen.
///   recetaLleva: alérgenos que contiene la receta.
///
/// Returns:
///   El paso de higiene, o null si nadie tiene alergias.
PasoVisible? pasoAlergias(Set<Alergeno> alergenos, Set<Alergeno> recetaLleva) {
  if (alergenos.isEmpty) return null;
  final nombres = [for (final a in alergenos) a.etiqueta.toLowerCase()]..sort();
  final enLaReceta = alergenos.intersection(recetaLleva);
  return PasoVisible(
    esPrevio: true,
    texto:
        'Hay alergia a ${_enumerar(nombres)} en la mesa. Antes de empezar, '
        'lávate las manos y limpia la encimera, la tabla y los utensilios.',
    fase: 'Antes de empezar',
    criticos: [
      if (enLaReceta.isNotEmpty)
        'Esta receta lleva ${_enumerar([for (final a in enLaReceta) a.etiqueta.toLowerCase()])}: '
            'prepara la ración de quien es alérgico aparte, antes que la '
            'del resto, con sus propios utensilios.',
      'No reutilices aceite, agua de cocción ni utensilios que hayan tocado '
          'el alérgeno. Tapa su plato y sírvelo el primero.',
    ],
    higiene:
        'Revisa la etiqueta de cada producto envasado: los alérgenos se '
        'esconden en caldos, salsas y embutidos.',
  );
}

String _enumerar(List<String> v) => v.length <= 1
    ? v.join()
    : '${v.sublist(0, v.length - 1).join(', ')} y ${v.last}';

String? _texto(Map<String, Object?> j, String clave) {
  final v = j[clave];
  if (v == null) return null;
  if (v is! String) {
    throw ErrorDominio('El campo «$clave» del guion debe ser texto.');
  }
  return v.trim().isEmpty ? null : v.trim();
}

int? _entero(Map<String, Object?> j, String clave) {
  final v = j[clave];
  if (v == null) return null;
  if (v is! int) {
    throw ErrorDominio('El campo «$clave» del guion debe ser un número.');
  }
  return v;
}

List<Object?> _lista(Map<String, Object?> j, String clave) {
  final v = j[clave];
  if (v == null) return const [];
  if (v is! List) {
    throw ErrorDominio('El campo «$clave» del guion debe ser una lista.');
  }
  return v;
}

Map<String, Object?> _mapa(Object? v, String que) {
  if (v is! Map<String, Object?>) {
    throw ErrorDominio('El $que del guion no tiene el formato esperado.');
  }
  return v;
}
