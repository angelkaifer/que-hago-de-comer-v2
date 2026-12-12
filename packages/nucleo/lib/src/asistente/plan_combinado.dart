/// Plan de varios fuegos: uno o dos platos a la vez en una cocina real.
///
/// Parte del plan de tiempos de cada receta ([planificar]) y lo vuelve a
/// colocar minuto a minuto con lo que hay en la cocina: una sola persona
/// (sus manos hacen una cosa a la vez), los fuegos disponibles y un horno con
/// una sola temperatura. Se respeta el orden de cada receta; entre dos
/// recetas no hay dependencias, solo comparten las manos, los fuegos y el
/// horno.
///
/// Reglas prudentes:
/// - Lo que se cocina solo (una espera al fuego o al horno) no se alarga: si
///   al terminar hay que actuar con algo corto (bajar el fuego, regar), eso
///   tiene prioridad y, si hace falta, interrumpe una preparación del otro
///   plato.
/// - Dentro de una receta, una espera en el horno deja seguir con los pasos
///   siguientes que no la necesitan (no juntan, sirven ni sacan lo horneado).
/// - Dos platos al horno a temperaturas distintas van uno detrás del otro.
/// - Los dos platos terminan a la vez, o el segundo [desfase] minutos
///   después del primero.
library;

import 'package:meta/meta.dart';

import '../dominio/guion.dart';
import '../dominio/ingrediente.dart';
import 'plan_cocina.dart';

/// Lo que ocupa un paso además de las manos.
enum Recurso {
  /// Un fuego de la placa.
  fuego,

  /// El horno.
  horno,

  /// Nada: preparación o reposo.
  nada,
}

/// Lo que hay en la cocina de quien cocina.
@immutable
class Cocina {
  /// Crea la cocina.
  ///
  /// Args:
  ///   fuegos: fuegos de la placa (1 a 6).
  ///   horno: si hay horno.
  const Cocina({this.fuegos = 4, this.horno = true})
    : assert(fuegos >= 1 && fuegos <= 6, 'Entre 1 y 6 fuegos');

  /// Fuegos de la placa.
  final int fuegos;

  /// Si hay horno.
  final bool horno;
}

/// Una tarea del plan combinado.
@immutable
class TareaCombinada {
  /// Crea la tarea.
  ///
  /// Args:
  ///   plato: posición del plato (0 o 1).
  ///   tarea: la tarea con su hora en el plan combinado.
  ///   recurso: lo que ocupa además de las manos.
  ///   grados: temperatura del horno, si la dice.
  const TareaCombinada({
    required this.plato,
    required this.tarea,
    required this.recurso,
    this.grados,
  });

  /// Posición del plato.
  final int plato;

  /// Tarea con su hora en el plan combinado.
  final TareaPlan tarea;

  /// Lo que ocupa además de las manos.
  final Recurso recurso;

  /// Temperatura del horno, si la dice.
  final int? grados;
}

/// Plan de uno o dos platos en la misma cocina.
@immutable
class PlanCombinado {
  /// Crea el plan.
  ///
  /// Args:
  ///   planes: plan de cada plato con las horas del plan combinado.
  ///   tareas: todas las tareas, ordenadas por inicio.
  ///   porSeparado: minutos de hacer los platos uno detrás de otro.
  ///   fuegos: fuegos que llegan a usarse a la vez.
  ///   horno: si algún plato usa el horno.
  ///   faltaHorno: algún plato necesita horno y la cocina no tiene.
  PlanCombinado({
    required List<PlanCocina> planes,
    required List<TareaCombinada> tareas,
    required this.porSeparado,
    required this.fuegos,
    required this.horno,
    required this.faltaHorno,
  }) : planes = List.unmodifiable(planes),
       tareas = List.unmodifiable(tareas);

  /// Plan de cada plato, con las horas del plan combinado.
  final List<PlanCocina> planes;

  /// Todas las tareas, ordenadas por inicio.
  final List<TareaCombinada> tareas;

  /// Minutos de hacer los platos uno detrás de otro, cada uno con su plan.
  final int porSeparado;

  /// Fuegos que llegan a usarse a la vez.
  final int fuegos;

  /// Si algún plato usa el horno.
  final bool horno;

  /// Algún plato necesita horno y la cocina no lo tiene.
  final bool faltaHorno;

  /// Minutos desde que se empieza hasta que todo está listo.
  int get total => tareas.fold(0, (m, t) => t.tarea.fin > m ? t.tarea.fin : m);

  /// Minuto en que termina cada plato.
  List<int> get fines => [for (final p in planes) p.total];

