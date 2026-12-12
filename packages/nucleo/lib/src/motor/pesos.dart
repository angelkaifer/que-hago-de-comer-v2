import 'package:meta/meta.dart';

import '../dominio/error_dominio.dart';

/// Pesos y ventanas de las reglas de puntuación (R3). Todos en un solo sitio.
@immutable
class Pesos {
  /// Crea un juego de pesos.
  const Pesos({
    this.leGustaReceta = 3,
    this.noLeGustaReceta = -4,
    this.leGustaIngrediente = 1,
    this.noLeGustaIngrediente = -2,
    this.topeIngredientesPorComensal = -6,
    this.platoReciente = -10,
    this.diasPlatoReciente = 7,
    this.divisorOlvidado = 3,
    this.topeOlvidado = 10,
    this.nuncaCocinada = 4,
    this.grupoRepetido = -5,
    this.diasGrupoRepetido = 2,
    this.ingredienteRepetido = -3,
    this.dietaRelajadaIncumplida = -3,
    this.estiloRepetido = -4,
    this.diasEstiloRepetido = 1,
    this.tecnicaRepetidaHoy = -3,
    this.gustoFamilia = 8,
    this.leToca = 1.2,
    this.calibracion = 4,
    this.novedad = 8,
    this.temporadaSi = 1,
    this.temporadaNo = -2,
    this.despensaMax = 3,
    this.exigenteParaNovato = -2,
  });

  /// Escala de la combinación justa de afinidades (−1 a +1) a puntos.
  final double gustoFamilia;

  /// Peso por turno a partir del cual se dice «esta semana le toca a…».
  final double leToca;

  /// Escala del impulso a tipos de plato que van por debajo.
  final double calibracion;

  /// Escala del premio de exploración para «Para probar».
  final double novedad;

  /// Plato de la temporada actual.
  final double temporadaSi;

  /// Plato de la otra temporada (un caldo en agosto).
  final double temporadaNo;

  /// Lo más que suma tener en casa todo lo necesario (solo con despensa).
  final double despensaMax;

  /// Plato exigente cuando quien cocina quiere los pasos detallados.
  final double exigenteParaNovato;

  /// Pesos por defecto del PRD.
  static const porDefecto = Pesos();

  /// Mínimo y máximo de días configurables para repetir plato o grupo.
  static const rangoDias = (min: 0, max: 30);

  /// Copia los pesos con otras ventanas de variedad (HU-17).
  ///
  /// Args:
  ///   plato: días antes de repetir un plato.
  ///   grupo: días antes de repetir un grupo.
  ///
  /// Returns:
  ///   Los mismos pesos con las ventanas cambiadas.
  ///
  /// Throws:
  ///   ErrorDominio: si algún valor está fuera de [rangoDias].
  Pesos conDias({required int plato, required int grupo}) {
    for (final d in [plato, grupo]) {
      exigir(
        d >= rangoDias.min && d <= rangoDias.max,
        'Los días deben estar entre ${rangoDias.min} y ${rangoDias.max}.',
      );
    }
    return Pesos(
      leGustaReceta: leGustaReceta,
      noLeGustaReceta: noLeGustaReceta,
      leGustaIngrediente: leGustaIngrediente,
      noLeGustaIngrediente: noLeGustaIngrediente,
      topeIngredientesPorComensal: topeIngredientesPorComensal,
      platoReciente: platoReciente,
      diasPlatoReciente: plato,
      divisorOlvidado: divisorOlvidado,
      topeOlvidado: topeOlvidado,
      nuncaCocinada: nuncaCocinada,
      grupoRepetido: grupoRepetido,
      diasGrupoRepetido: grupo,
      ingredienteRepetido: ingredienteRepetido,
      dietaRelajadaIncumplida: dietaRelajadaIncumplida,
      estiloRepetido: estiloRepetido,
      diasEstiloRepetido: diasEstiloRepetido,
      tecnicaRepetidaHoy: tecnicaRepetidaHoy,
      gustoFamilia: gustoFamilia,
      leToca: leToca,
      calibracion: calibracion,
      novedad: novedad,
      temporadaSi: temporadaSi,
      temporadaNo: temporadaNo,
      despensaMax: despensaMax,
      exigenteParaNovato: exigenteParaNovato,
    );
  }

  /// El mismo estilo (cuchara, italiana…) se comió hace poco.
  final int estiloRepetido;

  /// Días hacia atrás en que cuenta un estilo repetido (1 = hoy y ayer).
  final int diasEstiloRepetido;

  /// La otra comida de hoy usó la misma técnica (frito y frito).
  final int tecnicaRepetidaHoy;

  /// A un presente le gusta la receta.
  final int leGustaReceta;

  /// A un presente no le gusta la receta.
  final int noLeGustaReceta;

  /// Por cada ingrediente que le gusta a un presente.
  final int leGustaIngrediente;

  /// Por cada ingrediente que no le gusta a un presente.
  final int noLeGustaIngrediente;

  /// Lo más que pueden restar los ingredientes de un presente.
  final int topeIngredientesPorComensal;

  /// Se hizo en los últimos [diasPlatoReciente] días.
  final int platoReciente;

  /// Días en que un plato cuenta como reciente.
  final int diasPlatoReciente;

  /// Plato olvidado: suma días/[divisorOlvidado].
  final int divisorOlvidado;

  /// Máximo por plato olvidado.
  final int topeOlvidado;

  /// Nunca se ha cocinado.
  final int nuncaCocinada;

  /// Mismo grupo en los últimos [diasGrupoRepetido] días.
  final int grupoRepetido;

  /// Días en que un grupo cuenta como repetido.
  final int diasGrupoRepetido;

  /// Comparte un ingrediente no básico con lo comido esos días.
  final int ingredienteRepetido;

  /// Dieta flexible relajada que la receta no cumple.
  final int dietaRelajadaIncumplida;
}
