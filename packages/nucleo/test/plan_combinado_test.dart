import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

PasoGuiado paso(
  String accion, {
  int? m,
  String? f,
  List<String> i = const [],
}) => PasoGuiado(accion: accion, minutos: m, fuego: f, ingredientes: i);

GuionReceta guion(List<PasoGuiado> pasos) => GuionReceta(
  fases: [
    FaseGuion(titulo: 'Hacer', tiempo: '10 min', resumen: 'R', pasos: pasos),
  ],
);

(GuionReceta, PlanCocina) plato(GuionReceta g) => (g, planificar(g));

final guiso = guion([
  paso('Pica la cebolla y el pimiento.', i: ['1 cebolla', '1 pimiento']),
  paso('Pocha la verdura en la olla.', m: 8, f: 'Medio'),
  paso('Añade el agua y deja que se haga despacio.', m: 30, f: 'Bajo'),
  paso('Prueba, sala y deja reposar.', m: 5),
]);

GuionReceta asado(int grados) => guion([
  paso(
    'Enciende el horno a $grados °C. Corta las patatas en rodajas.',
    f: 'Horno $grados °C',
    i: ['4 patatas'],
  ),
  paso(
    'Asa el pollo y riégalo a mitad de tiempo.',
    m: 40,
    f: 'Horno $grados °C',
  ),
  paso('Gratina 5 minutos.', m: 5, f: 'Grill'),
]);

final horneadoConSalsa = guion([
  paso('Mete la bandeja en el horno.', m: 30, f: 'Horno 180 °C'),
  paso('Pica la cebolla para la salsa.', i: ['1 cebolla']),
  paso('Haz la salsa a fuego medio.', m: 10, f: 'Medio'),
  paso('Sirve la carne con la salsa.'),
]);

void main() {
  test('recursos y grados de cada paso', () {
    expect(recursoDe(paso('Asa.', m: 30, f: 'Horno 200 °C')), Recurso.horno);
    expect(recursoDe(paso('Hornea el bizcocho.', m: 30)), Recurso.horno);
    expect(recursoDe(paso('Pocha.', m: 8, f: 'Medio')), Recurso.fuego);
    expect(recursoDe(paso('Pica la cebolla.')), Recurso.nada);
    expect(gradosDe(paso('Asa.', f: 'Horno 200 °C')), 200);
    expect(gradosDe(paso('Pica.')), isNull);
  });

  test('dos platos comparten manos, fuego y horno y terminan a la vez', () {
    final c = combinar([plato(guiso), plato(asado(200))]);
    expect(c.total, lessThan(c.porSeparado));
    expect(c.ahorro, greaterThan(0));
    expect((c.fines[0] - c.fines[1]).abs(), lessThanOrEqualTo(5));
    expect(c.fuegos, 1);
    expect(c.horno, isTrue);
    expect(c.faltaHorno, isFalse);
    expect(c.manos, greaterThan(0));
    expect(c.planes, hasLength(2));
    // Cada plato conserva el orden de su receta.
    for (final p in c.planes) {
      final orden = [for (final t in p.tareas) t.paso];
      expect(orden, [...orden]..sort());
    }
  });

  test('el segundo plato termina después si se pide', () {
    final c = combinar([plato(guiso), plato(asado(200))], desfase: 15);
    expect(c.fines[1] - c.fines[0], inInclusiveRange(10, 20));
  });

  test('con un solo fuego, dos guisos van uno detrás de otro al fuego', () {
    final c = combinar([
      plato(guiso),
      plato(guiso),
    ], cocina: const Cocina(fuegos: 1));
    expect(c.fuegos, 1);
    final dos = combinar([plato(guiso), plato(guiso)]);
    expect(dos.fuegos, 2);
    expect(dos.total, lessThan(c.total));
  });

  test('horno a dos temperaturas: uno detrás de otro', () {
    final c = combinar([plato(asado(180)), plato(asado(220))]);
    final horno = [
      for (final t in c.tareas)
        if (t.recurso == Recurso.horno && t.grados != null) t,
    ];
    for (final a in horno) {
      for (final b in horno) {
        if (a.plato == b.plato) continue;
        expect(
          a.tarea.inicio < b.tarea.fin && b.tarea.inicio < a.tarea.fin,
          isFalse,
        );
      }
    }
  });

  test('sin horno se avisa', () {
    final c = combinar([plato(asado(200))], cocina: const Cocina(horno: false));
    expect(c.faltaHorno, isTrue);
  });

  test('una receta sigue con la salsa mientras algo está en el horno', () {
    final (g, plan) = plato(horneadoConSalsa);
    final mejor = planEnCocina(g, plan);
    expect(mejor.total, lessThan(plan.total));
    final sirve = mejor.tareas.firstWhere((t) => t.texto.startsWith('Sirve'));
    final horno = mejor.tareas.firstWhere((t) => t.texto.startsWith('Mete'));
    expect(sirve.inicio, greaterThanOrEqualTo(horno.fin));
    // Sin nada que adelantar, el plan es el de siempre.
    final (g2, p2) = plato(guiso);
    expect(identical(planEnCocina(g2, p2), p2), isTrue);
  });
}
