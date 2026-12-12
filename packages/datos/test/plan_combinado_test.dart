import 'package:datos/src/semilla/guiones_carne_huevo.dart';
import 'package:datos/src/semilla/guiones_legumbre_pasta.dart';
import 'package:datos/src/semilla/guiones_muestra.dart';
import 'package:datos/src/semilla/guiones_otros.dart';
import 'package:datos/src/semilla/guiones_pescado_arroz.dart';
import 'package:datos/src/semilla/guiones_verdura_sopa.dart';
import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

void main() {
  final todos = [
    ...guionesMuestra,
    ...guionesLegumbrePasta,
    ...guionesCarneHuevo,
    ...guionesPescadoArroz,
    ...guionesVerduraSopa,
    ...guionesOtros,
  ];
  (GuionReceta, PlanCocina) plato(String titulo) {
    final g = todos.firstWhere((g) => g.titulo == titulo).aGuion();
    return (g, planificar(g));
  }

  /// Comprueba que nadie hace dos cosas con las manos a la vez (salvo lo
  /// corto junto a un fuego vigilado o lo urgente que interrumpe una
  /// preparación) y que no se usan más fuegos de los que hay.
  void comprobar(PlanCombinado c, Cocina cocina) {
    final manos = [
      for (final t in c.tareas)
        if (t.tarea.tipo == TipoTarea.activa && t.tarea.duracion > 5) t,
    ];
    for (final a in manos) {
      for (final b in manos) {
        if (identical(a, b)) continue;
        final solapan =
            a.tarea.inicio < b.tarea.fin && b.tarea.inicio < a.tarea.fin;
        expect(solapan, isFalse, reason: '${a.tarea.texto} / ${b.tarea.texto}');
      }
    }
    expect(c.fuegos, lessThanOrEqualTo(cocina.fuegos));
    for (final a in c.tareas.where((t) => t.recurso == Recurso.horno)) {
      for (final b in c.tareas.where((t) => t.recurso == Recurso.horno)) {
        if (a.plato == b.plato || a.grados == null || b.grados == null) {
          continue;
        }
        if (a.grados == b.grados) continue;
        expect(
          a.tarea.inicio < b.tarea.fin && b.tarea.inicio < a.tarea.fin,
          isFalse,
          reason: 'horno a ${a.grados} y ${b.grados} °C a la vez',
        );
      }
    }
  }

  test(
    'lentejas y pollo al horno: a la vez y mucho antes que por separado',
    () {
      final c = combinar([
        plato('Lentejas estofadas'),
        plato('Pollo al horno con patatas'),
      ]);
      comprobar(c, const Cocina());
      expect(c.total, lessThan(c.porSeparado * 0.7));
      expect((c.fines[0] - c.fines[1]).abs(), lessThanOrEqualTo(5));
      expect(c.fuegos, 1);
      expect(c.horno, isTrue);
    },
  );

  test('el segundo plato, 15 minutos después del primero', () {
    final c = combinar([
      plato('Lentejas estofadas'),
      plato('Pollo al horno con patatas'),
    ], desfase: 15);
    expect(c.fines[1] - c.fines[0], inInclusiveRange(10, 20));
  });

  test('sin horno se avisa', () {
    final c = combinar([
      plato('Pollo al horno con patatas'),
    ], cocina: const Cocina(horno: false));
    expect(c.faltaHorno, isTrue);
  });

  test('una receta sola: nunca más larga y a veces más corta', () {
    var mejoran = 0;
    for (final g in todos) {
      final guion = g.aGuion();
      final plan = planificar(guion);
      final mejor = planEnCocina(guion, plan);
      expect(mejor.total, lessThanOrEqualTo(plan.total), reason: g.titulo);
      expect(mejor.tareas, hasLength(plan.tareas.length), reason: g.titulo);
      if (mejor.total < plan.total) mejoran++;
    }
    expect(mejoran, greaterThan(0));
  });

  test('parejas de recetas de serie: reglas de la cocina y con 1 fuego', () {
    for (var i = 0; i < todos.length; i += 3) {
      final a = todos[i].aGuion();
      final b = todos[(i * 7 + 5) % todos.length].aGuion();
      final platos = [(a, planificar(a)), (b, planificar(b))];
      for (final cocina in [const Cocina(), const Cocina(fuegos: 1)]) {
        final c = combinar(platos, cocina: cocina);
        comprobar(c, cocina);
        expect(
          c.total,
          lessThanOrEqualTo(c.porSeparado + 5),
          reason:
              '${todos[i].titulo} + ${todos[(i * 7 + 5) % todos.length].titulo}',
        );
      }
    }
  });
}
