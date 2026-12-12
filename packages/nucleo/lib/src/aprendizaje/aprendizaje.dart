/// Une las piezas del aprendizaje (afinidad, armonía, cansancio y
/// equilibrio) en lo que necesita el motor para proponer.
///
/// Principio «no suponer»: solo cuentan los gestos que la familia hace de
/// verdad. Que una receta se muestre, que no se conteste el «¿qué tal?» o
/// que se coma o tire un resto no deja señal de gusto.
library;

import 'dart:math' as math;

import 'package:meta/meta.dart';

import '../dominio/comida.dart';
import '../dominio/dia.dart';
import '../dominio/grupo_plato.dart';
import '../dominio/gusto.dart';
import '../dominio/momento.dart';
import '../dominio/receta.dart';
import 'armonia.dart';
import 'descubrimiento.dart';
import 'modelo_gustos.dart';
import 'senal.dart';
import 'termometro.dart';

/// Una receta enseñada como propuesta.
@immutable
class PropuestaMostrada {
  /// Crea el registro.
  ///
  /// Args:
  ///   dia: día de la petición.
  ///   momento: comida o cena.
  ///   recetaId: receta propuesta.
  ///   posicion: 1 a 3.
  ///   ronda: 1 la primera vez, 2 tras «otras tres»…
  ///   paraProbar: se propuso como novedad.
  ///   cansancio: valor del termómetro al proponer.
  ///   elegida: se acabó eligiendo.
  ///   id: identificador (0 si es nueva).
  const PropuestaMostrada({
    required this.dia,
    required this.momento,
    required this.recetaId,
    required this.posicion,
    this.ronda = 1,
    this.paraProbar = false,
    this.cansancio = 0,
    this.elegida = false,
    this.id = 0,
  });

  /// Identificador.
  final int id;

  /// Día.
  final Dia dia;

  /// Comida o cena.
  final Momento momento;

  /// Receta.
  final int recetaId;

  /// Posición (1 a 3).
  final int posicion;

  /// Ronda dentro de la misma petición.
  final int ronda;

  /// Propuesta como novedad.
  final bool paraProbar;

  /// Valor del termómetro.
  final double cansancio;

  /// Se eligió.
  final bool elegida;
}

/// Lo aprendido, listo para puntuar.
@immutable
class Aprendizaje {
  /// Crea el paquete.
  ///
  /// Args:
  ///   modelo: afinidad de cada comensal con cada receta.
  ///   armonia: turnos y peso del peor para la combinación justa.
  ///   paraProbar: el termómetro pide una novedad.
  ///   cansancio: valor del termómetro.
  ///   vecesCocinada: veces que se ha comido cada receta.
  ///   comidasTotales: comidas registradas.
  ///   calibracion: impulso por tipo de plato que va por debajo.
  const Aprendizaje({
    required this.modelo,
    required this.armonia,
    this.paraProbar = false,
    this.cansancio = 0,
    this.vecesCocinada = const {},
    this.comidasTotales = 0,
    this.calibracion = const {},
  });

  /// Afinidades.
  final ModeloGustos modelo;

  /// Armonía de la semana.
  final Armonia armonia;

  /// Toca proponer una novedad.
  final bool paraProbar;

  /// Valor del termómetro (0 a 1).
  final double cansancio;

  /// Veces que se ha comido cada receta.
  final Map<int, int> vecesCocinada;

  /// Comidas registradas en total.
  final int comidasTotales;

  /// Impulso por tipo de plato (0 a 0,5).
  final Map<GrupoPlato, double> calibracion;

  /// Afinidad de un comensal con una receta, contando el «Hoy no»
  /// reciente.
  ///
  /// Args:
  ///   comensalId: comensal.
  ///   recetaId: receta.
  ///
  /// Returns:
  ///   Valor de −1,5 a +1.
  double afinidad(int comensalId, int recetaId) =>
      modelo.afinidad(comensalId, recetaId) +
      modelo.contexto(comensalId, recetaId);
}

