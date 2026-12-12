import 'dart:math' as math;

import 'package:meta/meta.dart';

import '../dominio/dia.dart';

/// Tipo de señal que deja un gesto sobre una receta.
///
/// Cada tipo tiene un valor (−1 a +1), un peso (cuánto cuenta frente a otras
/// señales) y una vida media en días (cuándo pasa a contar la mitad).
enum TipoSenal {
  /// Alguien marca «Le encanta».
  encanta(1, 3, 180),

  /// Alguien marca «Le gusta» o responde bien al «¿qué tal?».
  gusta(0.7, 2, 180),

  /// Alguien marca «No le gusta».
  noGusta(-1, 3, 180),

  /// Se elige entre las propuestas.
  elegida(0.3, 1, 60),

  /// Se apunta sin estar propuesta: alguien la quería.
  pedida(0.5, 1, 60),

  /// Se llega al final del modo cocina.
  cocinada(0.2, 0.5, 60),

  /// Se propuso tres veces o más sin elegirse.
  pasada(-0.1, 0.3, 30),

  /// Se apuntó y se cambió el mismo día.
  cambiada(-0.3, 1, 60),

  /// «Hoy no»: no apetece ahora. Solo cuenta como contexto, no como gusto.
  hoyNo(-0.5, 1, 3);

  const TipoSenal(this.valor, this.peso, this.vidaMediaDias);

  /// Valor de −1 (rechazo) a +1 (entusiasmo).
  final double valor;

  /// Peso frente a otras señales.
  final double peso;

  /// Días en que la señal pasa a contar la mitad.
  final int vidaMediaDias;

  /// Si es una señal de contexto que no cambia la afinidad de fondo.
  bool get esContexto => this == hoyNo;
}

/// Una señal de un comensal sobre una receta en un día.
@immutable
class Senal {
  /// Crea una señal.
  ///
  /// Args:
  ///   comensalId: quién.
  ///   recetaId: sobre qué receta.
  ///   tipo: qué gesto.
  ///   fecha: cuándo.
  const Senal({
    required this.comensalId,
    required this.recetaId,
    required this.tipo,
    required this.fecha,
  });

  /// Comensal.
  final int comensalId;

  /// Receta.
  final int recetaId;

  /// Tipo de gesto.
  final TipoSenal tipo;

  /// Día de la señal.
  final Dia fecha;

  /// Factor de olvido en un día dado: 1 el mismo día, 0,5 tras la vida media.
  ///
  /// Args:
  ///   hoy: día de referencia.
  ///
  /// Returns:
  ///   Un valor entre 0 y 1.
  double olvido(Dia hoy) {
    final dias = hoy.diasDesde(fecha).clamp(0, 100000);
    return math.pow(0.5, dias / tipo.vidaMediaDias).toDouble();
  }
}
