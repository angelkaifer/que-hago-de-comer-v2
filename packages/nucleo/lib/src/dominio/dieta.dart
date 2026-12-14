import 'package:meta/meta.dart';

import 'dia.dart';
import 'error_dominio.dart';
import 'ingrediente.dart';
import 'momento.dart';

/// Tipos de dieta que puede seguir un comensal.
enum TipoDieta {
  /// Sin carne ni pescado.
  vegetariana('Vegetariana'),

  /// Sin ningún producto animal.
  vegana('Vegana'),

  /// Sin cerdo.
  sinCerdo('Sin cerdo'),

  /// Sin gluten (por elección; la celiaquía se marca como alergia).
  sinGluten('Sin gluten'),

  /// Sin lactosa (por elección; la alergia se marca como alergia).
  sinLactosa('Sin lactosa');

  const TipoDieta(this.etiqueta);

  /// Nombre para mostrar.
  final String etiqueta;

  /// Es una decisión alimenticia de la persona (religión, ética…), no
  /// una alergia: vegetariana, vegana y sin cerdo. Sin gluten y sin
  /// lactosa no se ofrecen como decisión porque ya están en los
  /// alérgenos (gluten y lácteos); los valores se conservan para los
  /// datos y filtros que ya los usan.
  bool get esDecision => switch (this) {
    TipoDieta.vegetariana || TipoDieta.vegana || TipoDieta.sinCerdo => true,
    TipoDieta.sinGluten || TipoDieta.sinLactosa => false,
  };

  /// Decisiones alimenticias que se ofrecen por comensal.
  static const decisiones = [
    TipoDieta.vegetariana,
    TipoDieta.vegana,
    TipoDieta.sinCerdo,
  ];
}

/// Dieta creada por la familia para un comensal concreto.
///
/// Quien decide seguirla sigue usando la app y la app le ayuda: un plato
/// no se le propone si lleva un ingrediente que su dieta evita (según el
/// texto apuntado en la receta) o si no cumple una decisión exigida.
@immutable
class DietaPropia {
  /// Crea una dieta propia.
  ///
  /// Args:
  ///   comensalId: de quién es la dieta.
  ///   nombre: nombre que le pone la familia, no vacío.
  ///   evitar: ingredientes que evita, en texto libre («cebolla»…).
  ///   exige: decisiones que el plato debe cumplir además.
  ///
  /// Throws:
  ///   ErrorDominio: si el nombre está vacío.
  DietaPropia({
    required this.comensalId,
    required String nombre,
    List<String> evitar = const [],
    Set<TipoDieta> exige = const {},
  }) : nombre = textoObligatorio(nombre, 'El nombre de la dieta'),
       evitar = List.unmodifiable(
         evitar.map((e) => e.trim()).where((e) => e.isNotEmpty),
       ),
       exige = Set.unmodifiable(exige);

  /// Comensal de la dieta.
  final int comensalId;

  /// Nombre visible.
  final String nombre;

  /// Ingredientes que evita, tal cual se escribieron.
  final List<String> evitar;

  /// Decisiones que el plato debe cumplir.
  final Set<TipoDieta> exige;

  /// Indica si un plato encaja en esta dieta según lo apuntado.
  ///
  /// Args:
  ///   ingredientes: textos de ingrediente de la receta.
  ///   dietasQueCumple: decisiones que la receta declara cumplir.
  ///
  /// Returns:
  ///   false si algún ingrediente evitado aparece en la receta o falta
  ///   una decisión exigida.
  bool admite({
    required Iterable<String> ingredientes,
    required Set<TipoDieta> dietasQueCumple,
  }) {
    if (!dietasQueCumple.containsAll(exige)) return false;
    final lineas = [for (final i in ingredientes) normalizar(i)];
    for (final evitado in evitar) {
      final termino = normalizar(evitado);
      if (termino.isEmpty) continue;
      // Sinónimos de cocina que la familia no tiene por qué escribir:
      // evitar «cebolla» también evita cebolleta y chalota según lo
      // apuntado en la receta.
      for (final t in [termino, ...?_sinonimosEvitar[termino]]) {
        final patron = RegExp('(^|[^a-zñ])${RegExp.escape(t)}s?(\$|[^a-zñ])');
        if (lineas.any(patron.hasMatch)) return false;
      }
    }
    return true;
  }

  /// Datos para guardar.
  Map<String, Object?> aDatos() => {
    'comensal': comensalId,
    'nombre': nombre,
    'evitar': evitar,
    'exige': [for (final t in exige) t.name],
  };

