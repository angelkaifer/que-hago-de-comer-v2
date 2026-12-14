import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import 'ayudantes.dart';
import 'capturas_testeo3_test.dart' as t3;

/// Capturas reales del testeo 27 con la app construida: Ideas de hoy
/// sin ruido, L1a clásica con chips y aparte, L1c noche en la cena,
/// Alimentar con comensales y tarjetas, y Dietas.
///
/// Se generan con:
/// `flutter test test/capturas_testeo27_test.dart
///   --dart-define=CAPTURAS_DIR=carpeta`
void main() {
  Future<void> capturar(WidgetTester tester, String nombre) async {
    await asentar(tester);
    final limite =
        marcoCapturas.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final imagen = await limite.toImage(pixelRatio: 2);
      final bytes = await imagen.toByteData(format: ui.ImageByteFormat.png);
      final fichero = File('${t3.carpetaCapturas}/$nombre.png');
      await fichero.create(recursive: true);
      await fichero.writeAsBytes(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('capturas testeo 27 comida L1a', (tester) async {
    await tester.runAsync(t3.cargarFuentes);
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await abrir(tester, DateTime(2026, 12, 14, 13), comensales: familia);
    await capturar(tester, '01-ideas-hoy-sin-ruido');
    await tocar(tester, find.text('Dame tres ideas'));
    await buscar(tester, find.text('Hoy en la mesa'));
    await capturar(tester, '02-l1a-clasica-chips-aparte');
    await tocar(tester, find.byType(BackButton));
    await tocar(tester, find.byIcon(Icons.notifications_outlined));
    await tocar(
      tester,
      find.textContaining('Alimentar lo que la app aprende').first,
    );
    await buscar(tester, find.textContaining('Seguir donde lo dejé'));
    await tocar(tester, find.textContaining('Seguir donde lo dejé'));
    await capturar(tester, '03-alimentar-comensales-tarjetas');
  }, skip: t3.carpetaCapturas.isEmpty);

  testWidgets('capturas testeo 27 cena L1c noche', (tester) async {
    await tester.runAsync(t3.cargarFuentes);
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await abrir(
      tester,
      DateTime(2026, 12, 14, 20, 30),
      comensales: [
        Comensal(id: 0, nombre: 'Angel'),
        Comensal(id: 0, nombre: 'Lucía', alergenos: {Alergeno.gluten}),
      ],
    );
    await tocar(tester, find.text('Dame tres ideas'));
    await buscar(tester, find.text('Cena en la mesa'));
    await capturar(tester, '04-l1c-noche-cena');
    await tocar(tester, find.byType(BackButton));
    await tocar(tester, find.text('Dietas'));
    await capturar(tester, '05-dietas');
  }, skip: t3.carpetaCapturas.isEmpty);
}
