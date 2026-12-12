/// Restos: lo que sobra de la olla, con plazos prudentes y ahorro estimado.
///
/// Principios: la app nunca dice que algo «está bien»; da un plazo fijo y
/// prudente. Pescado, marisco y platos con huevo son sensibles: se pueden
/// guardar con plazos más cortos, pero siempre con un aviso que recomienda
/// cocinar la medida justa. Pasado el plazo, un resto no vuelve a proponerse
/// y, si nadie dice nada en 2 días, se da por tirado. El ahorro solo cuenta
/// lo que alguien confirmó que se comió.
library;

import 'package:meta/meta.dart';

import 'alergeno.dart';
import 'dia.dart';
import 'error_dominio.dart';
import 'facetas.dart';
import 'grupo_plato.dart';
import 'momento.dart';
import 'receta.dart';

/// Cómo se conserva un plato cocinado.
///
/// Plazos prudentes tomados de las guías oficiales (AESAN; USDA FSIS y
/// FoodKeeper para días de nevera y congelador), siempre en el extremo
/// corto del intervalo recomendado.
enum TipoConservacion {
  /// Guisos, legumbres, carne, verdura cocinada y pasta: 3 días en nevera
  /// (guía: 3-4), 90 congelado (guía: 2-6 meses).
  general(nevera: 3, congelador: 90),

  /// Arroz cocinado: 3 días en nevera (guía: 4-6) si se enfrió en menos de
  /// 1 hora; se recalienta una sola vez (Bacillus cereus, AESAN).
  arroz(nevera: 3, congelador: 30),

  /// Ensalada aliñada: solo el mismo día; no se congela.
  ensalada(nevera: 0),

  /// Pescado y marisco cocinados: alimento sensible, 2 días en nevera
  /// (guía: 3-4) y 90 congelado (guía: 4-6 meses).
  pescado(nevera: 2, congelador: 90, sensible: true),

  /// Platos con huevo: alimento sensible, 3 días en nevera (guía: 3-4) y
  /// 60 congelado (guía: 2-3 meses).
  huevo(nevera: 3, congelador: 60, sensible: true);

  const TipoConservacion({
    required this.nevera,
    this.congelador,
    this.sensible = false,
  });

  /// Días en la nevera (0 = solo hoy).
  final int nevera;

  /// Días en el congelador, o null si no se congela.
  final int? congelador;

  /// Alimento más sensible: se avisa y se recomienda no guardar sobras.
  final bool sensible;
}

/// Tipo de conservación de una receta, deducido de sus alérgenos y su
/// tipo de plato.
///
/// Args:
///   receta: receta cocinada.
///
/// Returns:
///   El tipo más prudente que le aplica.
TipoConservacion conservacionDe(Receta receta) {
  const delMar = {Alergeno.pescado, Alergeno.crustaceos, Alergeno.moluscos};
  if (receta.alergenos.any(delMar.contains)) return TipoConservacion.pescado;
  if (receta.alergenos.contains(Alergeno.huevo)) return TipoConservacion.huevo;
  if (receta.grupo == GrupoPlato.arroz) return TipoConservacion.arroz;
  if (receta.estilo == Estilo.ensaladas) return TipoConservacion.ensalada;
  return TipoConservacion.general;
}

/// Dónde se guarda un resto.
enum LugarResto {
  /// Nevera, a 5 °C o menos.
  nevera,

  /// Congelador.
  congelador,
}

/// Cuánto ha sobrado, en la respuesta de un toque.
enum CantidadResto {
  /// Nada.
  nada(0),

  /// Un poco: media ración.
  poco(0.5),

  /// Una o dos raciones.
  unaODos(1.5),

  /// Más de dos raciones.
  mas(3);

  const CantidadResto(this.raciones);

  /// Raciones aproximadas.
  final double raciones;
}

/// Situación de un resto.
enum EstadoResto {
  /// En la nevera o el congelador, por comer.
  pendiente,

  /// Se comió (confirmado).
  comido,

  /// Se tiró (confirmado).
  tirado,

  /// Pasaron 2 días del plazo sin respuesta: se da por tirado.
  tiradoSinConfirmar,
}

/// Días que se esperan tras el plazo antes de dar un resto por tirado.
const diasCierreAutomatico = 2;

