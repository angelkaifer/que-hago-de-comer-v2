@Tags(['diag'])
library;

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/cocina/voz.dart';

import 'ayudantes.dart';

/// Carpeta de capturas; sin definir, la prueba se salta (en CI no se
/// escriben ficheros). Uso:
/// `flutter test test/capturas_testeo_test.dart
///  --dart-define=CAPTURAS_DIR=/ruta/capturas`
const carpetaCapturas = String.fromEnvironment('CAPTURAS_DIR');

/// Voz de simulación que no termina hasta que se le dice.
class _VozSimulada implements Voz {
  Completer<void>? _leyendo;

  @override
  Future<void> leer(String texto) => (_leyendo = Completer<void>()).future;

  @override
  Future<void> pausar() async {}

  @override
  Future<void> reanudar() => (_leyendo = Completer<void>()).future;

  @override
  Future<void> callar() async {
    if (!(_leyendo?.isCompleted ?? true)) _leyendo!.complete();
  }
}

/// Carga Roboto y los iconos de Material del SDK para que las capturas
/// se vean como en el móvil y no con la fuente de prueba.
Future<void> cargarFuentes() async {
  // Carpeta de fuentes del SDK de Flutter, subiendo desde el
  // ejecutable de las pruebas hasta encontrarla.
  var dir = File(Platform.resolvedExecutable).parent;
  String? base;
  for (var i = 0; i < 8 && base == null; i++) {
    for (final candidata in [
      '${dir.path}/cache/artifacts/material_fonts',
      '${dir.path}/bin/cache/artifacts/material_fonts',
      '${dir.path}/artifacts/material_fonts',
    ]) {
      if (Directory(candidata).existsSync()) base = candidata;
    }
    dir = dir.parent;
  }
  if (base == null) return;
  Future<void> cargar(String familia, List<String> ficheros) async {
    final cargador = FontLoader(familia);
    for (final f in ficheros) {
      final bytes = await File('$base/$f').readAsBytes();
      cargador.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await cargador.load();
  }

  await cargar('Roboto', [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Italic.ttf',
  ]);
  await cargar('MaterialIcons', ['MaterialIcons-Regular.otf']);
}

void main() {
  final ahora = DateTime(2026, 12, 11, 13);

  Future<void> capturar(WidgetTester tester, String nombre) async {
    await asentar(tester);
    final limite =
        marcoCapturas.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final imagen = await limite.toImage(pixelRatio: 2);
      final bytes = await imagen.toByteData(format: ui.ImageByteFormat.png);
      final fichero = File('$carpetaCapturas/$nombre.png');
      await fichero.create(recursive: true);
      await fichero.writeAsBytes(bytes!.buffer.asUint8List());
    });
  }

  Future<void> irRuta(WidgetTester tester, String ruta, {Object? extra}) async {
    unawaited(
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .push(ruta, extra: extra),
    );
    await asentar(tester);
  }

  for (final tema in ['claro', 'oscuro']) {
    testWidgets('capturas del testeo en $tema', (tester) async {
      await tester.runAsync(cargarFuentes);
      tester.view
        ..physicalSize = const Size(412, 915)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      // Datos sintéticos de simulación: familia, un resto y un
      // «¿qué tal?» pendiente, con el tema de esta pasada.
      final db = BaseDatos(NativeDatabase.memory());
      await tester.runAsync(
        () => RepositorioAjustesSql(db).escribir('tema', tema),
      );
      await abrir(
        tester,
        ahora,
        base: db,
        comensales: familia,
        bienvenidaHecha: false,
      );
      await tester.runAsync(() async {
        final recetas = {
          for (final r in await RepositorioRecetasSql(db).todas()) r.titulo: r,
        };
        await RepositorioRestosSql(db).guardar(
          guardarResto(
            receta: recetas['Lentejas estofadas']!,
            cantidad: CantidadResto.unaODos,
            lugar: LugarResto.nevera,
            hoy: Dia.de(ahora).sumar(-1),
          )!,
        );
        final desde = ahora
            .subtract(const Duration(hours: 2))
            .toIso8601String();
        await RepositorioAjustesSql(db).escribir(
          'que_tal',
          '{"r":${recetas['Lentejas estofadas']!.id},"d":"$desde"}',
        );
      });
      await tester.pumpWidget(const SizedBox());
      await abrir(
        tester,
        ahora,
        base: db,
        bienvenidaHecha: false,
        extra: [vozProvider.overrideWithValue(_VozSimulada())],
      );
      String n(String nombre) => '$tema-$nombre';

      await capturar(tester, n('01-bienvenida'));
      await tocar(tester, find.text('Crear mi perfil'));
      await capturar(tester, n('02-perfil-nombre-opcional'));
      await tocar(tester, find.byTooltip('Salir sin guardar'));
      await capturar(tester, n('03-salir-sin-guardar'));
      await tocar(tester, find.text('Seguir con el perfil'));
      await tester.enterText(find.byType(TextField).first, 'Carmen');
      await tocar(tester, find.text('Siguiente'));
      await tocar(tester, find.text('Siguiente'));
      await tocar(tester, find.text('Siguiente'));
      await tocar(tester, find.text('Ninguna'));
      await tocar(tester, find.text('Siguiente'));
      await tocar(tester, find.text('Siguiente'));
      await capturar(tester, n('04-compras-modulos'));
      await buscar(
        tester,
        find.textContaining('la app sigue completa sin ellos'),
      );
      await capturar(tester, n('04b-compras-restos'));
      await tocar(tester, find.text('Siguiente'));
      await tocar(tester, find.text('Guardar mi perfil'));

      await capturar(tester, n('05-hoy-resto'));
      await buscar(tester, find.text('Opinar'));
      await tocar(tester, find.text('Opinar'));
      await capturar(tester, n('06-gusto-aceptar'));
      await tocar(tester, find.text('Cancelar'));

      await tocar(tester, find.text('Recetario'));
      await tocar(tester, find.widgetWithText(FilterChip, 'Vegana'));
      await tocar(tester, find.widgetWithText(FilterChip, 'Sin gluten'));
      await capturar(tester, n('07-recetario-filtros-dieta'));

      tester.view
        ..physicalSize = const Size(320, 800)
        ..devicePixelRatio = 1;
      final sinAlergenos = (await tester.runAsync(() async {
        final recetas = await RepositorioRecetasSql(db).todas();
        return recetas.firstWhere(
          (r) => r.alergenos.isEmpty && r.alergenosRevisados,
        );
      }))!;
      await irRuta(tester, '/receta/${sinAlergenos.id}');
      await capturar(tester, n('08-etiqueta-sin-alergenos-320'));
      await tester.tap(find.byType(BackButton).first);
      await asentar(tester);
      tester.view
        ..physicalSize = const Size(412, 915)
        ..devicePixelRatio = 1;
      await asentar(tester);

      await tester.drag(find.byType(ListView).first, const Offset(0, 1200));
      await asentar(tester);
      await tester.enterText(find.byType(TextField).first, 'lentejas');
      await asentar(tester);
      await tocar(tester, find.text('Lentejas estofadas').first);
      await capturar(tester, n('09-ficha-dos-platos'));
      await tocar(tester, find.text('Empezar a cocinar'));
      await buscar(tester, find.text('Añadir otro plato a la vez'));
      await capturar(tester, n('10-preparacion-dos-platos'));
      await tocar(tester, find.text('Empezar'));
      await tocar(tester, find.byTooltip('Leer el paso en voz alta'));
      await capturar(tester, n('11-voz-leyendo'));
      await tocar(tester, find.text('Pausar la lectura'));
      await capturar(tester, n('12-voz-pausada-foto-propia'));
      await tocar(tester, find.byTooltip('Salir del modo cocina'));
      await tester.tap(find.byType(BackButton).first);
      await asentar(tester);

      await tocar(
        tester,
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Despensa'),
        ),
      );
      await buscar(
        tester,
        find.text('¿Y esto para qué sirve? Para las ideas de cada día'),
      );
      await capturar(tester, n('13-despensa-idea'));
      await buscar(tester, find.text('Marcar lo que no tengo'));
      await capturar(tester, n('14-despensa-botones'));
      await tocar(tester, find.text('Marcar lo que no tengo').first);
      await capturar(tester, n('15-no-tengo'));
      await tester.tap(find.byType(BackButton).first);
      await asentar(tester);

      // Simulación de ticket sintético, declarado como tal.
      await irRuta(
        tester,
        '/despensa/ticket',
        extra:
            'SUPERMERCADO SIMULADO\n'
            'LECHE ENT 1L 0,95\n'
            'HUEVOS L 12 2,35\n'
            'PECHUGA POLLO 4,50\n'
            'TOMATE PERA 1,20\n'
            'DETERGENTE 3,20\n'
            'TOTAL 12,20',
      );
      await capturar(tester, n('16-simulacion-ticket'));
      await tocar(tester, find.text('Guardar compra'));
      await capturar(tester, n('17-simulacion-despensa'));
      await tocar(tester, find.text('Gasto'));
      await capturar(tester, n('18-simulacion-gasto'));
      await tester.tap(find.byType(BackButton).first);
      await asentar(tester);
      await tocar(
        tester,
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Ideas de hoy'),
        ),
      );
      await tocar(tester, find.byTooltip('Ajustes'));
      await buscar(tester, find.text('Automático'));
      await capturar(tester, n('19-ajustes-tema'));
    }, skip: carpetaCapturas.isEmpty);
  }
}
