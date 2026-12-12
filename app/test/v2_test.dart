import 'package:datos/datos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import 'ayudantes.dart';

void main() {
  testWidgets('Hoy enseña la promesa de una frase', (tester) async {
    await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);

    expect(
      find.text(
        'Qué cocino hoy para que les guste a todos y nadie coma lo que '
        'no puede.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('las tarjetas rápidas siembran gustos por familia', (
    tester,
  ) async {
    final db = await abrir(tester, DateTime(2026, 12, 11, 13));

    await tocar(tester, find.text('Empezar'));
    await tester.enterText(find.byType(TextField), 'Carmen');
    await tocar(tester, find.text('Añadir'));
    await tocar(tester, find.text('Siguiente'));
    await tocar(tester, find.text('Siguiente'));
    expect(find.text('Esto en casa…'), findsOneWidget);
    // Pollo sí, gamba ni probarlo.
    await tocar(tester, find.text('En casa sí').first);
    await buscar(tester, find.text('Gamba'));
    await tocar(tester, find.text('Ni probarlo').at(4));
    await tocar(tester, find.text('Listo'));

    final gustos = await tester.runAsync(
      () => RepositorioGustosSql(db).porIngrediente(),
    );
    expect(gustos!.values, contains(GustoIngrediente.leGusta));
    expect(gustos.values, contains(GustoIngrediente.noLoCome));
  });

  testWidgets('apagar la despensa la quita de la barra y Hoy sigue', (
    tester,
  ) async {
    await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);
    expect(find.text('Despensa'), findsOneWidget);

    await tocar(tester, find.byTooltip('Ajustes'));
    await buscar(tester, find.text('Y además, si quieres'));
    await tocar(
      tester,
      find.widgetWithText(SwitchListTile, 'Despensa y lista de la compra'),
    );
    await tocar(tester, find.byType(BackButton));

    expect(find.text('Despensa'), findsNothing);
    expect(find.text('Dame tres ideas'), findsOneWidget);
  });

  testWidgets('lo aprendido se ve y se puede quitar', (tester) async {
    final db = await abrir(
      tester,
      DateTime(2026, 12, 11, 13),
      comensales: familia,
    );
    await tester.runAsync(() async {
      final comensales = await RepositorioComensalesSql(db).todos();
      final bases = await RepositorioRecetasSql(db).ingredientesBase();
      final pollo = bases.firstWhere((b) => b.nombre == 'pollo');
      await RepositorioGustosSql(db).fijarPorIngrediente(
        comensales.first.id,
        pollo.id,
        GustoIngrediente.leGusta,
      );
    });

    await tocar(tester, find.byTooltip('Ajustes'));
    await buscar(tester, find.text('Lo que ha aprendido de tu familia'));
    await tocar(tester, find.text('Lo que ha aprendido de tu familia').last);
    await esperarA(tester, find.text('pollo'));
    expect(find.text('Ingredientes · En casa sí'), findsOneWidget);

    await tocar(tester, find.text('Quitar'));
    await esperarA(tester, find.textContaining('Todavía no ha aprendido nada'));
    expect(find.textContaining('Todavía no ha aprendido nada'), findsOneWidget);
  });

  testWidgets('sin historial, las primeras ideas se anuncian probadas', (
    tester,
  ) async {
    await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);

    await tocar(tester, find.text('Dame tres ideas'));
    expect(find.textContaining('Primeras ideas'), findsOneWidget);
  });
}