/// Lo que sobró de una comida.
@immutable
class Resto {
  /// Crea un resto.
  ///
  /// Args:
  ///   id: identificador (0 si aún no se ha guardado).
  ///   recetaId: receta de la que sale.
  ///   raciones: raciones aproximadas, más de cero.
  ///   lugar: nevera o congelador.
  ///   guardadoEl: día en que se guardó.
  ///   caducaEl: último día en que se puede comer.
  ///   buscado: se cocinó de más a propósito («para mañana»).
  ///   estado: situación.
  ///   cerradoEl: día en que se comió o se tiró.
  ///   comidoEn: comida o cena en que se comió, si se sabe.
  ///
  /// Throws:
  ///   ErrorDominio: si las raciones no son positivas o el plazo es anterior
  ///     al día en que se guardó.
  Resto({
    required this.id,
    required this.recetaId,
    required this.raciones,
    required this.lugar,
    required this.guardadoEl,
    required this.caducaEl,
    this.buscado = false,
    this.estado = EstadoResto.pendiente,
    this.cerradoEl,
    this.comidoEn,
  }) {
    exigir(raciones > 0, 'Un resto necesita al menos media ración.');
    exigir(
      caducaEl.compareTo(guardadoEl) >= 0,
      'El plazo no puede ser anterior al día en que se guardó.',
    );
  }

  /// Identificador.
  final int id;

  /// Receta de la que sale.
  final int recetaId;

  /// Raciones aproximadas.
  final double raciones;

  /// Nevera o congelador.
  final LugarResto lugar;

  /// Día en que se guardó.
  final Dia guardadoEl;

  /// Último día en que se puede comer.
  final Dia caducaEl;

  /// Se cocinó de más a propósito: no cuenta como exceso.
  final bool buscado;

  /// Situación.
  final EstadoResto estado;

  /// Día en que se cerró.
  final Dia? cerradoEl;

  /// Comida o cena en que se comió (solo si [estado] es comido).
  final Momento? comidoEn;

  /// Sigue pendiente y dentro de plazo.
  bool vigenteEn(Dia hoy) =>
      estado == EstadoResto.pendiente && hoy.compareTo(caducaEl) <= 0;

  /// Sigue pendiente pero ya pasó el plazo.
  bool vencidoEn(Dia hoy) =>
      estado == EstadoResto.pendiente && hoy.compareTo(caducaEl) > 0;

  /// Días que quedan hasta el plazo (0 = hoy es el último día).
  int diasQuedan(Dia hoy) => caducaEl.diasDesde(hoy);

  /// Copia cerrada con un estado final.
  ///
  /// Args:
  ///   estado: comido, tirado o tirado sin confirmar.
  ///   dia: día del cierre.
  ///   momento: comida o cena en que se comió, si se comió.
  ///
  /// Returns:
  ///   El resto cerrado.
  Resto cerrar(EstadoResto estado, Dia dia, {Momento? momento}) {
    exigir(estado != EstadoResto.pendiente, 'Cerrar exige un estado final.');
    return Resto(
      id: id,
      recetaId: recetaId,
      raciones: raciones,
      lugar: lugar,
      guardadoEl: guardadoEl,
      caducaEl: caducaEl,
      buscado: buscado,
      estado: estado,
      cerradoEl: dia,
      comidoEn: estado == EstadoResto.comido ? momento : null,
    );
  }
}

/// Crea el resto de una comida, con su plazo prudente.
///
/// Args:
///   id: identificador (0 si es nuevo).
///   receta: receta cocinada.
///   cantidad: cuánto ha sobrado.
///   lugar: nevera o congelador.
///   hoy: día en que se guarda.
///   buscado: se hizo de más a propósito.
///
/// Returns:
///   El resto, o null si no sobró nada.
///
/// Throws:
///   ErrorDominio: si el plato no admite ese lugar (una ensalada no se
///     congela).
Resto? guardarResto({
  int id = 0,
  required Receta receta,
  required CantidadResto cantidad,
  required LugarResto lugar,
  required Dia hoy,
  bool buscado = false,
}) {
  if (cantidad == CantidadResto.nada) return null;
  final tipo = conservacionDe(receta);
  final dias = lugar == LugarResto.nevera ? tipo.nevera : tipo.congelador;
  exigir(dias != null, 'Este plato no se congela.');
  return Resto(
    id: id,
    recetaId: receta.id,
    raciones: cantidad.raciones,
    lugar: lugar,
    guardadoEl: hoy,
    caducaEl: hoy.sumar(dias!),
    buscado: buscado,
  );
}

