import 'dart:typed_data';

import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

import 'fakes.dart';

/// Páginas de ejemplo escritas para estas pruebas.
String _pagina(String jsonLd) =>
    '<html><head><title>Ejemplo</title>'
    '<script type="application/ld+json">$jsonLd</script>'
    '</head><body>…</body></html>';

const _sencilla = '''
{
  "@context": "https://schema.org",
  "@type": "Recipe",
  "name": "Garbanzos con bacalao",
  "recipeYield": "4 personas",
  "totalTime": "PT1H10M",
  "recipeIngredient": ["400 g de garbanzos", "300 g de bacalao", " "],
  "recipeInstructions": [
    {"@type": "HowToStep", "text": "Remoja los garbanzos.&nbsp;"},
    {"@type": "HowToStep", "text": "<b>Cuece</b> con el bacalao."}
  ]
}''';

const _grafo = '''
{
  "@context": "https://schema.org",
  "@graph": [
    {"@type": "WebPage", "name": "Blog"},
    {
      "@type": ["Recipe", "NewsArticle"],
      "name": ["Macarrones gratinados"],
      "recipeCategory": "Pasta",
      "prepTime": "PT10M",
      "cookTime": "PT25M",
      "recipeYield": ["2"],
      "recipeIngredient": ["200 g de macarrones"],
      "recipeInstructions": [
        {
          "@type": "HowToSection",
          "name": "Pasta",
          "itemListElement": [
            {"@type": "HowToStep", "text": "Cuece la pasta."},
            {"@type": "HowToStep", "name": "Gratina 10 minutos."}
          ]
        }
      ]
    }
  ]
}''';

class _WebFalsa implements ClienteWeb {
  _WebFalsa(this.html, {this.falla = false, this.error});

  final String html;
  final bool falla;
  final ErrorDescarga? error;
  int llamadas = 0;

  @override
  Future<String> descargar(Uri url) async {
    llamadas++;
    if (error != null) throw error!;
    if (falla) throw Exception('sin red');
    return html;
  }

  @override
  Future<Uint8List> descargarFichero(Uri url) async => Uint8List(0);
}

