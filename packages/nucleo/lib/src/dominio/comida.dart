import 'package:meta/meta.dart';

import 'dia.dart';
import 'error_dominio.dart';
import 'momento.dart';

/// Registro de lo que se comió en un día y momento.
@immutable
class Comida {
  /// Crea un registro.
  ///
  /// Args:
  ///   dia: fecha.
  ///   momento: comida o cena.
  ///   recetaId: receta elegida.
  ///   comensales: ids de quienes comieron; al menos uno.
  ///
  /// Throws:
  ///   ErrorDominio: si no hay comensales.
  Comida({
    required this.dia,
    required this.momento,
    required this.recetaId,
    required Set<int> comensales,
  }) : comensales = Set.unmodifiable(comensales) {
    exigir(comensales.isNotEmpty, 'Indica quién come.');
  }

  /// Fecha.
  final Dia dia;

  /// Comida o cena.
  final Momento momento;

  /// Receta elegida.
  final int recetaId;

  /// Quiénes comieron.
  final Set<int> comensales;
}
