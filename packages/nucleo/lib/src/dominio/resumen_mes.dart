/// Resumen del mes para Avisos: variedad, plato estrella, constancia y
/// aprovechamiento de restos. Solo cuenta lo que la familia apuntó.
library;

import 'package:meta/meta.dart';

import 'comida.dart';
import 'dia.dart';
import 'receta.dart';
import 'restos.dart';

/// Lo más destacado del mes en curso.
@immutable
class ResumenMes {
  /// Crea el resumen.
  const ResumenMes({
    required this.comidas,
    required this.platosDistintos,
    required this.estrellaId,
    required this.vecesEstrella,
    required this.diasSeguidos,
    required this.restos,
    required this.restosMesAnterior,
  });

  /// Comidas y cenas apuntadas este mes.
  final int comidas;

  /// Recetas distintas entre ellas.
  final int platosDistintos;

  /// Receta más repetida (con al menos 2 veces), o null.
  final int? estrellaId;

  /// Veces que se comió la receta estrella.
  final int vecesEstrella;

  /// Días seguidos, hasta hoy o ayer, con algo apuntado.
  final int diasSeguidos;

  /// Restos aprovechados y tirados este mes.
  final ResumenRestos restos;

  /// Restos del mes anterior, para comparar.
  final ResumenRestos restosMesAnterior;

  /// Kilos de comida aprovechados (aproximados).
  double get kilosAprovechados => restos.racionesComidas * gramosRacion / 1000;

  /// Raciones aprovechadas de más (o de menos) que el mes anterior.
  double get mejoraRestos =>
      restos.racionesComidas - restosMesAnterior.racionesComidas;

  /// No hay nada que contar.
  bool get vacio =>
      comidas == 0 && restos.racionesComidas + restos.racionesTiradas == 0;
}

/// Calcula el resumen del mes en curso.
///
/// Args:
///   comidas: comidas apuntadas (al menos desde el día 1 del mes anterior).
///   restos: todos los restos.
///   recetas: recetas por id, para el coste aproximado.
///   hoy: día de hoy.
///
/// Returns:
///   El resumen del mes de [hoy].
ResumenMes resumirMes(
  Iterable<Comida> comidas,
  Iterable<Resto> restos,
  Map<int, Receta> recetas,
  Dia hoy,
) {
  final inicio = Dia(hoy.anio, hoy.mes, 1);
  final delMes = [
    for (final c in comidas)
      if (c.dia.compareTo(inicio) >= 0 && c.dia.compareTo(hoy) <= 0) c,
  ];
  final veces = <int, int>{};
  for (final c in delMes) {
    veces.update(c.recetaId, (v) => v + 1, ifAbsent: () => 1);
  }
  int? estrella;
  var maximo = 1;
  for (final MapEntry(:key, :value) in veces.entries) {
    if (value > maximo) {
      maximo = value;
      estrella = key;
    }
  }
  final dias = {for (final c in comidas) c.dia};
  var desde = dias.contains(hoy) ? hoy : hoy.sumar(-1);
  var seguidos = 0;
  while (dias.contains(desde)) {
    seguidos++;
    desde = desde.sumar(-1);
  }
  final finAnterior = inicio.sumar(-1);
  return ResumenMes(
    comidas: delMes.length,
    platosDistintos: veces.length,
    estrellaId: estrella,
    vecesEstrella: estrella == null ? 0 : maximo,
    diasSeguidos: seguidos,
    restos: resumirRestos(restos, recetas, desde: inicio, hasta: hoy),
    restosMesAnterior: resumirRestos(
      restos,
      recetas,
      desde: Dia(finAnterior.anio, finAnterior.mes, 1),
      hasta: finAnterior,
    ),
  );
}
