@Tags(['diag'])
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:datos/datos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/recetas/fotos.dart';

import 'ayudantes.dart';

/// PNG mínimo válido (1×1 transparente).
final png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

void main() {
  final hoy = DateTime(2026, 12, 11, 13);

  group('almacén de fotos', () {
    late Directory carpeta;
    late AlmacenFotosLocal almacen;

    setUp(() async {
      carpeta = await Directory.systemTemp.createTemp('fotos');
      almacen = await AlmacenFotosLocal(carpeta: () async => carpeta)
          .preparar();
    });

    tearDown(() => carpeta.delete(recursive: true));

    test('reconoce imágenes por su contenido', () {
      expect(extensionDeImagen(png), 'png');
      expect(extensionDeImagen([0xFF, 0xD8, 0xFF, 0xE0]), 'jpg');
      expect(extensionDeImagen(utf8.encode('<html>')), isNull);
    });

    test('importa un fichero, exporta, limpia y restaura', () async {
      final origen = File('${carpeta.path}/origen.png')..writeAsBytesSync(png);
      final foto = await almacen.importar(origen.path);
      expect(foto, startsWith('fotos/'));
      expect(foto, endsWith('.png'));
      expect(await almacen.importar('${carpeta.path}/no-existe.png'), isNull);
      final texto = File('${carpeta.path}/nota.txt')..writeAsStringSync('hola');
      expect(await almacen.importar(texto.path), isNull);

      final copia = await almacen.exportar();
      expect(copia.keys, [foto]);

      expect(await almacen.limpiar({}), 1);
      expect(await almacen.exportar(), isEmpty);

      await almacen.restaurar({...copia, '../fuera.png': copia.values.single});
      expect((await almacen.exportar()).keys, [foto]);
      expect(File('${carpeta.parent.path}/fuera.png').existsSync(), isFalse);
    });

    test('las fotos de serie son assets y no se exportan', () async {
      expect(almacen.imagen('asset:assets/recetas/x.jpg'), isA<AssetImage>());
      expect(almacen.imagen('fotos/a.png'), isA<FileImage>());
      expect(
        await almacen.guardar(Uint8List.fromList(png), 'png'),
        startsWith('fotos/'),
      );
    });
  });

  testWidgets('nota, etiquetas y versión de una receta', (tester) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Recetario'));
    await tocar(tester, find.text('Nueva receta'));
    await tocar(tester, find.text('Escribir receta'));
    await escribir(
      tester,
      find.widgetWithText(TextFormField, 'Título'),
      'Tortilla de la abuela',
    );
    await escribir(
      tester,
      find.widgetWithText(TextFormField, 'Ingredientes (uno por línea)'),
      '6 huevos\n3 patatas',
    );
    await escribir(
      tester,
      find.widgetWithText(TextFormField, 'Nota de la casa'),
      'Poco cuajada para Lucía',
    );
    await escribir(
      tester,
      find.widgetWithText(TextFormField, 'Etiquetas'),
      'cena rápida, táper',
    );
    await tocar(tester, find.text('Guardar'));

    expect(find.text('Poco cuajada para Lucía'), findsOneWidget);
    expect(find.text('#cena rápida'), findsOneWidget);
    expect(find.text('#táper'), findsOneWidget);

    await tocar(tester, find.byTooltip('Hacer una versión'));
    expect(find.text('Tortilla de la abuela (mi versión)'), findsOneWidget);
    await tocar(tester, find.text('Guardar'));
    expect(find.text('Versión de «Tortilla de la abuela»'), findsOneWidget);

    final recetas = (await tester.runAsync(
      () => RepositorioRecetasSql(db).todas(),
    ))!;
    final original = recetas.firstWhere(
      (r) => r.titulo == 'Tortilla de la abuela',
    );
    final version = recetas.firstWhere(
      (r) => r.titulo == 'Tortilla de la abuela (mi versión)',
    );
    expect(version.versionDe, original.id);
    expect(version.etiquetas, {'cena rápida', 'táper'});
    expect(version.nota, 'Poco cuajada para Lucía');
  });

  testWidgets('despensa: lo de siempre, compra dictada y cambios', (
    tester,
  ) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await irA(tester, 'Despensa');
    expect(find.text('¿Qué hay siempre en tu cocina?'), findsOneWidget);

    await tocar(tester, find.text('Lo que siempre hay'));
    // La primera vez, una pregunta cada vez y con nombres legibles.
    expect(find.text('1 de 30'), findsOneWidget);
    await tocar(tester, find.text('Sí, casi siempre'));
    expect(find.text('2 de 30'), findsOneWidget);
    await tocar(tester, find.text('No'));
    await tocar(tester, find.text('Anterior'));
    expect(find.text('2 de 30'), findsOneWidget);
    await tocar(tester, find.text('Terminar por ahora'));
    expect(find.text('¡Listo! 1 cosa que siempre hay'), findsOneWidget);
    await tocar(tester, find.text('Ver la lista completa'));
    expect(find.text('1 marcado'), findsOneWidget);
    // «Atrás» vuelve a donde estaba, sin perder lo marcado.
    await tocar(tester, find.byType(BackButton));
    expect(find.text('¡Listo! 1 cosa que siempre hay'), findsOneWidget);
    await tocar(tester, find.text('Ver la lista completa'));
    expect(find.text('Ir de una en una, como la primera vez'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'arroz');
    await asentar(tester);
    // Deslizar a la derecha: sí, siempre hay.
    await tester.drag(find.text('Arroz'), const Offset(500, 0));
    await asentar(tester);
    expect(find.text('2 marcados'), findsOneWidget);
    await tester.drag(find.text('Arroz'), const Offset(-500, 0));
    await asentar(tester);
    expect(find.text('1 marcado'), findsOneWidget);
    await tocar(tester, find.text('Arroz'));
    expect(find.text('2 marcados'), findsOneWidget);
    await tocar(tester, find.text('Guardar'));

    expect(find.text('¿Qué hay siempre en tu cocina?'), findsNothing);
    expect(find.text('Seguro que hay'), findsOneWidget);
    await buscar(tester, find.text('Lo que siempre hay (2)'));
    expect(find.text('Lo que siempre hay (2)'), findsOneWidget);

    // La explicación de la idea alarga la pantalla: se vuelve arriba.
    await tester.drag(find.byType(ListView).first, const Offset(0, 1200));
    await asentar(tester);
    await tocar(tester, find.text('Apuntar compra'));
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Pollo y huevos',
    );
    await tocar(tester, find.widgetWithText(FilledButton, 'Apuntar'));
    expect(find.text('Apuntado: huevo, pollo'), findsOneWidget);
    expect(find.widgetWithText(Chip, 'pollo'), findsOneWidget);

    await tocar(tester, find.byTooltip('pollo'));
    await tocar(tester, find.text('Se acabó').last);
    expect(find.text('Probablemente no hay'), findsOneWidget);

    final articulos = (await tester.runAsync(
      () => RepositorioDespensaSql(db).todo(),
    ))!;
    expect(articulos, hasLength(4));
    expect(
      articulos.where((a) => a.estado == EstadoDespensa.noTengo),
      hasLength(1),
    );
  });

  testWidgets('recetario: ingredientes, filtros rápidos y avisos', (
    tester,
  ) async {
    await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Recetario'));
    expect(find.textContaining('Nunca hecha'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'calabacín, huevo');
    await asentar(tester);
    await buscar(tester, find.text('Tortilla de calabacín'));
    expect(find.text('Tortilla de calabacín'), findsOneWidget);
    expect(find.text('Crema de calabacín'), findsNothing);
    final lista = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    tester.state<ScrollableState>(lista.first).position.jumpTo(0);
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'macarrones');
    await asentar(tester);
    expect(find.textContaining('Lucía:'), findsWidgets);
    await tocar(tester, find.widgetWithText(FilterChip, 'Aptas para todos'));
    expect(find.text('Macarrones con tomate'), findsNothing);

    await tocar(tester, find.widgetWithText(FilterChip, 'Aptas para todos'));
    await tester.enterText(find.byType(TextField), 'lentejas');
    await asentar(tester);
    expect(find.text('Lentejas estofadas'), findsOneWidget);
    await tocar(tester, find.text('Tiempo'));
    await tocar(tester, find.text('≤ 30\u00a0min').last);
    expect(find.text('Lentejas estofadas'), findsNothing);
    // Sin despensa no se ofrece «Con lo que hay en casa».
    await tocar(tester, find.text('Ingredientes'));
    expect(find.text('Con lo que hay en casa'), findsNothing);
  });

  testWidgets('ampliación: cultura, coste y desayuno en la ficha', (
    tester,
  ) async {
    await abrir(tester, hoy, comensales: familia);
    await tocar(tester, find.text('Recetario'));
    await tester.enterText(find.byType(TextField), 'arepas de queso');
    await asentar(tester);
    await tocar(tester, find.text('Arepas de queso colombianas'));
    expect(find.text('Colombia'), findsOneWidget);
    expect(find.text('Coste bajo'), findsOneWidget);
    expect(find.text('Desayuno o merienda'), findsOneWidget);
    // Lenguaje condicionado también en sin gluten.
    await buscar(
      tester,
      find.textContaining('Sin gluten según los ingredientes'),
    );
    expect(find.textContaining('contaminación cruzada'), findsOneWidget);

    // Marruecos: sin cerdo y nota halal condicionada.
    await tocar(tester, find.byType(BackButton));
    final lista = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    tester.state<ScrollableState>(lista.first).position.jumpTo(0);
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'tajín de pollo');
    await asentar(tester);
    await tocar(
      tester,
      find.text('Tajín de pollo con limón encurtido y aceitunas'),
    );
    expect(find.text('Marruecos'), findsOneWidget);
    await buscar(tester, find.textContaining('certificación halal'));
    expect(find.textContaining('Sin cerdo según'), findsOneWidget);
  });
}