  /// Lee una dieta propia guardada, o null si no cuadra.
  static DietaPropia? desde(Map<String, Object?> datos) {
    try {
      return DietaPropia(
        comensalId: datos['comensal']! as int,
        nombre: datos['nombre']! as String,
        evitar: [
          for (final e in datos['evitar'] as List<Object?>? ?? const [])
            e! as String,
        ],
        exige: {
          for (final e in datos['exige'] as List<Object?>? ?? const [])
            TipoDieta.values.byName(e! as String),
        },
      );
    } on Object {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is DietaPropia &&
      other.comensalId == comensalId &&
      other.nombre == nombre &&
      other.evitar.join('|') == evitar.join('|') &&
      other.exige.length == exige.length &&
      other.exige.containsAll(exige);

  @override
  int get hashCode =>
      Object.hash(comensalId, nombre, Object.hashAll(evitar), exige.length);
}

/// Sinónimos que se evitan junto al término escrito en una dieta propia.
const _sinonimosEvitar = <String, List<String>>{
  'cebolla': ['cebolleta', 'chalota', 'cebolla larga'],
  'ajo': ['ajete', 'ajo tierno'],
  'pimiento': ['pimiento verde', 'pimiento rojo', 'morron'],
  'tomate': ['tomate triturado', 'tomate frito', 'cherry'],
  'queso': ['mozzarella', 'parmesano', 'feta', 'burrata'],
  'leche': ['nata', 'yogur', 'mantequilla'],
  'cerdo': ['jamon', 'chorizo', 'panceta', 'bacon', 'morcilla'],
  'pescado': ['atun', 'bacalao', 'merluza', 'salmon', 'anchoa'],
  'azucar': ['miel', 'sirope', 'panela'],
};

/// Cómo de estricta es una dieta.
enum Flexibilidad {
  /// Filtra siempre.
  estricta,

  /// Se relaja en fines de semana (si se marca) y en días especiales.
  flexible,
}

/// Día (o comida concreta) en que las dietas flexibles se relajan.
@immutable
class DiaEspecial {
  /// Crea un día especial.
  ///
  /// Args:
  ///   dia: fecha.
  ///   momento: comida o cena concreta, o null para todo el día.
  ///   motivo: celebración, imposibilidad…
  const DiaEspecial({required this.dia, this.momento, this.motivo});

  /// Fecha.
  final Dia dia;

  /// Momento concreto o null para todo el día.
  final Momento? momento;

  /// Motivo opcional.
  final String? motivo;

  /// Indica si cubre un día y momento.
  bool cubre(Dia otroDia, Momento otroMomento) =>
      dia == otroDia && (momento == null || momento == otroMomento);
}

/// Dieta que sigue un comensal.
@immutable
class Dieta {
  /// Crea una dieta.
  ///
  /// Args:
  ///   tipo: tipo de dieta.
  ///   flexibilidad: estricta o flexible.
  ///   libreFinesDeSemana: si es flexible, se relaja sábados y domingos.
  ///   desde: primer día en que se sigue, o null si no tiene inicio.
  ///   hasta: último día en que se sigue, o null si no tiene fin.
  ///
  /// Throws:
  ///   ErrorDominio: si [hasta] es anterior a [desde].
  Dieta({
    required this.tipo,
    this.flexibilidad = Flexibilidad.estricta,
    this.libreFinesDeSemana = false,
    this.desde,
    this.hasta,
  }) {
    exigir(
      desde == null || hasta == null || desde!.compareTo(hasta!) <= 0,
      'La dieta no puede terminar antes de empezar.',
    );
  }

  /// Tipo de dieta.
  final TipoDieta tipo;

  /// Estricta o flexible.
  final Flexibilidad flexibilidad;

  /// Solo cuenta si la dieta es flexible.
  final bool libreFinesDeSemana;

  /// Primer día programado, o null.
  final Dia? desde;

  /// Último día programado, o null.
  final Dia? hasta;

  /// Indica si la dieta está programada para un día.
  ///
  /// Fuera de sus fechas la dieta no cuenta: ni filtra ni resta puntos.
  ///
  /// Args:
  ///   dia: día a comprobar.
  ///
  /// Returns:
  ///   true si el día está dentro de [desde]–[hasta] (extremos incluidos).
  bool vigenteEn(Dia dia) =>
      (desde == null || desde!.compareTo(dia) <= 0) &&
      (hasta == null || dia.compareTo(hasta!) <= 0);

  /// Indica si la dieta filtra en un día y momento.
  ///
  /// Una dieta estricta filtra siempre. Una flexible no filtra en fin de
  /// semana (si se marcó) ni en un día especial.
  ///
  /// Args:
  ///   dia: día de la comida.
  ///   momento: comida o cena.
  ///   especiales: días especiales apuntados.
  ///
  /// Returns:
  ///   true si la receta debe cumplir la dieta.
  bool filtraEn(Dia dia, Momento momento, Iterable<DiaEspecial> especiales) {
    if (flexibilidad == Flexibilidad.estricta) return true;
    if (libreFinesDeSemana && dia.esFinDeSemana) return false;
    return !especiales.any((e) => e.cubre(dia, momento));
  }

  @override
  bool operator ==(Object other) =>
      other is Dieta &&
      other.tipo == tipo &&
      other.flexibilidad == flexibilidad &&
      other.libreFinesDeSemana == libreFinesDeSemana &&
      other.desde == desde &&
      other.hasta == hasta;

  @override
  int get hashCode =>
      Object.hash(tipo, flexibilidad, libreFinesDeSemana, desde, hasta);
}
