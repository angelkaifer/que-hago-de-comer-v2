// Recorrido de la app real (motor, SQLite en fichero y complementos de
// verdad) con capturas. Se ejecuta en escritorio Linux sin pantalla con
// `tool/recorrido_linux.sh`; también sirve en un emulador:
// `flutter test integration_test -d <dispositivo>`.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/app.dart';
import 'package:que_hago_de_comer/arranque.dart';
import 'package:que_hago_de_comer/recetas/fotos.dart';

/// Carpeta donde se guardan las capturas.
const carpetaCapturas = String.fromEnvironment(
  'CAPTURAS',
  defaultValue: 'build/capturas',
);

final _marco = GlobalKey();

/// Guarda una captura de la app tal y como se ve.
Future<void> capturar(WidgetTester tester, String nombre) async {
  await asentar(tester);
  final limite =
      _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final imagen = await limite.toImage(pixelRatio: 2);
    final bytes = await imagen.toByteData(format: ui.ImageByteFormat.png);
    final fichero = File('$carpetaCapturas/$nombre.png');
    await fichero.create(recursive: true);
    await fichero.writeAsBytes(bytes!.buffer.asUint8List());
  });
}

/// Deja que la base responda y se repinte.
Future<void> asentar(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    await tester.pumpAndSettle();
  }
}

/// Hace visible y pulsa.
Future<void> tocar(WidgetTester tester, Finder objetivo) async {
  if (objetivo.evaluate().isNotEmpty) {
    await tester.ensureVisible(objetivo);
    await tester.pumpAndSettle();
    await tester.tap(objetivo);
    await asentar(tester);
    return;
  }
  final lista = find
      .byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      )
      .first;
  try {
    await tester.scrollUntilVisible(objetivo, -300, scrollable: lista);
  } on StateError {
    await tester.scrollUntilVisible(objetivo, 300, scrollable: lista);
  }
  await tester.tap(objetivo);
  await asentar(tester);
}