/// Restos que siguen pendientes, para proponer, ordenados por plazo.
///
/// Args:
///   restos: todos los restos.
///   hoy: día de hoy.
///
/// Returns:
///   Los vigentes, primero los que caducan antes.
List<Resto> restosParaProponer(Iterable<Resto> restos, Dia hoy) => [
  for (final r in restos)
    if (r.vigenteEn(hoy)) r,
]..sort((a, b) => a.caducaEl.compareTo(b.caducaEl));

/// Restos vencidos que llevan [diasCierreAutomatico] días sin respuesta.
///
/// No se supone que el usuario los comió: se dan por tirados.
///
/// Args:
///   restos: todos los restos.
///   hoy: día de hoy.
///
/// Returns:
///   Los restos que hay que cerrar, ya cerrados como tirados sin confirmar.
List<Resto> cierresAutomaticos(Iterable<Resto> restos, Dia hoy) => [
  for (final r in restos)
    if (r.estado == EstadoResto.pendiente &&
        hoy.diasDesde(r.caducaEl) >= diasCierreAutomatico)
      r.cerrar(EstadoResto.tiradoSinConfirmar, hoy),
];

/// Comensales que no pueden comer un resto por sus alergias.
///
/// Args:
///   receta: receta del resto, cuyos alérgenos hereda.
///   alergias: alergias por id de comensal.
///
/// Returns:
///   Ids de quienes no deben comerlo.
Set<int> quienesNoPueden(Receta receta, Map<int, Set<Alergeno>> alergias) => {
  for (final MapEntry(:key, :value) in alergias.entries)
    if (value.any(receta.alergenos.contains)) key,
};

/// Coste aproximado de una ración casera por tipo de plato, en euros.
///
/// Referencia propia, prudente y marcada siempre como aproximada; con
/// tickets de la despensa se sustituirá por el precio real.
const costeRacionAprox = <GrupoPlato, double>{
  GrupoPlato.legumbre: 1.2,
  GrupoPlato.pasta: 1.1,
  GrupoPlato.arroz: 1.3,
  GrupoPlato.carne: 2.8,
  GrupoPlato.pescado: 3.2,
  GrupoPlato.huevo: 1.1,
  GrupoPlato.verdura: 1.4,
  GrupoPlato.sopa: 1.0,
  GrupoPlato.otro: 1.6,
};

/// Gramos de una ración media, para hablar de kilos.
const gramosRacion = 300;

/// Resumen del aprovechamiento de restos en un periodo.
@immutable
class ResumenRestos {
  /// Crea el resumen.
  const ResumenRestos({
    required this.racionesComidas,
    required this.racionesTiradas,
    required this.euros,
  });

  /// Raciones de resto que se confirmó que se comieron.
  final double racionesComidas;

  /// Raciones tiradas (confirmado o sin respuesta).
  final double racionesTiradas;

  /// Ahorro aproximado: raciones comidas por su coste.
  final double euros;

  /// Kilos aprovechados aproximados.
  double get kilos => racionesComidas * gramosRacion / 1000;
}

/// Resume los restos cerrados en un periodo.
///
/// Solo cuenta como ahorro lo que alguien confirmó que se comió.
///
/// Args:
///   restos: restos.
///   recetas: recetas por id, para el coste por ración.
///   desde: primer día del periodo.
///   hasta: último día del periodo.
///
/// Returns:
///   El resumen.
ResumenRestos resumirRestos(
  Iterable<Resto> restos,
  Map<int, Receta> recetas, {
  required Dia desde,
  required Dia hasta,
}) {
  var comidas = 0.0;
  var tiradas = 0.0;
  var euros = 0.0;
  for (final r in restos) {
    final c = r.cerradoEl;
    if (c == null || c.compareTo(desde) < 0 || c.compareTo(hasta) > 0) {
      continue;
    }
    switch (r.estado) {
      case EstadoResto.comido:
        comidas += r.raciones;
        final grupo = recetas[r.recetaId]?.grupo ?? GrupoPlato.otro;
        euros += r.raciones * costeRacionAprox[grupo]!;
      case EstadoResto.tirado || EstadoResto.tiradoSinConfirmar:
        tiradas += r.raciones;
      case EstadoResto.pendiente:
        break;
    }
  }
  return ResumenRestos(
    racionesComidas: comidas,
    racionesTiradas: tiradas,
    euros: euros,
  );
}

