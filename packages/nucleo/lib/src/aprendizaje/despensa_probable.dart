import 'dart:math' as math;

import '../dominio/despensa.dart';
import '../dominio/dia.dart';
import '../dominio/ingrediente.dart';
import '../dominio/receta.dart';

/// Días que suele durar un ingrediente en casa, por su nombre.
///
/// Es una aproximación para que la probabilidad baje sola: el pescado
/// fresco se acaba en un par de días; las lentejas, en meses.
const _vidaUtil = <int, List<String>>{
  2: [
    'merluza',
    'dorada',
    'lubina',
    'sardina',
    'gamba',
    'mejillon',
    'almeja',
    'calamar',
    'salmon',
    'bacalao fresco',
    'pescado',
    'pan',
  ],
  4: [
    'pollo',
    'ternera',
    'cerdo',
    'pavo',
    'cordero',
    'carne picada',
    'lechuga',
    'espinaca',
    'acelga',
    'champiñon',
    'perejil',
    'cilantro',
    'menta',
    'aguacate',
    'platano',
    'fresa',
    'mango',
    'papaya',
    'nata',
  ],
  8: [
    'tomate',
    'pepino',
    'calabacin',
    'berenjena',
    'pimiento',
    'pimiento rojo',
    'judia verde',
    'brocoli',
    'coliflor',
    'leche',
    'puerro',
    'apio',
    'limon',
    'tofu',
    'morcilla',
  ],
  15: [
    'zanahoria',
    'calabaza',
    'queso',
    'yogur',
    'chorizo',
    'panceta',
    'jamon',
    'mantequilla',
  ],
  25: ['huevo', 'patata', 'cebolla', 'ajo'],
};

/// Días que suele durar un ingrediente base en casa.
///
/// Args:
///   base: ingrediente base.
///
/// Returns:
///   Días hasta que la probabilidad de tenerlo baja a la mitad: los
///   básicos y la despensa seca duran un año.
int vidaUtilDias(IngredienteBase base) {
  // Lo fresco manda sobre lo básico: el perejil y el ajo son básicos
  // de la casa, pero no duran un año en la nevera.
  for (final MapEntry(key: dias, value: nombres) in _vidaUtil.entries) {
    if (nombres.contains(base.nombre)) return dias;
  }
  if (base.basico) return 365;
  return 180;
}

/// Qué tan seguro es tener un ingrediente.
enum Certeza {
  /// Probabilidad ≥ 0,7.
  segura,

  /// Entre 0,3 y 0,7: conviene preguntar.
  dudosa,

  /// Por debajo de 0,3, o sin datos.
  falta,
}

/// La despensa probable de una casa: qué hay, con qué probabilidad y qué
/// conviene preguntar.
///
/// No hace falta «escanear» la casa. Se parte de lo que la familia dice
/// tener siempre, se suma lo que entra (ticket, compra dictada) y se resta lo
/// que sale (lo cocinado y el paso del tiempo, según lo que dura cada
/// ingrediente). Cuando algo importa para decidir y no se sabe, se pregunta
/// una sola cosa.
class DespensaProbable {
  /// Calcula la despensa de un día.
  ///
  /// Args:
  ///   articulos: lo guardado en la despensa.
  ///   catalogo: ingredientes base.
  ///   hoy: día de cálculo.
  DespensaProbable({
    required List<ArticuloDespensa> articulos,
    required Iterable<IngredienteBase> catalogo,
    required Dia hoy,
  }) {
    final bases = {for (final b in catalogo) b.id: b};
    for (final a in articulos) {
      final base = bases[a.baseId];
      if (base == null) continue;
      final dias = math.max(0, hoy.diasDesde(a.fecha));
      _p[a.baseId] = switch (a.estado) {
        EstadoDespensa.siempre => a.confianza,
        EstadoDespensa.noTengo =>
          // Pasado un tiempo, «no tengo» deja de ser seguro: quizá se compró.
          dias > vidaUtilDias(base) ? 0.2 : a.confianza,
        EstadoDespensa.tengo =>
          a.confianza * math.pow(0.5, dias / vidaUtilDias(base)).toDouble(),
      };
      _articulos[a.baseId] = a;
    }
  }

  final Map<int, double> _p = {};
  final Map<int, ArticuloDespensa> _articulos = {};

  /// Probabilidad de tener un ingrediente base, o null si no se sabe nada.
  ///
  /// Args:
  ///   baseId: ingrediente base.
  ///
  /// Returns:
  ///   De 0 a 1, o null.
  double? probabilidad(int baseId) => _p[baseId];