/// Arranca la app con una base nueva y dos comensales (Lucía, sin gluten).
Future<void> arrancarConFamilia(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(412 * 2.625, 915 * 2.625)
    ..devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  final carpeta = (await tester.runAsync(
    () => Directory.systemTemp.createTemp('asistente'),
  ))!;
  final db = BaseDatos(NativeDatabase(File('${carpeta.path}/app.sqlite')));
  final dependencias = (await tester.runAsync(() async {
    final deps = await prepararArranque(
      db,
      fotos: await AlmacenFotosLocal(carpeta: () async => carpeta).preparar(),
    );
    final comensales = RepositorioComensalesSql(db);
    await comensales.guardar(Comensal(id: 0, nombre: 'Carmen'));
    await comensales.guardar(
      Comensal(id: 0, nombre: 'Lucía', alergenos: {Alergeno.gluten}),
    );
    return deps;
  }))!;
  addTearDown(() => tester.runAsync(db.close));
  await tester.pumpWidget(
    RepaintBoundary(
      key: _marco,
      child: ProviderScope(overrides: dependencias, child: const App()),
    ),
  );
  await asentar(tester);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('recorrido con datos de una familia', (tester) async {
    // Tamaño de un móvil mediano.
    tester.view
      ..physicalSize = const Size(412 * 2.625, 915 * 2.625)
      ..devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    final carpeta = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('recorrido'),
    ))!;
    final db = BaseDatos(NativeDatabase(File('${carpeta.path}/app.sqlite')));
    final dependencias = (await tester.runAsync(() async {
      final deps = await prepararArranque(
        db,
        fotos: await AlmacenFotosLocal(carpeta: () async => carpeta).preparar(),
      );
      final comensales = RepositorioComensalesSql(db);
      final carmen = await comensales.guardar(
        Comensal(id: 0, nombre: 'Carmen'),
      );
      final lucia = await comensales.guardar(
        Comensal(id: 0, nombre: 'Lucía', alergenos: {Alergeno.gluten}),
      );
      final recetas = {
        for (final r in await RepositorioRecetasSql(db).todas()) r.titulo: r,
      };
      final hoy = Dia.de(DateTime.now());
      final familia = {carmen.id, lucia.id};
      final comidas = RepositorioComidasSql(db);
      for (final (dias, titulo) in [
        (-4, 'Lentejas estofadas'),
        (-3, 'Macarrones con tomate'),
        (-2, 'Lentejas estofadas'),
        (-1, 'Tortilla de patatas'),
      ]) {
        await comidas.guardar(
          Comida(
            dia: hoy.sumar(dias),
            momento: Momento.comida,
            recetaId: recetas[titulo]!.id,
            comensales: familia,
          ),
        );
      }
      final restos = RepositorioRestosSql(db);
      for (final (titulo, lugar) in [
        ('Lentejas estofadas', LugarResto.nevera),
        ('Macarrones con tomate', LugarResto.nevera),
        ('Tortilla de patatas', LugarResto.nevera),
        ('Lentejas estofadas', LugarResto.congelador),
      ]) {
        await restos.guardar(
          guardarResto(
            receta: recetas[titulo]!,
            cantidad: CantidadResto.unaODos,
            lugar: lugar,
            hoy: hoy.sumar(-1),
          )!,
        );
      }
      // Se cocinaron 2 raciones de más hace un rato: toca preguntar.
      final desde = DateTime.now()
          .subtract(const Duration(minutes: 10))
          .toIso8601String();
      final id = recetas['Macarrones con tomate']!.id;
      await RepositorioAjustesSql(db)
          .escribir('que_tal', '{"r":$id,"d":"$desde","p":2}');
      return deps;
    }))!;
    addTearDown(() => tester.runAsync(db.close));

    await tester.pumpWidget(
      RepaintBoundary(
        key: _marco,
        child: ProviderScope(overrides: dependencias, child: const App()),
      ),
    );
    await asentar(tester);
    await capturar(tester, '01-hoy-restos');
    expect(find.textContaining('de más de Macarrones'), findsOneWidget);
    await tocar(tester, find.text('Sí, lo guardé'));
    await capturar(tester, '01b-sobro-previsto');
    await tester.tapAt(const Offset(20, 40));
    await asentar(tester);
    expect(find.textContaining('No es para Lucía: lleva gluten'), findsOne);
    expect(
      find.text('Según lo que has apuntado, sin gluten para Lucía.'),
      findsWidgets,
    );

    // Salir al inicio del móvil y volver: la app debe seguir respondiendo.
    for (final estado in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      // En pausa el motor no pinta: solo se espera, sin pedir fotogramas.
      tester.binding.handleAppLifecycleStateChanged(estado);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
    }
    await asentar(tester);
    await capturar(tester, '02-tras-segundo-plano');

    // Dos restos en la misma comida: ambos quedan en el historial.
    await tocar(tester, find.text('Nos lo comemos').first);
    await capturar(tester, '02b-quien-se-lo-come');
    await tocar(tester, find.text('Apuntar'));
    await tocar(tester, find.text('Nos lo comemos').first);
    await tocar(tester, find.text('Apuntar'));
    for (
      var i = 0;
      i < 50 && find.text('Nos lo comemos').evaluate().isNotEmpty;
      i++
    ) {
      await asentar(tester);
    }
    await tocar(tester, find.text('Historial'));
    await capturar(tester, '03-historial-dos-restos');
    expect(find.textContaining('y el resto de'), findsOneWidget);

    await tocar(tester, find.text('Ideas de hoy'));
    await tocar(tester, find.byIcon(Icons.notifications_outlined));
    await capturar(tester, '04-avisos-mes');
    expect(find.textContaining('en la cocina'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await asentar(tester);

    await tocar(tester, find.text('Despensa'));
    await tocar(tester, find.text('Despensa'));
    await capturar(tester, '05-despensa');
    await tocar(tester, find.text('Lo que siempre hay'));
    await capturar(tester, '06-siempre-una-a-una');
    await tocar(tester, find.text('Sí, casi siempre'));
    await tocar(tester, find.text('Sí, casi siempre'));
    await tocar(tester, find.text('Terminar por ahora'));
    await capturar(tester, '07-siempre-terminado');
    await tocar(tester, find.text('Guardar').last);

    await tocar(tester, find.text('Lista de la compra'));
    await tester.enterText(find.byType(TextField), 'carne servilletas leche');
    await tocar(tester, find.byTooltip('Añadir'));
    await capturar(tester, '08-lista-separada');
    await tocar(tester, find.text('servilletas'));
    await tocar(tester, find.text('leche'));
    await capturar(tester, '08b-lista-barra-elegidos');
    await tocar(tester, find.text('Borrar seleccionados'));
    await capturar(tester, '09-lista-confirmar-plural');
    await tocar(tester, find.text('Cancelar'));
    await tocar(tester, find.byTooltip('Cancelar'));
    await tester.tap(find.byType(BackButton));
    await asentar(tester);

    await tocar(tester, find.text('Recetario'));
    await tester.enterText(find.byType(TextField), 'lentejas estofadas');
    await asentar(tester);
    await tocar(tester, find.text('Lentejas estofadas'));
    await tocar(tester, find.text('Añadir lo que falta a la lista'));
    await capturar(tester, '10-receta-faltantes');
    await tocar(tester, find.byTooltip('Más raciones'));
    await tocar(tester, find.byTooltip('Más raciones'));
    expect(find.textContaining('Harás 2 raciones de más'), findsOneWidget);
    await capturar(tester, '11-receta-de-mas');

    // Lector: un ticket inglés se registra en español y sin libras.
    await tester.tap(find.byType(BackButton));
    await asentar(tester);
    await tocar(tester, find.text('Despensa'));
    await tocar(tester, find.text('Despensa'));
    unawaited(
      GoRouter.of(tester.element(find.byType(Scaffold).first)).push(
        '/despensa/ticket',
        extra:
            'TESCO\nWHOLE MILK 2L 1.45\nCHICKEN BREAST 4.50\n'
            'Clubcard saving -0.50\nTOTAL £5.45\nVISA £5.45\n'
            'VAT NO 220430231',
      ),
    );
    for (
      var i = 0;
      i < 20 && find.text('Revisar ticket').evaluate().isEmpty;
      i++
    ) {
      await asentar(tester);
    }
    await asentar(tester);
    await capturar(tester, '12-ticket-ingles');
    expect(find.textContaining('leche entera'), findsOneWidget);
  });

  testWidgets('asistente de cocina: de la preparación al final', (
    tester,
  ) async {
    await arrancarConFamilia(tester);
    await tocar(tester, find.text('Recetario'));
    await tester.enterText(find.byType(TextField), 'lentejas estofadas');
    await asentar(tester);
    await tocar(tester, find.text('Lentejas estofadas'));
    await tocar(tester, find.text('Empezar a cocinar'));
    await capturar(tester, 'a1-preparacion');
    await tocar(tester, find.text('Empezar'));
    await capturar(tester, 'a2-alergias');
    var n = 2;
    while (find.text('Iniciar').evaluate().isEmpty) {
      await tocar(tester, find.text('Hecho, siguiente paso'));
      await capturar(tester, 'a3-paso-${n++}');
    }
    await tocar(tester, find.text('Iniciar'));
    await capturar(tester, 'a4-reloj-destacado');
    await tester.tapAt(const Offset(200, 300));
    await asentar(tester);
    await capturar(tester, 'a5-reloj-en-marcha');
    while (find.text('Terminar').evaluate().isEmpty) {
      await tocar(tester, find.text('Hecho, siguiente paso'));
    }
    await capturar(tester, 'a6-ultimo-paso');
    await tocar(tester, find.text('Terminar'));
    await capturar(tester, 'a7-recuerda');
    await tocar(tester, find.text('Entendido'));
    await tocar(tester, find.text('Ha sobrado'));
    await capturar(tester, 'a8-fin');
  });

  testWidgets('dos platos a la vez: lentejas y pollo al horno', (tester) async {
    await arrancarConFamilia(tester);
    await tocar(tester, find.text('Recetario'));
    await tester.enterText(find.byType(TextField), 'lentejas estofadas');
    await asentar(tester);
    await tocar(tester, find.text('Lentejas estofadas'));
    await capturar(tester, 'd0-ficha-otro-plato');
    await tocar(tester, find.text('Otro plato'));
    await tester.enterText(find.byType(TextField).last, 'pollo al horno');
    await asentar(tester);
    await capturar(tester, 'd1-elegir-plato');
    await tocar(tester, find.text('Pollo al horno con patatas'));
    await capturar(tester, 'd2-preparacion-dos-platos');
    await tocar(tester, find.text('Empezar'));
    await tocar(tester, find.text('Hecho, siguiente paso'));
    var n = 3;
    while (find.text('Terminar').evaluate().isEmpty && n < 30) {
      await capturar(tester, 'd${n++}-paso');
      await tocar(tester, find.text('Hecho, siguiente paso'));
    }
    await capturar(tester, 'd${n++}-ultimo-paso');
    expect(find.text('Terminar'), findsOneWidget);
  });

  for (final (prefijo, brillo) in [
    ('', Brightness.light),
    ('oscuro-', Brightness.dark),
  ]) {
    testWidgets('visita de todas las pantallas ($brillo)', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brillo;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      tester.view
        ..physicalSize = const Size(412 * 2.625, 915 * 2.625)
        ..devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      final carpeta = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('visita'),
      ))!;
      final db = BaseDatos(NativeDatabase(File('${carpeta.path}/app.sqlite')));
      final dependencias = (await tester.runAsync(() async {
        final deps = await prepararArranque(
          db,
          fotos: await AlmacenFotosLocal(carpeta: () async => carpeta)
              .preparar(),
        );
        final comensales = RepositorioComensalesSql(db);
        final carmen = await comensales.guardar(
          Comensal(id: 0, nombre: 'Carmen'),
        );
        final lucia = await comensales.guardar(
          Comensal(id: 0, nombre: 'Lucía', alergenos: {Alergeno.gluten}),
        );
        final recetas = {
          for (final r in await RepositorioRecetasSql(db).todas()) r.titulo: r,
        };
        final hoy = Dia.de(DateTime.now());
        for (final (dias, titulo) in [
          (-3, 'Lentejas estofadas'),
          (-2, 'Tortilla de patatas'),
          (-1, 'Macarrones con tomate'),
        ]) {
          await RepositorioComidasSql(db).guardar(
            Comida(
              dia: hoy.sumar(dias),
              momento: Momento.comida,
              recetaId: recetas[titulo]!.id,
              comensales: {carmen.id, lucia.id},
            ),
          );
        }
        return deps;
      }))!;
      addTearDown(() => tester.runAsync(db.close));
      await tester.pumpWidget(
        RepaintBoundary(
          key: _marco,
          child: ProviderScope(overrides: dependencias, child: const App()),
        ),
      );
      await asentar(tester);
      await capturar(tester, '${prefijo}v01-hoy');
      await tocar(tester, find.text('Dame tres ideas'));
      await capturar(tester, '${prefijo}v01b-tres-ideas');
      await tester.tap(find.byType(BackButton));
      await asentar(tester);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await asentar(tester);
      await capturar(tester, '${prefijo}v02-hoy-abajo');

      await tocar(tester, find.text('Recetario'));
      await capturar(tester, '${prefijo}v03-recetario');
      await tester.enterText(find.byType(TextField).first, 'cocido');
      await asentar(tester);
      await capturar(tester, '${prefijo}v04-recetario-buscar');
      await tocar(tester, find.text('Cocido madrileño').first);
      await capturar(tester, '${prefijo}v05-ficha-cocido');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await asentar(tester);
      await capturar(tester, '${prefijo}v06-ficha-cocido-abajo');
      await tester.tap(find.byType(BackButton));
      await asentar(tester);

      // Ampliación del recetario: variedad nueva sin foto honesta.
      await tester.enterText(find.byType(TextField).first, 'arepas');
      await asentar(tester);
      await capturar(tester, '${prefijo}v06b-recetario-arepas');
      await tocar(tester, find.text('Arepas de queso colombianas').first);
      await capturar(tester, '${prefijo}v06c-ficha-arepas');
      await tester.tap(find.byType(BackButton));
      await asentar(tester);
      await tester.enterText(find.byType(TextField).first, 'tajín de pollo');
      await asentar(tester);
      await tocar(
        tester,
        find.text('Tajín de pollo con limón encurtido y aceitunas').first,
      );
      await capturar(tester, '${prefijo}v06d-ficha-tajin');
      await tester.tap(find.byType(BackButton));
      await asentar(tester);

      await tocar(tester, find.text('Casa'));
      await tocar(tester, find.text('Comensales'));
      await capturar(tester, '${prefijo}v07-comensales');
      await tocar(tester, find.text('Lucía'));
      await capturar(tester, '${prefijo}v08-comensal');
      await tester.tap(find.byType(BackButton));
      await asentar(tester);

      await tester.tap(find.byType(BackButton));
      await asentar(tester);
      await tocar(tester, find.text('Historial'));
      await capturar(tester, '${prefijo}v09-historial');

      await tocar(tester, find.text('Ideas de hoy'));
      await tocar(tester, find.byTooltip('Ajustes'));
      await capturar(tester, '${prefijo}v10-ajustes');
      await tester.tap(find.byType(BackButton));
      await asentar(tester);

      // Modo cocina con foto de acción acorde al paso, si la hay.
      await tocar(tester, find.text('Recetario'));
      await tester.enterText(
        find.byType(TextField).first,
        'lentejas estofadas',
      );
      await asentar(tester);
      await tocar(tester, find.text('Lentejas estofadas').first);
      await tocar(tester, find.text('Empezar a cocinar'));
      await tocar(tester, find.text('Empezar'));
      for (var i = 0; i < 8; i++) {
        if (find.byType(Image).evaluate().isNotEmpty) break;
        if (find.text('Hecho, siguiente paso').evaluate().isEmpty) break;
        await tocar(tester, find.text('Hecho, siguiente paso'));
      }
      await capturar(tester, '${prefijo}v11-modo-cocina');
    });
  }
}