  /// Minutos con las manos ocupadas.
  int get manos => tareas
      .where((t) => t.tarea.tipo != TipoTarea.espera)
      .fold(0, (s, t) => s + t.tarea.duracion);

  /// Minutos que se ahorran frente a hacerlos por separado.
  int get ahorro => porSeparado - total;
}

final _grados = RegExp(r'(\d{2,3})\s*°\s*c');

/// Lo que ocupa un paso además de las manos.
///
/// Args:
///   paso: paso del guion.
///
/// Returns:
///   Fuego, horno o nada.
Recurso recursoDe(PasoGuiado paso) {
  final fuego = normalizar(paso.fuego ?? '');
  final accion = normalizar(paso.accion);
  if (fuego.contains('horno') || fuego.contains('grill')) return Recurso.horno;
  if (paso.minutos != null &&
      RegExp(r'\b(horno|hornea|asa|gratina|grill)\b').hasMatch(accion)) {
    return Recurso.horno;
  }
  if (fuego.isNotEmpty) return Recurso.fuego;
  return Recurso.nada;
}

/// Temperatura del horno que dice un paso, si la dice.
///
/// Args:
///   paso: paso del guion.
///
/// Returns:
///   Grados, o null.
int? gradosDe(PasoGuiado paso) {
  final m = _grados.firstMatch(
    normalizar('${paso.fuego ?? ''} ${paso.accion}'),
  );
  return m == null ? null : int.parse(m.group(1)!);
}

/// Pasos que juntan, sirven o sacan lo cocinado: no siguen sin esperar.
final _junta = RegExp(
  r'\b(sirve|emplata|reparte|anade|incorpora|mezcla|junta|vierte|cubre|'
  r'riega|saca|trincha|acompana|coloca|pon|echa|rellena|monta)\b|'
  r'\bcon (el|la|los|las)\b',
);

/// Paso del guion por su índice global (el de [TareaPlan.paso]).
Map<int, PasoGuiado> _pasosPorIndice(GuionReceta guion) {
  final pasos = <int, PasoGuiado>{};
  var i = 0;
  for (final f in guion.fases) {
    for (final p in f.pasos) {
      pasos[i++] = p;
    }
  }
  return pasos;
}

class _Pieza {
  _Pieza(this.plato, this.tarea, this.recurso, this.grados);

  final int plato;
  final TareaPlan tarea;
  final Recurso recurso;
  final int? grados;
  final antes = <_Pieza>[];
  int? inicio;
  int fin = 0;
  int extra = 0; // minutos que se interrumpió

  bool get manos => tarea.tipo != TipoTarea.espera;
  bool get cocina => recurso != Recurso.nada && tarea.tipo != TipoTarea.activa;
}

