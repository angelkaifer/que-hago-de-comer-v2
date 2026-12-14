import 'dart:math' as math;

import '../aprendizaje/aprendizaje.dart';
import '../aprendizaje/despensa_probable.dart';
import '../dominio/comensal.dart';
import '../dominio/comida.dart';
import '../dominio/dia.dart';
import '../dominio/dieta.dart';
import '../dominio/facetas.dart';
import '../dominio/guion.dart';
import '../dominio/gusto.dart';
import '../dominio/ingrediente.dart';
import '../dominio/momento.dart';
import '../dominio/receta.dart';
import 'pesos.dart';
import 'propuesta.dart';

/// Datos que necesita el motor para proponer.
class EntradaMotor {
  /// Crea la entrada.
  ///
  /// Args:
  ///   dia: día para el que se propone.
  ///   momento: comida o cena.
  ///   presentes: comensales que comen.
  ///   recetas: todas las recetas (se filtran aquí).
  ///   historial: comidas de los últimos días (al menos [Pesos.diasGrupoRepetido]).
  ///   ultimaVez: última fecha en que se cocinó cada receta.
  ///   gustosReceta: gusto por (comensalId, recetaId).
  ///   gustosIngrediente: gusto por (comensalId, ingredienteBaseId).
  ///   ingredientesBase: catálogo, para saber cuáles son básicos.
  ///   diasEspeciales: días en que las dietas flexibles se relajan.
  ///   minutosMaximos: tiempo disponible, o null sin límite.
  ///   yaMostradas: recetas ya enseñadas en esta sesión.
  ///   aprendizaje: afinidades, armonía y cansancio; sin él se usan solo los
  ///     gustos marcados.
  ///   conResto: recetas con un resto vigente en la nevera.
  ///   despensa: lo que probablemente hay en casa; null o vacía no cuenta.
  ///   nivelCocinero: nivel de quien cocina, si se sabe.
  EntradaMotor({
    required this.dia,
    required this.momento,
    required this.presentes,
    required this.recetas,
    this.historial = const [],
    this.ultimaVez = const {},
    this.gustosReceta = const {},
    this.gustosIngrediente = const {},
    this.ingredientesBase = const [],
    this.diasEspeciales = const [],
    this.minutosMaximos,
    this.yaMostradas = const {},
    this.aprendizaje,
    this.conResto = const {},
    this.despensa,
    this.nivelCocinero,
    this.dietasPropias = const [],
    this.dietasExigidas = const {},
    this.presupuesto = PresupuestoCompra.normal,
    this.sinHorno = false,
    this.ajustesContados = const {},
  });

  /// Lo aprendido de la familia.
  final Aprendizaje? aprendizaje;

  /// Recetas con resto vigente.
  final Set<int> conResto;

  /// Despensa probable.
  final DespensaProbable? despensa;

  /// Nivel de quien cocina.
  final NivelCocina? nivelCocinero;

  /// Dietas creadas por la familia para comensales concretos.
  final List<DietaPropia> dietasPropias;

  /// Decisiones exigidas por la dieta (patrón) que sigue algún
  /// comensal presente, p. ej. vegana si sigue la dieta vegana.
  final Set<TipoDieta> dietasExigidas;

  /// Presupuesto orientativo de la compra; ordena, no descarta.
  final PresupuestoCompra presupuesto;

  /// La cocina no tiene horno: los platos de horno no se proponen.
  final bool sinHorno;

  /// Ajuste por receta de lo contado en «Alimentar lo que la app
  /// aprende»: puntos (positivos o negativos) y el porqué en llano.
  /// Ordena, nunca descarta por sí solo.
  final Map<int, (double, String)> ajustesContados;

  /// Día de la propuesta.
  final Dia dia;

  /// Comida o cena.
  final Momento momento;

  /// Quienes comen.
  final List<Comensal> presentes;

