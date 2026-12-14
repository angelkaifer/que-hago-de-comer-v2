import 'dart:async';
import 'dart:io';

import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/ajustes/preferencia_tema.dart';
import 'package:que_hago_de_comer/cocina/voz.dart';

import 'ayudantes.dart';

/// Voz falsa que no termina hasta que la prueba lo dice: así se puede
/// pausar y reanudar de verdad.
class _VozPausable implements Voz {
  final leidos = <String>[];
  var pausas = 0;
  var reanudaciones = 0;
  Completer<void>? _leyendo;

  @override
  Future<void> leer(String texto) {
    leidos.add(texto);
    return (_leyendo = Completer<void>()).future;
  }

  @override
  Future<void> pausar() async => pausas++;

  @override
  Future<void> reanudar() {
    reanudaciones++;
    return (_leyendo = Completer<void>()).future;
  }

  @override
  Future<void> callar() async {
    if (!(_leyendo?.isCompleted ?? true)) _leyendo!.complete();
  }

  /// Termina la lectura en curso, como el motor al acabar el paso.
  void terminar() {
    if (!(_leyendo?.isCompleted ?? true)) _leyendo!.complete();
  }
}

/// Sin red: crear el cliente vale (como en el móvil), pero cualquier
/// intento de usarlo explota como en modo avión.
class _SinRed extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _ClienteSinRed();
}

class _ClienteSinRed implements HttpClient {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw const SocketException('sin red (simulación modo avión)');
}

