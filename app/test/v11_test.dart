import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import 'ayudantes.dart';

void main() {
  final hoy = DateTime(2026, 12, 11, 13);

  Future<void> apuntar(
    BaseDatos db,
    WidgetTester tester,
    Dia dia,
    Momento momento,
    String titulo,
    Set<int> comensales,
  ) => tester.runAsync(() async {
    final receta = (await RepositorioRecetasSql(
      db,
    ).todas()).firstWhere((r) => r.titulo == titulo);
    await RepositorioComidasSql(db).guardar(
      Comida(
        dia: dia,
        momento: momento,
        recetaId: receta.id,
        comensales: comensales,
      ),
    );
  });

  testWidgets('las propuestas explican lo descartado', (tester) async {
    await abrir(tester, hoy, comensales: familia);
    await buscar(tester, find.text('Dame tres ideas'));
    await tocar(tester, find.text('Dame tres ideas'));
    // Las tres ideas de hoy las puede comer Lucía (gluten): junto a
    // la común se dice que puede comerla, sin apartado aparte.
    expect(find.text('Hacemos esta'), findsWidgets);
    await buscar(tester, find.text('Para Lucía'));
    expect(find.text('Para Lucía'), findsOneWidget);
    expect(find.textContaining('un plato aparte'), findsNothing);
  });

  testWidgets('el recetario filtra por tiempo y momento', (tester) async {
    await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Recetario'));
    await tester.enterText(find.byType(TextField), 'lentejas');
    await asentar(tester);
    expect(find.text('Lentejas estofadas'), findsOneWidget);

    await tocar(tester, find.text('Tiempo'));
    await tocar(tester, find.text('≤ 20\u00a0min').last);
    expect(find.text('Lentejas estofadas'), findsNothing);

    await tocar(tester, find.text('≤ 20\u00a0min'));
    await tocar(tester, find.text('Cualquier tiempo').last);
    await tocar(tester, find.text('Momento'));
    await tocar(tester, find.text('Cena').last);
    expect(find.text('Lentejas estofadas'), findsNothing);
  });

  testWidgets('el recetario filtra por estilo y por técnica', (tester) async {
    await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Recetario'));
    await tester.enterText(find.byType(TextField), 'lentejas');
    await asentar(tester);
    await tocar(tester, find.text('Estilo'));
    await tocar(tester, find.text('Cuchara').last);
    expect(find.text('Lentejas estofadas'), findsOneWidget);
    expect(find.text('Ensalada de lentejas'), findsNothing);

    await tocar(tester, find.text('Más filtros'));
    await tocar(tester, find.widgetWithText(ChoiceChip, 'Horno'));
    await tocar(tester, find.text('Listo'));
    expect(find.text('Más filtros (1)'), findsOneWidget);
    expect(find.text('Lentejas estofadas'), findsNothing);
  });

  testWidgets('la receta ajusta los ingredientes a quienes comen', (
    tester,
  ) async {
    await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Recetario'));
    await tester.enterText(find.byType(TextField), 'lentejas estofadas');
    await asentar(tester);
    await tocar(tester, find.text('Lentejas estofadas'));

    await buscar(tester, find.text('2 raciones'));
    expect(find.text('2 raciones'), findsOneWidget);
    await buscar(tester, find.text('lentejas'));
    expect(find.text('200 g'), findsOneWidget);
    await tocar(tester, find.byTooltip('Más raciones'));
    expect(find.text('300 g'), findsOneWidget);
  });

  testWidgets('la variedad se configura y se guarda', (tester) async {
    final db = await abrir(tester, hoy);
    await tocar(tester, find.byTooltip('Ajustes'));
    await buscar(tester, find.byType(Slider).first);
    await tester.ensureVisible(find.byType(Slider).first);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Slider).first, const Offset(200, 0));
    await asentar(tester);

    final guardado = await tester.runAsync(
      () => RepositorioAjustesSql(db).leer('dias_plato'),
    );
    expect(int.parse(guardado!), greaterThan(7));
  });

  testWidgets('una dieta se programa con fecha de inicio', (tester) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await irA(tester, 'Comensales');
    await tocar(tester, find.text('Carmen'));
    await tocar(tester, find.widgetWithText(SwitchListTile, 'Vegana'));
    await tocar(tester, find.text('Programar fechas'));
    await tocar(tester, find.text('Desde'));
    await tocar(tester, find.text('ACEPTAR'));
    await tocar(tester, find.text('Guardar'));

    final carmen = (await tester.runAsync(
      () => RepositorioComensalesSql(db).todos(),
    ))!.firstWhere((c) => c.nombre == 'Carmen');
    expect(carmen.dietas.single.desde, isNotNull);
    expect(carmen.dietas.single.hasta, isNull);
  });

  testWidgets('se borra una comida del historial y se puede deshacer', (
    tester,
  ) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await apuntar(
      db,
      tester,
      Dia(2026, 12, 10),
      Momento.cena,
      'Lentejas estofadas',
      {1},
    );
    await irA(tester, 'Historial');
    await tocar(tester, find.byTooltip('Borrar del historial'));
    expect(find.text('Lentejas estofadas'), findsNothing);

    await tocar(tester, find.text('Deshacer'));
    await esperarA(tester, find.text('Lentejas estofadas'));
    expect(find.text('Lentejas estofadas'), findsOneWidget);
  });

  testWidgets('por defecto comen los habituales, no los de la última vez', (
    tester,
  ) async {
    final db = BaseDatos(NativeDatabase.memory());
    await tester.runAsync(() async {
      await sembrar(db);
      for (final c in familia) {
        await RepositorioComensalesSql(db).guardar(c);
      }
    });
    await apuntar(
      db,
      tester,
      Dia(2026, 12, 10),
      Momento.comida,
      'Lentejas estofadas',
      {1},
    );
    await abrir(tester, hoy, base: db);

    expect(find.text('Ideas para Carmen y Lucía'), findsOneWidget);
  });
}