  /// Lo último guardado de un ingrediente base.
  ///
  /// Args:
  ///   baseId: ingrediente base.
  ///
  /// Returns:
  ///   El artículo, o null.
  ArticuloDespensa? articulo(int baseId) => _articulos[baseId];

  /// Ingredientes con algún dato.
  Iterable<int> get conocidos => _p.keys;

  /// Certeza de tener un ingrediente.
  ///
  /// Args:
  ///   baseId: ingrediente base.
  ///
  /// Returns:
  ///   Segura, dudosa o falta (sin datos cuenta como falta).
  Certeza certeza(int baseId) {
    final p = _p[baseId] ?? 0;
    return p >= 0.7
        ? Certeza.segura
        : p >= 0.3
        ? Certeza.dudosa
        : Certeza.falta;
  }

  /// Cuánto de una receta se puede hacer con lo que hay.
  ///
  /// Args:
  ///   receta: receta con ingredientes enlazados al catálogo.
  ///
  /// Returns:
  ///   Media de las probabilidades de sus ingredientes base (0 a 1), o null
  ///   si la receta no tiene ninguno enlazado.
  double? cobertura(Receta receta) {
    final bases = receta.bases;
    if (bases.isEmpty) return null;
    return bases.map((b) => _p[b] ?? 0).reduce((a, b) => a + b) / bases.length;
  }

  /// Ingredientes base de una receta que probablemente faltan.
  ///
  /// Args:
  ///   receta: receta.
  ///
  /// Returns:
  ///   Los que tienen certeza «falta».
  List<int> faltan(Receta receta) => [
    for (final b in receta.bases)
      if (certeza(b) == Certeza.falta) b,
  ];

  /// La pregunta más útil para decidir: el ingrediente dudoso que aparece en
  /// más recetas candidatas.
  ///
  /// Args:
  ///   candidatas: recetas que se están valorando hoy.
  ///
  /// Returns:
  ///   El ingrediente base por el que preguntar, o null si no hay dudas.
  int? pregunta(Iterable<Receta> candidatas) {
    final veces = <int, int>{};
    for (final r in candidatas) {
      for (final b in r.bases) {
        if (certeza(b) == Certeza.dudosa) veces[b] = (veces[b] ?? 0) + 1;
      }
    }
    if (veces.isEmpty) return null;
    final orden = veces.entries.toList()
      ..sort((a, b) {
        final c = b.value.compareTo(a.value);
        // A igualdad, la más cercana a 0,5: es donde más se aprende.
        return c != 0
            ? c
            : ((_p[a.key]! - 0.5).abs()).compareTo((_p[b.key]! - 0.5).abs());
      });
    return orden.first.key;
  }
}

/// Lo que cambia en la despensa al cocinar una receta.
///
/// Args:
///   receta: receta cocinada.
///   actual: despensa antes de cocinar.
///   hoy: día.
///   catalogo: ingredientes base; los básicos (sal, aceite, agua) no se
///     gastan al cocinar una vez.
///
/// Returns:
///   Artículos a guardar: lo que no es «siempre» ni básico pasa a «quizá
///   queda algo».
List<ArticuloDespensa> trasCocinar(
  Receta receta,
  DespensaProbable actual,
  Dia hoy, {
  Iterable<IngredienteBase> catalogo = const [],
}) {
  final basicos = {
    for (final b in catalogo)
      if (b.basico) b.id,
  };
  return [
    for (final b in receta.bases)
      if (actual.articulo(b)?.estado != EstadoDespensa.siempre &&
          !basicos.contains(b))
        ArticuloDespensa(
          baseId: b,
          estado: EstadoDespensa.tengo,
          fecha: hoy,
          fuente: FuenteDespensa.cocinado,
          confianza: 0.3,
        ),
  ];
}

/// Ingredientes base que aparecen en un texto de compra o en un ticket.
///
/// Sirve para «He comprado pollo, tomates y huevos» (escrito o dictado con
/// el teclado) y para las líneas de un ticket leídas con OCR, que vienen en
/// mayúsculas y abreviadas («PECHUGA POLLO», «HUEVOS L 12»).
///
/// Args:
///   texto: texto libre o ticket.
///   catalogo: ingredientes base.
///
/// Returns:
///   Los ingredientes base encontrados, sin repetir.
Set<int> ingredientesEnCompra(
  String texto,
  Iterable<IngredienteBase> catalogo,
) {
  final partes = texto
      .split(RegExp(r'[\n,;]|\by\b|\be\b', caseSensitive: false))
      .map((p) => p.replaceAll(RegExp(r'[0-9.,€x%*]+'), ' ').trim())
      .where((p) => p.isNotEmpty);
  return {for (final p in partes) ?reconocerIngrediente(p, catalogo)};
}