/// Propone cocinar menos si una receta suele sobrar.
///
/// Si en al menos 3 de las últimas 4 veces que se cocinó sobró sin
/// buscarlo, propone quitar una ración (nunca por debajo de 1).
///
/// Args:
///   sobro: por cada vez que se cocinó, de más antigua a más reciente, si
///     sobró sin buscarlo.
///   racionesHabituales: raciones que se suelen cocinar.
///
/// Returns:
///   Las raciones propuestas, o null si no hay motivo.
int? racionesSugeridas(List<bool> sobro, int racionesHabituales) {
  if (racionesHabituales <= 1 || sobro.length < 3) return null;
  final ultimas = sobro.sublist(sobro.length > 4 ? sobro.length - 4 : 0);
  return ultimas.where((s) => s).length >= 3 ? racionesHabituales - 1 : null;
}

/// Raciones que se cocinan de más para quienes comen.
///
/// Args:
///   raciones: raciones que se van a cocinar.
///   comensales: quienes comen hoy.
///
/// Returns:
///   Las raciones de más, o 0 si no sobra nada (o nadie está marcado).
int racionesDeMas(int raciones, int comensales) =>
    comensales <= 0 || raciones <= comensales ? 0 : raciones - comensales;

/// Respuesta de un toque que corresponde a unas raciones previstas.
///
/// Args:
///   raciones: raciones de más que se cocinaron.
///
/// Returns:
///   La cantidad que se propone marcada al preguntar «¿Sobró?».
CantidadResto cantidadPrevista(int raciones) => switch (raciones) {
  <= 0 => CantidadResto.nada,
  <= 2 => CantidadResto.unaODos,
  _ => CantidadResto.mas,
};

/// Resultado de comerse parte (o todo) de un resto.
typedef ComidaDeResto = ({Resto comido, Resto? queda});

/// Reparte un resto entre lo que se come y lo que queda.
///
/// Cada persona cuenta como una ración, sin pasar de las que había: si se
/// acaba, cuenta todo lo que había. Si queda algo, lo comido se separa en
/// un resto nuevo (id 0) ya cerrado y el original sigue pendiente con las
/// raciones que quedan y el mismo plazo.
///
/// Args:
///   resto: resto pendiente.
///   personas: quienes se lo comen.
///   dia: día en que se come.
///   momento: comida o cena.
///   acabado: no queda nada.
///
/// Returns:
///   Lo comido y, si queda algo, lo que sigue guardado.
///
/// Throws:
///   ErrorDominio: si nadie se lo come o el resto no está pendiente.
ComidaDeResto comerParte(
  Resto resto, {
  required int personas,
  required Dia dia,
  required Momento momento,
  required bool acabado,
}) {
  exigir(personas > 0, 'Alguien tiene que comérselo.');
  exigir(resto.estado == EstadoResto.pendiente, 'Este resto ya no está.');
  final quedan = resto.raciones - personas;
  if (acabado || quedan < CantidadResto.poco.raciones) {
    return (
      comido: resto.cerrar(EstadoResto.comido, dia, momento: momento),
      queda: null,
    );
  }
  final comido = Resto(
    id: 0,
    recetaId: resto.recetaId,
    raciones: personas.toDouble(),
    lugar: resto.lugar,
    guardadoEl: resto.guardadoEl,
    caducaEl: resto.caducaEl,
    buscado: resto.buscado,
  ).cerrar(EstadoResto.comido, dia, momento: momento);
  final queda = Resto(
    id: resto.id,
    recetaId: resto.recetaId,
    raciones: quedan,
    lugar: resto.lugar,
    guardadoEl: resto.guardadoEl,
    caducaEl: resto.caducaEl,
    buscado: resto.buscado,
  );
  return (comido: comido, queda: queda);
}

/// Restos cuyo último día para comerlos es [dia].
///
/// Args:
///   restos: todos los restos.
///   dia: día del aviso.
///
/// Returns:
///   Los pendientes que acaban ese día.
List<Resto> ultimoDiaEn(Iterable<Resto> restos, Dia dia) => [
  for (final r in restos)
    if (r.estado == EstadoResto.pendiente && r.caducaEl == dia) r,
];
