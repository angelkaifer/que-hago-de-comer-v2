import 'package:datos/datos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import 'ayudantes.dart';

void main() {
  testWidgets('las propuestas aprenden: «Hoy no», «Sorpréndeme» y elegir', (
    tester,
  ) async {
    final db = await abrir(
      tester,
      DateTime(2026, 12, 11, 13),
      comensales: familia,
    );
    final senales = RepositorioSenalesSql(db);
    final hoy = Dia(2026, 12, 11);

    await tocar(tester, find.text('Dame tres ideas'));
    expect(find.text('Hoy no'), findsWidgets); // tarjetas con foto
    final mostradas = await tester.runAsync(
      () => senales.mostradas(desde: hoy),
    );
    expect(mostradas!.map((m) => m.posicion), [1, 2, 3]);

    await tocar(tester, find.text('Hoy no').first);
    expect(find.text('Apartada unos días.'), findsOneWidget);
    expect(find.text('Hacemos esta'), findsWidgets);
    final tras = await tester.runAsync(() => senales.senales(desde: hoy));
    expect(tras!.map((s) => s.tipo).toSet(), {TipoSenal.hoyNo});

    await tocar(tester, find.text('Sorpréndeme'));
    expect(find.text('Para probar'), findsOneWidget);
    expect(find.text('Hacemos esta'), findsWidgets);

    await tocar(tester, find.text('Hacemos esta').first);
    // Si la idea deja a Lucía fuera, avisa por nombre antes de apuntar.
    if (find.text('Apuntarlo así').evaluate().isNotEmpty) {
      await tocar(tester, find.text('Apuntarlo así'));
    }
    final fin = await tester.runAsync(() => senales.senales(desde: hoy));
    expect(fin!.map((s) => s.tipo), contains(TipoSenal.elegida));
    final rondas = await tester.runAsync(() => senales.mostradas(desde: hoy));
    expect(rondas!.where((m) => m.elegida), hasLength(1));
    expect(rondas.map((m) => m.ronda).toSet(), {1, 2});
  });

  testWidgets('la opinión ofrece «Le encanta»', (tester) async {
    await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);
    await tocar(tester, find.text('Dame tres ideas'));
    await tocar(tester, find.text('Ver receta').first);
    await buscar(tester, find.text('Le encanta').first);
    expect(find.widgetWithText(ChoiceChip, 'Le encanta'), findsWidgets);
  });
}