  /// Recetas candidatas.
  final List<Receta> recetas;

  /// Comidas recientes.
  final List<Comida> historial;

  /// Última vez que se hizo cada receta.
  final Map<int, Dia> ultimaVez;

  /// Gustos por receta.
  final Map<(int, int), GustoReceta> gustosReceta;

  /// Gustos por ingrediente.
  final Map<(int, int), GustoIngrediente> gustosIngrediente;

  /// Catálogo de ingredientes.
  final List<IngredienteBase> ingredientesBase;

  /// Días especiales.
  final List<DiaEspecial> diasEspeciales;

  /// Tiempo disponible.
  final int? minutosMaximos;

  /// Ya mostradas en esta sesión.
  final Set<int> yaMostradas;
}

/// Calcula hasta tres propuestas aplicando las reglas R1 a R5.
///
/// Es una función pura: no lee ni escribe nada fuera de sus argumentos.
///
/// Args:
///   entrada: datos del día, comensales, recetas e historial.
///   pesos: pesos de puntuación.
///   cuantas: número máximo de propuestas.
///
/// Returns:
///   Propuestas ordenadas de mejor a peor, de grupos distintos, y el recuento
///   de descartes por filtro.
ResultadoPropuestas proponer(
  EntradaMotor entrada, {
  Pesos pesos = Pesos.porDefecto,
  int cuantas = 3,
}) {
  final descartes = <Filtro, int>{};
  final puntuadas = <Propuesta>[];
  final basicos = {
    for (final b in entrada.ingredientesBase)
      if (b.basico) b.id,
  };
  final recientes = entrada.historial
      .where(
        (c) =>
            c.dia.compareTo(entrada.dia) < 0 &&
            entrada.dia.diasDesde(c.dia) <= pesos.diasGrupoRepetido,
      )
      .toList();
  final recetasPorId = {for (final r in entrada.recetas) r.id: r};
  final gruposRecientes = {
    for (final c in recientes) ?recetasPorId[c.recetaId]?.grupo,
    // Lo que espera en la nevera cuenta como comido hace poco.
    for (final id in entrada.conResto) ?recetasPorId[id]?.grupo,
  };
  final basesRecientes = {
    for (final c in recientes) ...?recetasPorId[c.recetaId]?.bases,
  }.difference(basicos);
  // Estilos de hoy (la otra comida) y de los últimos días.
  final estilosRecientes = {
    for (final c in entrada.historial)
      if (c.dia.compareTo(entrada.dia) <= 0 &&
          entrada.dia.diasDesde(c.dia) <= pesos.diasEstiloRepetido &&
          !(c.dia == entrada.dia && c.momento == entrada.momento))
        ?recetasPorId[c.recetaId]?.estilo,
  };
  final tecnicasHoy = {
    for (final c in entrada.historial)
      if (c.dia == entrada.dia && c.momento != entrada.momento)
        ?recetasPorId[c.recetaId]?.tecnica,
  };
  final comidasHoy = entrada.historial
      .where((c) => c.dia == entrada.dia && c.momento != entrada.momento)
      .map((c) => c.recetaId)
      .toSet();

  // R1: candidatas.
  final candidatas = entrada.recetas.where(
    (r) => !r.archivada && r.sirvePara(entrada.momento),
  );

  for (final receta in candidatas) {
    // R2: filtros duros.
    final filtro = _primerFiltro(receta, entrada, comidasHoy);
    if (filtro != null) {
      descartes[filtro] = (descartes[filtro] ?? 0) + 1;
      continue;
    }
    puntuadas.add(
      _puntuar(
        receta,
        entrada,
        pesos,
        gruposRecientes,
        basesRecientes,
        estilosRecientes,
        tecnicasHoy,
      ),
    );
  }

  // R4: mejores primero, desempate estable por id, sin repetir grupo y, si
  // se puede, tampoco estilo.
  puntuadas.sort((a, b) {
    final porPuntos = b.puntuacion.compareTo(a.puntuacion);
    return porPuntos != 0 ? porPuntos : a.receta.id.compareTo(b.receta.id);
  });
  final elegidas = <Propuesta>[];
  for (final distintoEstilo in [true, false]) {
    for (final p in puntuadas) {
      if (elegidas.length == cuantas) break;
      if (elegidas.contains(p) ||
          elegidas.any((e) => e.receta.grupo == p.receta.grupo)) {
        continue;
      }
      if (distintoEstilo &&
          p.receta.estilo != null &&
          elegidas.any((e) => e.receta.estilo == p.receta.estilo)) {
        continue;
      }
      elegidas.add(p);
    }
  }
  elegidas.sort((a, b) {
    final porPuntos = b.puntuacion.compareTo(a.puntuacion);
    return porPuntos != 0 ? porPuntos : a.receta.id.compareTo(b.receta.id);
  });
  final ap = entrada.aprendizaje;
  if (ap != null && ap.paraProbar && elegidas.length == cuantas) {
    final novedad = _novedad(puntuadas, elegidas.take(cuantas - 1), ap, pesos);
    if (novedad != null) elegidas[cuantas - 1] = novedad.comoNovedad();
  }
  return ResultadoPropuestas(propuestas: elegidas, descartes: descartes);
}