void main() {
  final url = Uri.parse('https://recetas.example.org/garbanzos');

  group('leerRecetaSchemaOrg', () {
    test('lee una receta sencilla con pasos HowToStep', () {
      final r = leerRecetaSchemaOrg(_pagina(_sencilla), url)!;
      expect(r.titulo, 'Garbanzos con bacalao');
      expect(r.raciones, 4);
      expect(r.minutos, 70);
      expect(r.grupo, GrupoPlato.legumbre);
      expect(r.ingredientes.map((l) => l.texto), [
        '400 g de garbanzos',
        '300 g de bacalao',
      ]);
      expect(r.pasos, ['Remoja los garbanzos.', 'Cuece con el bacalao.']);
      expect(r.origen, OrigenReceta.importada);
      expect(r.urlOrigen, url.toString());
      expect(r.alergenosRevisados, isFalse);
    });

    test('busca en @graph, listas de tipos y secciones', () {
      final r = leerRecetaSchemaOrg(_pagina(_grafo), url)!;
      expect(r.titulo, 'Macarrones gratinados');
      expect(r.grupo, GrupoPlato.pasta);
      expect(r.minutos, 35);
      expect(r.raciones, 2);
      expect(r.pasos, ['Cuece la pasta.', 'Gratina 10 minutos.']);
    });

    test('pasos como texto con saltos y valores por defecto', () {
      final r = leerRecetaSchemaOrg(
        _pagina('''
[{"@type": "Recipe", "name": "Tarta de queso",
  "recipeInstructions": "<p>Mezcla todo.</p><p>Hornea.</p>",
  "recipeYield": 0}]'''),
        url,
      )!;
      expect(r.pasos, ['Mezcla todo.', 'Hornea.']);
      expect(r.minutos, 30);
      expect(r.raciones, 4);
      expect(r.grupo, GrupoPlato.otro);
    });

    test('ignora JSON roto, páginas sin receta y recetas sin nombre', () {
      expect(leerRecetaSchemaOrg('<p>Hola</p>', url), isNull);
      expect(
        leerRecetaSchemaOrg(
          _pagina('{roto') + _pagina('{"@type": "Recipe", "name": ""}'),
          url,
        ),
        isNull,
      );
      expect(
        leerRecetaSchemaOrg(_pagina('{roto') + _pagina(_sencilla), url)!.titulo,
        'Garbanzos con bacalao',
      );
    });
  });

  test('minutosIso8601', () {
    expect(minutosIso8601('PT45M'), 45);
    expect(minutosIso8601('PT1H30M'), 90);
    expect(minutosIso8601('P0DT2H'), 120);
    expect(minutosIso8601('PT90S'), 2);
    expect(minutosIso8601('PT0M'), isNull);
    expect(minutosIso8601('45 minutos'), isNull);
  });

  test('adivinarGrupo', () {
    expect(adivinarGrupo('Arroz con pollo'), GrupoPlato.arroz);
    expect(adivinarGrupo('Lentejas con chorizo'), GrupoPlato.legumbre);
    expect(adivinarGrupo('Crema de calabacín'), GrupoPlato.sopa);
    expect(adivinarGrupo('Merluza en salsa verde'), GrupoPlato.pescado);
    expect(adivinarGrupo('Tortilla de patatas'), GrupoPlato.huevo);
    expect(adivinarGrupo('Pisto manchego'), GrupoPlato.verdura);
    expect(adivinarGrupo('Albóndigas'), GrupoPlato.carne);
    expect(adivinarGrupo('Bizcocho'), GrupoPlato.otro);
  });

  group('ImportarReceta', () {
    late MemoriaRecetas recetas;
    setUp(() => recetas = MemoriaRecetas());

    test('extrae el enlace de un texto compartido', () {
      expect(
        ImportarReceta.enlaceEn(
          'Mira esto: https://a.example/x?y=1 ¡qué rico!',
        ),
        Uri.parse('https://a.example/x?y=1'),
      );
      expect(ImportarReceta.enlaceEn('sin enlace'), isNull);
    });

    test('devuelve un borrador sin guardarlo', () async {
      final web = _WebFalsa(_pagina(_sencilla));
      final r = await ImportarReceta(web: web, recetas: recetas)(
        'Receta: ${url.toString()}',
      );
      expect(r, isA<Borrador>());
      expect((r as Borrador).receta.titulo, 'Garbanzos con bacalao');
      expect(await recetas.todas(), isEmpty);
    });

    test('no descarga si el enlace ya está importado', () async {
      final guardada = await recetas.guardar(
        leerRecetaSchemaOrg(_pagina(_sencilla), url)!,
      );
      final web = _WebFalsa('');
      final r = await ImportarReceta(web: web, recetas: recetas)('$url');
      expect((r as YaImportada).receta.id, guardada.id);
      expect(web.llamadas, 0);
    });

    test('enlaces sin esquema y con signos al final', () {
      expect(
        ImportarReceta.enlaceEn('mira www.recetas.example/lentejas.')
            .toString(),
        'https://www.recetas.example/lentejas',
      );
      expect(
        ImportarReceta.enlaceEn('(https://a.example/b)').toString(),
        'https://a.example/b',
      );
      expect(ImportarReceta.enlaceEn('www'), isNull);
      expect(ImportarReceta.enlaceEn('hola www.'), isNull);
    });

    test('un enlace a un PDF o una foto se lee como fichero', () async {
      final web = _WebFalsa('');
      final pdf = await ImportarReceta(web: web, recetas: recetas)(
        'https://a.example/libro.PDF',
      );
      expect(pdf, isA<EnlaceAFichero>());
      expect((pdf as EnlaceAFichero).extension, '.pdf');
      expect(web.llamadas, 0);
      final foto = await ImportarReceta(
        web: _WebFalsa(
          '',
          error: const ErrorDescarga(
            MotivoDescarga.noEsPagina,
            tipo: 'image/jpeg; q=1',
          ),
        ),
        recetas: recetas,
      )('https://a.example/foto');
      expect((foto as EnlaceAFichero).extension, '.jpg');
      await expectLater(
        ImportarReceta(
          web: _WebFalsa(
            '',
            error: const ErrorDescarga(
              MotivoDescarga.noEsPagina,
              tipo: 'application/zip',
            ),
          ),
          recetas: recetas,
        )('https://a.example/x'),
        throwsA(isA<ErrorDominio>()),
      );
      expect(extensionDeTipo('image/heif'), '.heic');
      expect(extensionDeTipo('image/png'), '.png');
      expect(extensionDeTipo('image/webp'), '.webp');
      expect(extensionDeTipo(null), isNull);
    });

    test('cada fallo de descarga tiene su mensaje', () async {
      Future<String> mensaje(ErrorDescarga e) async {
        try {
          await ImportarReceta(
            web: _WebFalsa('', error: e),
            recetas: recetas,
          )('$url');
        } on ErrorDominio catch (x) {
          return x.mensaje;
        }
        return '';
      }

      expect(
        await mensaje(const ErrorDescarga(MotivoDescarga.noEncontrada)),
        contains('No encuentro esa dirección'),
      );
      expect(
        await mensaje(const ErrorDescarga(MotivoDescarga.sinConexion)),
        contains('conexión'),
      );
      expect(
        await mensaje(const ErrorDescarga(MotivoDescarga.tiempo)),
        contains('tarda'),
      );
      expect(
        await mensaje(const ErrorDescarga(MotivoDescarga.demasiadoGrande)),
        contains('grande'),
      );
      expect(
        await mensaje(
          const ErrorDescarga(MotivoDescarga.respuesta, codigo: 404),
        ),
        contains('no existe (error 404)'),
      );
      expect(
        await mensaje(
          const ErrorDescarga(MotivoDescarga.respuesta, codigo: 403),
        ),
        contains('no deja'),
      );
      expect(
        await mensaje(
          const ErrorDescarga(MotivoDescarga.respuesta, codigo: 503),
        ),
        contains('error 503'),
      );
      expect(
        await mensaje(
          const ErrorDescarga(MotivoDescarga.respuesta, codigo: 418),
        ),
        contains('error 418'),
      );
      expect(
        const ErrorDescarga(MotivoDescarga.noEsPagina).mensaje,
        contains('fichero'),
      );
      expect(
        const ErrorDescarga(MotivoDescarga.tiempo).toString(),
        contains('tiempo'),
      );
    });

    test('errores claros', () async {
      Future<Importacion> importar(ClienteWeb web, String texto) =>
          ImportarReceta(web: web, recetas: recetas)(texto);
      await expectLater(
        importar(_WebFalsa(''), 'hola'),
        throwsA(isA<ErrorDominio>()),
      );
      await expectLater(
        importar(_WebFalsa('', falla: true), '$url'),
        throwsA(
          isA<ErrorDominio>().having((e) => e.mensaje, 'm', contains('abrir')),
        ),
      );
      await expectLater(
        importar(_WebFalsa('<p>nada</p>'), '$url'),
        throwsA(
          isA<ErrorDominio>().having(
            (e) => e.mensaje,
            'm',
            contains('ninguna receta'),
          ),
        ),
      );
    });
  });
}
