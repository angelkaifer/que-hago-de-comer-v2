import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/ajustes/preferencia_tema.dart';

import 'ayudantes.dart';

void main() {
  testWidgets('Hoy sin textos de cabecera y comida en su franja', (
    tester,
  ) async {
    await abrir(tester, DateTime(2026, 12, 11, 13, 30), comensales: familia);

    expect(find.text('Viernes, 11 de diciembre'), findsNothing);
    await buscar(tester, find.text('Para la comida de hoy'));
    expect(find.text('Para la comida de hoy'), findsOneWidget);
    expect(find.byType(SegmentedButton<Momento>), findsNothing);
  });

  testWidgets('desde las 18:30 propone la cena', (tester) async {
    await abrir(tester, DateTime(2026, 12, 11, 20, 0), comensales: familia);

    await buscar(tester, find.text('Para la cena de hoy'));
    expect(find.text('Para la cena de hoy'), findsOneWidget);
    expect(find.byType(SegmentedButton<Momento>), findsNothing);
  });

  testWidgets('sin comensales el perfil se abre solo y los crea', (
    tester,
  ) async {
    await abrir(tester, DateTime(2026, 12, 11, 13), bienvenidaHecha: false);
    expect(find.byType(SegmentedButton<Momento>), findsNothing);

    // Bienvenida primero; paso 1: quien cocina; paso 2: la familia.
    expect(find.text('¡Hola! Esto es «¿Qué hago de comer?»'), findsOneWidget);
    await tocar(tester, find.text('Crear mi perfil'));
    expect(find.text('¿Quién cocina en casa?'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Carmen');
    await tocar(tester, find.text('Siguiente'));
    await buscar(tester, find.text('Añadir'));
    await tester.enterText(find.byType(TextField).last, 'Lucía');
    await tocar(tester, find.text('Añadir'));
    await tocar(tester, find.text('Siguiente'));
    // Paso 3: alergias, con confirmación para Carmen.
    await tocar(tester, find.widgetWithText(FilterChip, 'Gluten').last);
    await tocar(tester, find.text('Siguiente'));
    expect(find.text('¿Carmen no tiene ninguna alergia?'), findsOneWidget);
    await tocar(tester, find.text('Ninguna'));
    // Pasos 4 a 6: tarjetas, cocina y compras.
    await tocar(tester, find.text('Siguiente'));
    await tocar(tester, find.text('Siguiente'));
    await tocar(tester, find.text('Siguiente'));
    expect(find.text('Así te conoce la app'), findsOneWidget);
    await tocar(tester, find.text('Guardar mi perfil'));

    await buscar(tester, find.text('Ideas para Carmen y Lucía'));
    expect(find.text('Ideas para Carmen y Lucía'), findsOneWidget);
    expect(find.textContaining('Lucía: alergia a gluten'), findsOneWidget);
  });

  testWidgets('propone tres platos, apunta uno y se puede deshacer', (
    tester,
  ) async {
    await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);

    await tocar(tester, find.text('Dame tres ideas'));
    expect(find.text('Hoy en la mesa'), findsOneWidget);
    expect(find.text('Carmen y Lucía'), findsOneWidget);
    // Tres tarjetas con foto: en pantalla cabe la primera y parte de la
    // segunda; «Otras tres» está tras la tercera.
    expect(find.text('Hacemos esta'), findsWidgets);

    final primera = tester
        .widget<Text>(
          find
              .descendant(
                of: find.byType(Card).first,
                matching: find.byType(Text),
              )
              .first,
        )
        .data!;
    await tocar(tester, find.text('Otras tres'));
    expect(find.text(primera), findsNothing);

    await tocar(tester, find.text('Hacemos esta').first);
    // Directo a la receta sin suponer elección; se apunta desde ahí.
    expect(find.text('Apuntada como comida de hoy'), findsNothing);
    await tocar(tester, find.textContaining('Apuntar como comida de hoy'));
    if (find.text('Apuntarlo así').evaluate().isNotEmpty) {
      await tocar(tester, find.text('Apuntarlo así'));
    }
    expect(find.text('Apuntada como comida de hoy'), findsOneWidget);
    await buscar(tester, find.text('Ingredientes'));
    expect(find.text('Ingredientes'), findsOneWidget);

    await tocar(tester, find.text('Deshacer'));
    expect(find.textContaining('Apuntar como comida de hoy'), findsOneWidget);
    await tocar(tester, find.text('Volver a inicio sin perder la idea'));
    await buscar(tester, find.text('Dame tres ideas'));
    expect(find.text('Dame tres ideas'), findsOneWidget);
    expect(find.text('Esta semana'), findsNothing);
  });

  testWidgets('elegir idea va a la receta sin suponer elección', (
    tester,
  ) async {
    await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);

    await tocar(tester, find.text('Dame tres ideas'));
    await tocar(tester, find.text('Hacemos esta').first);
    // Directo a la receta, sin apuntarla todavía como comida.
    expect(find.textContaining('Apuntada como'), findsNothing);
    await buscar(tester, find.text('Ingredientes'));
    expect(find.text('Ingredientes'), findsOneWidget);
    await tocar(tester, find.byType(BackButton));

    // Ni «Esta semana» ni historial en Ideas de hoy.
    expect(find.text('Esta semana'), findsNothing);
    expect(find.text('Historial'), findsNothing);
  });

  testWidgets('la barra inferior lleva a cada sección', (tester) async {
    await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);

    await tocar(tester, find.text('Recetario'));
    expect(
      find.text(
        'Buscar por nombre, alias o ingredientes (papas, frijoles, huevo)',
      ),
      findsOneWidget,
    );

    await irA(tester, 'Despensa');
    expect(find.text('¿Qué hay siempre en tu cocina?'), findsOneWidget);

    await irA(tester, 'Comensales');
    expect(find.text('Lucía'), findsOneWidget);

    await irA(tester, 'Historial');
    expect(find.textContaining('Lo que vayáis comiendo'), findsOneWidget);
  });

  testWidgets('el tema sigue al sistema y se puede fijar en oscuro o claro', (
    tester,
  ) async {
    await abrir(tester, DateTime(2026, 12, 11, 13));
    ThemeMode modo() =>
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

    expect(modo(), ThemeMode.system);

    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle();
    await tocar(tester, find.text('Oscuro'));
    expect(modo(), ThemeMode.dark);

    await tocar(tester, find.text('Claro'));
    expect(modo(), ThemeMode.light);
  });

  testWidgets('el tema elegido se recuerda al volver a abrir', (tester) async {
    final db = BaseDatos(NativeDatabase.memory());
    await tester.runAsync(
      () => RepositorioAjustesSql(db).escribir(claveTema, 'oscuro'),
    );
    await abrir(tester, DateTime(2026, 12, 11, 13), base: db);

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('Hoy no se desborda con letra al 200 % en un móvil pequeño', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);

    expect(tester.takeException(), isNull);
  });
}
