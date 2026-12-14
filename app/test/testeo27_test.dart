import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/hoy/aprender.dart';
import 'package:que_hago_de_comer/recetas/paso_guiado_vista.dart';

import 'ayudantes.dart';

void main() {
  group('testeo 27', () {
    test('20: franjas 04:00-18:30 comida y 18:30-04:00 cena', () {
      expect(Momento.para(DateTime(2026, 12, 14, 17, 48)), Momento.comida);
      expect(Momento.para(DateTime(2026, 12, 14, 18, 30)), Momento.cena);
      expect(Momento.para(DateTime(2026, 12, 14, 3, 59)), Momento.cena);
      expect(Momento.para(DateTime(2026, 12, 14, 4, 0)), Momento.comida);
      expect(Dia.delMomento(DateTime(2026, 12, 14, 2)), Dia(2026, 12, 13));
    });

    test('2/12: el gasto no se pregunta en Alimentar, solo en Ajustes', () {
      expect(preguntasAprender.any((p) => p.id == 'presupuesto'), isFalse);
      expect(chipsAprendido({'presupuesto': 'normal'}), isEmpty);
    });

    test('5/8/12: Most Likely, edades de peques y casa/fuera llano', () {
      final porId = {for (final p in preguntasAprender) p.id: p};
      expect(porId['platos_casa']!.titulo, '¿Cuál te gusta más?');
      expect(porId['platos_no']!.titulo, '¿Cuál no os gusta?');
      expect(
        porId['ninos']!.opciones.map((o) => o.etiqueta),
        containsAll([
          'Sí, peques (hasta 6 años)',
          'Niños ya mayores (de 7 a 12 años)',
          'Sin niños',
        ]),
      );
      expect(porId['ninos']!.ayuda, contains('sin picante'));
      expect(
        porId['casa_fuera']!.titulo,
        '¿Qué os apetece más cuando cocináis en casa?',
      );
      expect(
        porId['casa_fuera']!.opciones.map((o) => o.etiqueta),
        contains('Algo distinto, como cuando salís a comer fuera'),
      );
    });

    test('15/16: aviso de alergia es paso previo sin ingredientes', () {
      final previo = pasoAlergias({
        Alergeno.cacahuete,
        Alergeno.gluten,
      }, const {})!;
      expect(previo.esPrevio, isTrue);
      expect(previo.fase, 'Antes de empezar');
      expect(cantidadesDe(previo, ['Cacahuete picado', 'Harina'], 1), isEmpty);
    });

    test('20bis: el historial guarda los dos platos del hueco', () async {
      final db = BaseDatos(NativeDatabase.memory());
      addTearDown(db.close);
      await sembrar(db);
      final comensales = RepositorioComensalesSql(db);
      final angel = await comensales.guardar(Comensal(id: 0, nombre: 'Angel'));
      final pepe = await comensales.guardar(Comensal(id: 0, nombre: 'Pepe'));
      final recetas = await RepositorioRecetasSql(db).todas();
      final repo = RepositorioComidasSql(db);
      final dia = Dia(2026, 12, 14);
      await repo.guardar(
        Comida(
          dia: dia,
          momento: Momento.comida,
          recetaId: recetas[0].id,
          comensales: {angel.id},
        ),
      );
      await repo.anadir(
        Comida(
          dia: dia,
          momento: Momento.comida,
          recetaId: recetas[1].id,
          comensales: {pepe.id},
        ),
      );
      final historial = await repo.entre(dia, dia);
      expect(historial.map((c) => c.recetaId), [recetas[0].id, recetas[1].id]);
    });

    testWidgets('21/22/23: Ideas de hoy sin semana, historial ni textos', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(412, 915)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await abrir(
        tester,
        DateTime(2026, 12, 14, 13),
        comensales: [Comensal(id: 0, nombre: 'Angel')],
      );
      expect(find.text('Esta semana'), findsNothing);
      expect(find.text('Historial'), findsNothing);
      expect(
        find.textContaining('Qué cocino hoy para que les guste'),
        findsNothing,
      );
      await buscar(tester, find.text('Dame tres ideas'));
      expect(find.text('Dame tres ideas'), findsOneWidget);
    });

    testWidgets('20: a las 17:48 es comida, no cena', (tester) async {
      tester.view
        ..physicalSize = const Size(412, 915)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await abrir(
        tester,
        DateTime(2026, 12, 14, 17, 48),
        comensales: [Comensal(id: 0, nombre: 'Angel')],
      );
      expect(find.text('Para la comida de hoy'), findsOneWidget);
      expect(find.text('Para la cena de hoy'), findsNothing);
      await tocar(tester, find.text('Dame tres ideas'));
      expect(find.text('Hoy en la mesa'), findsOneWidget);
      expect(find.text('Cena en la mesa'), findsNothing);
    });
  });
}
