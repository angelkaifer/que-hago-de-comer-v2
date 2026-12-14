import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/cocina/fin_cocina.dart';
import 'package:que_hago_de_comer/cocina/voz.dart';

import 'ayudantes.dart';

class _VozFalsa implements Voz {
  final leidos = <String>[];
  var pausas = 0;
  var reanudaciones = 0;

  @override
  Future<void> leer(String texto) async => leidos.add(texto);

  @override
  Future<void> pausar() async => pausas++;

  @override
  Future<void> reanudar() async => reanudaciones++;

  @override
  Future<void> callar() async {}
}

void main() {
  final hoy = DateTime(2026, 12, 11, 13);

  Future<void> abrirLentejas(WidgetTester tester) async {
    await tocar(tester, find.text('Recetario'));
    await tester.enterText(find.byType(TextField), 'lentejas estofadas');
    await asentar(tester);
    await tocar(tester, find.text('Lentejas estofadas'));
  }

  testWidgets('la ficha muestra lo esencial y los pasos con temporizador', (
    tester,
  ) async {
    await abrir(tester, hoy, comensales: familia);
    await abrirLentejas(tester);

    expect(find.text('55\u00a0min'), findsOneWidget);
    expect(find.text('Contiene apio'), findsOneWidget);
    await buscar(tester, find.text('2 comensales'));
    expect(find.text('¿Para quién?'), findsOneWidget);
    expect(find.text('2 comensales'), findsOneWidget);

    await buscar(tester, find.text('lentejas pardinas'));
    await tocar(tester, find.text('lentejas pardinas'));
    final tachado = tester.widget<Text>(find.text('lentejas pardinas'));
    expect(tachado.style?.decoration, TextDecoration.lineThrough);

    await verPasos(tester);
    await buscar(tester, find.text('30\u00a0min'));
    expect(find.text('30\u00a0min'), findsOneWidget);
    expect(find.text('200 g de lentejas'), findsOneWidget);
  });

  testWidgets('modo cocina: pasos, voz, temporizador, sobras y apunte', (
    tester,
  ) async {
    final voz = _VozFalsa();
    final db = await abrir(
      tester,
      hoy,
      comensales: familia,
      extra: [vozProvider.overrideWithValue(voz)],
    );
    await abrirLentejas(tester);
    await tocar(tester, find.text('Empezar a cocinar'));

    // Antes de empezar: el plan, la hora y la seguridad.
    expect(find.text('Antes de empezar'), findsOneWidget);
    await tocar(tester, find.text('Empezar'));

    // Lucía es alérgica al gluten: primero, el aviso previo, que no
    // es un paso de la receta ni lleva ingredientes.
    expect(find.textContaining('AVISO PREVIO'), findsOneWidget);
    expect(find.textContaining('Hay alergia a gluten'), findsOneWidget);
    await tocar(tester, find.text('Hecho, siguiente paso'));
    // Después, la preparación fusionada como paso 1.
    final total = RegExp(r'PASO 1 DE (\d+)');
    final cabecera = find.textContaining(total);
    expect(cabecera, findsOneWidget);
    final pasos = int.parse(
      total.firstMatch((tester.widget<Text>(cabecera)).data!)!.group(1)!,
    );
    await tocar(tester, find.text('Hecho, siguiente paso'));
    await tocar(tester, find.byTooltip('Leer el paso en voz alta'));
    expect(voz.leidos.single, startsWith('Paso 2 de $pasos.'));

    // Hasta el primer paso con temporizador.
    while (find.text('Iniciar').evaluate().isEmpty) {
      await tocar(tester, find.text('Hecho, siguiente paso'));
    }
    await tocar(tester, find.text('Iniciar'));
    // Se nota que empieza: el reloj en grande hasta que se toca.
    expect(find.text('Toca la pantalla para seguir'), findsOneWidget);
    expect(find.textContaining('Listo a las'), findsOneWidget);
    await tester.tapAt(const Offset(200, 300));
    await asentar(tester);
    expect(find.text('Toca la pantalla para seguir'), findsNothing);
    expect(find.text('Pausar'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();

    // Al acabar, otra vez en grande.
    await tester.pump(const Duration(hours: 2));
    await tester.pump();
    expect(find.textContaining('¡Tiempo!'), findsWidgets);
    await tester.tapAt(const Offset(200, 300));
    await asentar(tester);

    while (find.text('Terminar').evaluate().isEmpty) {
      await tocar(tester, find.text('Hecho, siguiente paso'));
    }
    // El consejo de guardar sobras ya no está en el último paso.
    expect(find.textContaining('Si sobra'), findsNothing);
    await tocar(tester, find.text('Terminar'));

    // Primero «Recuerda», solo informativo.
    expect(find.text('Recuerda'), findsOneWidget);
    expect(find.text('¿Ha sobrado de la olla?'), findsNothing);
    await tocar(tester, find.text('Entendido'));

    expect(find.text('¡Listo! Buen provecho'), findsOneWidget);
    expect(find.text('Le gusta'), findsNothing);
    await tocar(tester, find.widgetWithText(ChoiceChip, 'Ha sobrado'));
    expect(
      find.text('¡Gracias! Nos ayuda a acertar la próxima vez.'),
      findsOne,
    );
    await tocar(tester, find.widgetWithText(ChoiceChip, 'Fácil'));
    await tocar(tester, find.textContaining('Apuntar como comida de hoy'));
    await esperarA(tester, find.text('Apuntada como comida de hoy'));

    final (
      sobras,
      comida,
      queTal,
      dificultad,
    ) = (await tester.runAsync(() async {
      final recetas = await RepositorioRecetasSql(db).todas();
      final id = recetas.firstWhere((r) => r.titulo == 'Lentejas estofadas').id;
      return (
        await RepositorioRestosSql(db).sobrasDe(id),
        await RepositorioComidasSql(db).en(Dia.de(hoy), Momento.comida),
        await RepositorioAjustesSql(db).leer('que_tal'),
        await RepositorioAjustesSql(db).leer('dificultad_recetas'),
      );
    }))!;
    expect(sobras, [true]);
    expect(comida, isNotNull);
    expect(queTal, contains('2026-12-11T14:00'));
    expect(dificultad, contains('[1]'));
  });

  test('«Recuerda» vuelve cada vez más espaciado si no se oculta', () async {
    final db = BaseDatos(NativeDatabase.memory());
    addTearDown(db.close);
    final ajustes = RepositorioAjustesSql(db);
    final veces = [
      for (var v = 1; v <= 9; v++)
        if (await tocaRecuerdaGuardar(ajustes)) v,
    ];
    expect(veces, [1, 2, 4, 8]);
    await ajustes.escribir(claveRecuerdaOculto, '1');
    for (var v = 10; v <= 40; v++) {
      expect(await tocaRecuerdaGuardar(ajustes), isFalse);
    }
  });

  testWidgets('«No volver a mostrar» oculta «Recuerda» la próxima vez', (
    tester,
  ) async {
    final db = await abrir(tester, hoy, comensales: familia);
    Future<void> cocinarHastaElFinal() async {
      await abrirLentejas(tester);
      await tocar(tester, find.text('Empezar a cocinar'));
      await tocar(tester, find.text('Empezar'));
      while (find.text('Terminar').evaluate().isEmpty) {
        await tocar(tester, find.text('Hecho, siguiente paso'));
      }
      await tocar(tester, find.text('Terminar'));
    }

    await cocinarHastaElFinal();
    await tocar(tester, find.text('No volver a mostrarlo nunca'));
    await tocar(tester, find.text('Entendido'));
    expect(find.text('¡Listo! Buen provecho'), findsOneWidget);

    // «Otro…»: lo escrito se guarda en la nota de la casa.
    await tocar(tester, find.text('Otro…'));
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Menos ajo',
    );
    await tocar(tester, find.text('Guardar'));
    await esperarA(tester, find.text('Anotado en la nota: «Menos ajo»'));
    await buscar(tester, find.text('Anotado en la nota: «Menos ajo»'));
    expect(find.text('Anotado en la nota: «Menos ajo»'), findsOneWidget);
    final receta = await tester.runAsync(
      () async => (await RepositorioRecetasSql(
        db,
      ).todas()).firstWhere((r) => r.titulo == 'Lentejas estofadas'),
    );
    expect(ultimaAnotacion(receta!.nota), 'Menos ajo');
    expect(
      await tester.runAsync(
        () => RepositorioAjustesSql(db).leer('recuerda_guardar_oculto'),
      ),
      '1',
    );
    // Al terminar se vuelve al inicio; tras cocinar, «Dame tres
    // ideas» desaparece y queda la tarjeta de lo comido.
    await tocar(tester, find.text('Volver al inicio'));
    expect(find.text('Dame tres ideas'), findsNothing);
    await buscar(tester, find.textContaining('Habéis comido'));
    expect(find.textContaining('Habéis comido'), findsWidgets);
  });

  testWidgets('sin nadie marcado en «¿Para quién?» no deja apuntar', (
    tester,
  ) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await abrirLentejas(tester);
    await tocar(tester, find.text('Carmen'));
    await tocar(tester, find.text('Lucía'));
    expect(find.text('Nadie marcado'), findsOneWidget);

    await tocar(tester, find.textContaining('Apuntar como comida de hoy'));
    expect(find.text('Para empezar, elige para quién es.'), findsWidgets);
    await tocar(tester, find.text('Empezar a cocinar'));
    expect(find.text('Para empezar, elige para quién es.'), findsWidgets);
    expect(find.text('Antes de empezar'), findsNothing);

    await tocar(tester, find.text('Carmen'));
    await tocar(tester, find.textContaining('Apuntar como comida de hoy'));
    await esperarA(tester, find.text('Deshacer'));
    final comida = await tester.runAsync(
      () => RepositorioComidasSql(db).en(Dia.de(hoy), Momento.comida),
    );
    expect(comida!.comensales, hasLength(1));
  });

  testWidgets('sin comensales registrados lo dice y ofrece añadir', (
    tester,
  ) async {
    await abrir(tester, hoy);
    await abrirLentejas(tester);
    await tocar(tester, find.textContaining('Apuntar como comida de hoy'));
    expect(
      find.textContaining('No hay comensales registrados por el momento'),
      findsOneWidget,
    );
    expect(find.text('Añadir comensal'), findsOneWidget);
  });

  testWidgets('se apunta desde la ficha y se deshace', (tester) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await abrirLentejas(tester);

    await tocar(tester, find.textContaining('Apuntar como comida de hoy'));
    await esperarA(tester, find.text('Deshacer'));
    expect(find.text('Apuntada como comida de hoy'), findsOneWidget);

    await tocar(tester, find.text('Deshacer'));
    await esperarA(tester, find.textContaining('Apuntar como comida de hoy'));
    expect(
      await tester.runAsync(
        () => RepositorioComidasSql(db).en(Dia.de(hoy), Momento.comida),
      ),
      isNull,
    );
  });

  testWidgets('dos platos a la vez: pasos mezclados con su plato y voz', (
    tester,
  ) async {
    final voz = _VozFalsa();
    await abrir(
      tester,
      hoy,
      comensales: familia,
      extra: [vozProvider.overrideWithValue(voz)],
    );
    await abrirLentejas(tester);
    await tocar(tester, find.text('Cocinar dos platos a la vez'));
    await tester.enterText(find.byType(TextField).last, 'pollo al horno');
    await asentar(tester);
    await tocar(tester, find.text('Pollo al horno con patatas'));

    expect(find.text('Antes de empezar'), findsOneWidget);
    expect(
      find.text('Lentejas estofadas y Pollo al horno con patatas a la vez'),
      findsOneWidget,
    );
    expect(find.textContaining('el horno'), findsWidgets);
    await tocar(tester, find.text('Servir el segundo 15 min después'));
    await tocar(tester, find.text('Empezar'));

    // Tras el aviso de alergias, cada paso dice de qué plato es.
    await tocar(tester, find.text('Hecho, siguiente paso'));
    final platos = <String>{};
    for (var i = 0; i < 30 && find.text('Terminar').evaluate().isEmpty; i++) {
      if (find.text('Ahora toca: Lentejas estofadas').evaluate().isNotEmpty) {
        platos.add('lentejas');
      }
      if (find
          .text('Ahora toca: Pollo al horno con patatas')
          .evaluate()
          .isNotEmpty) {
        platos.add('pollo');
      }
      await tocar(tester, find.text('Hecho, siguiente paso'));
    }
    expect(platos, {'lentejas', 'pollo'});
    await tocar(tester, find.byTooltip('Leer el paso en voz alta'));
    expect(
      voz.leidos.last,
      anyOf(contains('Lentejas estofadas: '), contains('Pollo al horno')),
    );
  });
}
