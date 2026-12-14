// Pruebas de la sección H del guion: lo que depende del paso del tiempo.
//
// En vez de cambiar la hora del emulador, la app corre con un reloj que se
// adelanta y se simula la salida a segundo plano y la vuelta (lo mismo que
// pasa al ir al inicio del móvil y reabrirla). Así se prueba también que la
// app recalcula «hoy» al volver.
import 'dart:async';

import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import 'ayudantes.dart';

void main() {
  final inicio = DateTime(2026, 12, 11, 13);
  final hoy = Dia.de(inicio);

  /// Siembra la base, deja datos y abre la app con el reloj móvil.
  Future<(BaseDatos, RelojMovil)> abrirConReloj(
    WidgetTester tester,
    Future<void> Function(BaseDatos db, Map<String, Receta> recetas) preparar,
  ) async {
    final db = await abrir(
      tester,
      inicio,
      base: BaseDatos(NativeDatabase.memory()),
      comensales: familia,
    );
    await tester.runAsync(() async {
      final recetas = {
        for (final r in await RepositorioRecetasSql(db).todas()) r.titulo: r,
      };
      await preparar(db, recetas);
    });
    final reloj = RelojMovil(inicio);
    await tester.pumpWidget(const SizedBox());
    await abrir(tester, inicio, base: db, relojMovil: reloj);
    return (db, reloj);
  }

  Resto resto(Receta receta, LugarResto lugar) => guardarResto(
    receta: receta,
    cantidad: CantidadResto.unaODos,
    lugar: lugar,
    hoy: hoy,
  )!;

  testWidgets('35. la invitación a la despensa vuelve a los 22 días', (
    tester,
  ) async {
    final (_, reloj) = await abrirConReloj(tester, (db, recetas) async {
      final receta = recetas['Lentejas estofadas']!;
      final ids = {
        for (final c in await RepositorioComensalesSql(db).todos()) c.id,
      };
      for (final (dias, momento) in [
        (-1, Momento.comida),
        (-1, Momento.cena),
        (0, Momento.comida),
      ]) {
        await RepositorioComidasSql(db).guardar(
          Comida(
            dia: hoy.sumar(dias),
            momento: momento,
            recetaId: receta.id,
            comensales: ids,
          ),
        );
      }
    });
    expect(find.text('¿Te ayudo con la despensa?'), findsOneWidget);
    await tocar(tester, find.text('Ahora no'));
    expect(find.text('¿Te ayudo con la despensa?'), findsNothing);

    reloj.adelantar(const Duration(days: 10));
    await irYVolver(tester);
    expect(find.text('¿Te ayudo con la despensa?'), findsNothing);

    reloj.adelantar(const Duration(days: 12));
    await irYVolver(tester);
    expect(find.text('¿Te ayudo con la despensa?'), findsOneWidget);
  });

  testWidgets('36. «¿Qué tal?» sale 1 h después y se olvida a las 24 h', (
    tester,
  ) async {
    final (_, reloj) = await abrirConReloj(tester, (db, recetas) async {
      final id = recetas['Lentejas estofadas']!.id;
      // Se terminó de cocinar justo ahora: se preguntará dentro de 1 h.
      final desde = inicio.add(const Duration(hours: 1)).toIso8601String();
      await RepositorioAjustesSql(db)
          .escribir('que_tal', '{"r":$id,"d":"$desde"}');
    });
    expect(find.text('¿Qué tal Lentejas estofadas?'), findsNothing);

    reloj.adelantar(const Duration(minutes: 30));
    await irYVolver(tester);
    expect(find.text('¿Qué tal Lentejas estofadas?'), findsNothing);

    reloj.adelantar(const Duration(minutes: 35));
    await irYVolver(tester);
    expect(find.text('¿Qué tal Lentejas estofadas?'), findsOneWidget);
    expect(find.text('Opinar'), findsOneWidget);
    expect(find.text('Ahora no'), findsWidgets);

    // Sigue a las 23 h; pasadas 24 h desde que se ofreció, se olvida.
    reloj.adelantar(const Duration(hours: 23));
    await irYVolver(tester);
    expect(find.text('¿Qué tal Lentejas estofadas?'), findsOneWidget);
    reloj.adelantar(const Duration(hours: 1));
    await irYVolver(tester);
    expect(find.text('¿Qué tal Lentejas estofadas?'), findsNothing);
  });

  testWidgets('38-39. un resto vence, va a Avisos y luego se da por tirado', (
    tester,
  ) async {
    final (db, reloj) = await abrirConReloj(tester, (db, recetas) async {
      await RepositorioRestosSql(db)
          .guardar(resto(recetas['Lentejas estofadas']!, LugarResto.nevera));
    });
    expect(find.text('En la nevera: Lentejas estofadas'), findsOneWidget);

    // Último día del plazo (3 días): aún se ofrece.
    reloj.adelantar(const Duration(days: 3));
    await irYVolver(tester);
    expect(find.text('En la nevera: Lentejas estofadas'), findsOneWidget);

    // Día 4: fuera de Hoy, la campana marca 1 y Avisos pregunta.
    reloj.adelantar(const Duration(days: 1));
    await irYVolver(tester);
    expect(find.text('En la nevera: Lentejas estofadas'), findsNothing);
    expect(
      find.descendant(of: find.byType(Badge), matching: find.text('1')),
      findsOneWidget,
    );
    await tocar(tester, find.byTooltip('Avisos'));
    expect(find.text('Restos que pasaron de plazo'), findsOneWidget);
    expect(find.text('Nos las comimos'), findsOneWidget);
    expect(find.text('Las tiramos'), findsOneWidget);

    // Día 5 (plazo + 2) con Avisos abierto: se da por tirado sin suponer
    // que se comió.
    reloj.adelantar(const Duration(days: 1));
    await irYVolver(tester);
    expect(find.text('Restos que pasaron de plazo'), findsNothing);
    expect(find.text('Dados por tirados'), findsOneWidget);
    var guardado = (await tester.runAsync(
      () => RepositorioRestosSql(db).todos(),
    ))!.single;
    expect(guardado.estado, EstadoResto.tiradoSinConfirmar);

    await tocar(tester, find.text('Nos las comimos'));
    guardado = (await tester.runAsync(() => RepositorioRestosSql(db).todos()))!
        .single;
    expect(guardado.estado, EstadoResto.comido);
    expect(
      find.text('Anotado. ¡Gracias! Así sabemos cuánto aprovecháis.'),
      findsOneWidget,
    );
  });

  testWidgets('40. lo congelado sale en Ideas de hoy cuando le quedan 7 días', (
    tester,
  ) async {
    final (_, reloj) = await abrirConReloj(tester, (db, recetas) async {
      await RepositorioRestosSql(
        db,
      ).guardar(resto(recetas['Lentejas estofadas']!, LugarResto.congelador));
    });
    expect(find.text('En el congelador: Lentejas estofadas'), findsNothing);
    await tocar(tester, find.byTooltip('Avisos'));
    expect(find.text('Congelador'), findsOneWidget);
    expect(find.text('Lentejas estofadas'), findsOneWidget);
    await tocar(tester, find.byType(BackButton));

    reloj.adelantar(const Duration(days: 82));
    await irYVolver(tester);
    expect(find.text('En el congelador: Lentejas estofadas'), findsNothing);

    reloj.adelantar(const Duration(days: 1));
    await irYVolver(tester);
    expect(find.text('En el congelador: Lentejas estofadas'), findsOneWidget);
  });

  testWidgets('pasada la medianoche con la app abierta, «hoy» cambia', (
    tester,
  ) async {
    final (_, reloj) = await abrirConReloj(tester, (db, recetas) async {
      final ids = {
        for (final c in await RepositorioComensalesSql(db).todos()) c.id,
      };
      await RepositorioComidasSql(db).guardar(
        Comida(
          dia: hoy,
          momento: Momento.comida,
          recetaId: recetas['Lentejas estofadas']!.id,
          comensales: ids,
        ),
      );
    });
    await irA(tester, 'Historial');
    expect(find.textContaining('Hoy, '), findsOneWidget);

    reloj.adelantar(const Duration(hours: 12));
    await irYVolver(tester);
    expect(find.textContaining('Ayer, '), findsOneWidget);
  });

  testWidgets('lo cocinado de más se pregunta en la tarjeta única', (
    tester,
  ) async {
    late int id;
    final (db, reloj) = await abrirConReloj(tester, (db, recetas) async {
      id = recetas['Lentejas estofadas']!.id;
    });
    unawaited(
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .push('/receta/$id'),
    );
    await asentar(tester);
    await tocar(tester, find.byTooltip('Más raciones'));
    await tocar(tester, find.byTooltip('Más raciones'));
    expect(find.textContaining('Harás 2 raciones de más'), findsOneWidget);
    await tocar(tester, find.textContaining('Apuntar como comida de hoy'));
    await tocar(tester, find.byType(BackButton));
    await asentar(tester);

    // Hasta que pasa una hora no se pregunta nada.
    expect(find.textContaining('¿Sobró?'), findsNothing);
    reloj.adelantar(const Duration(minutes: 61));
    await irYVolver(tester);
    expect(
      find.text('Hiciste 2 raciones de más de Lentejas estofadas. ¿Sobró?'),
      findsOneWidget,
    );
    await tocar(tester, find.text('Sí, lo guardé'));
    // Lo previsto ya va marcado: 1 o 2 raciones, hecho a propósito.
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, '1 o 2 raciones'),
    );
    expect(chip.selected, isTrue);
    await tocar(tester, find.text('Guardar'));
    final restos = (await tester.runAsync(
      () => RepositorioRestosSql(db).todos(),
    ))!;
    expect(restos.single.buscado, isTrue);
    expect(restos.single.raciones, 1.5);
    await tester.tapAt(const Offset(10, 10));
    await asentar(tester);
    expect(find.textContaining('¿Sobró?'), findsNothing);
    expect(find.text('En la nevera: Lentejas estofadas'), findsOneWidget);
  });

  testWidgets('sin respuesta en 24 h, lo previsto desaparece sin dato', (
    tester,
  ) async {
    final (db, reloj) = await abrirConReloj(tester, (db, recetas) async {
      final id = recetas['Lentejas estofadas']!.id;
      final desde = inicio.add(const Duration(hours: 1)).toIso8601String();
      await RepositorioAjustesSql(db)
          .escribir('que_tal', '{"r":$id,"d":"$desde","p":1}');
    });
    reloj.adelantar(const Duration(hours: 2));
    await irYVolver(tester);
    expect(
      find.text('Hiciste 1 ración de más de Lentejas estofadas. ¿Sobró?'),
      findsOneWidget,
    );
    reloj.adelantar(const Duration(hours: 24));
    await irYVolver(tester);
    expect(find.textContaining('¿Sobró?'), findsNothing);
    final restos = (await tester.runAsync(
      () => RepositorioRestosSql(db).todos(),
    ))!;
    expect(restos, isEmpty);
  });
}
