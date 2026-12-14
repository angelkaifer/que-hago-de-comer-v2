import 'dart:io';

import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/app.dart';
import 'package:que_hago_de_comer/arranque.dart';
import 'package:que_hago_de_comer/comun/reloj.dart';
import 'package:que_hago_de_comer/recetas/fotos.dart';

/// Marco para capturar la pantalla en pruebas de capturas.
final marcoCapturas = GlobalKey();

/// Reloj de pruebas con hora fija.
class RelojFijo implements Reloj {
  const RelojFijo(this._ahora);

  final DateTime _ahora;

  @override
  DateTime ahora() => _ahora;
}

/// Reloj de pruebas que se puede adelantar, como si pasara el tiempo con
/// la app abierta (o en segundo plano).
class RelojMovil {
  /// Crea el reloj en una hora inicial.
  RelojMovil(this.ahora);

  /// Hora actual del reloj.
  DateTime ahora;

  /// Adelanta el reloj.
  void adelantar(Duration tiempo) => ahora = ahora.add(tiempo);
}

/// Simula que la app pasa a segundo plano y vuelve, como al salir al
/// inicio del móvil y reabrirla.
Future<void> irYVolver(WidgetTester tester) async {
  for (final estado in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(estado);
  }
  await asentar(tester);
}

/// Abre la app sobre una base en memoria ya sembrada.
///
/// [comensales] se dan de alta antes de pintar la app.
Future<BaseDatos> abrir(
  WidgetTester tester,
  DateTime ahora, {
  BaseDatos? base,
  List<Comensal> comensales = const [],
  bool bienvenidaHecha = true,
  List<Override> extra = const [],
  RelojMovil? relojMovil,
}) async {
  final db = base ?? BaseDatos(NativeDatabase.memory());
  final dependencias = (await tester.runAsync(() async {
    final repo = RepositorioComensalesSql(db);
    for (final c in comensales) {
      await repo.guardar(c);
    }
    if (bienvenidaHecha) {
      // Perfil ya hecho: no se abre solo en cada test. Los tests de
      // arranque en frío pasan bienvenidaHecha: false.
      await RepositorioAjustesSql(db).escribir('bienvenida_hecha', '1');
      await RepositorioAjustesSql(db).escribir('perfil_hecho', '1');
    }
    final carpeta = await Directory.systemTemp.createTemp('fotos');
    addTearDown(() => tester.runAsync(() => carpeta.delete(recursive: true)));
    return prepararArranque(
      db,
      fotos: await AlmacenFotosLocal(carpeta: () async => carpeta).preparar(),
    );
  }))!;
  await tester.pumpWidget(
    RepaintBoundary(
      key: marcoCapturas,
      child: ProviderScope(
        overrides: [
          ...dependencias,
          if (relojMovil == null)
            relojProvider.overrideWithValue(RelojFijo(ahora))
          else
            // Como el de la app: se renueva al volver a primer plano.
            relojProvider.overrideWith((ref) {
              ref.watch(despertaresProvider);
              return RelojFijo(relojMovil.ahora);
            }),
          ...extra,
        ],
        child: const App(),
      ),
    ),
  );
  await asentar(tester);
  addTearDown(() => tester.runAsync(db.close));
  return db;
}

/// Deja que terminen las consultas a la base y se repinte la pantalla.
Future<void> asentar(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pumpAndSettle();
  }
}

/// Hace visible un elemento, lo pulsa y espera a la base.
///
/// Espera a que el elemento exista antes de buscarlo: con la suite entera
/// en paralelo la pantalla puede tardar en pintar el paso siguiente, y
/// tocar sin esperar fallaba en CI aunque el elemento acababa saliendo.
Future<void> tocar(WidgetTester tester, Finder objetivo) async {
  for (var i = 0; i < 100 && objetivo.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
  await buscar(tester, objetivo);
  await tester.ensureVisible(objetivo);
  await tester.pumpAndSettle();
  await tester.tap(objetivo);
  await asentar(tester);
}

/// Va a una sección que vive dentro de Despensa o Casa (Despensa,
/// Comensales, Historial), volviendo atrás si hace falta.
Future<void> irA(WidgetTester tester, String seccion) async {
  final pestana = seccion == 'Despensa' ? 'Despensa' : 'Casa';
  Finder enBarra() => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(pestana),
  );
  for (var i = 0; i < 6 && enBarra().evaluate().isEmpty; i++) {
    await tocar(tester, find.byType(BackButton));
  }
  await tocar(tester, enBarra());
  // La pestaña Despensa ya es la despensa: si se ven sus botones, ya
  // estamos. Si la pestaña aún enseña otra pantalla con la entrada
  // «Despensa», se toca la entrada (la primera: la barra va después).
  if (seccion == 'Despensa' &&
      (find.text('Apuntar compra').evaluate().isNotEmpty ||
          find.text('Leer ticket').evaluate().isNotEmpty)) {
    return;
  }
  await buscar(tester, find.text(seccion));
  await tocar(tester, find.text(seccion).first);
}

/// Dos comensales; Lucía es alérgica al gluten.
final familia = [
  Comensal(id: 0, nombre: 'Carmen'),
  Comensal(id: 0, nombre: 'Lucía', alergenos: {Alergeno.gluten}),
];

/// Desplaza la lista vertical que haga falta hasta que aparezca [objetivo].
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
      // Pestañas no visibles: su desplazamiento no tiene clientes.
      if (!antes.position.hasPixels) break;
      final posicion = antes.position.pixels;
      antes.position.jumpTo(
        (posicion + 200).clamp(0, antes.position.maxScrollExtent),
      );
      await tester.pump();
      if (!antes.position.hasPixels || antes.position.pixels == posicion) {
        break;
      }
    }
    if (hay()) return;
  }
}

/// Escribe en un campo, desplazándose hasta él si hace falta.
Future<void> escribir(WidgetTester tester, Finder campo, String texto) async {
  await buscar(tester, campo);
  await tester.enterText(campo, texto);
  await tester.pump();
}

/// Espera (hasta 5 s reales) a que aparezca [objetivo] tras trabajo largo.
Future<void> esperarA(WidgetTester tester, Finder objetivo) async {
  for (var i = 0; i < 100 && objetivo.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
  await tester.pumpAndSettle();
}

/// En la ficha de una receta, cambia a la pestaña de pasos.
Future<void> verPasos(WidgetTester tester) async {
  final pestana = find.widgetWithText(SegmentedButton<bool>, 'Pasos');
  await buscar(tester, pestana);
  await tocar(
    tester,
    find.descendant(of: pestana, matching: find.text('Pasos')),
  );
}
