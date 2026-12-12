import 'package:flutter/foundation.dart' show immutable;
import 'package:nucleo/nucleo.dart';

/// Comida recién apuntada, con lo necesario para deshacerla.
@immutable
class Apunte {
  /// Crea el apunte.
  ///
  /// Args:
  ///   dia: día apuntado.
  ///   momento: comida o cena.
  ///   previa: lo que había antes en ese hueco, o null.
  const Apunte({required this.dia, required this.momento, this.previa});

  /// Día apuntado.
  final Dia dia;

  /// Comida o cena.
  final Momento momento;

  /// Comida anterior en el hueco.
  final Comida? previa;
}
