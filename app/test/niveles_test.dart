@Tags(['diag'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/recetas/dibujos_glosario.dart';
import 'package:que_hago_de_comer/recetas/glosario_vista.dart';

import 'ayudantes.dart';

void main() {
  final hoy = DateTime(2026, 12, 11, 13);

  test('cada técnica del glosario tiene su dibujo', () {
    expect(dibujosGlosario.keys.toSet(), glosarioCocina.keys.toSet());
  });

  testWidgets('la tortilla se lee en tres niveles', (tester) async {
    await abrir(tester, hoy, comensales: [Comensal(id: 0, nombre: 'Carmen')]);
    await tocar(tester, find.text('Recetario'));
    await tester.enterText(find.byType(TextField), 'tortilla de patatas');
    await asentar(tester);
    await tocar(tester, find.text('Tortilla de patatas'));
    await verPasos(tester);

    // Normal por defecto: pasos con su punto, sin el porqué.
    await buscar(tester, find.text('CONFITAR'));
    expect(find.textContaining('Con un burbujeo suave'), findsNothing);
    expect(find.textContaining('la patata se rompe'), findsOneWidget);

    await tocar(tester, find.text('Paso a paso'));
    await buscar(tester, find.textContaining('Con un burbujeo suave'));
    expect(find.textContaining('Con un burbujeo suave'), findsOneWidget);
    final tecnica = find.text('Cómo se hace: confitar');
    await tocar(tester, tecnica);
    expect(find.byType(FichaTecnica), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await asentar(tester);

    await tocar(tester, find.text('Recordatorio'));
    expect(find.textContaining('la patata se rompe'), findsNothing);
    expect(find.textContaining('Aceite caliente'), findsWidgets);

    await tocar(tester, find.text('Glosario de técnicas'));
    expect(find.byType(FichaTecnica), findsWidgets);
  });

  testWidgets('el nivel de quien cocina es el de por defecto', (tester) async {
    await abrir(
      tester,
      hoy,
      comensales: [
        Comensal(
          id: 0,
          nombre: 'Carmen',
          nivelCocina: NivelCocina.recordatorio,
        ),
      ],
    );
    await tocar(tester, find.text('Recetario'));
    await tester.enterText(find.byType(TextField), 'tortilla de patatas');
    await asentar(tester);
    await tocar(tester, find.text('Tortilla de patatas'));
    await verPasos(tester);
    expect(find.text('Cocina Carmen'), findsOneWidget);
    expect(find.textContaining('la patata se rompe'), findsNothing);
  });
}
