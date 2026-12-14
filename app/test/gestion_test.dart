@Tags(['diag'])
library;

import 'package:datos/datos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import 'ayudantes.dart';

void main() {
  final hoy = DateTime(2026, 12, 11, 13);

  testWidgets('el recetario busca y filtra por tipo de plato', (tester) async {
    await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Recetario'));

    await tester.enterText(find.byType(TextField), 'lentejas');
    await asentar(tester);
    expect(find.text('Lentejas estofadas'), findsOneWidget);
    expect(find.text('Lentejas con chorizo'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tocar(tester, find.text('Ingredientes'));
    await tocar(tester, find.text('Pescado').last);
    expect(find.text('Lentejas estofadas'), findsNothing);
  });

  testWidgets('crea una receta propia y la abre', (tester) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Recetario'));
    await tocar(tester, find.text('Nueva receta'));
    await tocar(tester, find.text('Escribir receta'));

    await escribir(
      tester,
      find.widgetWithText(TextFormField, 'Título'),
      'Crema de calabaza de casa',
    );
    await escribir(
      tester,
      find.widgetWithText(TextFormField, 'Ingredientes (uno por línea)'),
      '1 calabaza\n1 cebolla\nSal',
    );
    await escribir(
      tester,
      find.widgetWithText(TextField, 'Empieza aquí a escribir'),
      '\u200BCuece.\nTritura.',
    );
    await tocar(tester, find.text('Guardar'));

    expect(find.text('Crema de calabaza de casa'), findsOneWidget);
    await verPasos(tester);
    expect(find.text('Tritura.'), findsOneWidget);
    final guardada = (await tester.runAsync(
      () => RepositorioRecetasSql(db).todas(),
    ))!.firstWhere((r) => r.titulo == 'Crema de calabaza de casa');
    expect(guardada.origen, OrigenReceta.propia);
    expect(guardada.ingredientes.where((l) => l.baseId != null), isNotEmpty);
  });

  testWidgets('valora una receta por comensal', (tester) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Recetario'));
    // La rejilla es perezosa y con 402 platos «Lentejas estofadas» no
    // está construida al abrir: se busca primero, como haría la familia.
    await tester.enterText(find.byType(TextField), 'lentejas estofadas');
    await asentar(tester);
    await tocar(tester, find.text('Lentejas estofadas'));
    // La ficha es larga: los gustos quedan bajo el pliegue.
    await buscar(tester, find.widgetWithText(ChoiceChip, 'Le gusta').first);
    await tocar(tester, find.widgetWithText(ChoiceChip, 'Le gusta').first);

    final gustos = (await tester.runAsync(
      () => RepositorioGustosSql(db).porReceta(),
    ))!;
    expect(gustos.values.single, GustoReceta.leGusta);
  });

  testWidgets('edita un comensal: dieta flexible libre los findes', (
    tester,
  ) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await irA(tester, 'Comensales');
    await tocar(tester, find.text('Carmen'));

    await tocar(tester, find.widgetWithText(SwitchListTile, 'Vegetariana'));
    await tocar(tester, find.text('Flexible'));
    await tocar(tester, find.text('Libre los fines de semana'));
    await tocar(tester, find.text('Guardar'));

    expect(find.textContaining('vegetariana (flexible)'), findsOneWidget);
    final carmen = (await tester.runAsync(
      () => RepositorioComensalesSql(db).todos(),
    ))!.firstWhere((c) => c.nombre == 'Carmen');
    expect(carmen.dietas.single.flexibilidad, Flexibilidad.flexible);
    expect(carmen.dietas.single.libreFinesDeSemana, isTrue);
  });

  testWidgets('con dieta flexible, Hoy permite marcar un día especial', (
    tester,
  ) async {
    final db = await abrir(
      tester,
      hoy,
      comensales: [
        Comensal(
          id: 0,
          nombre: 'Ana',
          dietas: [
            Dieta(tipo: TipoDieta.vegana, flexibilidad: Flexibilidad.flexible),
          ],
        ),
      ],
    );
    await tocar(tester, find.text('Hoy es un día especial'));

    final especiales = (await tester.runAsync(
      () => RepositorioComidasSql(db).diasEspecialesDesde(Dia(2026, 12, 11)),
    ))!;
    expect(especiales.single.momento, Momento.comida);

    await tocar(tester, find.text('Hoy es un día especial'));
    expect(
      await tester.runAsync(
        () => RepositorioComidasSql(db).diasEspecialesDesde(Dia(2026, 12, 11)),
      ),
      isEmpty,
    );
  });

  testWidgets('el historial agrupa por día', (tester) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await tester.runAsync(() async {
      final recetas = await RepositorioRecetasSql(db).todas();
      final comidas = RepositorioComidasSql(db);
      for (final (dia, momento, receta) in [
        (Dia(2026, 12, 10), Momento.cena, recetas[0]),
        (Dia(2026, 12, 10), Momento.comida, recetas[1]),
        (Dia(2026, 12, 1), Momento.comida, recetas[2]),
      ]) {
        await comidas.guardar(
          Comida(
            dia: dia,
            momento: momento,
            recetaId: receta.id,
            comensales: {1},
          ),
        );
      }
    });
    await irA(tester, 'Historial');

    expect(find.text('Ayer, 10 de diciembre'), findsOneWidget);
    expect(find.text('Martes, 1 de diciembre'), findsOneWidget);
    final cena = tester.getTopLeft(find.text('Cena')).dy;
    final comida = tester.getTopLeft(find.text('Comida').last).dy;
    expect(cena, lessThan(comida));
  });
}
