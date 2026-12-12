import 'dart:async';

import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import 'ayudantes.dart';

void main() {
  final hoy = DateTime(2026, 12, 11, 13);

  Future<void> irA(WidgetTester tester, String ruta, {Object? extra}) async {
    unawaited(
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .push(ruta, extra: extra),
    );
    await asentar(tester);
  }

  testWidgets('el ticket se revisa, cuenta el gasto y aprende', (tester) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Despensa'));
    await irA(
      tester,
      '/despensa/ticket',
      extra:
          'LECHE ENT 1L 0,95\nPECHUGA POLLO 4,50\nDETERGENTE 3,20\nTOTAL 8,65',
    );
    expect(find.text('LECHE ENT 1L'), findsOneWidget);
    expect(find.text('TOTAL'), findsNothing);
    // El total no se pierde: queda en los datos del ticket, sin contar,
    // y sirve para comprobar la suma.
    await buscar(tester, find.text('Datos del ticket que no son compras (1)'));
    await tocar(tester, find.text('Datos del ticket que no son compras (1)'));
    expect(find.text('TOTAL 8,65'), findsOneWidget);
    expect(
      find.textContaining('La suma cuadra con el total del ticket'),
      findsOne,
    );
    expect(find.text('Droguería (no cuenta)'), findsOneWidget);
    expect(find.text('Gasto de comida: 5,45\u00a0€'), findsOneWidget);

    // La pechuga se pasa a congelados y la casa lo recuerda.
    await tocar(tester, find.text('Carne y charcutería'));
    await tocar(tester, find.text('Congelados').last);
    await tocar(tester, find.text('Guardar compra'));
    await esperarA(tester, find.text('Compra guardada: 5,45\u00a0€.'));

    final (gastos, aprendido, despensa) = (await tester.runAsync(
      () async => (
        await RepositorioComprasSql(db).gastos(),
        await RepositorioComprasSql(db).aprendido(),
        await RepositorioDespensaSql(db).todo(),
      ),
    ))!;
    expect(gastos.map((g) => g.importe), [0.95, 4.5]);
    expect(gastos.last.categoria, CategoriaGasto.congelados);
    expect(
      aprendido[claveTicket('PECHUGA POLLO')]?.categoria,
      CategoriaGasto.congelados,
    );
    expect(despensa, isNotEmpty);

    await tocar(tester, find.text('Gasto'));
    expect(find.text('Diciembre 2026'), findsOneWidget);
    expect(find.text('5,45\u00a0€'), findsOneWidget);
    expect(find.text('Congelados'), findsOneWidget);
    await tocar(tester, find.byTooltip('Mes anterior'));
    expect(find.text('Noviembre 2026'), findsOneWidget);
    expect(find.textContaining('Aún no hay tickets'), findsOneWidget);
  });

  testWidgets('un ticket inglés se registra en español y sin libras', (
    tester,
  ) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Despensa'));
    await irA(
      tester,
      '/despensa/ticket',
      extra:
          'TESCO\nWHOLE MILK 2L 1.45\nCHICKEN BREAST 4.50\n'
          'TOTAL £5.95\nVISA £5.95',
    );
    expect(find.text('leche entera 2L'), findsOneWidget);
    expect(find.text('En el ticket: WHOLE MILK 2L'), findsOneWidget);
    expect(find.textContaining('Ticket en inglés'), findsOneWidget);
    expect(find.textContaining('Importes en GBP'), findsOneWidget);
    await buscar(tester, find.text('Guardar compra'));
    await tocar(tester, find.text('Guardar compra'));
    final (gastos, despensa) = (await tester.runAsync(
      () async => (
        await RepositorioComprasSql(db).gastos(),
        await RepositorioDespensaSql(db).todo(),
      ),
    ))!;
    // En libras no se suma al gasto, pero la compra sí entra en casa.
    expect(gastos, isEmpty);
    expect(despensa, isNotEmpty);
  });

  testWidgets('lo que se estropea cuenta como merma a su último precio', (
    tester,
  ) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Despensa'));
    await irA(tester, '/despensa/ticket', extra: 'LECHE ENT 1L 0,95');
    await tocar(tester, find.text('Guardar compra'));
    await tocar(tester, find.text('leche'));
    await tocar(tester, find.text('Se estropeó'));
    await esperarA(tester, find.textContaining('apuntado como estropeado'));
    expect(
      find.text('leche: apuntado como estropeado (0,95\u00a0€).'),
      findsOneWidget,
    );
    final gastos = (await tester.runAsync(
      () => RepositorioComprasSql(db).gastos(),
    ))!;
    expect(gastos.last.tipo, TipoGasto.merma);
  });

  testWidgets('la lista se ordena por secciones y la compra entra en casa', (
    tester,
  ) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Despensa'));
    await tocar(tester, find.text('Lista de la compra'));
    expect(find.text('La lista está vacía.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'servilletas, leche');
    await tocar(tester, find.byTooltip('Añadir'));
    expect(find.text('Lácteos y huevos'), findsOneWidget);
    expect(find.text('Menaje de cocina'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('leche')).dy,
      lessThan(tester.getTopLeft(find.text('servilletas')).dy),
    );

    await tocar(tester, find.text('leche'));
    await tocar(tester, find.text('Terminar compra'));
    await esperarA(tester, find.text('1 artículo apuntado en la despensa.'));
    final (lista, despensa) = (await tester.runAsync(
      () async => (
        await RepositorioComprasSql(db).lista(),
        await RepositorioDespensaSql(db).todo(),
      ),
    ))!;
    expect(lista.single.texto, 'servilletas');
    expect(despensa.single.estado, EstadoDespensa.tengo);

    await tocar(tester, find.text('Añadir lo que se acabó'));
    expect(find.text('No había nada nuevo que añadir.'), findsOneWidget);
  });

  testWidgets('lista: deslizar, separar sin comas y elegir varios', (
    tester,
  ) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Despensa'));
    await tocar(tester, find.text('Lista de la compra'));
    await tester.enterText(
      find.byType(TextField),
      'carne servilletas leche tomate',
    );
    await tocar(tester, find.byTooltip('Añadir'));
    final articulos = (await tester.runAsync(
      () => RepositorioComprasSql(db).lista(),
    ))!;
    expect(articulos.map((a) => a.texto).toSet(), {
      'carne',
      'servilletas',
      'leche',
      'tomate',
    });

    // Lo que no se reconoce va aparte, a «Sin sección», y se aprende.
    await tester.enterText(find.byType(TextField), 'arroz turbo tres mil');
    await tocar(tester, find.byTooltip('Añadir'));
    await buscar(tester, find.text('turbo tres mil'));
    expect(find.text('Sin sección'), findsOneWidget);
    await tocar(tester, find.byTooltip('Elegir sección'));
    await tocar(tester, find.text('Menaje de cocina').last);
    await esperarA(tester, find.text('Menaje de cocina'));
    expect(find.text('Sin sección'), findsNothing);
    final aprendido = (await tester.runAsync(
      () => RepositorioAjustesSql(db).leer('secciones_lista'),
    ))!;
    expect(aprendido, contains('menaje'));
    for (final t in ['turbo tres mil', 'arroz']) {
      await buscar(tester, find.text(t));
      await tester.drag(find.text(t), const Offset(-500, 0));
      await esperarA(tester, find.text('Artículo borrado de la lista.'));
      await tester.pump(const Duration(seconds: 6));
      await asentar(tester);
    }

    // Derecha: a la despensa.
    await tester.drag(find.text('carne'), const Offset(500, 0));
    await esperarA(tester, find.text('1 artículo apuntado en la despensa.'));
    expect(find.text('carne'), findsNothing);
    await tester.pump(const Duration(seconds: 6));
    await asentar(tester);

    // Izquierda: descartar, con «Deshacer».
    await buscar(tester, find.text('servilletas'));
    await tester.drag(find.text('servilletas'), const Offset(-500, 0));
    await esperarA(tester, find.text('Artículo borrado de la lista.'));
    expect(find.text('servilletas'), findsNothing);
    await tocar(tester, find.text('Deshacer'));
    await esperarA(tester, find.text('servilletas'));
    await tester.pump(const Duration(seconds: 6));
    await asentar(tester);

    // Marcar varios: borrar con confirmación en plural.
    await buscar(tester, find.text('servilletas'));
    await tocar(tester, find.text('servilletas'));
    await buscar(tester, find.text('leche'));
    await tocar(tester, find.text('leche'));
    expect(find.text('2 elegidos'), findsOneWidget);
    expect(find.text('Borrar seleccionados'), findsOneWidget);
    await tocar(tester, find.text('Borrar seleccionados'));
    expect(find.text('¿Borrar estos 2 artículos de la lista?'), findsOneWidget);
    await tocar(tester, find.text('Borrar'));
    await esperarA(tester, find.text('2 artículos borrados de la lista.'));
    // El aviso con «Deshacer» se cierra solo (antes se quedaba fijo).
    await tester.pump(const Duration(seconds: 6));
    await asentar(tester);
    expect(find.text('2 artículos borrados de la lista.'), findsNothing);

    // Uno solo: sin confirmación.
    await buscar(tester, find.text('tomate'));
    await tocar(tester, find.text('tomate'));
    expect(find.text('Borrar seleccionado'), findsOneWidget);
    await tocar(tester, find.text('Terminar compra'));
    await esperarA(tester, find.text('1 artículo apuntado en la despensa.'));
    for (var i = 0; i < 50 && find.text('tomate').evaluate().isNotEmpty; i++) {
      await asentar(tester);
    }
    final (lista, despensa) = (await tester.runAsync(
      () async => (
        await RepositorioComprasSql(db).lista(),
        await RepositorioDespensaSql(db).todo(),
      ),
    ))!;
    expect(lista, isEmpty);
    expect(despensa, isNotEmpty);
  });

  testWidgets('la receta añade lo que falta a la lista', (tester) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Recetario'));
    await tester.enterText(find.byType(TextField), 'lentejas estofadas');
    await asentar(tester);
    await tocar(tester, find.text('Lentejas estofadas'));
    await buscar(tester, find.text('Añadir lo que falta a la lista'));
    await tocar(tester, find.text('Añadir lo que falta a la lista'));
    await esperarA(tester, find.textContaining('a la lista.'));
    final lista = (await tester.runAsync(
      () => RepositorioComprasSql(db).lista(),
    ))!;
    expect(lista, isNotEmpty);
    expect(lista.every((a) => a.origen == OrigenLista.receta), isTrue);
  });

  testWidgets('la receta marca lo que no está registrado en la despensa', (
    tester,
  ) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await tester.runAsync(() async {
      final recetas = RepositorioRecetasSql(db);
      final lentejas = (await recetas.todas()).firstWhere(
        (r) => r.titulo == 'Lentejas estofadas',
      );
      final base = lentejas.ingredientes.firstWhere((l) => l.baseId != null);
      await RepositorioDespensaSql(db).fijar([
        ArticuloDespensa(
          baseId: base.baseId!,
          estado: EstadoDespensa.tengo,
          fecha: Dia.de(hoy),
        ),
      ]);
    });
    await tester.pumpWidget(const SizedBox());
    await abrir(tester, hoy, base: db);
    await tocar(tester, find.text('Recetario'));
    await tester.enterText(find.byType(TextField), 'lentejas estofadas');
    await asentar(tester);
    await tocar(tester, find.text('Lentejas estofadas'));
    await buscar(tester, find.text('no registrado en despensa').first);
    expect(find.text('no registrado en despensa'), findsWidgets);
    await buscar(tester, find.text('Añadir lo que falta a la lista'));
    expect(
      tester.getTopLeft(find.text('Añadir lo que falta a la lista')).dy,
      lessThan(tester.getTopLeft(find.textContaining('Revisa la etiqueta')).dy),
    );
  });

  testWidgets('modo sencillo: letra grande y Hoy con menos opciones', (
    tester,
  ) async {
    final db = await abrir(tester, hoy, comensales: familia);
    expect(find.text('¿Cuánto tiempo tienes?'), findsOneWidget);
    await tocar(tester, find.byTooltip('Ajustes'));
    await buscar(tester, find.text('Modo sencillo'));
    await tocar(tester, find.text('Modo sencillo'));
    expect(
      await tester.runAsync(
        () => RepositorioAjustesSql(db).leer('modo_sencillo'),
      ),
      '1',
    );
    final escala = MediaQuery.of(tester.element(find.text('Modo sencillo')))
        .textScaler
        .scale(1);
    expect(escala, greaterThanOrEqualTo(1.3));
    Navigator.of(tester.element(find.text('Modo sencillo'))).pop();
    await asentar(tester);
    expect(find.text('¿Cuánto tiempo tienes?'), findsNothing);
  });

  testWidgets('invita a la despensa tras 3 comidas y «Ahora no» calla', (
    tester,
  ) async {
    final base = BaseDatos(NativeDatabase.memory());
    final db = await abrir(tester, hoy, base: base, comensales: familia);
    expect(find.text('¿Te ayudo con la despensa?'), findsNothing);
    await tester.runAsync(() async {
      final receta = (await RepositorioRecetasSql(db).todas()).first;
      final ids = {
        for (final c in await RepositorioComensalesSql(db).todos()) c.id,
      };
      for (var i = 1; i <= 3; i++) {
        await RepositorioComidasSql(db).guardar(
          Comida(
            dia: Dia.de(hoy).sumar(-i),
            momento: Momento.comida,
            recetaId: receta.id,
            comensales: ids,
          ),
        );
      }
    });
    await tester.pumpWidget(const SizedBox());
    await abrir(tester, hoy, base: db);
    expect(find.text('¿Te ayudo con la despensa?'), findsOneWidget);
    await tocar(tester, find.text('Ahora no'));
    expect(find.text('¿Te ayudo con la despensa?'), findsNothing);
    expect(
      await tester.runAsync(
        () => RepositorioAjustesSql(db).leer('invitacion_despensa'),
      ),
      '2027-01-01',
    );
  });
}