/// Coloca uno o dos platos en la misma cocina.
///
/// Args:
///   platos: guion y plan de tiempos de cada plato (1 o 2), en orden de
///     servir.
///   cocina: fuegos y horno disponibles.
///   desfase: minutos que el segundo plato termina después del primero.
///
/// Returns:
///   El plan combinado.
PlanCombinado combinar(
  List<(GuionReceta, PlanCocina)> platos, {
  Cocina cocina = const Cocina(),
  int desfase = 0,
}) {
  assert(platos.isNotEmpty && platos.length <= 2, 'Uno o dos platos');
  final piezas = <List<_Pieza>>[];
  for (final (d, (guion, plan)) in platos.indexed) {
    final pasos = _pasosPorIndice(guion);
    final lista = <_Pieza>[
      for (final t in plan.tareas)
        if (pasos[t.paso] case final p?)
          _Pieza(d, t, recursoDe(p), gradosDe(p))
        else
          _Pieza(d, t, Recurso.nada, null),
    ];
    for (final j in lista) {
      for (final i in lista) {
        if (identical(i, j) || i.tarea.fin > j.tarea.inicio) continue;
        if (i.tarea.inicio == j.tarea.inicio && i.tarea.paso >= j.tarea.paso) {
          continue;
        }
        // Mientras algo se hace solo en el horno, se sigue con lo que no lo
        // necesita.
        final sigue =
            i.recurso == Recurso.horno &&
            i.tarea.tipo == TipoTarea.espera &&
            j.recurso != Recurso.horno &&
            !_junta.hasMatch(normalizar(j.tarea.texto));
        if (!sigue) j.antes.add(i);
      }
    }
    piezas.add(lista);
  }

  final todas = [for (final l in piezas) ...l];
  // Lo que queda de cada plato desde cada tarea, para dar prioridad a la
  // cadena más larga.
  final finPlan = [for (final (_, plan) in platos) plan.total];

  void simular(List<int> salida) {
    for (final p in todas) {
      p
        ..inicio = null
        ..fin = 0
        ..extra = 0;
    }
    final placa = <int>{}; // platos con un fuego ocupado
    final horno = <int, int?>{}; // plato en el horno → grados
    bool hecha(_Pieza p, int t) => p.inicio != null && p.fin <= t;
    bool enCurso(_Pieza p, int t) => p.inicio != null && p.fin > t;
    for (var t = 0; t < 2000 && todas.any((p) => !hecha(p, t)); t++) {
      // Fuegos y horno se sueltan al terminar lo último que los usa.
      for (final d in placa.toList()) {
        if (piezas[d]
            .where((p) => p.recurso == Recurso.fuego)
            .every((p) => hecha(p, t))) {
          placa.remove(d);
        }
      }
      for (final d in horno.keys.toList()) {
        if (piezas[d]
            .where((p) => p.recurso == Recurso.horno)
            .every((p) => hecha(p, t))) {
          horno.remove(d);
        }
      }
      final listas = [
        for (final p in todas)
          if (p.inicio == null &&
              t >= salida[p.plato] &&
              p.antes.every((a) => hecha(a, t)))
            p,
      ];
      int urgencia(_Pieza p) {
        final cocinado = p.antes.any(
          (a) => a.cocina && a.fin == t && a.recurso != Recurso.nada,
        );
        return cocinado && p.tarea.duracion <= 5 ? 0 : 1;
      }

      listas.sort((a, b) {
        final u = urgencia(a) - urgencia(b);
        if (u != 0) return u;
        // Cadena más larga primero.
        final ra = finPlan[a.plato] - a.tarea.inicio;
        final rb = finPlan[b.plato] - b.tarea.inicio;
        if (ra != rb) return rb - ra;
        return a.tarea.inicio - b.tarea.inicio;
      });
      for (final p in listas) {
        if (p.recurso == Recurso.fuego &&
            !placa.contains(p.plato) &&
            placa.length >= cocina.fuegos) {
          continue;
        }
        if (p.recurso == Recurso.horno && !horno.containsKey(p.plato)) {
          final otro = horno.entries.where((e) => e.key != p.plato);
          final choca = otro.any(
            (e) => e.value != null && p.grados != null && e.value != p.grados,
          );
          if (choca) continue;
        }
        if (p.manos) {
          final ocupan = todas.where((q) => q.manos && enCurso(q, t));
          // Una preparación de otro plato se interrumpe para lo urgente y
          // corto; junto a un fuego vigilado caben tareas de 5 minutos.
          final libre = ocupan.every(
            (q) =>
                (q.tarea.tipo == TipoTarea.vigilada &&
                    p.tarea.tipo == TipoTarea.activa &&
                    p.tarea.duracion <= 5) ||
                (urgencia(p) == 0 &&
                    q.plato != p.plato &&
                    q.tarea.tipo == TipoTarea.activa &&
                    q.recurso == Recurso.nada),
          );
          if (!libre) continue;
          if (urgencia(p) == 0) {
            for (final q in ocupan) {
              if (q.tarea.tipo == TipoTarea.activa &&
                  q.recurso == Recurso.nada) {
                q
                  ..fin += p.tarea.duracion
                  ..extra += p.tarea.duracion;
              }
            }
          }
        }
        p
          ..inicio = t
          ..fin = t + p.tarea.duracion;
        if (p.recurso == Recurso.fuego) placa.add(p.plato);
        if (p.recurso == Recurso.horno) {
          horno[p.plato] = p.grados ?? horno[p.plato];
        }
      }
    }
  }

  int finDe(int d) => piezas[d].fold(0, (m, p) => p.fin > m ? p.fin : m);

  // Los platos terminan a la vez (o con el desfase pedido): el que acaba
  // antes empieza más tarde. Se prueba cada retraso y se queda el que mejor
  // junta los finales sin alargar de más.
  final salida = List<int>.filled(platos.length, 0);
  simular(salida);
  if (platos.length == 2) {
    int desajuste() => (finDe(1) - desfase - finDe(0)).abs();
    int coste() {
      final total = finDe(0) > finDe(1) ? finDe(0) : finDe(1);
      final d = desajuste();
      return (d <= 5 ? 0 : d * 10) + total;
    }

    final dif = finDe(1) - desfase - finDe(0);
    if (dif.abs() > 5) {
      final d = dif > 0 ? 0 : 1;
      var mejor = (0, coste());
      for (var k = 1; k <= dif.abs() + 10; k++) {
        salida[d] = k;
        simular(salida);
        final c = coste();
        if (c < mejor.$2) mejor = (k, c);
      }
      salida[d] = mejor.$1;
      simular(salida);
    }
  }
  // Empieza en el minuto 0.
  final cero = todas.fold(1 << 30, (m, p) => p.inicio! < m ? p.inicio! : m);

  final planes = <PlanCocina>[];
  final tareas = <TareaCombinada>[];
  for (final (d, (_, plan)) in platos.indexed) {
    final nuevas = <int, TareaPlan>{};
    for (final p in piezas[d]) {
      final t = p.tarea;
      nuevas[t.paso] = TareaPlan(
        paso: t.paso,
        texto: t.texto,
        tipo: t.tipo,
        inicio: p.inicio! - cero,
        duracion: t.duracion + p.extra,
        fase: t.fase,
        durante: t.durante,
        estimada: t.estimada,
      );
    }
    // «Aprovecha la espera de…» solo si sigue cayendo dentro de ella.
    final lista =
        [
          for (final t in nuevas.values)
            if (t.durante case final dur?)
              if (nuevas[dur] case final e?
                  when e.inicio <= t.inicio && e.fin >= t.inicio)
                t
              else
                TareaPlan(
                  paso: t.paso,
                  texto: t.texto,
                  tipo: t.tipo,
                  inicio: t.inicio,
                  duracion: t.duracion,
                  fase: t.fase,
                  estimada: t.estimada,
                )
            else
              t,
        ]..sort(
          (a, b) =>
              a.inicio != b.inicio ? a.inicio - b.inicio : a.paso - b.paso,
        );
    final avisos = [
      for (final a in plan.avisos)
        AvisoPlan(
          minuto:
              a.minuto +
              ((nuevas[a.antesDePaso]?.inicio ?? 0) -
                  (plan.tareas
                          .where((t) => t.paso == a.antesDePaso)
                          .firstOrNull
                          ?.inicio ??
                      0)),
          texto: a.texto,
          antesDePaso: a.antesDePaso,
        ),
    ];
    planes.add(
      PlanCocina(
        tareas: lista,
        avisos: avisos,
        previas: plan.previas,
        enSerie: plan.enSerie,
        hornoMovido: plan.hornoMovido,
      ),
    );
    for (final p in piezas[d]) {
      tareas.add(
        TareaCombinada(
          plato: d,
          tarea: lista.firstWhere((t) => t.paso == p.tarea.paso),
          recurso: p.recurso,
          grados: p.grados,
        ),
      );
    }
  }
  tareas.sort(
    (a, b) => a.tarea.inicio != b.tarea.inicio
        ? a.tarea.inicio - b.tarea.inicio
        : a.plato != b.plato
        ? a.plato - b.plato
        : a.tarea.paso - b.tarea.paso,
  );

  // Fuegos a la vez: platos con algún fuego en marcha en cada minuto.
  var fuegos = 0;
  final total = tareas.fold(0, (m, t) => t.tarea.fin > m ? t.tarea.fin : m);
  for (var t = 0; t < total; t++) {
    final n = {
      for (final d in piezas.indexed)
        if (tareas.any(
          (x) =>
              x.plato == d.$1 &&
              x.recurso == Recurso.fuego &&
              x.tarea.inicio <= t &&
              x.tarea.fin > t,
        ))
          d.$1,
    }.length;
    if (n > fuegos) fuegos = n;
  }
  final usaHorno = tareas.any((t) => t.recurso == Recurso.horno);
  return PlanCombinado(
    planes: planes,
    tareas: tareas,
    porSeparado: platos.fold(0, (s, p) => s + p.$2.total),
    fuegos: fuegos,
    horno: usaHorno,
    faltaHorno: usaHorno && !cocina.horno,
  );
}

/// Plan de una sola receta aprovechando la cocina: si mientras algo está en
/// el horno se puede seguir con otros pasos, el plan se acorta.
///
/// Args:
///   guion: guion de la receta.
///   plan: su plan de tiempos.
///   cocina: fuegos y horno disponibles.
///
/// Returns:
///   El plan más corto de los dos (el de siempre si empatan).
PlanCocina planEnCocina(
  GuionReceta guion,
  PlanCocina plan, {
  Cocina cocina = const Cocina(),
}) {
  final c = combinar([(guion, plan)], cocina: cocina);
  return c.total < plan.total ? c.planes.single : plan;
}