/// Mejor receta nunca o casi nunca hecha, con premio de exploración, de un
/// tipo de plato distinto de las que ya van.
Propuesta? _novedad(
  List<Propuesta> puntuadas,
  Iterable<Propuesta> fijas,
  Aprendizaje ap,
  Pesos pesos,
) {
  Propuesta? mejor;
  var maximo = double.negativeInfinity;
  for (final p in puntuadas) {
    if ((ap.vecesCocinada[p.receta.id] ?? 0) > 1) continue;
    if (fijas.any(
      (f) => f.receta.id == p.receta.id || f.receta.grupo == p.receta.grupo,
    )) {
      continue;
    }
    final valor = p.puntuacion + pesos.novedad * premioNovedad(ap, p.receta.id);
    if (valor > maximo) (mejor, maximo) = (p, valor);
  }
  return mejor;
}

Filtro? _primerFiltro(Receta receta, EntradaMotor e, Set<int> comidasHoy) {
  final presentes = e.presentes;
  if (presentes.any((c) => c.alergenos.any(receta.alergenos.contains))) {
    return Filtro.alergeno;
  }
  if (!receta.alergenosRevisados && presentes.any((c) => c.tieneAlergias)) {
    return Filtro.alergenosSinRevisar;
  }
  final incumpleDieta = presentes.any(
    (c) => c.dietas.any(
      (d) =>
          d.vigenteEn(e.dia) &&
          d.filtraEn(e.dia, e.momento, e.diasEspeciales) &&
          !receta.dietasQueCumple.contains(d.tipo),
    ),
  );
  if (incumpleDieta) return Filtro.dieta;
  final rompePropia = e.dietasPropias.any(
    (d) =>
        presentes.any((c) => c.id == d.comensalId) &&
        !d.admite(
          ingredientes: receta.ingredientes.map((i) => i.texto),
          dietasQueCumple: receta.dietasQueCumple,
        ),
  );
  if (rompePropia) return Filtro.dieta;
  if (!receta.dietasQueCumple.containsAll(e.dietasExigidas)) {
    return Filtro.dieta;
  }
  final rechaza = presentes.any(
    (c) => receta.bases.any(
      (b) => e.gustosIngrediente[(c.id, b)] == GustoIngrediente.noLoCome,
    ),
  );
  if (rechaza) return Filtro.ingredienteRechazado;
  if (e.minutosMaximos != null && receta.minutos > e.minutosMaximos!) {
    return Filtro.tiempo;
  }
  if (e.sinHorno && receta.tecnica == Tecnica.horno) {
    return Filtro.tiempo;
  }
  if (comidasHoy.contains(receta.id)) return Filtro.yaComidaHoy;
  if (e.conResto.contains(receta.id)) return Filtro.conResto;
  if (e.yaMostradas.contains(receta.id)) return Filtro.yaMostrada;
  return null;
}

