import 'dart:io';
import 'dart:ui' as ui;

import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';

import 'ayudantes.dart';

/// Carpeta de capturas; sin definir, la prueba se salta (en CI no se
/// escriben ficheros).
const carpetaCapturas = String.fromEnvironment('CAPTURAS_DIR');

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
  final ahora = DateTime(2026, 12, 14, 13);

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

  for (final tema in ['claro', 'oscuro']) {
    testWidgets('capturas testeo 3 en $tema', (tester) async {
      await tester.runAsync(cargarFuentes);
      tester.view
        ..physicalSize = const Size(412, 915)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = BaseDatos(NativeDatabase.memory());
      await tester.runAsync(
        () => RepositorioAjustesSql(db).escribir('tema', tema),
      );
      await abrir(
        tester,
        ahora,
        base: db,
        comensales: [
          Comensal(id: 0, nombre: 'Carmen'),
          Comensal(id: 0, nombre: 'Celiaca'),
        ],
      );
      String n(String nombre) => '$tema-$nombre';
      await buscar(tester, find.text('Para la comida de hoy'));
      await capturar(tester, n('01-ideas-sin-selector'));
      await tocar(tester, find.text('Dame tres ideas'));
      await capturar(tester, n('02-tres-ideas'));
    }, skip: carpetaCapturas.isEmpty);
  }
}
