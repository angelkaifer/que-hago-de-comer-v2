import 'package:intl/intl.dart';
import 'package:nucleo/nucleo.dart';

import '../l10n/app_localizations.dart';

/// Une una lista como en castellano: «A», «A y B», «A, B y C».
///
/// Args:
///   partes: elementos en orden.
///   y: conjunción traducida.
///
/// Returns:
///   El texto unido; vacío si no hay elementos.
String unirLista(List<String> partes, String y) => switch (partes.length) {
  0 => '',
  1 => partes.single,
  _ => '${partes.sublist(0, partes.length - 1).join(', ')} $y ${partes.last}',
};

/// Texto visible de un motivo de propuesta.
///
/// Args:
///   textos: textos de la app.
///   motivo: motivo calculado por el motor.
///
/// Returns:
///   Una frase corta.
String textoMotivo(Textos textos, Motivo motivo) => switch (motivo) {
  LeGusta(:final nombres) => textos.motivoLeGusta(unirLista(nombres, textos.y)),
  HaceTiempo(:final dias) => textos.motivoHaceTiempo(dias),
  NuncaHecha() => textos.motivoNunca,
  VariaGrupo() => textos.motivoVaria,
  LeToca(:final nombre) => textos.motivoLeToca(nombre),
  EnCasa() => textos.motivoEnCasa,
  DeTemporada() => textos.motivoTemporada,
  Facil() => textos.motivoFacil,
  FaltaTipo() => textos.motivoFaltaTipo,
  Barato() => textos.motivoBarato,
  ContadoEnCasa(:final texto) => texto,
};

/// Lista de alérgenos en minúsculas y orden fijo.
///
/// Args:
///   textos: textos de la app.
///   alergenos: alérgenos a mostrar.
///
/// Returns:
///   «gluten, huevo y leche», por ejemplo.
String listaAlergenos(Textos textos, Set<Alergeno> alergenos) => unirLista([
  for (final a in Alergeno.values)
    if (alergenos.contains(a)) a.etiqueta.toLowerCase(),
], textos.y);

/// Nombre relativo de un día: «Hoy», «Ayer» o el día de la semana.
///
/// Args:
///   textos: textos de la app.
///   hoy: día actual.
///   dia: día a nombrar.
///
/// Returns:
///   El nombre con mayúscula inicial.
String nombreDia(Textos textos, Dia hoy, Dia dia) {
  final diferencia = dia.diasDesde(hoy);
  if (diferencia == 0) return textos.hoyMinuscula;
  if (diferencia == -1) return textos.ayer;
  return toBeginningOfSentenceCase(
    DateFormat('EEEE', 'es').format(DateTime(dia.anio, dia.mes, dia.dia)),
  );
}