/// Señales explícitas a partir de la opinión actual de cada comensal.
///
/// La opinión guardada es la vigente: cuenta como señal de hoy (no se
/// olvida mientras siga marcada).
///
/// Args:
///   gustos: gusto por (comensalId, recetaId).
///   hoy: día de referencia.
///
/// Returns:
///   Una señal por opinión.
List<Senal> senalesDeOpiniones(Map<(int, int), GustoReceta> gustos, Dia hoy) =>
    [
      for (final MapEntry(key: (c, r), :value) in gustos.entries)
        Senal(
          comensalId: c,
          recetaId: r,
          tipo: switch (value) {
            GustoReceta.leEncanta => TipoSenal.encanta,
            GustoReceta.leGusta => TipoSenal.gusta,
            GustoReceta.noLeGusta => TipoSenal.noGusta,
          },
          fecha: hoy,
        ),
    ];

/// Indicios de cansancio a partir de lo que pasó en las últimas peticiones.
///
/// Args:
///   mostradas: propuestas enseñadas (últimas semanas).
///   senales: señales implícitas (para contar «Hoy no»).
///   comidas: comidas de los últimos 30 días o más.
///   primeraVez: día en que se comió cada receta por primera vez.
///   grupos: tipo de plato por receta.
///   hoy: día de referencia.
///
/// Returns:
///   Los indicios, cada uno de 0 a 1.
IndiciosCansancio indiciosDe({
  required List<PropuestaMostrada> mostradas,
  required List<Senal> senales,
  required List<Comida> comidas,
  required Map<int, Dia> primeraVez,
  required Map<int, GrupoPlato> grupos,
  required Dia hoy,
}) {
  final sesiones = _sesiones(mostradas);
  final ultimas = sesiones.length > 6
      ? sesiones.sublist(sesiones.length - 6)
      : sesiones;
  double fraccion(bool Function(List<PropuestaMostrada>) cumple) =>
      ultimas.isEmpty ? 0 : ultimas.where(cumple).length / ultimas.length;
  final conEleccion = [
    for (final s in ultimas)
      if (s.any((m) => m.elegida)) s,
  ];
  final hoyNo = senales
      .where((s) => s.tipo == TipoSenal.hoyNo && hoy.diasDesde(s.fecha) < 7)
      .map((s) => (s.recetaId, s.fecha))
      .toSet()
      .length;
  final recientes = comidas.where((c) => hoy.diasDesde(c.dia) < 14);
  final tipos = {for (final c in recientes) ?grupos[c.recetaId]};
  final novedades = [
    for (final c in comidas)
      if (primeraVez[c.recetaId] == c.dia) c.dia,
  ]..sort();
  final diasSinNovedad = comidas.isEmpty
      ? 0
      : novedades.isEmpty
      ? 30
      : hoy.diasDesde(novedades.last);
  return IndiciosCansancio(
    otrasTres: fraccion((s) => s.any((m) => m.ronda > 1)),
    primeraIgnorada: conEleccion.isEmpty
        ? 0
        : conEleccion
                  .where(
                    (s) => !s.any(
                      (m) => m.elegida && m.ronda == 1 && m.posicion == 1,
                    ),
                  )
                  .length /
              conEleccion.length,
    hoyNo: hoyNo / 3,
    pocaVariedad: recientes.isEmpty
        ? 0
        : (1 - (tipos.length - 1) / 4).clamp(0, 1).toDouble(),
    diasSinNovedad: (diasSinNovedad / 30).clamp(0, 1).toDouble(),
  );
}

/// Peticiones agrupadas por día y momento, de la más antigua a la última.
List<List<PropuestaMostrada>> _sesiones(List<PropuestaMostrada> mostradas) {
  final porClave = <(Dia, Momento), List<PropuestaMostrada>>{};
  for (final m in mostradas) {
    (porClave[(m.dia, m.momento)] ??= []).add(m);
  }
  final claves = porClave.keys.toList()
    ..sort((a, b) {
      final d = a.$1.compareTo(b.$1);
      return d != 0 ? d : a.$2.index.compareTo(b.$2.index);
    });
  return [for (final k in claves) porClave[k]!];
}

