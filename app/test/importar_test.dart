@Tags(['diag'])
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:datos/datos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/datos/proveedores.dart';
import 'package:que_hago_de_comer/importar/cliente_web_http.dart';
import 'package:que_hago_de_comer/importar/lector_entradas.dart';

import 'ayudantes.dart';

/// Página de ejemplo escrita para estas pruebas.
const _pagina = '''
<html><head><script type="application/ld+json">
{"@context":"https://schema.org","@type":"Recipe","name":"Pollo al limón de prueba",
 "totalTime":"PT40M","recipeYield":"3",
 "recipeIngredient":["1 pollo","2 limones"],
 "recipeInstructions":[{"@type":"HowToStep","text":"Asa el pollo con limón."}]}
</script></head><body></body></html>''';

class _WebFija implements ClienteWeb {
  @override
  Future<String> descargar(Uri url) async => _pagina;

  @override
  Future<Uint8List> descargarFichero(Uri url) async => Uint8List(0);
}

void main() {
  group('ClienteWebHttp', () {
    test('descarga con agente genérico y rechaza lo que no es web', () async {
      late http.Request pedida;
      final cliente = ClienteWebHttp(
        cliente: MockClient((r) async {
          pedida = r;
          return http.Response.bytes('<p>ñ</p>'.codeUnits, 200);
        }),
      );
      expect(
        await cliente.descargar(Uri.parse('https://a.example/r')),
        isNotEmpty,
      );
      expect(pedida.headers['User-Agent'], ClienteWebHttp.agente);
      await expectLater(
        cliente.descargar(Uri.parse('file:///etc/passwd')),
        throwsFormatException,
      );
    });

    test('falla con su causa: código, tamaño, red y tiempo', () async {
      Matcher motivo(MotivoDescarga m, [int? codigo]) => throwsA(
        isA<ErrorDescarga>()
            .having((e) => e.motivo, 'motivo', m)
            .having((e) => e.codigo, 'codigo', codigo),
      );
      final url = Uri.parse('https://a.example/x');
      await expectLater(
        ClienteWebHttp(cliente: MockClient((r) async => http.Response('', 404)))
            .descargar(url),
        motivo(MotivoDescarga.respuesta, 404),
      );
      await expectLater(
        ClienteWebHttp(
          maximoBytes: 10,
          cliente: MockClient((r) async => http.Response('x' * 11, 200)),
        ).descargar(url),
        motivo(MotivoDescarga.demasiadoGrande),
      );
      await expectLater(
        ClienteWebHttp(
          maximoFichero: 10,
          cliente: MockClient((r) async => http.Response('x' * 11, 200)),
        ).descargarFichero(url),
        motivo(MotivoDescarga.demasiadoGrande),
      );
      await expectLater(
        ClienteWebHttp(
          cliente: MockClient(
            (r) async => throw http.ClientException('Failed host lookup'),
          ),
        ).descargar(url),
        motivo(MotivoDescarga.noEncontrada),
      );
      await expectLater(
        ClienteWebHttp(
          cliente: MockClient(
            (r) async => throw const SocketException('Connection reset'),
          ),
        ).descargar(url),
        motivo(MotivoDescarga.sinConexion),
      );
      await expectLater(
        ClienteWebHttp(
          cliente: MockClient(
            (r) async => throw http.ClientException('Connection closed'),
          ),
        ).descargar(url),
        motivo(MotivoDescarga.sinConexion),
      );
      await expectLater(
        ClienteWebHttp(
          espera: Duration.zero,
          cliente: MockClient((r) => Completer<http.Response>().future),
        ).descargar(url),
        motivo(MotivoDescarga.tiempo),
      );
    });

    test('un PDF o una imagen no es una página, pero se descarga', () async {
      final pdf = ClienteWebHttp(
        cliente: MockClient(
          (r) async => http.Response.bytes(
            [37, 80, 68, 70],
            200,
            headers: {'content-type': 'application/pdf'},
          ),
        ),
      );
      final url = Uri.parse('https://a.example/libro');
      await expectLater(
        pdf.descargar(url),
        throwsA(
          isA<ErrorDescarga>().having((e) => e.tipo, 'tipo', 'application/pdf'),
        ),
      );
      expect(await pdf.descargarFichero(url), [37, 80, 68, 70]);
    });
  });

  testWidgets('importa por enlace, se revisa y se guarda', (tester) async {
    final db = await abrir(
      tester,
      DateTime(2026, 12, 11, 13),
      comensales: familia,
      extra: [clienteWebProvider.overrideWithValue(_WebFija())],
    );
    await tocar(tester, find.text('Recetario'));
    await tocar(tester, find.text('Nueva receta'));
    await tocar(tester, find.text('Importar receta'));
    await tester.enterText(
      find.byType(TextField),
      'Mira https://recetas.example.org/pollo',
    );
    await tocar(tester, find.text('Leer'));
    expect(find.text('1 receta encontrada'), findsOneWidget);
    expect(find.text('Lista'), findsOneWidget);
    await tocar(tester, find.text('Pollo al limón de prueba'));
    expect(find.text('Nueva receta'), findsOneWidget);
    expect(find.textContaining('Revisa los alérgenos'), findsOneWidget);
    await tocar(tester, find.text('Guardar'));
    expect(find.text('Corregida'), findsOneWidget);
    await tocar(tester, find.text('Guardar 1 receta'));
    await verPasos(tester);
    expect(find.text('Asa el pollo con limón.'), findsOneWidget);

    final guardada = (await tester.runAsync(
      () =>
          RepositorioRecetasSql(db).porUrl('https://recetas.example.org/pollo'),
    ))!;
    expect(guardada.origen, OrigenReceta.importada);
    expect(guardada.grupo, GrupoPlato.carne);
    expect(guardada.alergenosRevisados, isTrue);

    await tocar(tester, find.byType(BackButton));
    // Espera a que se vaya el aviso de «guardada», que tapa el botón.
    await tester.pump(const Duration(seconds: 10));
    await asentar(tester);
    await tocar(tester, find.text('Nueva receta'));
    await tocar(tester, find.text('Importar receta'));
    await tester.enterText(
      find.byType(TextField),
      'https://recetas.example.org/pollo',
    );
    await tocar(tester, find.text('Leer'));
    expect(find.text('Ya tenías esta receta.'), findsOneWidget);
  });

  testWidgets('una lista pegada va a la lista de la compra', (tester) async {
    final db = await abrir(
      tester,
      DateTime(2026, 12, 11, 13),
      comensales: familia,
    );
    await tocar(tester, find.text('Recetario'));
    await tocar(tester, find.text('Nueva receta'));
    await tocar(tester, find.text('Importar receta'));
    await tester.enterText(find.byType(TextField), 'leche\npan\nhuevos');
    await tocar(tester, find.text('Leer'));
    expect(find.textContaining('parece una lista de la compra'), findsOne);
    await tocar(tester, find.text('Añadir a la lista de la compra'));
    final lista = (await tester.runAsync(
      () => RepositorioComprasSql(db).lista(),
    ))!;
    expect(lista, hasLength(3));
  });

  testWidgets('un ticket pegado se lee como ticket', (tester) async {
    await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);
    await tocar(tester, find.text('Recetario'));
    await tocar(tester, find.text('Nueva receta'));
    await tocar(tester, find.text('Importar receta'));
    await tester.enterText(
      find.byType(TextField),
      'LECHE 0,95\nPAN 1,20\nHUEVOS 2,10\nTOTAL 4,25',
    );
    await tocar(tester, find.text('Leer'));
    expect(find.textContaining('parece un ticket de compra'), findsOne);
    await tocar(tester, find.text('Leerlo como ticket'));
    expect(find.text('Revisar ticket'), findsOneWidget);
    expect(find.text('LECHE'), findsOneWidget);
  });

  testWidgets('separa varias recetas pegadas y las guarda de una vez', (
    tester,
  ) async {
    final db = await abrir(
      tester,
      DateTime(2026, 12, 11, 13),
      comensales: familia,
    );
    await tocar(tester, find.text('Recetario'));
    await tocar(tester, find.text('Nueva receta'));
    await tocar(tester, find.text('Importar receta'));
    await tocar(tester, find.text('Leer'));
    expect(
      find.text('Pega un enlace o un texto, o elige un fichero.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), _dos);
    await tocar(tester, find.text('Leer'));
    expect(find.text('2 recetas encontradas'), findsOneWidget);
    expect(find.text('Gazpacho de prueba'), findsOneWidget);
    expect(find.text('Raciones no indicadas'), findsOneWidget);
    // Se desmarca la primera y solo se guarda la segunda.
    await tocar(tester, find.byType(Checkbox).first);
    await tocar(tester, find.text('Guardar 1 receta'));
    final todas = (await tester.runAsync(
      () => RepositorioRecetasSql(db).todas(),
    ))!;
    final nueva = todas.singleWhere((r) => r.titulo == 'Huevos de prueba');
    expect(nueva.alergenosRevisados, isFalse);
    expect(nueva.alergenos, contains(Alergeno.huevo));
    expect(todas.where((r) => r.titulo == 'Gazpacho de prueba'), isEmpty);
  });

  testWidgets('lee un fichero compartido y avisa si no hay recetas', (
    tester,
  ) async {
    await abrir(
      tester,
      DateTime(2026, 12, 11, 13),
      comensales: familia,
      extra: [lectorEntradasProvider.overrideWithValue(_LectorFalso())],
    );
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    unawaited(router.push('/importar', extra: 'archivo:/tmp/libro.pdf'));
    await asentar(tester);
    expect(find.text('1 receta encontrada'), findsOneWidget);
    expect(find.text('Lentejas del PDF'), findsOneWidget);
    await tocar(tester, find.byType(BackButton));
    unawaited(
      router.push('/importar', extra: 'archivo:/tmp/a.jpg\n/tmp/b.jpg'),
    );
    await asentar(tester);
    expect(find.textContaining('No encuentro ninguna receta'), findsOneWidget);
  });
}

const _dos = '''
Gazpacho de prueba
1 kg de tomates
1 pepino
Tritura todo con aceite y sal y enfría.

Huevos de prueba
Para 2 personas
4 huevos
1 cebolla
Fríe la cebolla y cuaja los huevos encima 5 minutos.
''';

class _LectorFalso implements LectorEntradas {
  @override
  Future<Documento> fichero(String ruta) async => Documento.deTexto('''
Lentejas del PDF
300 g de lentejas
1 cebolla
Cuece las lentejas con la cebolla 40 minutos.''');

  @override
  Future<Documento> fotos(List<String> rutas) async =>
      Documento.deTexto('Una foto del perro');
}
