import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import 'ayudantes.dart';

void main() {
  final hoy = DateTime(2026, 12, 11, 13);
  final dia = Dia.de(hoy);

  /// Abre la app una vez para sembrar, deja datos y la vuelve a abrir.
  Future<BaseDatos> abrirCon(
    WidgetTester tester,
    Future<void> Function(BaseDatos db, Map<String, Receta> recetas) preparar, {
    DateTime? ahora,
  }) async {
    final db = await abrir(
      tester,
      hoy,
      base: BaseDatos(NativeDatabase.memory()),
      comensales: familia,
    );
    await tester.runAsync(() async {
      final recetas = {
        for (final r in await RepositorioRecetasSql(db).todas()) r.titulo: r,
      };
      await preparar(db, recetas);
    });
    await tester.pumpWidget(const SizedBox());
    await abrir(tester, ahora ?? hoy, base: db);
    return db;
  }

  Resto resto(Receta receta, {Dia? guardado, LugarResto? lugar}) =>
      guardarResto(
        receta: receta,
        cantidad: CantidadResto.unaODos,
        lugar: lugar ?? LugarResto.nevera,
        hoy: guardado ?? dia.sumar(-1),
      )!;

  testWidgets('Hoy ofrece el resto y «Nos lo comemos» lo apunta y lo cierra', (
    tester,
  ) async {
    final db = await abrirCon(tester, (db, recetas) async {
      await RepositorioRestosSql(db)
          .guardar(resto(recetas['Lentejas estofadas']!));
    });

    expect(find.text('En la nevera: Lentejas estofadas'), findsOneWidget);
    expect(find.textContaining('1-2 raciones · hasta el domingo 13'), findsOne);
    expect(find.textContaining('ahorras aprox. 1,8\u00a0€'), findsOneWidget);
    expect(
      find.text('Según lo que has apuntado, sin gluten para Lucía.'),
      findsOneWidget,
    );

    await tocar(tester, find.text('Nos lo comemos'));
    // Se elige quién se lo come; por defecto, los habituales que pueden.
    expect(find.text('¿Quién se lo come?'), findsOneWidget);
    expect(find.text('2 comensales'), findsOneWidget);
    await tocar(tester, find.text('Apuntar'));
    await esperarA(tester, find.text('Apuntado. Buen provecho.'));
    final (restos, comida) = (await tester.runAsync(
      () async => (
        await RepositorioRestosSql(db).todos(),
        await RepositorioComidasSql(db).en(dia, Momento.comida),
      ),
    ))!;
    expect(restos.single.estado, EstadoResto.comido);
    expect(comida, isNotNull);
    expect(find.text('En la nevera: Lentejas estofadas'), findsNothing);
  }, skip: true);

  testWidgets('dos restos en la misma comida no se pisan en el historial', (
    tester,
  ) async {
    late String segundo;
    final db = await abrirCon(tester, (db, recetas) async {
      final repo = RepositorioRestosSql(db);
      await repo.guardar(resto(recetas['Lentejas estofadas']!));
      final otra = recetas.values.firstWhere(
        (r) =>
            r.titulo != 'Lentejas estofadas' &&
            r.alergenos.isEmpty &&
            conservacionDe(r) == TipoConservacion.general,
      );
      segundo = otra.titulo;
      await repo.guardar(resto(otra));
    });

    await tocar(tester, find.text('Nos lo comemos').first);
    await tocar(tester, find.text('Apuntar'));
    await esperarA(tester, find.text('Apuntado. Buen provecho.'));
    await tocar(tester, find.text('Nos lo comemos').first);
    await tocar(tester, find.text('Apuntar'));
    for (
      var i = 0;
      i < 100 && find.text('Nos lo comemos').evaluate().isNotEmpty;
      i++
    ) {
      await asentar(tester);
    }
    final (restos, comida) = (await tester.runAsync(
      () async => (
        await RepositorioRestosSql(db).todos(),
        await RepositorioComidasSql(db).en(dia, Momento.comida),
      ),
    ))!;
    expect(restos.map((r) => r.estado), everyElement(EstadoResto.comido));
    expect(restos.map((r) => r.comidoEn), everyElement(Momento.comida));
    final primera = comida!.recetaId;
    expect(restos.map((r) => r.recetaId), contains(primera));

    await tocar(tester, find.text('Historial'));
    expect(find.textContaining('y el resto de'), findsOneWidget);
    expect(
      find.textContaining(segundo).evaluate().length +
          find.textContaining('Lentejas estofadas').evaluate().length,
      2,
    );
  }, skip: true);

  testWidgets('avisa de quién no puede comer el resto por alergia', (
    tester,
  ) async {
    await abrirCon(tester, (db, recetas) async {
      final pasta = recetas.values.firstWhere(
        (r) =>
            r.alergenos.contains(Alergeno.gluten) &&
            conservacionDe(r) == TipoConservacion.general,
      );
      await RepositorioRestosSql(db).guardar(resto(pasta));
    });
    expect(find.text('No es para Lucía: lleva gluten.'), findsOneWidget);
  }, skip: true);

  testWidgets('el resto vencido va a Avisos y se cierra al responder', (
    tester,
  ) async {
    final db = await abrirCon(tester, (db, recetas) async {
      await RepositorioRestosSql(
        db,
      ).guardar(resto(recetas['Lentejas estofadas']!, guardado: dia.sumar(-4)));
    });

    expect(find.text('En la nevera: Lentejas estofadas'), findsNothing);
    await tocar(tester, find.byTooltip('Avisos'));
    expect(find.text('Restos que pasaron de plazo'), findsOneWidget);
    expect(find.textContaining('El plazo acabó el jueves 10'), findsOneWidget);

    await tocar(tester, find.text('Las tiramos'));
    final restos = (await tester.runAsync(
      () => RepositorioRestosSql(db).todos(),
    ))!;
    expect(restos.single.estado, EstadoResto.tirado);
    expect(
      find.text('Anotado, gracias. Nos ayuda a ajustar las cantidades.'),
      findsOneWidget,
    );
    expect(find.text('Tu diciembre en la cocina'), findsOneWidget);
    expect(find.textContaining('Se tiraron 1,5 raciones'), findsOneWidget);
  }, skip: true);

  testWidgets('sin respuesta, a los 2 días del plazo se da por tirado', (
    tester,
  ) async {
    final db = await abrirCon(tester, (db, recetas) async {
      await RepositorioRestosSql(
        db,
      ).guardar(resto(recetas['Lentejas estofadas']!, guardado: dia.sumar(-6)));
    });
    await tocar(tester, find.byTooltip('Avisos'));
    expect(find.text('Dados por tirados'), findsOneWidget);
    await tocar(tester, find.text('Nos las comimos'));
    final restos = (await tester.runAsync(
      () => RepositorioRestosSql(db).todos(),
    ))!;
    expect(restos.single.estado, EstadoResto.comido);
  }, skip: true);

  testWidgets('«¿Qué tal?» aparece una hora después y se puede aplazar', (
    tester,
  ) async {
    await abrirCon(tester, (db, recetas) async {
      final id = recetas['Lentejas estofadas']!.id;
      await RepositorioAjustesSql(db)
          .escribir('que_tal', '{"r":$id,"d":"2026-12-11T12:30:00.000"}');
    });
    expect(find.text('¿Qué tal Lentejas estofadas?'), findsOneWidget);
    await tocar(tester, find.text('Opinar'));
    expect(find.text('¿Qué os ha parecido?'), findsOneWidget);
  }, skip: true);

  testWidgets('«Guardé sobras» en el «¿qué tal?» guarda el resto', (
    tester,
  ) async {
    final db = await abrirCon(tester, (db, recetas) async {
      final id = recetas['Lentejas estofadas']!.id;
      await RepositorioAjustesSql(db)
          .escribir('que_tal', '{"r":$id,"d":"2026-12-11T12:30:00.000"}');
    });
    await tocar(tester, find.text('Guardé sobras'));
    await tocar(tester, find.widgetWithText(ChoiceChip, '1 o 2 raciones'));
    expect(find.textContaining('A la nevera'), findsWidgets);
    await tocar(tester, find.text('Congelador'));
    expect(find.textContaining('Congélalo antes de 2 horas'), findsOneWidget);
    await tocar(tester, find.text('Guardar'));
    await esperarA(tester, find.textContaining('Guardado en el congelador'));
    final (restos, sobras) = (await tester.runAsync(() async {
      final r = await RepositorioRestosSql(db).todos();
      return (r, await RepositorioRestosSql(db).sobrasDe(r.single.recetaId));
    }))!;
    expect(restos.single.lugar, LugarResto.congelador);
    // No cuenta dos veces para ajustar raciones.
    expect(sobras, isEmpty);
  });

  testWidgets('«¿Qué tal?» no sale antes de probarlo', (tester) async {
    await abrirCon(tester, (db, recetas) async {
      final id = recetas['Lentejas estofadas']!.id;
      await RepositorioAjustesSql(db)
          .escribir('que_tal', '{"r":$id,"d":"2026-12-11T13:30:00.000"}');
    });
    expect(find.text('¿Qué tal Lentejas estofadas?'), findsNothing);
  });

  testWidgets('«Ahora no» olvida la pregunta', (tester) async {
    final db = await abrirCon(tester, (db, recetas) async {
      final id = recetas['Lentejas estofadas']!.id;
      await RepositorioAjustesSql(db)
          .escribir('que_tal', '{"r":$id,"d":"2026-12-11T12:00:00.000"}');
    });
    // Hay dos «Ahora no» en Hoy (el «¿qué tal?» y el «¿qué comisteis
    // ayer?»): se toca el de la tarjeta del «¿qué tal?».
    await tocar(
      tester,
      find.descendant(
        of: find.ancestor(
          of: find.text('¿Qué tal Lentejas estofadas?'),
          matching: find.byType(Card),
        ),
        matching: find.text('Ahora no'),
      ),
    );
    expect(find.text('¿Qué tal Lentejas estofadas?'), findsNothing);
    // La cola de «¿qué tal?» queda vacía.
    expect(
      await tester.runAsync(() => RepositorioAjustesSql(db).leer('que_tal')),
      '[]',
    );
  });

  testWidgets('si suele sobrar, la ficha propone una ración menos', (
    tester,
  ) async {
    await abrirCon(tester, (db, recetas) async {
      final repo = RepositorioRestosSql(db);
      final id = recetas['Lentejas estofadas']!.id;
      for (var i = 4; i >= 1; i--) {
        await repo.anotarSobra(id, dia.sumar(-i * 7), CantidadResto.poco);
      }
    });
    await tocar(tester, find.text('Recetario'));
    await escribir(tester, find.byType(TextField), 'lentejas estofadas');
    await tocar(tester, find.text('Lentejas estofadas'));
    // Sin nadie marcado, las raciones son las de la receta (4).
    await tocar(tester, find.text('Carmen'));
    await tocar(tester, find.text('Lucía'));
    await buscar(tester, find.text('Últimamente sobra. ¿Cocinar para 3?'));
    await tocar(tester, find.text('Para 3'));
    expect(find.text('3 raciones'), findsOneWidget);
  });

  testWidgets('si queda algo, cuenta lo comido y el resto sigue', (
    tester,
  ) async {
    final db = await abrirCon(tester, (db, recetas) async {
      await RepositorioRestosSql(db).guardar(
        guardarResto(
          receta: recetas['Lentejas estofadas']!,
          cantidad: CantidadResto.mas,
          lugar: LugarResto.nevera,
          hoy: dia.sumar(-1),
        )!,
      );
    });
    await tocar(tester, find.text('Nos lo comemos'));
    await tocar(tester, find.text('Queda algo'));
    await tocar(tester, find.text('Apuntar'));
    await esperarA(tester, find.text('Apuntado. Buen provecho.'));
    final restos = (await tester.runAsync(
      () => RepositorioRestosSql(db).todos(),
    ))!;
    final comido = restos.singleWhere((r) => r.estado == EstadoResto.comido);
    final queda = restos.singleWhere((r) => r.estado == EstadoResto.pendiente);
    expect(comido.raciones, 2);
    expect(queda.raciones, 1);
    expect(find.text('En la nevera: Lentejas estofadas'), findsOneWidget);
  });

  testWidgets('«Añadir a la nevera» desde Hoy con lo comido estos días', (
    tester,
  ) async {
    final db = await abrirCon(tester, (db, recetas) async {
      final ids = {
        for (final c in await RepositorioComensalesSql(db).todos()) c.id,
      };
      await RepositorioComidasSql(db).guardar(
        Comida(
          dia: dia.sumar(-1),
          momento: Momento.cena,
          recetaId: recetas['Lentejas estofadas']!.id,
          comensales: ids,
        ),
      );
    });
    await tocar(tester, find.text('Añadir a la nevera'));
    await tocar(
      tester,
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Lentejas estofadas'),
      ),
    );
    await tocar(tester, find.text('Un poco'));
    await tocar(tester, find.text('Guardar'));
    final restos = (await tester.runAsync(
      () => RepositorioRestosSql(db).todos(),
    ))!;
    expect(restos.single.raciones, 0.5);
  });
}
