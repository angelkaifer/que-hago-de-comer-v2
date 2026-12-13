// Capturas de las correcciones del primer testeo, en claro y en
// oscuro, con datos sintéticos declarados (familia y ticket de
// simulación). Se ejecuta en escritorio Linux sin pantalla con
// `tool/recorrido_linux.sh`; deja los PNG en la carpeta CAPTURAS.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/app.dart';
import 'package:que_hago_de_comer/arranque.dart';
import 'package:que_hago_de_comer/cocina/voz.dart';
import 'package:que_hago_de_comer/comun/reloj.dart';
import 'package:que_hago_de_comer/recetas/fotos.dart';

/// Carpeta donde se guardan las capturas.
const carpetaCapturas = String.fromEnvironment(
  'CAPTURAS',
  defaultValue: 'build/capturas',
);

final _marco = GlobalKey();

/// Voz de simulación que no termina hasta que se le dice: así la
/// captura enseña «Leyendo el paso…» y la pausa de verdad.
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

class _RelojFijo implements Reloj {
  const _RelojFijo(this._ahora);
  final DateTime _ahora;
  @override
  DateTime ahora() => _ahora;
}

Future<void> asentar(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    await tester.pumpAndSettle();
  }
}

Future<void> capturar(WidgetTester tester, String nombre) async {
  await asentar(tester);
  final limite =
      _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final imagen = await limite.toImage(pixelRatio: 2);
    final bytes = await imagen.toByteData(format: ui.ImageByteFormat.png);
    final fichero = File('$carpetaCapturas/$nombre.png');
    await fichero.create(recursive: true);
    await fichero.writeAsBytes(bytes!.buffer.asUint8List());
  });
}

/// Desplaza la lista vertical hasta que [objetivo] exista.
Future<void> buscar(WidgetTester tester, Finder objetivo) async {
  bool hay() {
    try {
      return objetivo.evaluate().isNotEmpty;
    } on StateError {
      return false;
    }
  }

  final verticales = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );
  for (final lista in verticales.evaluate().toList().reversed) {
    for (var i = 0; i < 30 && !hay(); i++) {
      final antes = (lista as StatefulElement).state as ScrollableState;
      final posicion = antes.position.pixels;
      antes.position.jumpTo(
        (posicion + 250).clamp(0, antes.position.maxScrollExtent),
      );
      await tester.pump();
      if (antes.position.pixels == posicion) break;
    }
    if (hay()) return;
  }
}

Future<void> tocar(WidgetTester tester, Finder objetivo) async {
  await buscar(tester, objetivo);
  await tester.ensureVisible(objetivo);
  await tester.pumpAndSettle();
  await tester.tap(objetivo);
  await asentar(tester);
}

Future<void> irRuta(WidgetTester tester, String ruta, {Object? extra}) async {
  unawaited(
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push(ruta, extra: extra),
  );
  await asentar(tester);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (final tema in ['claro', 'oscuro']) {
    testWidgets('capturas del testeo en $tema', (tester) async {
      tester.view
        ..physicalSize = const Size(412 * 2.625, 915 * 2.625)
        ..devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);

      final carpeta = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('capturas-testeo'),
      ))!;
      final db = BaseDatos(NativeDatabase(File('${carpeta.path}/app.sqlite')));
      final ahora = DateTime(2026, 12, 11, 13);
      final dependencias = (await tester.runAsync(() async {
        await RepositorioAjustesSql(db).escribir('tema', tema);
        final deps = await prepararArranque(
          db,
          fotos: await AlmacenFotosLocal(carpeta: () async => carpeta)
              .preparar(),
        );
        // Familia sintética de simulación: Carmen y Lucía (sin gluten).
        final comensales = RepositorioComensalesSql(db);
        await comensales.guardar(Comensal(id: 0, nombre: 'Carmen'));
        await comensales.guardar(
          Comensal(id: 0, nombre: 'Lucía', alergenos: {Alergeno.gluten}),
        );
        final recetas = {
          for (final r in await RepositorioRecetasSql(db).todas()) r.titulo: r,
        };
        // Un resto en la nevera y un «¿qué tal?» pendiente.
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
        return deps;
      }))!;
      addTearDown(() => tester.runAsync(db.close));

      await tester.pumpWidget(
        RepaintBoundary(
          key: _marco,
          child: ProviderScope(
            overrides: [
              ...dependencias,
              relojProvider.overrideWithValue(_RelojFijo(ahora)),
              vozProvider.overrideWithValue(_VozSimulada()),
            ],
            child: const App(),
          ),
        ),
      );
      await asentar(tester);
      String n(String nombre) => '$tema-$nombre';

      // 1. Bienvenida de la primera apertura.
      await capturar(tester, n('01-bienvenida'));
      await tocar(tester, find.text('Crear mi perfil'));
      // 2. Nombre opcional.
      await capturar(tester, n('02-perfil-nombre-opcional'));
      // Extra: salir pide confirmación.
      await tocar(tester, find.byTooltip('Salir sin guardar'));
      await capturar(tester, n('03-salir-sin-guardar'));
      await tocar(tester, find.text('Seguir con el perfil'));
      await tester.enterText(find.byType(TextField).first, 'Carmen');
      // Pasos hasta «Cómo compras y guardas» (7).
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

      // 21. Resto en Ideas de hoy, cada cosa en su línea; y el «¿qué tal?».
      await capturar(tester, n('05-hoy-resto'));
      await buscar(tester, find.text('Opinar'));
      await tocar(tester, find.text('Opinar'));
      await capturar(tester, n('06-gusto-aceptar'));
      await tocar(tester, find.text('Cancelar'));

      // 16. Filtros directos de dieta combinados.
      await tocar(tester, find.text('Recetario'));
      await tocar(tester, find.widgetWithText(FilterChip, 'Vegana'));
      await tocar(tester, find.widgetWithText(FilterChip, 'Sin gluten'));
      await capturar(tester, n('07-recetario-filtros-dieta'));

      // 13. Etiqueta de alérgenos entera en móvil estrecho (320 px).
      tester.view
        ..physicalSize = const Size(320 * 2.625, 800 * 2.625)
        ..devicePixelRatio = 2.625;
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
        ..physicalSize = const Size(412 * 2.625, 915 * 2.625)
        ..devicePixelRatio = 2.625;
      await asentar(tester);

      // 20. Dos platos en la ficha y en la preparación; 17/18 en el paso.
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

      // 22+23. Despensa: idea explicada y «No tengo».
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

      // 24. Simulación de ticket (sintético, declarado) → gasto/despensa.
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

      // 25. Ajustes: «Noche en la cocina» y Automático con sus horas.
      await tester.tap(find.byType(BackButton).first);
      await asentar(tester);
      await tocar(tester, find.text('Ideas de hoy'));
      await tocar(tester, find.byTooltip('Ajustes'));
      await buscar(tester, find.text('Automático'));
      await capturar(tester, n('19-ajustes-tema'));
    });
  }
}
