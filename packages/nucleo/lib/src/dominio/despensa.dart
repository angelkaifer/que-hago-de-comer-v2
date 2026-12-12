import 'package:meta/meta.dart';

import 'dia.dart';
import 'error_dominio.dart';

/// Lo que se sabe de un ingrediente en la despensa de esta casa.
enum EstadoDespensa {
  /// Siempre lo hay (lo dijo la familia): no se gasta ni caduca.
  siempre,

  /// Lo hay, o lo había en [ArticuloDespensa.fecha].
  tengo,

  /// Se acabó.
  noTengo,
}

/// De dónde salió el dato.
enum FuenteDespensa {
  /// Lista inicial «¿qué tienes siempre?».
  arranque,

  /// Ticket de la compra leído con OCR.
  ticket,

  /// Compra apuntada a mano o dictada.
  compra,

  /// Cambio manual en la despensa.
  manual,

  /// Se cocinó una receta que lo usaba: quizá quede algo.
  cocinado,

  /// Respuesta a «¿te queda…?».
  pregunta,
}

/// Un ingrediente base en la despensa.
@immutable
class ArticuloDespensa {
  /// Crea un artículo.
  ///
  /// Args:
  ///   baseId: ingrediente base.
  ///   estado: siempre, tengo o no tengo.
  ///   fecha: día del dato.
  ///   fuente: de dónde salió.
  ///   confianza: probabilidad de tenerlo ese día, de 0 a 1.
  ///
  /// Throws:
  ///   ErrorDominio: si la confianza no está entre 0 y 1.
  ArticuloDespensa({
    required this.baseId,
    required this.estado,
    required this.fecha,
    this.fuente = FuenteDespensa.manual,
    double? confianza,
  }) : confianza =
           confianza ??
           switch (estado) {
             EstadoDespensa.siempre => 0.95,
             EstadoDespensa.tengo => 1,
             EstadoDespensa.noTengo => 0,
           } {
    exigir(
      this.confianza >= 0 && this.confianza <= 1,
      'La confianza va de 0 a 1.',
    );
  }

  /// Ingrediente base.
  final int baseId;

  /// Estado.
  final EstadoDespensa estado;

  /// Día del dato.
  final Dia fecha;

  /// Fuente.
  final FuenteDespensa fuente;

  /// Probabilidad de tenerlo el día [fecha].
  final double confianza;
}