/// Correcciones del primer testeo de la app en la mano, una prueba por
/// punto visible.
void main() {
  final hoy = DateTime(2026, 12, 11, 13);

  Future<void> irRuta(WidgetTester tester, String ruta, {Object? extra}) async {
    unawaited(
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .push(ruta, extra: extra),
    );
    await asentar(tester);
  }

  testWidgets('1+2+7: bienvenida, nombre obligatorio y módulos presentados', (
    tester,
  ) async {
    await abrir(tester, hoy, bienvenidaHecha: false);

    // 1. Bienvenida antes de configurar: qué hace y para qué el perfil.
    expect(find.text('¡Hola! Esto es «¿Qué hago de comer?»'), findsOneWidget);
    expect(find.textContaining('tres ideas de comida o cena'), findsOneWidget);
    expect(find.text('Crear mi perfil'), findsOneWidget);
    expect(find.text('Saltar por ahora'), findsOneWidget);
    await tocar(tester, find.text('Crear mi perfil'));

    // 2. Sin nombre no se sigue: aviso y el cuadro remarcado.
    expect(find.text('¿Quién cocina en casa?'), findsOneWidget);
    await tocar(tester, find.text('Siguiente'));
    expect(find.text('Nombre es un campo obligatorio'), findsOneWidget);
    expect(find.text('¿Quién cocina en casa?'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Angel');
    await tocar(tester, find.text('Siguiente'));
    expect(find.text('¿Quién más come en casa?'), findsOneWidget);
    await tocar(tester, find.text('Siguiente'));
    expect(find.text('Alergias: esto es seguridad'), findsOneWidget);
    await tocar(tester, find.text('Siguiente'));
    await tocar(tester, find.text('Ninguna'));
    await tocar(tester, find.text('Siguiente'));
    expect(find.text('Tu cocina y tus horarios'), findsWidgets);
    await tocar(tester, find.text('Siguiente'));

    // 7. Restos y Despensa presentados con ejemplos, sin culpa si no.
    expect(find.text('Cómo compras y guardas'), findsOneWidget);
    await buscar(tester, find.textContaining('la tortilla sube en la lista'));
    expect(find.textContaining('la tortilla sube en la lista'), findsOneWidget);
    await buscar(tester, find.textContaining('En la nevera: lentejas'));
    expect(find.textContaining('En la nevera: lentejas'), findsOneWidget);
    await buscar(
      tester,
      find.textContaining('la app sigue completa sin ellos'),
    );
    expect(
      find.textContaining('la app sigue completa sin ellos'),
      findsWidgets,
    );
  });

  testWidgets('extra: salir del perfil pide confirmación en llano', (
    tester,
  ) async {
    final db = await abrir(tester, hoy, bienvenidaHecha: false);
    await tocar(tester, find.text('Crear mi perfil'));
    await tester.enterText(find.byType(TextField).first, 'Carmen');
    await asentar(tester);

    // Arriba a la izquierda: confirmar, y «seguir» no sale.
    await tocar(tester, find.byTooltip('Salir sin guardar'));
    expect(
      find.text(
        'Vas a salir sin guardar el perfil, ¿seguro? Puedes '
        'personalizarlo cuando quieras en Ajustes.',
      ),
      findsOneWidget,
    );
    await tocar(tester, find.text('Seguir con el perfil'));
    expect(find.text('¿Quién cocina en casa?'), findsOneWidget);

    // Y «salir sin guardar» sale y no lo vuelve a abrir solo.
    await tocar(tester, find.byTooltip('Salir sin guardar'));
    await tocar(tester, find.text('Salir sin guardar').last);
    expect(find.text('¿Quién cocina en casa?'), findsNothing);
    final ajustes = RepositorioAjustesSql(db);
    expect(await tester.runAsync(() => ajustes.leer('perfil_nombre')), isNull);
    expect(await tester.runAsync(() => ajustes.leer('bienvenida_hecha')), '1');
  });

  testWidgets('13: «Sin alérgenos apuntados…» cabe entero a 320 y 390 px', (
    tester,
  ) async {
    for (final (ancho, tema) in [
      (320.0, PreferenciaTema.claro),
      (390.0, PreferenciaTema.oscuro),
    ]) {
      tester.view
        ..physicalSize = Size(ancho, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = BaseDatos(NativeDatabase.memory());
      await tester.runAsync(
        () => RepositorioAjustesSql(db).escribir('tema', tema.name),
      );
      await abrir(tester, hoy, base: db, comensales: familia);
      // Una receta de serie sin alérgenos apuntados, directa a su ficha.
      final sinAlergenos = (await tester.runAsync(() async {
        final recetas = await RepositorioRecetasSql(db).todas();
        return recetas.firstWhere(
          (r) => r.alergenos.isEmpty && r.alergenosRevisados,
        );
      }))!;
      await irRuta(tester, '/receta/${sinAlergenos.id}');
      final etiqueta = find.text(
        'Sin alérgenos apuntados en los ingredientes de esta receta',
      );
      await buscar(tester, etiqueta);
      expect(etiqueta, findsOneWidget);
      final rect = tester.getRect(etiqueta);
      expect(rect.left, greaterThanOrEqualTo(0), reason: 'ancho $ancho');
      expect(rect.right, lessThanOrEqualTo(ancho), reason: 'ancho $ancho');
      expect(tester.takeException(), isNull, reason: 'ancho $ancho');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('16: filtros directos de dieta, visibles y combinables', (
    tester,
  ) async {
    await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Recetario'));
    for (final filtro in ['Sin gluten', 'Vegana', 'Vegetariana', 'Sin cerdo']) {
      expect(
        find.widgetWithText(FilterChip, filtro),
        findsOneWidget,
        reason: filtro,
      );
    }
    await tocar(tester, find.widgetWithText(FilterChip, 'Vegana'));
    expect(
      find.textContaining('Según los ingredientes apuntados en cada receta'),
      findsOneWidget,
    );
    // Combinar con sin gluten sigue enseñando platos.
    await tocar(tester, find.widgetWithText(FilterChip, 'Sin gluten'));
    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('No hay recetas que coincidan.'), findsNothing);
    // Con vegana activa no sale un plato con huevo.
    await tester.drag(find.byType(ListView).first, const Offset(0, 1200));
    await asentar(tester);
    await tester.enterText(find.byType(TextField).first, 'tortilla de patatas');
    await asentar(tester);
    expect(find.text('Tortilla de patatas'), findsNothing);
  });

  testWidgets('18: la voz del paso se pausa y se reanuda con estado', (
    tester,
  ) async {
    final voz = _VozPausable();
    await abrir(
      tester,
      hoy,
      comensales: familia,
      extra: [vozProvider.overrideWithValue(voz)],
    );
    await tocar(tester, find.text('Recetario'));
    await tester.enterText(find.byType(TextField), 'lentejas estofadas');
    await asentar(tester);
    await tocar(tester, find.text('Lentejas estofadas'));
    await tocar(tester, find.text('Empezar a cocinar'));
    await tocar(tester, find.text('Empezar'));

    await tocar(tester, find.byTooltip('Leer el paso en voz alta'));
    expect(voz.leidos, hasLength(1));
    expect(find.text('Leyendo el paso…'), findsOneWidget);
    await tocar(tester, find.text('Pausar la lectura'));
    expect(voz.pausas, 1);
    expect(find.text('Lectura en pausa'), findsOneWidget);
    await tocar(tester, find.text('Seguir leyendo'));
    expect(voz.reanudaciones, 1);
    expect(find.text('Leyendo el paso…'), findsOneWidget);
    voz.terminar();
    await asentar(tester);
    expect(find.text('Leyendo el paso…'), findsNothing);
    expect(find.byTooltip('Leer el paso en voz alta'), findsOneWidget);
  });

  testWidgets('20: dos platos a la vez, encontrable en ficha y cocina', (
    tester,
  ) async {
    await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Recetario'));
    await tester.enterText(find.byType(TextField), 'lentejas estofadas');
    await asentar(tester);
    await tocar(tester, find.text('Lentejas estofadas'));
    // En la ficha, con su nombre entero.
    expect(find.text('Cocinar dos platos a la vez'), findsOneWidget);
    await tocar(tester, find.text('Empezar a cocinar'));
    // Y en la preparación, sin volver atrás.
    await buscar(tester, find.text('Añadir otro plato a la vez'));
    await tocar(tester, find.text('Añadir otro plato a la vez'));
    expect(find.text('Cocinar dos platos a la vez'), findsWidgets);
    await tocar(tester, find.byType(ListTile).at(1));
    expect(find.textContaining('a la vez'), findsWidgets);
    expect(find.text('Añadir otro plato a la vez'), findsNothing);
  });

  testWidgets('22+23: «No tengo» reversible y la idea explicada', (
    tester,
  ) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await irA(tester, 'Despensa');

    // 23. La explicación vive en la propia pantalla, con ejemplo.
    await buscar(
      tester,
      find.text('¿Y esto para qué sirve? Para las ideas de cada día'),
    );
    expect(
      find.textContaining('la tortilla de patatas te saldrá entre las ideas'),
      findsOneWidget,
    );

    // 22. «No tengo» junto a «Lo que siempre hay», con efecto real.
    await buscar(tester, find.textContaining('No tengo'));
    await tocar(tester, find.textContaining('Marcar lo que no tengo'));
    expect(find.text('No tengo'), findsWidgets);
    await tester.enterText(find.byType(TextField), 'huevo');
    await asentar(tester);
    await tocar(tester, find.text('Huevo'));
    expect(find.text('1 cosa marcada como que no tienes'), findsOneWidget);
    await tocar(tester, find.text('Guardar'));
    var articulos = (await tester.runAsync(
      () => RepositorioDespensaSql(db).todo(),
    ))!;
    expect(
      articulos.where((a) => a.estado == EstadoDespensa.noTengo),
      hasLength(1),
    );
    // Reversible: desmarcar lo olvida.
    await buscar(tester, find.text('No tengo (1)'));
    await tocar(tester, find.text('No tengo (1)'));
    await tester.enterText(find.byType(TextField), 'huevo');
    await asentar(tester);
    await tocar(tester, find.text('Huevo'));
    await tocar(tester, find.text('Guardar'));
    articulos = (await tester.runAsync(
      () => RepositorioDespensaSql(db).todo(),
    ))!;
    expect(articulos.where((a) => a.estado == EstadoDespensa.noTengo), isEmpty);
  });

  testWidgets('extra gusto: sin Aceptar no se guarda nada', (tester) async {
    // «¿Qué tal?» programado hace una hora, como en restos_test.
    final db = await abrir(tester, hoy, comensales: familia);
    final id = (await tester.runAsync(() async {
      final recetas = await RepositorioRecetasSql(db).todas();
      final lentejas = recetas.firstWhere(
        (r) => r.titulo == 'Lentejas estofadas',
      );
      await RepositorioAjustesSql(db).escribir(
        'que_tal',
        '{"r":${lentejas.id},"d":"2026-12-11T12:00:00.000"}',
      );
      return lentejas.id;
    }))!;
    await tester.pumpWidget(const SizedBox());
    await abrir(tester, hoy, base: db);

    await tocar(tester, find.text('Opinar'));
    expect(find.text('¿Qué os ha parecido?'), findsOneWidget);
    await tocar(tester, find.widgetWithText(ChoiceChip, 'Le gusta').first);
    // Tocar fuera no cierra ni manda el resultado.
    await tester.tapAt(const Offset(10, 10));
    await asentar(tester);
    expect(find.text('¿Qué os ha parecido?'), findsOneWidget);
    var gustos = (await tester.runAsync(
      () => RepositorioGustosSql(db).porReceta(),
    ))!;
    expect(gustos.values, isNot(contains(GustoReceta.leGusta)));

    // Cancelar tampoco guarda, y la tarjeta sigue ahí.
    await tocar(tester, find.text('Cancelar'));
    expect(find.text('Opinar'), findsOneWidget);
    gustos = (await tester.runAsync(
      () => RepositorioGustosSql(db).porReceta(),
    ))!;
    expect(gustos.values, isNot(contains(GustoReceta.leGusta)));

    // Aceptar sí guarda.
    await tocar(tester, find.text('Opinar'));
    await tocar(tester, find.widgetWithText(ChoiceChip, 'Le gusta').first);
    await tocar(tester, find.text('Aceptar'));
    gustos = (await tester.runAsync(
      () => RepositorioGustosSql(db).porReceta(),
    ))!;
    expect(gustos.values, contains(GustoReceta.leGusta));
    expect(id, greaterThan(0));
  });

  testWidgets('25: Oscuro, Claro y Automático por hora, persistente', (
    tester,
  ) async {
    // La regla de horas, en llano: oscuro 20:00–07:00.
    expect(esNocheAutomatica(DateTime(2026, 12, 11, 19, 59)), isFalse);
    expect(esNocheAutomatica(DateTime(2026, 12, 11, 20)), isTrue);
    expect(esNocheAutomatica(DateTime(2026, 12, 11, 6, 59)), isTrue);
    expect(esNocheAutomatica(DateTime(2026, 12, 11, 7)), isFalse);
    expect(
      proximoCambioTemaAutomatico(DateTime(2026, 12, 11, 13)),
      DateTime(2026, 12, 11, 20),
    );

    final db = await abrir(tester, DateTime(2026, 12, 11, 21));
    ThemeMode modo() =>
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('Oscuro'), findsOneWidget);
    expect(find.text('Claro'), findsOneWidget);
    expect(find.text('Noche en la cocina'), findsNothing);
    await buscar(tester, find.text('Automático'));
    expect(find.textContaining('de 20:00 a 07:00'), findsOneWidget);
    await tocar(tester, find.text('Automático'));
    // A las 21:00, automático es oscuro.
    expect(modo(), ThemeMode.dark);
    expect(
      await tester.runAsync(() => RepositorioAjustesSql(db).leer('tema')),
      'automatico',
    );
    // El despertador de la frontera (07:00) no queda colgando.
    await tester.pump(const Duration(hours: 11));
    await tester.pumpAndSettle();
  });

  testWidgets('24: simulación de ticket → despensa y gasto', (tester) async {
    // Ticket SINTÉTICO de simulación, declarado como tal: no es una
    // compra real. Flujo completo con la lógica real de la app.
    final db = await abrir(tester, hoy, comensales: familia);
    await irA(tester, 'Despensa');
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
    expect(find.text('Gasto de comida: 9,00\u00a0€'), findsOneWidget);
    await tocar(tester, find.text('Guardar compra'));
    await esperarA(tester, find.text('Compra guardada: 9,00\u00a0€.'));

    final (gastos, despensa) = (await tester.runAsync(
      () async => (
        await RepositorioComprasSql(db).gastos(),
        await RepositorioDespensaSql(db).todo(),
      ),
    ))!;
    // El detergente no cuenta como gasto de comida ni entra en despensa.
    expect(gastos.map((g) => g.importe), [0.95, 2.35, 4.5, 1.2]);
    expect(despensa, hasLength(4));
    expect(despensa.every((a) => a.estado == EstadoDespensa.tengo), isTrue);

    await tocar(tester, find.text('Gasto'));
    expect(find.text('Diciembre 2026'), findsOneWidget);
    expect(find.text('9,00\u00a0€'), findsWidgets);
  });

  testWidgets('28: modo avión, el núcleo funciona sin red', (tester) async {
    HttpOverrides.global = _SinRed();
    addTearDown(() => HttpOverrides.global = null);
    await abrir(tester, hoy, comensales: familia);

    // Ideas de hoy, recetario con filtros, ficha y modo cocina: todo
    // local, sin una sola conexión.
    await tocar(tester, find.text('Dame tres ideas'));
    expect(find.text('Hacemos esta'), findsWidgets);
    await tocar(tester, find.text('Recetario'));
    await tocar(tester, find.widgetWithText(FilterChip, 'Sin gluten'));
    expect(find.byType(GridView), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, 1200));
    await asentar(tester);
    await tester.enterText(find.byType(TextField), 'lentejas estofadas');
    await asentar(tester);
    await tocar(tester, find.text('Lentejas estofadas'));
    await tocar(tester, find.text('Empezar a cocinar'));
    await tocar(tester, find.text('Empezar'));
    // Aviso previo de alergia antes del paso 1.
    expect(find.textContaining('AVISO PREVIO'), findsOneWidget);
    await tocar(tester, find.text('Hecho, siguiente paso'));
    expect(find.textContaining('PASO 1 DE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
