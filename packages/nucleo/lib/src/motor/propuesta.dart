import 'package:meta/meta.dart';

import '../dominio/receta.dart';

/// Razón que explica una propuesta (R5).
sealed class Motivo {
  const Motivo();
}

/// A alguien que come le gusta el plato.
final class LeGusta extends Motivo {
  /// Crea el motivo.
  const LeGusta(this.nombres);

  /// Nombres de quienes lo disfrutan.
  final List<String> nombres;
}

/// Hace tiempo que no se cocina.
final class HaceTiempo extends Motivo {
  /// Crea el motivo.
  const HaceTiempo(this.dias);

  /// Días desde la última vez.
  final int dias;
}

/// Nunca se ha cocinado.
final class NuncaHecha extends Motivo {
  /// Crea el motivo.
  const NuncaHecha();
}

/// Esta semana va por detrás en disfrute y este plato le gusta.
final class LeToca extends Motivo {
  /// Crea el motivo.
  const LeToca(this.nombre);

  /// Comensal al que le toca.
  final String nombre;
}

/// En casa está casi todo lo que hace falta.
final class EnCasa extends Motivo {
  /// Crea el motivo.
  const EnCasa();
}

/// Es plato de esta época del año.
final class DeTemporada extends Motivo {
  /// Crea el motivo.
  const DeTemporada();
}

/// Sencillo para quien cocina hoy.
final class Facil extends Motivo {
  /// Crea el motivo.
  const Facil();
}

/// Variedad: este tipo de plato va por debajo de lo habitual.
final class FaltaTipo extends Motivo {
  /// Crea el motivo.
  const FaltaTipo();
}

/// Cambia de grupo respecto a los últimos días.
final class VariaGrupo extends Motivo {
  /// Crea el motivo.
  const VariaGrupo();
}

/// Receta propuesta con su puntuación y sus motivos.
@immutable
class Propuesta {
  /// Crea una propuesta.
  const Propuesta({
    required this.receta,
    required this.puntuacion,
    required this.motivos,
    this.paraProbar = false,
    this.preguntar = const [],
  });

  /// Novedad propuesta porque la familia parece cansada de lo de siempre.
  final bool paraProbar;

  /// Ingredientes dudosos de la despensa por los que conviene preguntar.
  final List<int> preguntar;

  /// Copia marcada como «Para probar».
  ///
  /// Returns:
  ///   La propuesta con [paraProbar] y el motivo «nunca la habéis hecho».
  Propuesta comoNovedad() => Propuesta(
    receta: receta,
    puntuacion: puntuacion,
    motivos: [
      const NuncaHecha(),
      ...motivos.whereType<LeGusta>(),
    ].take(2).toList(),
    paraProbar: true,
    preguntar: preguntar,
  );

  /// Receta propuesta.
  final Receta receta;

  /// Suma de pesos (R3).
  final double puntuacion;

  /// Motivos en orden de importancia, como mucho dos.
  final List<Motivo> motivos;
}

/// Filtros duros (R2) que pueden descartar una receta.
enum Filtro {
  /// Contiene un alérgeno de alguien que come.
  alergeno,

  /// No cumple una dieta que filtra ese día.
  dieta,

  /// Lleva un ingrediente que alguien no come.
  ingredienteRechazado,

  /// Alérgenos sin revisar y alguien que come tiene alergias.
  alergenosSinRevisar,

  /// Tarda más del tiempo disponible.
  tiempo,

  /// Ya se comió ese día.
  yaComidaHoy,

  /// Ya se mostró en esta sesión.
  yaMostrada,

  /// Hay un resto de esta receta en la nevera: se ofrece aparte.
  conResto,
}

/// Plato aparte para el comensal que no encaja en la recomendación común.
///
/// La recomendación común es para toda la familia; si a alguien no le
/// encaja (por su alergia, su restricción o su dieta), se le propone un
/// plato propio, seguro para esa persona según lo apuntado, sin obligar
/// al resto a comer lo mismo ni a esa persona a quedarse sin plato.
@immutable
class PlatoAparte {
  /// Crea el plato aparte.
  const PlatoAparte({
    required this.comensalId,
    required this.nombre,
    required this.propuesta,
  });

  /// Comensal para quien es el plato aparte.
  final int comensalId;

  /// Su nombre, para decirlo en llano.
  final String nombre;

  /// Plato propuesto solo para esa persona.
  final Propuesta propuesta;
}

/// Resultado del motor: propuestas y por qué se descartó el resto.
@immutable
class ResultadoPropuestas {
  /// Crea el resultado.
  const ResultadoPropuestas({
    required this.propuestas,
    required this.descartes,
    this.aparte,
  });

  /// Hasta tres propuestas comunes de grupos distintos.
  final List<Propuesta> propuestas;

  /// Plato aparte para quien no encaja en la común, si lo hay.
  final PlatoAparte? aparte;

  /// Recetas descartadas por cada filtro (cuenta el primero que aplica).
  final Map<Filtro, int> descartes;

  /// Filtro que más recetas descartó, para explicar un resultado vacío.
  Filtro? get filtroPrincipal => descartes.isEmpty
      ? null
      : (descartes.entries.toList()..sort((a, b) => b.value - a.value))
            .first
            .key;
}
