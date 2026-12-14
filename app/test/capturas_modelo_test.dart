@Tags(['diag'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import 'ayudantes.dart';
import 'capturas_testeo_test.dart' show cargarFuentes;

/// Carpeta de capturas; sin definir, la prueba se salta (en CI no se
/// escriben ficheros).
const carpetaCapturas = String.fromEnvironment('CAPTURAS_DIR');

/// Capturas del modelo completo: «Ideas de hoy», añadir un plato,
/// «¿qué comisteis ayer?», menú con patrones y plato aparte, en claro
/// y en oscuro.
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
    testWidgets('capturas del modelo en $tema', (tester) async {
      await tester.runAsync(cargarFuentes);
      tester.view
        ..physicalSize = const Size(412, 915)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = BaseDatos(NativeDatabase.memory());
      await tester.runAsync(
        () => RepositorioAjustesSql(db).escribir('tema', tema),
      );
      // Familia con gustos marcados: a Carmen le encantan platos con
      // gluten y a Lucía (alérgica) los sin gluten, para que salga la
      // común del resto con su plato aparte.
      await tester.runAsync(() async {
        await sembrar(db);
        final repo = RepositorioComensalesSql(db);
        for (final c in familia) {
          await repo.guardar(c);
        }
        final todos = await repo.todos();
        final carmen = todos.firstWhere((c) => c.nombre == 'Carmen');
        final lucia = todos.firstWhere((c) => c.nombre == 'Lucía');
        final repoRecetas = RepositorioRecetasSql(db);
        final recetas = await repoRecetas.todas();
        final gustos = RepositorioGustosSql(db);
        var sinGluten = 0;
        for (final r in recetas) {
          if (r.alergenos.contains(Alergeno.gluten)) {
            await gustos.fijarPorReceta(carmen.id, r.id, GustoReceta.leEncanta);
          } else {
            await gustos.fijarPorReceta(lucia.id, r.id, GustoReceta.leEncanta);
            await gustos.fijarPorReceta(carmen.id, r.id, GustoReceta.noLeGusta);
            // Casa muy de pan y pasta: casi todo lo sin gluten está
            // archivado, así la común del resto lleva gluten y a Lucía
            // le toca plato aparte.
            sinGluten++;
            if (sinGluten > 30 && r.titulo != 'Puchero') {
              await repoRecetas.guardar(r.copiar(archivada: true));
            }
          }
        }
      });
      await abrir(tester, ahora, base: db);
      String n(String nombre) => '$tema-$nombre';

      // Ideas de hoy con «¿qué comisteis ayer?» arriba.
      await capturar(tester, n('01-ideas-de-hoy-que-comisteis'));
      await buscar(tester, find.text('Añadir un plato'));
      await capturar(tester, n('02-ideas-botones'));
      await tocar(tester, find.text('Añadir un plato'));
      await capturar(tester, n('03-anadir-un-plato'));
      await tester.tapAt(const Offset(206, 60));
      await asentar(tester);

      // Tres ideas: común del resto + plato aparte si no encaja.
      await buscar(tester, find.text('Dame tres ideas'));
      await tocar(tester, find.text('Dame tres ideas'));
      await capturar(tester, n('04-tres-ideas'));
      await buscar(tester, find.textContaining('plato aparte'));
      await capturar(tester, n('05-plato-aparte'));
      await tester.tap(find.byType(BackButton).first);
      await asentar(tester);

      // Menú con patrones citados y restricciones aparte.
      await buscar(tester, find.text('Menú de la semana'));
      await tocar(tester, find.text('Menú de la semana').first);
      await capturar(tester, n('06-menu-patrones'));
      await buscar(tester, find.textContaining('no son patrones'));
      await capturar(tester, n('07-menu-restricciones'));
      await buscar(tester, find.text('Proponer menú'));
      await tocar(tester, find.text('Proponer menú'));
      await buscar(tester, find.text('Saltarme este día').first);
      await capturar(tester, n('08-menu-semana'));
      await tocar(tester, find.text('Saltarme este día').first);
      await capturar(tester, n('09-menu-dia-saltado'));

      // Alias locales: buscar «papas» encuentra la tortilla de patatas
      // y la ficha del puchero dice sus otros nombres.
      await tester.tap(find.byType(BackButton).first);
      await asentar(tester);
      await tocar(tester, find.text('Recetario'));
      await tester.enterText(find.byType(TextField).first, 'papas');
      await asentar(tester);
      await capturar(tester, n('10-buscar-por-alias'));
      await tester.enterText(find.byType(TextField).first, 'puchero andaluz');
      await asentar(tester);
      await tocar(tester, find.text('Puchero').first);
      await capturar(tester, n('11-ficha-alias'));
    }, skip: carpetaCapturas.isEmpty);
  }
}
