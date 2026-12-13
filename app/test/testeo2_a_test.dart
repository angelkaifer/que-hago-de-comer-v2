import 'package:datos/datos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/ajustes/perfil.dart';

import 'ayudantes.dart';

/// Correcciones del segundo testeo, puntos 5, 7, 25, 30 y 32.
void main() {
  final hoy = DateTime(2026, 12, 11, 13);

  test('7: la hora guardada se lee y se escribe como HH:MM', () {
    expect(horaDesdeTexto('13:30', (14, 0)), (13, 30));
    expect(horaDesdeTexto(null, (14, 0)), (14, 0));
    expect(horaDesdeTexto('99:99', (21, 0)), (21, 0));
    expect(textoHora((9, 5)), '09:05');
  });

  testWidgets('5: sin nombre, Siguiente avisa y no avanza', (tester) async {
    await abrir(tester, hoy, bienvenidaHecha: false);
    await tocar(tester, find.text('Crear mi perfil'));
    expect(find.text('¿Quién cocina en casa?'), findsOneWidget);

    // Siguiente se puede pulsar, pero sin nombre no se sigue.
    await tocar(tester, find.text('Siguiente'));
    expect(find.text('Nombre es un campo obligatorio'), findsOneWidget);
    expect(find.text('¿Quién cocina en casa?'), findsOneWidget);
    expect(find.text('¿Quién más come en casa?'), findsNothing);
    final campo = tester.widget<TextField>(find.byType(TextField).first);
    expect(campo.decoration?.errorText, 'Nombre es un campo obligatorio');

    // Con nombre, el aviso se va y se avanza.
    await tester.enterText(find.byType(TextField).first, 'Angel');
    await asentar(tester);
    expect(find.text('Nombre es un campo obligatorio'), findsNothing);
    await tocar(tester, find.text('Siguiente'));
    expect(find.text('¿Quién más come en casa?'), findsOneWidget);
  });

  testWidgets(
    '32+7: sin cerdo y vegetariano en alergias, horas y lista explicada',
    (tester) async {
      final db = await abrir(tester, hoy, bienvenidaHecha: false);
      await tocar(tester, find.text('Crear mi perfil'));
      await tester.enterText(find.byType(TextField).first, 'Angel');
      await tocar(tester, find.text('Siguiente'));

      await tester.enterText(find.byType(TextField).last, 'Lucía');
      await tocar(tester, find.text('Añadir'));
      await tocar(tester, find.text('Siguiente'));

      // En el paso de alergias, sin ir después a Comensales: Angel
      // vegetariano (primera persona) y Lucía sin cerdo (segunda).
      expect(find.text('Alergias: esto es seguridad'), findsOneWidget);
      await tocar(tester, find.text('Vegetariano').first);
      await tocar(tester, find.text('Sin cerdo').last);
      await tocar(tester, find.text('Siguiente'));
      // Confirmación de «ninguna alergia» por persona.
      await tocar(tester, find.text('Ninguna'));
      await tocar(tester, find.text('Ninguna'));

      // Tarjetas rápidas: se pasa de largo.
      await tocar(tester, find.text('Siguiente'));

      // Tu cocina y tus horarios: fuegos, horno, tiempos y horas.
      expect(find.text('Tu cocina y tus horarios'), findsOneWidget);
      expect(find.text('Tu cocina'), findsNothing);
      await buscar(tester, find.text('Hora de la comida'));
      expect(find.text('14:00'), findsOneWidget);
      expect(find.text('21:00'), findsOneWidget);
      // Cambiar la hora de la comida a las 13:30 con el reloj. La fila
      // se centra para que no quede bajo la barra de Siguiente.
      await Scrollable.ensureVisible(
        tester.element(find.text('Hora de la comida')),
        alignment: 0.3,
      );
      await asentar(tester);
      await tester.tap(find.text('Hora de la comida'));
      await asentar(tester);
      // El reloj abre en modo escritura; si abriera en esfera, se pasa
      // a escritura con el icono de teclado.
      if (find.byIcon(Icons.keyboard_outlined).evaluate().isNotEmpty) {
        await tocar(tester, find.byIcon(Icons.keyboard_outlined));
      }
      await tester.enterText(find.byType(TextField).first, '13');
      await tester.enterText(find.byType(TextField).last, '30');
      await tocar(tester, find.text('ACEPTAR'));
      expect(find.text('13:30'), findsOneWidget);
      await tocar(tester, find.text('Siguiente'));

      // Compras y guardado: la lista de la compra, bien explicada.
      expect(find.text('Cómo compras y guardas'), findsOneWidget);
      await buscar(
        tester,
        find.textContaining('pasa solo a la lista de la compra'),
      );
      expect(
        find.textContaining('pasa solo a la lista de la compra'),
        findsOneWidget,
      );
      expect(
        find.textContaining('ordenada por las secciones del súper'),
        findsOneWidget,
      );
      await tocar(tester, find.text('Siguiente'));

      // Resumen: horas y gasto en comida visibles.
      expect(find.text('Así te conoce la app'), findsOneWidget);
      await buscar(tester, find.textContaining('Comida a las 13:30'));
      expect(find.textContaining('Cena a las 21:00'), findsOneWidget);
      await buscar(tester, find.textContaining('Gasto en comida'));
      expect(find.textContaining('Gasto en comida: Normal'), findsOneWidget);
      await tocar(tester, find.text('Guardar mi perfil'));

      final ajustes = RepositorioAjustesSql(db);
      expect(await tester.runAsync(() => ajustes.leer('hora_comida')), '13:30');
      expect(await tester.runAsync(() => ajustes.leer('hora_cena')), '21:00');
      final comensales = await tester.runAsync(
        () => RepositorioComensalesSql(db).todos(),
      );
      final angel = comensales!.firstWhere((c) => c.nombre == 'Angel');
      final lucia = comensales.firstWhere((c) => c.nombre == 'Lucía');
      expect(angel.dietas.map((d) => d.tipo), [TipoDieta.vegetariana]);
      expect(angel.dietas.single.flexibilidad, Flexibilidad.estricta);
      expect(lucia.dietas.map((d) => d.tipo), [TipoDieta.sinCerdo]);
    },
  );

  testWidgets('25+30: Claro y Oscuro sin florituras, gasto en llano', (
    tester,
  ) async {
    final db = await abrir(tester, hoy);
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle();

    await buscar(tester, find.text('Oscuro'));
    expect(find.text('Oscuro'), findsOneWidget);
    expect(find.text('Claro'), findsOneWidget);
    expect(find.text('Automático'), findsOneWidget);
    expect(find.text('Noche en la cocina'), findsNothing);
    expect(find.text('Clara y directa'), findsNothing);
    expect(
      find.textContaining('Claro de día y oscuro de 20:00 a 07:00'),
      findsOneWidget,
    );

    // El gasto en comida, explicado en llano y opcional.
    await buscar(tester, find.text('Gasto en comida'));
    expect(find.text('Presupuesto de la compra'), findsNothing);
    expect(find.textContaining('No es un límite'), findsOneWidget);
    expect(find.textContaining('Es opcional'), findsOneWidget);
    await tocar(tester, find.text('Ajustado'));
    expect(
      await tester.runAsync(
        () => RepositorioAjustesSql(db).leer('perfil_presupuesto'),
      ),
      'ajustado',
    );

    // Y el bloque de cocina y horarios, con sus horas, en Ajustes.
    await buscar(tester, find.text('Tu cocina y tus horarios'));
    expect(find.text('Tu cocina y tus horarios'), findsOneWidget);
    await buscar(tester, find.text('Hora de la cena'));
    expect(find.text('Hora de la comida'), findsOneWidget);
    expect(find.text('Hora de la cena'), findsOneWidget);
  });
}
