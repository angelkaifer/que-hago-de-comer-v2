@Tags(['diag'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:que_hago_de_comer/l10n/app_localizations.dart';
import 'package:que_hago_de_comer/recetas/editor_pasos.dart';

void main() {
  late List<String> pasos;

  Future<void> montar(WidgetTester tester, List<String> inicial) async {
    pasos = inicial;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: Textos.localizationsDelegates,
        supportedLocales: Textos.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: EditorPasos(inicial: inicial, alCambiar: (p) => pasos = p),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder campo(int i) => find.byType(TextField).at(i);

  testWidgets('cada paso lleva su titular y empieza con una pista', (
    tester,
  ) async {
    await montar(tester, const []);
    expect(find.text('Paso 1: '), findsOneWidget);
    expect(find.text('Empieza aquí a escribir'), findsOneWidget);
  });

  testWidgets('Intro crea el paso siguiente y pasa a él', (tester) async {
    await montar(tester, const ['Pela las patatas.']);
    await tester.showKeyboard(campo(0));
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(find.text('Paso 2: '), findsOneWidget);
    await tester.enterText(campo(1), '​Fríelas.');
    await tester.pumpAndSettle();
    expect(pasos, ['Pela las patatas.', 'Fríelas.']);
  });

  testWidgets('borrar al principio de un paso lo une al anterior', (
    tester,
  ) async {
    await montar(tester, const ['Pela las patatas.', 'Fríelas.']);
    // Borrar la marca invisible del segundo paso equivale a pulsar
    // «borrar» con el cursor al principio.
    await tester.enterText(campo(1), 'Fríelas.');
    await tester.pumpAndSettle();
    expect(find.text('Paso 2: '), findsNothing);
    expect(pasos, ['Pela las patatas.Fríelas.']);
    final union = tester.widget<TextField>(campo(0)).controller!;
    expect(union.selection.baseOffset, 'Pela las patatas.'.length + 1);
  });

  testWidgets('en el primer paso, borrar al principio no hace nada', (
    tester,
  ) async {
    await montar(tester, const ['Pela las patatas.']);
    await tester.enterText(campo(0), 'Pela las patatas.');
    await tester.pumpAndSettle();
    expect(find.text('Paso 1: '), findsOneWidget);
    expect(pasos, ['Pela las patatas.']);
  });

  testWidgets('pegar varias líneas crea un paso por línea', (tester) async {
    await montar(tester, const []);
    await tester.enterText(campo(0), '​Cuece.\nTritura.\nSirve.');
    await tester.pumpAndSettle();
    expect(find.text('Paso 3: '), findsOneWidget);
    expect(pasos, ['Cuece.', 'Tritura.', 'Sirve.']);
  });

  testWidgets('el botón añade un paso al final', (tester) async {
    await montar(tester, const ['Cuece.']);
    await tester.tap(find.text('Añadir paso'));
    await tester.pumpAndSettle();
    expect(find.text('Paso 2: '), findsOneWidget);
  });
}
