import 'package:datos/datos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import 'ayudantes.dart';

/// Avanza desde alergias confirmando «Ninguna» por cada persona sin
/// alergia marcada que lo pida.
Future<void> confirmarSinAlergia(WidgetTester tester, int personas) async {
  await tocar(tester, find.text('Siguiente'));
  for (var i = 0; i < personas; i++) {
    expect(find.text('Ninguna'), findsOneWidget);
    await tocar(tester, find.text('Ninguna'));
  }
}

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
    final db = await abrir(
      tester,
      DateTime(2026, 12, 11, 13),
      bienvenidaHecha: false,
    );

    // Sin tocar nada: primero la bienvenida y, al crear el perfil, el
    // paso de quién cocina con la ayuda bajo el nombre vacío.
    expect(find.text('¡Hola! Esto es «¿Qué hago de comer?»'), findsOneWidget);
    await tocar(tester, find.text('Crear mi perfil'));
    expect(find.text('¿Quién cocina en casa?'), findsOneWidget);
    expect(
      find.text('Todo queda en tu móvil. Sin cuentas y sin internet.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Si lo dejas en blanco no pasa nada: pulsa Siguiente y seguimos sin nombre. Puedes ponerlo cuando quieras en Ajustes.',
      ),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField).first, 'Carmen');
    await asentar(tester);
    expect(
      find.text(
        'Si lo dejas en blanco no pasa nada: pulsa Siguiente y seguimos sin nombre. Puedes ponerlo cuando quieras en Ajustes.',
      ),
      findsNothing,
    );
    await tocar(tester, find.text('Siguiente'));
    expect(find.text('¿Quién más come en casa?'), findsOneWidget);
    await tocar(tester, find.text('Siguiente'));
    expect(find.text('Alergias: esto es seguridad'), findsOneWidget);
    // Sin marcar nada, confirma persona a persona antes de seguir.
    await tocar(tester, find.text('Siguiente'));
    expect(find.text('¿Carmen no tiene ninguna alergia?'), findsOneWidget);
    await tocar(tester, find.text('Volver a mirar'));
    expect(find.text('Alergias: esto es seguridad'), findsOneWidget);
    await confirmarSinAlergia(tester, 1);
    expect(find.text('Y de gustos, ¿qué tal?'), findsOneWidget);
    // Pollo gusta, gamba ni probarlo.
    await tocar(tester, find.text('En casa gusta').first);
    await buscar(tester, find.text('Gamba'));
    // La tarjeta de la gamba es la primera «Ni probarlo» bajo su título
    // (la etiqueta larga hace las tarjetas altas y los índices varían).
    final gambaY = tester.getTopLeft(find.text('Gamba')).dy;
    final niProbarlo = find.text('Ni probarlo: fuera de las ideas');
    var indice = 0;
    for (var i = 0; i < niProbarlo.evaluate().length; i++) {
      if (tester.getTopLeft(niProbarlo.at(i)).dy > gambaY) {
        indice = i;
        break;
      }
    }
    await tocar(tester, niProbarlo.at(indice));
    await tocar(tester, find.text('Siguiente'));
    await tocar(tester, find.text('Siguiente'));
    await tocar(tester, find.text('Siguiente'));
    expect(find.text('Así te conoce la app'), findsOneWidget);
    await buscar(
      tester,
      find.text(
        'Si algo no encaja, se corrige en Lo que ha aprendido: '
        'manda lo que digas tú.',
      ),
    );
    await tocar(tester, find.text('Guardar mi perfil'));

    final gustos = await tester.runAsync(
      () => RepositorioGustosSql(db).porIngrediente(),
    );
    expect(gustos!.values, contains(GustoIngrediente.leGusta));
    expect(gustos.values, contains(GustoIngrediente.noLoCome));
  });

  testWidgets('con comensales creados a mano el perfil los precarga', (
    tester,
  ) async {
    final db = await abrir(
      tester,
      DateTime(2026, 12, 11, 13),
      comensales: familia,
      bienvenidaHecha: false,
    );

    // Sin pedir nombres otra vez: familia precargada en su paso.
    await tocar(tester, find.text('Crear mi perfil'));
    expect(find.text('¿Quién cocina en casa?'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Carmen');
    await tocar(tester, find.text('Siguiente'));
    expect(find.text('¿Quién más come en casa?'), findsOneWidget);
    await buscar(tester, find.widgetWithText(InputChip, 'Carmen'));
    expect(find.widgetWithText(InputChip, 'Carmen'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Lucía'), findsOneWidget);
    await tocar(tester, find.text('Siguiente'));
    // Lucía tiene gluten precargado; Carmen confirma que ninguna.
    await confirmarSinAlergia(tester, 1);
    await tocar(tester, find.text('En casa gusta').first);
    await tocar(tester, find.text('Siguiente'));
    await tocar(tester, find.text('Siguiente'));
    await tocar(tester, find.text('Siguiente'));
    await tocar(tester, find.text('Guardar mi perfil'));

    final comensales = await tester.runAsync(
      () => RepositorioComensalesSql(db).todos(),
    );
    expect(comensales, hasLength(familia.length));
    // Las alergias precargadas no se borran al guardar el perfil.
    expect(
      comensales!.firstWhere((c) => c.nombre == 'Lucía').alergenos,
      contains(Alergeno.gluten),
    );
    final nombrePerfil = await tester.runAsync(
      () => RepositorioAjustesSql(db).leer('perfil_nombre'),
    );
    expect(nombrePerfil, 'Carmen');
    final gustos = await tester.runAsync(
      () => RepositorioGustosSql(db).porIngrediente(),
    );
    expect(gustos!.values, contains(GustoIngrediente.leGusta));
  });

  testWidgets('saltar el perfil no lo vuelve a abrir solo', (tester) async {
    final db = await abrir(
      tester,
      DateTime(2026, 12, 11, 13),
      bienvenidaHecha: false,
    );

    expect(find.text('¡Hola! Esto es «¿Qué hago de comer?»'), findsOneWidget);
    await tocar(tester, find.text('Saltar por ahora'));

    expect(find.text('Empezar'), findsOneWidget);
    final ajustes = RepositorioAjustesSql(db);
    expect(await tester.runAsync(() => ajustes.leer('perfil_hecho')), '1');
    expect(await tester.runAsync(() => ajustes.leer('bienvenida_hecha')), '1');
  });

  testWidgets('apagar la despensa la quita de Cocina y Hoy sigue', (
    tester,
  ) async {
    await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);
    await tocar(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Cocina'),
      ),
    );
    expect(find.text('Despensa'), findsOneWidget);
    await tocar(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Ideas de hoy'),
      ),
    );

    await tocar(tester, find.byTooltip('Ajustes'));
    await buscar(tester, find.text('Y además, si quieres'));
    await buscar(tester, find.text('Despensa y lista de la compra'));
    await tocar(
      tester,
      find.descendant(
        of: find.ancestor(
          of: find.text('Despensa y lista de la compra'),
          matching: find.byType(SwitchListTile),
        ),
        matching: find.byType(Switch),
      ),
    );
    await asentar(tester);
    await tocar(tester, find.byType(BackButton));

    expect(find.text('Dame tres ideas'), findsOneWidget);
    await tocar(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Cocina'),
      ),
    );
    expect(find.text('Despensa'), findsNothing);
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
    expect(find.text('Ingredientes · En casa gusta'), findsOneWidget);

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

  testWidgets('el perfil en pasos guarda y adapta Hoy', (tester) async {
    final db = await abrir(
      tester,
      DateTime(2026, 12, 11, 13),
      bienvenidaHecha: false,
    );

    // Bienvenida y 1. Quién cocina y trato.
    await tocar(tester, find.text('Crear mi perfil'));
    await tester.enterText(find.byType(TextField).first, 'Angel');
    await tocar(tester, find.textContaining('Con humor'));
    await tocar(tester, find.text('Siguiente'));

    // 2. Familia.
    await buscar(tester, find.text('Añadir'));
    await tester.enterText(find.byType(TextField).last, 'Lucía');
    await tocar(tester, find.text('Añadir'));
    await tocar(tester, find.text('Siguiente'));

    // 3. Alergias con confirmación por persona, y 4. tarjetas.
    await confirmarSinAlergia(tester, 2);
    expect(find.text('Y de gustos, ¿qué tal?'), findsOneWidget);
    await tocar(tester, find.text('En casa gusta').first);
    await tocar(tester, find.text('Siguiente'));

    // 5. Tu cocina: 2 fuegos, sin horno, 20 min entre semana.
    expect(find.text('Tu cocina'), findsWidgets);
    // Visibles sin desplazar: tocar directo, buscar pasaría de largo.
    await tester.tap(find.text('2'));
    await asentar(tester);
    await tester.tap(find.widgetWithText(SwitchListTile, 'Tengo horno'));
    await asentar(tester);
    await tester.tap(find.text('20\u00a0min').first);
    await asentar(tester);
    await tocar(tester, find.text('Siguiente'));

    // 6. Compras: sin despensa y sin preguntar el presupuesto.
    await buscar(tester, find.text('Despensa y lista de la compra'));
    // En el perfil el módulo es una tarjeta con interruptor (no un
    // SwitchListTile como en Ajustes): se busca el interruptor de su tarjeta.
    await tocar(
      tester,
      find.descendant(
        of: find.ancestor(
          of: find.text('Despensa y lista de la compra'),
          matching: find.byType(Card),
        ),
        matching: find.byType(Switch),
      ),
    );
    await asentar(tester);
    expect(find.text('Presupuesto de la compra'), findsNothing);
    await tocar(tester, find.text('Siguiente'));

    // 7. Resumen editable, con presupuesto Normal por defecto visible.
    expect(find.text('Así te conoce la app'), findsOneWidget);
    expect(find.textContaining('Angel'), findsWidgets);
    await buscar(tester, find.textContaining('Presupuesto de la compra'));
    expect(find.textContaining('Normal'), findsWidgets);
    await tocar(tester, find.text('Guardar mi perfil'));

    final ajustes = RepositorioAjustesSql(db);
    Future<String?> leer(String clave) =>
        tester.runAsync(() => ajustes.leer(clave)).then((v) => v);
    expect(await leer('perfil_nombre'), 'Angel');
    expect(await leer('perfil_trato'), 'humor');
    expect(await leer('perfil_fuegos'), '2');
    expect(await leer('perfil_horno'), '0');
    expect(await leer('perfil_tiempo_semana'), '20');
    expect(await leer('perfil_presupuesto'), 'normal');
    expect(await leer('modulo_despensa'), '0');
    expect(await leer('cocina'), '2,0');
    final comensales = await tester.runAsync(
      () => RepositorioComensalesSql(db).todos(),
    );
    expect(comensales!.map((c) => c.nombre), containsAll(['Angel', 'Lucía']));
    final gustos = await tester.runAsync(
      () => RepositorioGustosSql(db).porIngrediente(),
    );
    expect(gustos!.values, contains(GustoIngrediente.leGusta));

    // Hoy saluda con el trato elegido y preselecciona su tiempo habitual
    // (viernes: entre semana, 20 min) sin que lo haya tocado.
    expect(
      find.text('Hola, Angel. A ver qué sale hoy de esa cocina.'),
      findsOneWidget,
    );
    await buscar(tester, find.text('20\u00a0min'));
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, '20\u00a0min'),
    );
    expect(chip.selected, isTrue);
  });

  testWidgets('tu perfil en Ajustes se cambia y persiste sin duplicar', (
    tester,
  ) async {
    final db = await abrir(
      tester,
      DateTime(2026, 12, 11, 13),
      comensales: familia,
    );

    await tocar(tester, find.byTooltip('Ajustes'));
    await tocar(tester, find.widgetWithText(ListTile, 'Tu perfil'));
    expect(find.text('¿Quién cocina en casa?'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Carmen');
    await tocar(tester, find.textContaining('Directo'));
    await tocar(tester, find.text('Siguiente'));
    await tocar(tester, find.text('Siguiente'));
    await confirmarSinAlergia(tester, 1);
    for (var paso = 0; paso < 3; paso++) {
      await tocar(tester, find.text('Siguiente'));
    }
    await tocar(tester, find.text('Guardar mi perfil'));

    // De vuelta en Ajustes, el resumen del perfil se ve y el
    // presupuesto vive aquí, con su ayuda.
    expect(find.textContaining('Carmen · Directo'), findsOneWidget);
    await buscar(tester, find.text('Presupuesto de la compra'));
    expect(
      find.text(
        'Solo sirve para ajustar las ideas de platos. '
        'Puedes cambiarlo cuando quieras.',
      ),
      findsOneWidget,
    );
    await tocar(tester, find.text('Ajustado'));
    final ajustesPrevio = RepositorioAjustesSql(db);
    expect(
      await tester.runAsync(() => ajustesPrevio.leer('perfil_presupuesto')),
      'ajustado',
    );
    // Volver arriba de Ajustes, donde está Tu perfil.
    await tester.drag(find.byType(ListView).last, const Offset(0, 800));
    await asentar(tester);

    // Reabrir precarga lo guardado; cambiar el trato persiste.
    await tocar(tester, find.widgetWithText(ListTile, 'Tu perfil'));
    final campo = tester.widget<TextField>(find.byType(TextField).first);
    expect(campo.controller!.text, 'Carmen');
    await tocar(tester, find.textContaining('Cercano'));
    await tocar(tester, find.text('Siguiente'));
    await tocar(tester, find.text('Siguiente'));
    await confirmarSinAlergia(tester, 1);
    for (var paso = 0; paso < 3; paso++) {
      await tocar(tester, find.text('Siguiente'));
    }
    await tocar(tester, find.text('Guardar mi perfil'));

    final ajustes = RepositorioAjustesSql(db);
    expect(
      await tester.runAsync(() => ajustes.leer('perfil_trato')),
      'cercano',
    );
    final comensales = await tester.runAsync(
      () => RepositorioComensalesSql(db).todos(),
    );
    expect(comensales, hasLength(familia.length));
  });
}
