import 'package:datos/datos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ayudantes.dart';

/// Modelo de uso completo: pestaña «Ideas de hoy», añadir un plato,
/// «¿qué comisteis ayer?» y menú con patrones oficiales.
void main() {
  final hoy = DateTime(2026, 12, 14, 13);

  testWidgets('la pestaña se llama «Ideas de hoy» y se puede añadir un plato', (
    tester,
  ) async {
    await abrir(tester, hoy, comensales: familia);
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Ideas de hoy'),
      ),
      findsOneWidget,
    );
    await buscar(tester, find.text('Añadir un plato'));
    await tocar(tester, find.text('Añadir un plato'));
    expect(find.textContaining('sin pasar por las tres ideas'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Lentejas estofadas');
    await tester.pump();
    expect(find.textContaining('Lentejas'), findsWidgets);
  });

  testWidgets(
    'recién creado el perfil no pregunta qué cenó ayer; pasada la hora '
    'fijada sin apuntar, sí',
    (tester) async {
      final db = await abrir(tester, hoy, comensales: familia);
      // Recién creado: ni se tenía la app ayer, no se pregunta.
      expect(
        find.text('Ayer no apuntaste nada. ¿Qué comisteis?'),
        findsNothing,
      );
      // Perfil creado hace días y comida de hoy sin apuntar pasada su
      // hora fijada (12:30): pregunta por ese hueco.
      await tester.runAsync(
        () =>
            RepositorioAjustesSql(db)
                .escribir('perfil_creado_el', '2026-12-10'),
      );
      await abrir(tester, hoy, base: db, comensales: const []);
      expect(find.textContaining('¿Qué comisteis?'), findsOneWidget);
      await tocar(tester, find.text('Fuera de casa'));
      await asentar(tester);
      expect(find.textContaining('¿Qué comisteis?'), findsNothing);
      final guardado = await tester.runAsync(
        () => RepositorioAjustesSql(db).leer('que_comisteis'),
      );
      expect(guardado, contains('fuera'));
      expect(guardado, contains('2026-12-14|comida'));
    },
  );

  testWidgets('el recetario encuentra por alias local sin acentos', (
    tester,
  ) async {
    await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Recetario'));
    await tester.enterText(find.byType(TextField).first, 'papas');
    await asentar(tester);
    expect(find.text('Tortilla de patatas'), findsWidgets);
    await tester.enterText(find.byType(TextField).first, 'frijoles');
    await asentar(tester);
    expect(find.text('Alubias blancas con verduras'), findsWidgets);
    await tester.enterText(find.byType(TextField).first, 'puchero andaluz');
    await asentar(tester);
    expect(find.text('Puchero'), findsWidgets);
  });

  testWidgets('menú con patrón citado, semana y salto sin castigo', (
    tester,
  ) async {
    await abrir(tester, hoy, comensales: familia);
    await buscar(tester, find.text('Menú de la semana'));
    await tocar(tester, find.text('Menú de la semana').first);
    expect(find.text('Mediterráneo de cada día'), findsWidgets);
    expect(find.textContaining('AESAN'), findsWidgets);
    // Cambiar de patrón: el nombre no lleva el organismo, la cita sí.
    await buscar(tester, find.text('Verdura, legumbre y poca sal'));
    await tocar(tester, find.text('Verdura, legumbre y poca sal'));
    await asentar(tester);
    expect(find.textContaining('NHLBI'), findsWidgets);
    await buscar(
      tester,
      find.textContaining('Decisiones alimenticias y dietas, por comensal'),
    );
    expect(
      find.textContaining('Decisiones alimenticias y dietas, por comensal'),
      findsWidgets,
    );
    await buscar(tester, find.text('Volver a proponer'));
    await tocar(tester, find.text('Volver a proponer'));
    await asentar(tester);
    await buscar(tester, find.text('Saltarme este día').first);
    await tocar(tester, find.text('Saltarme este día').first);
    await asentar(tester);
    expect(find.textContaining('Saltado, sin castigo'), findsWidgets);
  });
}
