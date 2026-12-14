import 'package:meta/meta.dart';

import '../dominio/comensal.dart';
import '../dominio/dia.dart';
import '../dominio/dieta.dart';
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

/// Sale barato y la familia declaró presupuesto ajustado.
final class Barato extends Motivo {
  /// Crea el motivo.
  const Barato();
}

/// Cambia de grupo respecto a los últimos días.
final class VariaGrupo extends Motivo {
  /// Crea el motivo.
  const VariaGrupo();
}

/// Encaja con lo que la familia contó en «Alimentar lo que la app
/// aprende» (picante, texturas, platos de siempre…).
final class ContadoEnCasa extends Motivo {
  /// Crea el motivo con su explicación en llano.
  const ContadoEnCasa(this.texto);

  /// Por qué encaja, en palabras de la casa.
  final String texto;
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

/// Apartado «un plato aparte» para quien no encaja en las ideas
/// principales: una persona o varias que comparten plato aparte.
///
/// Si ninguna de las tres ideas principales vale para un comensal por
/// su alergia o su decisión estricta, se le dan sus tres opciones con
/// la misma presentación que las principales. Si un mismo plato vale
/// para dos comensales excluidos, comparten apartado: no se hacen
/// platos distintos pudiendo compartir.
@immutable
class PlatoAparte {
  /// Crea el apartado.
  ///
  /// Args:
  ///   comensalesIds: para quiénes es el plato aparte.
  ///   nombres: sus nombres, en el mismo orden.
  ///   propuestas: sus opciones (hasta tres), con foto como las demás.
  PlatoAparte({
    required List<int> comensalesIds,
    required List<String> nombres,
    required List<Propuesta> propuestas,
  }) : comensalesIds = List.unmodifiable(comensalesIds),
       nombres = List.unmodifiable(nombres),
       propuestas = List.unmodifiable(propuestas);

  /// Para quiénes es el plato aparte.
  final List<int> comensalesIds;

  /// Sus nombres.
  final List<String> nombres;

  /// Sus opciones, hasta tres.
  final List<Propuesta> propuestas;

  /// Primer comensal del apartado.
  int get comensalId => comensalesIds.first;

  /// Nombre del primer comensal.
  String get nombre => nombres.first;

  /// Primera opción del apartado.
  Propuesta get propuesta => propuestas.first;
}

/// Quien encaja en la común sin necesitar plato aparte.
///
/// Una persona con alergia o decisión estricta para la que alguna de
/// las ideas principales sí vale: se le dice junto a la común, por su
/// nombre, qué puede comer, para que no parezca olvidada ni se le
/// duplique un apartado que no necesita.
@immutable
class EncajaEnComun {
  /// Crea el encaje.
  const EncajaEnComun({required this.nombre, required this.titulos});

  /// Nombre del comensal, tal cual lo escribió la familia.
  final String nombre;

  /// Ideas principales que sí puede comer, en orden.
  final List<String> titulos;
}

/// Resultado del motor: propuestas y por qué se descartó el resto.
@immutable
class ResultadoPropuestas {
  /// Crea el resultado.
  const ResultadoPropuestas({
    required this.propuestas,
    required this.descartes,
    this.apartes = const [],
    this.encajanEnComun = const [],
    this.destacadaParaTodosId,
  });

  /// Hasta tres propuestas principales de grupos distintos.
  final List<Propuesta> propuestas;

  /// Recetas descartadas por cada filtro (cuenta el primero que aplica).
  final Map<Filtro, int> descartes;

  /// Apartados de plato aparte para quien no encaja en las principales.
  final List<PlatoAparte> apartes;

  /// Quienes, con alergia o decisión, sí encajan en alguna principal.
  final List<EncajaEnComun> encajanEnComun;

  /// Plato principal que gusta y podrían comer todos, si lo hay: va el
  /// primero y se destaca con borde dorado.
  final int? destacadaParaTodosId;

  /// Primer apartado, si lo hay.
  PlatoAparte? get aparte => apartes.firstOrNull;

  /// Filtro que más recetas descartó, para explicar un resultado vacío.
  Filtro? get filtroPrincipal => descartes.isEmpty
      ? null
      : (descartes.entries.toList()..sort((a, b) => b.value - a.value))
            .first
            .key;
}

/// Si un comensal es un caso especial habitual: alergia o decisión
/// estricta vigente (sin cerdo, vegetariana, vegana, sin gluten…).
///
/// Args:
///   comensal: persona a mirar.
///   dia: día de la comida.
///
/// Returns:
///   true si su plato puede necesitar ir aparte.
bool esCasoEspecial(Comensal comensal, Dia dia) =>
    comensal.tieneAlergias ||
    comensal.dietas.any(
      (d) => d.flexibilidad == Flexibilidad.estricta && d.vigenteEn(dia),
    );

/// Cuántos platos se pueden cocinar a la vez en esta casa.
///
/// De manera general, dos (el común y un aparte). Si entre los
/// comensales habituales hay más de dos casos especiales, el límite
/// crece para que nadie se quede sin su plato: el común más uno por
/// cada caso especial.
///
/// Args:
///   habituales: comensales que comen en casa habitualmente.
///   dia: día de la comida.
///
/// Returns:
///   El límite de platos a la vez, como mínimo dos.
int limitePlatos(List<Comensal> habituales, Dia dia) {
  final especiales = habituales.where((c) => esCasoEspecial(c, dia)).length;
  return especiales > 2 ? especiales + 1 : 2;
}
