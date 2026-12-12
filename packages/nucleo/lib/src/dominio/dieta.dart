import 'package:meta/meta.dart';

import 'dia.dart';
import 'error_dominio.dart';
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
}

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