/// Prepara todo lo aprendido para una petición de propuestas.
///
/// Args:
///   senales: señales implícitas guardadas (elegida, cocinada, «Hoy no»…).
///   gustos: opiniones actuales (Le encanta, Le gusta, No le gusta).
///   recetas: recetario.
///   comensales: ids de todos los comensales.
///   comidas: comidas registradas (cuantas más, mejor; al menos 30 días).
///   mostradas: propuestas enseñadas en las últimas semanas.
///   hoy: día de la petición.
///   sorprendeme: la familia pide una novedad a propósito.
///
/// Returns:
///   El aprendizaje listo para el motor.
Aprendizaje prepararAprendizaje({
  required List<Senal> senales,
  required Map<(int, int), GustoReceta> gustos,
  required List<Receta> recetas,
  required List<int> comensales,
  required List<Comida> comidas,
  List<PropuestaMostrada> mostradas = const [],
  required Dia hoy,
  bool sorprendeme = false,
}) {
  final modelo = ModeloGustos.calcular(
    senales: [...senales, ...senalesDeOpiniones(gustos, hoy)],
    recetas: recetas,
    comensales: comensales,
    hoy: hoy,
  );
  final armonia = Armonia.calcular(
    comidas: [
      for (final c in comidas)
        (dia: c.dia, recetaId: c.recetaId, presentes: c.comensales),
    ],
    afinidad: modelo.afinidad,
    comensales: comensales,
    hoy: hoy,
  );
  final veces = <int, int>{};
  final primeraVez = <int, Dia>{};
  for (final c in comidas) {
    veces[c.recetaId] = (veces[c.recetaId] ?? 0) + 1;
    final p = primeraVez[c.recetaId];
    if (p == null || c.dia.compareTo(p) < 0) primeraVez[c.recetaId] = c.dia;
  }
  final grupos = {for (final r in recetas) r.id: r.grupo};
  final indicios = indiciosDe(
    mostradas: mostradas,
    senales: senales,
    comidas: comidas,
    primeraVez: primeraVez,
    grupos: grupos,
    hoy: hoy,
  );
  final sesiones = _sesiones(mostradas);
  final ultimaNovedad = sesiones.lastIndexWhere(
    (s) => s.any((m) => m.paraProbar),
  );
  final novedades = [
    for (final m in mostradas)
      if (m.paraProbar) m,
  ];
  final cansancio = Termometro.valor(indicios);
  final historia = <GrupoPlato, int>{};
  final recientes = <GrupoPlato, int>{};
  for (final c in comidas) {
    final g = grupos[c.recetaId];
    if (g == null) continue;
    historia[g] = (historia[g] ?? 0) + 1;
    if (hoy.diasDesde(c.dia) < 14) recientes[g] = (recientes[g] ?? 0) + 1;
  }
  return Aprendizaje(
    modelo: modelo,
    armonia: armonia,
    cansancio: cansancio,
    paraProbar: Termometro.tocaProbar(
      indicios: indicios,
      peticionesDesdeNovedad: ultimaNovedad < 0
          ? sesiones.length
          : sesiones.length - 1 - ultimaNovedad,
      exitoNovedades: novedades.isEmpty
          ? null
          : novedades.where((m) => m.elegida).length / novedades.length,
      finDeSemana: hoy.esFinDeSemana,
      sorprendeme: sorprendeme,
    ),
    vecesCocinada: veces,
    comidasTotales: comidas.length,
    calibracion: comidas.length < _minimoCalibrar
        ? const {}
        : impulsoCalibracion(historia, recientes),
  );
}

/// Comidas registradas antes de empezar a equilibrar tipos de plato.
const _minimoCalibrar = 20;

/// Premio de exploración para la receta «Para probar».
///
/// Args:
///   aprendizaje: lo aprendido.
///   recetaId: receta candidata.
///
/// Returns:
///   El premio (mayor cuanto menos se ha hecho).
double premioNovedad(Aprendizaje aprendizaje, int recetaId) =>
    premioDescubrimiento(
      aprendizaje.vecesCocinada[recetaId] ?? 0,
      math.max(aprendizaje.comidasTotales, 2),
    );
