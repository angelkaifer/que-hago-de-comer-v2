import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/hoy/aprender.dart';
import 'package:que_hago_de_comer/hoy/aprendizaje_unico.dart';
import 'package:que_hago_de_comer/hoy/habeis_comido.dart';
import 'package:que_hago_de_comer/menu/menu_vistas.dart';

import 'ayudantes.dart';
import 'capturas_testeo3_test.dart' as t3;

/// Capturas del testeo 4 en claro y oscuro, con la app construida de
/// verdad: menú programado en Ideas, «Habéis comido», modo cocina,
/// alimentar lo que aprende y menú de la semana.
///
/// Se generan con:
/// `flutter test test/capturas_testeo4_test.dart
///   --dart-define=CAPTURAS_DIR=carpeta`
void main() {
  final ahora = DateTime(2026, 12, 14, 13);
  final hoy = Dia(2026, 12, 14);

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

  for (final tema in ['claro', 'oscuro']) {
    testWidgets('capturas testeo 4 en $tema', (tester) async {
      await tester.runAsync(t3.cargarFuentes);
      tester.view
        ..physicalSize = const Size(412, 915)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = BaseDatos(NativeDatabase.memory());
      late Receta lentejas;
      late Receta tortilla;
      await tester.runAsync(() async {
        await sembrar(db);
        final recetas = await RepositorioRecetasSql(db).todas();
        lentejas = recetas.firstWhere((r) => r.titulo == 'Lentejas estofadas');
        tortilla = recetas.firstWhere((r) => r.titulo == 'Tortilla de patatas');
        final ajustes = RepositorioAjustesSql(db);
        await ajustes.escribir('tema', tema);
        // Familia con mucho aprendizaje: comensales, historial que
        // deduce, un «sí» inferido y respuestas de varios bloques.
        await RepositorioComensalesSql(db)
            .guardar(Comensal(id: 0, nombre: 'Carmen'));
        await RepositorioComensalesSql(db).guardar(
          Comensal(
            id: 0,
            nombre: 'Lucía',
            dietas: [Dieta(tipo: TipoDieta.vegetariana)],
          ),
        );
        for (var i = 1; i <= 3; i++) {
          await RepositorioComidasSql(db).guardar(
            Comida(
              dia: hoy.sumar(-i * 7),
              momento: Momento.comida,
              recetaId: lentejas.id,
              comensales: const {1, 2},
            ),
          );
        }
        await ajustes.escribir(
          claveGustosInferidos,
          jsonEncode([
            GustoInferido(
              comensalId: 1,
              recetaId: tortilla.id,
              titulo: tortilla.titulo,
              nombre: 'Carmen',
            ).aDatos(),
          ]),
        );
        await ajustes.escribir(
          claveAprenderRespuestas,
          jsonEncode({
            'favoritos_ing': ['pollo', 'legumbre'],
            'odiados_ing': ['setas'],
            'picante': 1,
            'tiempo_semana': 2,
            'tiempo_finde': 4,
            'presupuesto': 'ajustado',
            'restos': 'aprovechar',
            'variedad': 3,
          }),
        );
        await ajustes.escribir(
          claveMenu,
          jsonEncode(
            MenuPropuesto(
              patron: PatronAlimentario.mediterraneo,
              huecos: [
                HuecoMenu(
                  dia: hoy,
                  momento: Momento.comida,
                  recetaId: lentejas.id,
                ),
                HuecoMenu(
                  dia: hoy,
                  momento: Momento.cena,
                  recetaId: tortilla.id,
                ),
                HuecoMenu(
                  dia: hoy.sumar(1),
                  momento: Momento.comida,
                  recetaId: tortilla.id,
                ),
                HuecoMenu(
                  dia: hoy.sumar(1),
                  momento: Momento.cena,
                  recetaId: lentejas.id,
                ),
              ],
            ).aDatos(),
          ),
        );
        await ajustes.escribir(claveMenuFijado, '1');
        await ajustes.escribir(
          claveHabeisComido,
          jsonEncode([
            ComidaPorValorar(
              recetaId: tortilla.id,
              titulo: tortilla.titulo,
              dia: hoy.sumar(-1),
              momento: Momento.cena,
              paraIds: const [1, 2],
              paraNombres: const ['Carmen', 'Lucía'],
            ).aDatos(),
          ]),
        );
      });
      await abrir(tester, ahora, base: db);
      String n(String nombre) => '$tema-$nombre';
      // Ideas con menú activo, Habéis comido e iconos centrados.
      await buscar(tester, find.text('Menú programado de hoy'));
      await capturar(tester, n('01-ideas-menu-activo-habeis-comido'));
      // Menú de la semana: patrón, decisiones y dietas.
      await tocar(tester, find.text('Menú de la semana'));
      await buscar(tester, find.text('Crear mi menú así'));
      await capturar(tester, n('02-menu-patron-decisiones'));
      await tocar(tester, find.text('Quiero ajustarlo un poco'));
      await buscar(tester, find.text('Platos por comida'));
      await capturar(tester, n('03-menu-personalizado'));
      await tocar(tester, find.byType(BackButton));
      // Interruptor: apagado con confirmación y encendido otra vez.
      await buscar(tester, find.text('Menú programado: Encendido'));
      await capturar(tester, n('03b-menu-encendido'));
      await tocar(tester, find.byType(Switch));
      await buscar(tester, find.text('¿Apagar el menú programado?'));
      await tocar(tester, find.text('Apagar el menú'));
      await buscar(tester, find.text('Menú programado: Apagado'));
      await capturar(tester, n('03c-menu-apagado'));
      await tocar(tester, find.byType(Switch));
      await buscar(tester, find.text('Menú programado: Encendido'));
      await tocar(tester, find.byType(BackButton));
      // Modo cocina: paso y foto protagonistas.
      await buscar(tester, find.text('A cocinar: Lentejas estofadas'));
      await tocar(tester, find.text('A cocinar: Lentejas estofadas'));
      await buscar(tester, find.text('Empezar a cocinar'));
      await tocar(tester, find.text('Empezar a cocinar'));
      await tocar(tester, find.text('Empezar'));
      await capturar(tester, n('04a-modo-cocina-primer-paso'));
      for (var i = 0; i < 14; i++) {
        if (find.textContaining('Pocha la verdura').evaluate().isNotEmpty &&
            find.text('08:00').evaluate().isNotEmpty) {
          break;
        }
        await tocar(tester, find.text('Hecho, siguiente paso'));
      }
      await capturar(tester, n('04-modo-cocina-paso'));
      await tocar(tester, find.byIcon(Icons.close));
      await tester.tap(find.byType(BackButton).last);
      await asentar(tester);
      // Alimentar lo que la app aprende: centro y primera pregunta.
      await tester.drag(find.byType(ListView).first, const Offset(0, 2000));
      await asentar(tester);
      await tocar(tester, find.byIcon(Icons.notifications_outlined));
      await tocar(
        tester,
        find.textContaining('Alimentar lo que la app aprende').first,
      );
      await buscar(tester, find.text('Cuéntanos de tu casa, a tu ritmo'));
      await capturar(tester, n('05-aprender-centro-bloques'));
      await tocar(tester, find.textContaining('Seguir donde lo dejé'));
      await buscar(tester, find.text('¿Qué ingredientes gustan en casa?'));
      await capturar(tester, n('06-aprender-gustos-foto'));
      // Apartado único: tu casa de un vistazo y revisión una a una.
      await tester.tapAt(const Offset(28, 28));
      await asentar(tester);
      await tester.tapAt(const Offset(28, 28));
      await asentar(tester);
      await tester.tapAt(const Offset(28, 28));
      await asentar(tester);
      await tester.tap(find.text('Casa').last);
      await asentar(tester);
      await tocar(tester, find.text('Lo que ha aprendido de tu familia'));
      await buscar(tester, find.text('Tu casa de un vistazo'));
      await capturar(tester, n('07-aprendizaje-vistazo'));
      await tocar(tester, find.text('Revisar lo que creo'));
      await buscar(tester, find.text('Es verdad'));
      await capturar(tester, n('08-aprendizaje-revision'));
    }, skip: t3.carpetaCapturas.isEmpty);
  }

  testWidgets('capturas testeo 4 con letra grande del sistema', (tester) async {
    await tester.runAsync(t3.cargarFuentes);
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final db = BaseDatos(NativeDatabase.memory());
    await tester.runAsync(() async {
      await sembrar(db);
      final recetas = await RepositorioRecetasSql(db).todas();
      final lentejas = recetas.firstWhere(
        (r) => r.titulo == 'Lentejas estofadas',
      );
      final ajustes = RepositorioAjustesSql(db);
      await ajustes.escribir('tema', 'claro');
      await ajustes.escribir(
        claveMenu,
        jsonEncode(
          MenuPropuesto(
            patron: PatronAlimentario.mediterraneo,
            huecos: [
              HuecoMenu(
                dia: hoy,
                momento: Momento.comida,
                recetaId: lentejas.id,
              ),
            ],
          ).aDatos(),
        ),
      );
      await ajustes.escribir(claveMenuFijado, '1');
    });
    await abrir(
      tester,
      ahora,
      base: db,
      comensales: [Comensal(id: 0, nombre: 'Carmen')],
    );
    await buscar(tester, find.text('Menú programado de hoy'));
    await capturar(tester, 'claro-letra-grande-01-ideas-menu-activo');
  }, skip: t3.carpetaCapturas.isEmpty);
}