Propuesta _puntuar(
  Receta receta,
  EntradaMotor e,
  Pesos pesos,
  Set<Object> gruposRecientes,
  Set<int> basesRecientes,
  Set<Object> estilosRecientes,
  Set<Object> tecnicasHoy,
) {
  var puntos = 0.0;
  final disfrutan = <String>[];
  final motivos = <(double, Motivo)>[];

  final ap = e.aprendizaje;
  if (ap != null) {
    final afinidades = {
      for (final c in e.presentes) c.id: ap.afinidad(c.id, receta.id),
    };
    final justa = ap.armonia.puntuar(afinidades);
    puntos += pesos.gustoFamilia * justa;
    final gustan = [
      for (final c in e.presentes)
        if (afinidades[c.id]! >= _afinidadGusta) c,
    ];
    if (gustan.isNotEmpty) {
      motivos.add((
        pesos.gustoFamilia * justa,
        LeGusta([for (final c in gustan) c.nombre]),
      ));
    }
    final toca = gustan
        .where(
          (c) =>
              e.presentes.length > 1 && ap.armonia.peso(c.id) >= pesos.leToca,
        )
        .toList();
    if (toca.isNotEmpty) {
      motivos.add((pesos.gustoFamilia, LeToca(toca.first.nombre)));
    }
    final impulso = ap.calibracion[receta.grupo] ?? 0;
    if (impulso > 0) {
      puntos += pesos.calibracion * impulso;
      motivos.add((pesos.calibracion * impulso, const FaltaTipo()));
    }
  }
  for (final comensal in e.presentes) {
    // Con aprendizaje, la opinión de la receta ya va en la afinidad.
    final gusto = ap == null ? e.gustosReceta[(comensal.id, receta.id)] : null;
    if (ap != null) {
      puntos += _deIngredientes(receta, comensal.id, e, pesos);
      continue;
    }
    if (gusto != null) {
      if (gusto != GustoReceta.noLeGusta) {
        puntos += pesos.leGustaReceta;
        disfrutan.add(comensal.nombre);
      } else {
        puntos += pesos.noLeGustaReceta;
      }
      continue;
    }
    puntos += _deIngredientes(receta, comensal.id, e, pesos);
  }
  if (disfrutan.isNotEmpty) {
    motivos.add((
      pesos.leGustaReceta * disfrutan.length + 0.0,
      LeGusta(disfrutan),
    ));
  }

  final ultima = e.ultimaVez[receta.id];
  if (ultima == null) {
    puntos += pesos.nuncaCocinada;
    motivos.add((pesos.nuncaCocinada + 0.0, const NuncaHecha()));
  } else {
    final dias = e.dia.diasDesde(ultima);
    if (dias <= pesos.diasPlatoReciente) {
      puntos += pesos.platoReciente;
    } else {
      final extra = math.min(
        dias / pesos.divisorOlvidado,
        pesos.topeOlvidado + 0.0,
      );
      puntos += extra;
      motivos.add((extra, HaceTiempo(dias)));
    }
  }

  if (gruposRecientes.contains(receta.grupo)) {
    puntos += pesos.grupoRepetido;
  } else if (gruposRecientes.isNotEmpty) {
    motivos.add((1, const VariaGrupo()));
  }
  if (receta.bases.any(basesRecientes.contains)) {
    puntos += pesos.ingredienteRepetido;
  }
  if (receta.estilo != null && estilosRecientes.contains(receta.estilo)) {
    puntos += pesos.estiloRepetido;
  }
  if (receta.tecnica != null && tecnicasHoy.contains(receta.tecnica)) {
    puntos += pesos.tecnicaRepetidaHoy;
  }

  final temporada = Temporada.delMes(e.dia.mes);
  if (receta.temporada == temporada) {
    puntos += pesos.temporadaSi;
    motivos.add((pesos.temporadaSi + 0.0, const DeTemporada()));
  } else if (receta.temporada != Temporada.todoElAno) {
    puntos += pesos.temporadaNo;
  }

  final despensa = e.despensa;
  final preguntar = <int>[];
  if (despensa != null && despensa.conocidos.isNotEmpty) {
    final cobertura = despensa.cobertura(receta);
    if (cobertura != null) {
      final extra = pesos.despensaMax * math.max(0, (cobertura - 0.5) * 2);
      puntos += extra;
      if (cobertura >= _coberturaEnCasa) motivos.add((extra, const EnCasa()));
    }
    preguntar.addAll([
      for (final b in receta.bases)
        if (despensa.certeza(b) == Certeza.dudosa) b,
    ]);
  }

  if (e.nivelCocinero == NivelCocina.pasoAPaso) {
    if (esExigente(receta)) {
      puntos += pesos.exigenteParaNovato;
    } else {
      motivos.add((0.5, const Facil()));
    }
  }

  final relajadasIncumplidas = e.presentes
      .expand((c) => c.dietas)
      .where(
        (d) =>
            d.vigenteEn(e.dia) &&
            !d.filtraEn(e.dia, e.momento, e.diasEspeciales) &&
            !receta.dietasQueCumple.contains(d.tipo),
      )
      .length;
  puntos += relajadasIncumplidas * pesos.dietaRelajadaIncumplida;

  // El gasto en comida que declaró la familia ordena las ideas:
  // con presupuesto ajustado, lo barato sube y lo caro baja.
  puntos += e.presupuesto.ajuste(receta.coste);
  if (e.presupuesto == PresupuestoCompra.ajustado &&
      receta.coste == Coste.barato) {
    motivos.add((3, const Barato()));
  }

  // Lo que la familia contó de su casa ordena las ideas y se explica:
  // «porque os gusta el picante», «porque en casa no entra la cebolla».
  if (e.ajustesContados[receta.id] case (final ajuste, final porque)) {
    puntos += ajuste;
    if (ajuste > 0) motivos.add((ajuste, ContadoEnCasa(porque)));
  }

  motivos.sort((a, b) => b.$1.compareTo(a.$1));
  return Propuesta(
    receta: receta,
    puntuacion: puntos,
    motivos: motivos.take(2).map((m) => m.$2).toList(),
    preguntar: preguntar,
  );
}

/// Afinidad a partir de la cual se dice que a alguien le gusta.
const _afinidadGusta = 0.5;

/// Cobertura de despensa a partir de la cual «tenéis casi todo».
const _coberturaEnCasa = 0.8;

/// Puntos por los ingredientes que un comensal marcó, con tope.
int _deIngredientes(
  Receta receta,
  int comensalId,
  EntradaMotor e,
  Pesos pesos,
) {
  var total = 0;
  for (final base in receta.bases) {
    switch (e.gustosIngrediente[(comensalId, base)]) {
      case GustoIngrediente.leGusta:
        total += pesos.leGustaIngrediente;
      case GustoIngrediente.noLeGusta:
        total += pesos.noLeGustaIngrediente;
      case GustoIngrediente.noLoCome || null:
        break;
    }
  }
  return math.max(total, pesos.topeIngredientesPorComensal);
}

/// Plato exigente: muchas técnicas distintas o más de hora y media.
///
/// Args:
///   receta: receta.
///
/// Returns:
///   true si conviene evitarlo a quien quiere los pasos muy detallados.
bool esExigente(Receta receta) =>
    receta.minutos > 90 || (receta.guion?.tecnicas.length ?? 0) >= 5;
