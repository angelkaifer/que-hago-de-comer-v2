import 'dart:io';
import 'dart:typed_data';

import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

import 'fakes.dart';

ResultadoLectura _leer(String fichero, {List<IngredienteBase>? catalogo}) =>
    leerRecetas(
      Documento.deTexto(File('test/corpus/$fichero').readAsStringSync()),
      catalogo: catalogo ?? const [],
    );

TipoLinea _tipo(String t) => LineaAnalizada.de(Linea(t)).tipo;

class _Web implements ClienteWeb {
  _Web(this.html);
  final String html;
  @override
  Future<String> descargar(Uri url) async => html;

  @override
  Future<Uint8List> descargarFichero(Uri url) async => Uint8List(0);
}

void main() {
  group('líneas', () {
    test('reconoce cada tipo', () {
      expect(_tipo(''), TipoLinea.vacia);
      expect(_tipo('12'), TipoLinea.ruido);
      expect(_tipo('Página 3'), TipoLinea.ruido);
      expect(_tipo('Ingredientes:'), TipoLinea.cabeceraIngredientes);
      expect(_tipo('Ingredientes para 4'), TipoLinea.cabeceraIngredientes);
      expect(_tipo('Elaboración'), TipoLinea.cabeceraPasos);
      expect(_tipo('Consejo: sírvelo templado'), TipoLinea.cabeceraNotas);
      expect(_tipo('Para 4 personas'), TipoLinea.meta);
      expect(_tipo('Tiempo: 1 h'), TipoLinea.meta);
      expect(_tipo('300 g de lentejas'), TipoLinea.ingrediente);
      expect(_tipo('- ½ cebolla'), TipoLinea.ingrediente);
      expect(_tipo('Una pizca de sal'), TipoLinea.ingrediente);
      expect(_tipo('Pimienta al gusto'), TipoLinea.ingrediente);
      expect(_tipo('Salsa: 1 cebolla, 1 tomate'), TipoLinea.ingrediente);
      expect(_tipo('1. Pica la cebolla fina'), TipoLinea.paso);
      expect(_tipo('Añade el arroz y remueve'), TipoLinea.paso);
      expect(_tipo('LENTEJAS CON CHORIZO'), TipoLinea.texto);
      expect(_tipo('COCINA DE CASA'), TipoLinea.texto);
      expect(
        _tipo('Un clásico de cuchara para los días de frío.'),
        TipoLinea.texto,
      );
    });

    test('títulos posibles', () {
      bool titulo(String t) => LineaAnalizada.de(Linea(t)).pareceTitulo;
      expect(titulo('Dorada a la espalda'), isTrue);
      expect(titulo('Merluza a la marinera'), isTrue);
      expect(titulo('Pela las patatas y córtalas'), isFalse);
      expect(titulo('Esto es una frase.'), isFalse);
    });

    test('raciones y minutos', () {
      expect(racionesEn('para 4 personas'), 4);
      expect(racionesEn('raciones: 6'), 6);
      expect(racionesEn('sin numero'), isNull);
      expect(racionesEn('para 99 personas'), isNull);
      expect(minutosEn('1 h 15 min'), 75);
      expect(minutosEn('1,5 horas'), 90);
      expect(minutosEn('45 minutos'), 45);
      expect(minutosEn('nada'), isNull);
    });
  });

  group('lector de recetas', () {
    test('separa las cinco recetas de un libro', () {
      final r = _leer('libro_cinco_recetas.txt');
      expect(r.recetas.map((x) => x.titulo), [
        'Lentejas con chorizo',
        'Merluza en salsa verde',
        'Tortilla de patatas',
        'Crema de calabacín',
        'Arroz con leche',
      ]);
      expect(r.descartado, greaterThan(0));
      final lentejas = r.recetas.first;
      expect(lentejas.raciones, 4);
      expect(lentejas.minutos, 60);
      expect(lentejas.ingredientes, hasLength(9));
      expect(lentejas.pasos, hasLength(3));
      expect(lentejas.pasos.first, contains('sofríelos en una cazuela'));
      expect(lentejas.notas, contains(startsWith('Si las dejas reposar')));
      for (final x in r.recetas) {
        expect(x.pasos.join(), isNot(contains('COCINA DE CASA')));
        expect(x.confianza, greaterThanOrEqualTo(confianzaAlta));
      }
      final crema = r.recetas[3];
      expect(crema.raciones, 4);
      expect(crema.minutos, 35);
      expect(crema.ingredientes, containsAll(['Para servir:', 'picatostes']));
      expect(r.recetas[2].pasos, hasLength(2));
      expect(r.recetas.last.dudas, ['Raciones no indicadas']);
      expect(r.recetas.last.segura, isFalse);
      expect(r.recetas[1].segura, isTrue);
    });

    test('un mensaje de WhatsApp con saludo y despedida', () {
      final r = _leer('whatsapp.txt');
      expect(r.recetas, hasLength(1));
      final a = r.recetas.single;
      expect(a.titulo, 'Albóndigas en salsa');
      expect(a.raciones, 4);
      expect(a.ingredientes, hasLength(6));
      expect(a.ingredientes.last, startsWith('Salsa:'));
      expect(a.pasos, hasLength(4));
      // Los saludos y despedidas no pasan a la nota de la casa.
      expect(a.notas, isEmpty);
      expect(r.descartado, 1);
    });

    test('un blog con migas, presentación, truco y comentarios', () {
      final r = _leer('blog.txt');
      final p = r.recetas.single;
      expect(p.titulo, 'Pollo al chilindrón');
      expect(p.raciones, 4);
      expect(p.minutos, 70);
      expect(p.ingredientes, hasLength(9));
      expect(p.ingredientes.last, startsWith('Aceite de oliva virgen extra'));
      expect(p.pasos, hasLength(4));
      expect(p.notas, [
        'Si la salsa queda muy líquida, destapa los últimos 10 minutos.',
      ]);
      expect(p.pasos.join(), isNot(contains('María')));
      final receta = p.aReceta(const []);
      expect(receta.nota, startsWith('Si la salsa'));
      expect(receta.temporada, Temporada.todoElAno);
    });

    test('una foto de libro leída con OCR', () {
      final b = _leer('ocr_libro.txt').recetas.single;
      expect(b.titulo, 'Berenjenas rellenas de carne');
      expect(b.ingredientes, containsAll(['1 cebolla', '1 diente de ajo']));
      expect(b.pasos, hasLength(4));
      expect(b.pasos.first, endsWith('ásalas 25 minutos a 180 °C.'));
      expect(b.pasos.first, contains('por la mitad a lo largo'));
      expect(b.pasos.join(), isNot(contains('COCINA DE TEMPORADA')));
    });

    test('ingredientes en una sola línea y pasos en un párrafo', () {
      final b = _leer('en_linea.txt').recetas.single;
      expect(b.ingredientes, [
        '1 yogur natural',
        '3 huevos',
        '2 medidas de harina',
        '1 medida y media de azúcar',
        '1 medida de aceite',
        '1 sobre de levadura',
      ]);
      expect(b.pasos, hasLength(4));
      expect(b.pasos.last, 'Hornea 35 minutos a 180 grados.');
    });

    test('ingredientes por apartados («Para la masa:»)', () {
      final e = _leer('subsecciones.txt').recetas.single;
      expect(e.titulo, 'Empanada gallega de atún');
      expect(e.ingredientes.first, 'Para la masa:');
      expect(e.ingredientes, contains('Para el relleno:'));
      expect(e.ingredientes, hasLength(12));
      expect(e.pasos, hasLength(4));
    });

    test('temporada sugerida por el título', () {
      expect(temporadaSugerida('Gazpacho andaluz', const []), Temporada.calor);
      expect(temporadaSugerida('Cocido madrileño', const []), Temporada.frio);
      expect(
        temporadaSugerida('Pollo con cebolla', const []),
        Temporada.todoElAno,
      );
    });

    test('una libreta sin cabeceras ni puntos', () {
      final r = _leer('libreta.txt');
      final b = r.recetas.single;
      expect(b.titulo, 'Bizcocho de yogur de la abuela');
      expect(b.ingredientes, hasLength(6));
      expect(b.pasos, hasLength(4));
      expect(b.pasos[1], startsWith('Añade el yogur'));
      expect(b.minutos, 45);
    });

    test('un texto que no es una receta', () {
      final r = _leer('no_receta.txt');
      expect(r.recetas, isEmpty);
      expect(r.descartado, greaterThan(0));
    });

    test('una lista de la compra con cantidades no es una receta', () {
      expect(_leer('lista_compra.txt').recetas, isEmpty);
    });

    test('un ticket de compra no es una receta', () {
      expect(_leer('ticket.txt').recetas, isEmpty);
    });

    test('con el catálogo, una línea sin cantidad es un ingrediente', () {
      final catalogo = [
        IngredienteBase(id: 1, nombre: 'perejil'),
        IngredienteBase(id: 2, nombre: 'huevo'),
      ];
      final r = leerRecetas(
        Documento.deTexto('''
Huevos con perejil
2 huevos
Perejil
Cuece los huevos 10 minutos y pícalos con el perejil.'''),
        catalogo: catalogo,
      );
      expect(r.recetas.single.ingredientes, ['2 huevos', 'Perejil']);
      final receta = r.recetas.single.aReceta(catalogo);
      expect(receta.ingredientes.map((l) => l.baseId), [2, 1]);
      expect(receta.grupo, GrupoPlato.huevo);
      expect(receta.alergenos, {Alergeno.huevo});
      expect(receta.alergenosRevisados, isFalse);
      expect(receta.minutos, 20);
      expect(receta.raciones, 4);
    });

    test('pasos sin ingredientes: receta dudosa', () {
      final r = leerRecetas(
        Documento.deTexto('''
Huevo frito
Calienta aceite abundante en una sartén pequeña.
Casca el huevo y fríelo echándole aceite por encima.'''),
      );
      final x = r.recetas.single;
      expect(x.titulo, 'Huevo frito');
      expect(x.confianza, lessThan(confianzaAlta));
      expect(x.dudas, contains('No encuentro la lista de ingredientes'));
    });
  });

  group('PDF con geometría', () {
    Linea l(
      String t, {
      int p = 1,
      double x = 50,
      required double y,
      double ancho = 400,
      double alto = 10,
    }) => Linea(t, pagina: p, x: x, y: y, ancho: ancho, alto: alto);

    test('títulos por tamaño de letra y cabeceras repetidas', () {
      final lineas = <Linea>[];
      for (final (p, titulo) in [
        (1, 'Gazpacho'),
        (2, 'Salmorejo cordobés'),
        (3, 'Pisto manchego'),
      ]) {
        lineas.addAll([
          l('Recetas de verano', p: p, y: 10, alto: 8),
          l(titulo, p: p, y: 40, alto: 22),
          l(
            'Una receta fresquísima que gusta a todos los de casa en julio.',
            p: p,
            y: 70,
          ),
          l('1 kg de tomates', p: p, y: 100),
          l('1 pimiento', p: p, y: 112),
          l('2 dientes de ajo', p: p, y: 124),
          l(
            'Trocea todo, tritúralo con aceite y sal y enfría dos horas',
            p: p,
            y: 150,
          ),
          l('en la nevera antes de servir el $titulo.', p: p, y: 162),
          l('$p', p: p, y: 800, alto: 8),
        ]);
      }
      final r = leerRecetas(
        Documento(
          lineas,
          imagenes: const [
            ImagenDocumento(pagina: 2, ref: 'p2-img1', area: 0.3),
            ImagenDocumento(pagina: 2, ref: 'icono', area: 0.01),
          ],
        ),
      );
      expect(r.recetas.map((x) => x.titulo), [
        'Gazpacho',
        'Salmorejo cordobés',
        'Pisto manchego',
      ]);
      expect(r.recetas[1].foto, 'p2-img1');
      expect(r.recetas[0].foto, isNull);
      expect(r.recetas[0].pasos, hasLength(1));
      expect(
        r.recetas[0].pasos.single,
        endsWith('antes de servir el Gazpacho.'),
      );
      expect(r.recetas[0].notas.single, startsWith('Una receta fresquísima'));
      expect(r.recetas[2].paginas, (3, 3));
    });

    test('lee a dos columnas', () {
      final doc = Documento([
        l('Pollo al ajillo', y: 20, ancho: 200, alto: 20),
        l('1 pollo troceado', y: 60, ancho: 200),
        l('8 dientes de ajo', y: 72, ancho: 200),
        l('1 vaso de vino blanco', y: 84, ancho: 200),
        l(
          'Dora el pollo salpimentado en una cazuela.',
          x: 320,
          y: 60,
          ancho: 200,
        ),
        l(
          'Añade los ajos y el vino y cuece 30 minutos.',
          x: 320,
          y: 72,
          ancho: 200,
        ),
        l('Sirve con patatas fritas.', x: 320, y: 84, ancho: 200),
      ]);
      expect(
        doc.enOrdenDeLectura().map((x) => x.texto).take(4).last,
        '1 vaso de vino blanco',
      );
      final x = leerRecetas(doc).recetas.single;
      expect(x.titulo, 'Pollo al ajillo');
      expect(x.ingredientes, hasLength(3));
      expect(x.pasos, hasLength(3));
      expect(x.minutos, 40);
    });

    test('título en dos líneas grandes', () {
      final x = leerRecetas(
        Documento([
          l('Intro de la sección', y: 5),
          l('Patatas a la', y: 20, alto: 20),
          l('importancia', y: 42, alto: 20),
          l('1 kg de patatas', y: 80),
          l('2 huevos', y: 92),
          l('Harina para rebozar', y: 104),
          l('Corta las patatas en rodajas, rebózalas y fríelas.', y: 130),
          l('Cuécelas en caldo 20 minutos.', y: 142),
          l('Otra línea más', y: 154),
          l('Y otra para la mediana', y: 166),
        ]),
      ).recetas.single;
      expect(x.titulo, 'Patatas a la importancia');
    });
  });

  group('HTML', () {
    test('lee una página sin datos estructurados', () {
      final doc = documentoDeHtml(
        '''
<html><head><script>var x = 1;</script><style>p{}</style></head>
<body><nav>Inicio · Recetas</nav><article>
<h1>Croquetas de jam&oacute;n</h1>
<p>Las de toda la vida, cremosas por dentro.</p>
<h2>Ingredientes</h2>
<ul><li>100 g de jamón serrano</li><li>1 litro de leche</li>
<li>100 g de harina &amp; un poco más</li><li>2 huevos</li></ul>
<h2>Preparación</h2>
<p>Haz una bechamel espesa con la harina, la mantequilla y la leche.</p>
<p>Añade el jamón picado, deja enfriar y forma las croquetas.</p>
<!-- comentario -->
</article><footer>© Web</footer></body></html>''',
        origen: 'https://ejemplo.es',
      );
      expect(doc.origen, 'https://ejemplo.es');
      expect(
        doc.lineas.map((l) => l.texto),
        isNot(contains('Inicio · Recetas')),
      );
      final x = leerRecetas(doc).recetas.single;
      expect(x.titulo, 'Croquetas de jamón');
      expect(x.ingredientes, contains('100 g de harina & un poco más'));
      expect(x.pasos, hasLength(2));
      expect(x.notas.single, startsWith('Las de toda la vida'));
    });

    test('entidades numéricas', () {
      final doc = documentoDeHtml('<p>&#241;&#xF1; &frac12; &lt;&gt;</p>');
      expect(doc.lineas.first.texto, 'ññ ½ <>');
    });
  });

  group('sugerencias', () {
    test('alérgenos con excepciones', () {
      expect(sugerirAlergenos(['200 g de harina de maíz']), isEmpty);
      expect(sugerirAlergenos(['Harina']), {Alergeno.gluten});
      expect(sugerirAlergenos(['1 lata de leche de coco']), isEmpty);
      expect(sugerirAlergenos(['100 g de panceta']), isEmpty);
      expect(
        sugerirAlergenos(['2 huevos', '50 g de queso', '6 gambas', 'Almejas']),
        {
          Alergeno.huevo,
          Alergeno.lacteos,
          Alergeno.crustaceos,
          Alergeno.moluscos,
        },
      );
    });

    test('dietas', () {
      final verdura = ['2 calabacines', '1 cebolla'];
      expect(sugerirDietas(verdura, const {}), TipoDieta.values.toSet());
      expect(sugerirDietas(['1 chorizo', 'Pan'], {Alergeno.gluten}), {
        TipoDieta.sinLactosa,
      });
      expect(sugerirDietas(['Miel', 'Yogur'], {Alergeno.lacteos}), {
        TipoDieta.vegetariana,
        TipoDieta.sinCerdo,
        TipoDieta.sinGluten,
      });
      expect(sugerirDietas(['Merluza'], {Alergeno.pescado}), {
        TipoDieta.sinCerdo,
        TipoDieta.sinGluten,
        TipoDieta.sinLactosa,
      });
    });
  });

  group('importar', () {
    late MemoriaRecetas recetas;
    setUp(() async {
      recetas = MemoriaRecetas()
        ..catalogo.addAll([
          IngredienteBase(id: 1, nombre: 'lenteja'),
          IngredienteBase(id: 2, nombre: 'chorizo'),
          IngredienteBase(id: 3, nombre: 'cebolla'),
        ]);
      await recetas.guardar(
        Receta(
          id: 0,
          titulo: 'Lentejas con chorizo',
          grupo: GrupoPlato.legumbre,
          minutos: 50,
          raciones: 4,
        ),
      );
    });

    test('LeerDocumento avisa de las que ya existen', () async {
      final encontradas = await LeerDocumento(recetas)(
        Documento.deTexto(
          File('test/corpus/libro_cinco_recetas.txt').readAsStringSync(),
        ),
      );
      expect(encontradas, hasLength(5));
      expect(encontradas.first.parecida?.titulo, 'Lentejas con chorizo');
      expect(
        encontradas.first.dudas,
        contains('Ya tienes «Lentejas con chorizo»'),
      );
      expect(encontradas.first.segura, isFalse);
      expect(encontradas.first.receta.ingredientes.first.baseId, 1);
      expect(encontradas[1].parecida, isNull);
      expect(encontradas[1].segura, isTrue);
      final estructurada = await LeerDocumento(recetas)
          .estructurada(encontradas[1].receta, foto: 'https://x/foto.jpg');
      expect(estructurada.confianza, 1);
      expect(estructurada.foto, 'https://x/foto.jpg');
    });

    const receta =
        'Chicken Tikka\n\nIngredients\n2 cups rice\n'
        '1 lb chicken breast\n2 cloves garlic\n\nMethod\n'
        'Cook the rice in plenty of salted water for twelve minutes.\n'
        'Fry the chicken with the garlic until golden and serve hot.';

    test('una receta en inglés se lee con medidas españolas', () async {
      final encontradas = await LeerDocumento(recetas)(
        Documento.deTexto(receta),
      );
      final r = encontradas.single.receta;
      expect(r.ingredientes.map((i) => i.texto), [
        '480 ml arroz',
        '455 g pechuga de pollo',
        '2 dientes de ajo',
      ]);
      // Sin traductor, las frases siguen en inglés y se avisa.
      expect(r.pasos.first, startsWith('Cook the rice'));
      expect(r.nota, contains('Traducida del inglés en parte'));
    });

    test('con traductor, todo queda en el idioma de la app', () async {
      final traductor = _TraductorFalso();
      final encontradas = await LeerDocumento(recetas, traductor: traductor)(
        Documento.deTexto(receta),
      );
      final r = encontradas.single.receta;
      expect(traductor.de, 'en');
      expect(r.titulo, 'ES: Chicken Tikka');
      expect(r.pasos.first, startsWith('ES: Cook the rice'));
      expect(r.nota, 'Traducida del inglés.');
      expect(r.ingredientes.first.texto, '480 ml arroz');
    });

    test('la receta de una web en inglés también se traduce', () async {
      final web = Receta(
        id: 0,
        titulo: 'Garlic chicken',
        grupo: GrupoPlato.carne,
        minutos: 30,
        raciones: 2,
        ingredientes: [LineaIngrediente(texto: '8 oz chicken breast')],
        pasos: const ['Fry the chicken with the garlic until golden.'],
      );
      final hecha = await LeerDocumento(
        recetas,
        traductor: _TraductorFalso(),
      ).estructurada(web);
      expect(hecha.receta.ingredientes.single.texto, '225 g pechuga de pollo');
      expect(hecha.receta.pasos.single, startsWith('ES: Fry'));
    });

    test('clasifica tickets, listas y otras cosas', () {
      final leer = LeerDocumento(recetas);
      expect(
        leer.clasificar(
          Documento.deTexto('LECHE 0,95\nPAN 1,20\nHUEVOS 2,10\nTOTAL 4,25'),
        ),
        TipoEntrada.ticket,
      );
      expect(
        leer.clasificar(Documento.deTexto('leche\npan\nhuevos\ntomates')),
        TipoEntrada.lista,
      );
      expect(
        leer.clasificar(
          Documento.deTexto(
            'Hola Marta, mañana no puedo ir a la reunión porque tengo médico.',
          ),
        ),
        TipoEntrada.otra,
      );
      expect(tipoDeEntrada('', hayRecetas: true), TipoEntrada.receta);
    });

    test('recetaParecida por título e ingredientes', () {
      Receta r(String t, List<int> b) => Receta(
        id: 0,
        titulo: t,
        grupo: GrupoPlato.otro,
        minutos: 10,
        raciones: 2,
        ingredientes: [
          for (final i in b) LineaIngrediente(texto: 'x$i', baseId: i),
        ],
      );
      final guardadas = [
        r('Lentejas estofadas', [1, 2, 3]),
        r('Pisto', [4]),
      ];
      expect(
        recetaParecida(
          r('Lentejas estofadas de casa', [1, 2, 3]),
          guardadas,
        )?.titulo,
        'Lentejas estofadas',
      );
      expect(
        recetaParecida(r('Lentejas estofadas de casa', [7]), guardadas),
        isNull,
      );
      expect(recetaParecida(r('PISTO', []), guardadas)?.titulo, 'Pisto');
    });

    test('una web sin schema.org con una o varias recetas', () async {
      const una = '''
<html><head><meta property="og:image" content="https://w.es/f.jpg"></head><body>
<h1>Huevos rellenos</h1><ul><li>6 huevos</li><li>1 lata de atún</li></ul>
<p>Cuece los huevos 10 minutos, pélalos y rellénalos con el atún.</p></body></html>''';
      final r = await ImportarReceta(web: _Web(una), recetas: recetas)(
        'https://w.es/huevos',
      );
      expect((r as Borrador).receta.titulo, 'Huevos rellenos');
      expect(r.foto, 'https://w.es/f.jpg');
      expect(r.receta.urlOrigen, 'https://w.es/huevos');
      final varias = await ImportarReceta(
        web: _Web(
          una.replaceFirst('</body>', '''
<h1>Ensalada de tomate</h1><ul><li>3 tomates</li><li>1 cebolleta</li></ul>
<p>Corta los tomates y la cebolleta y aliña con aceite y sal.</p></body>'''),
        ),
        recetas: recetas,
      )('https://w.es/menu');
      expect((varias as Varias).recetas.map((e) => e.receta.titulo), [
        'Huevos rellenos',
        'Ensalada de tomate',
      ]);
    });

    test('foto de schema.org en sus tres formas', () {
      String pagina(String image) =>
          '<script type="application/ld+json">{"@type":"Recipe","name":"X",'
          '"image":$image}</script>';
      expect(fotoDePagina(pagina('"https://a/1.jpg"')), 'https://a/1.jpg');
      expect(fotoDePagina(pagina('["https://a/2.jpg"]')), 'https://a/2.jpg');
      expect(
        fotoDePagina(pagina('{"url":"https://a/3.jpg"}')),
        'https://a/3.jpg',
      );
      expect(fotoDePagina('<p>sin foto</p>'), isNull);
      expect(
        fotoDePagina('<script type="application/ld+json">{roto</script>'),
        isNull,
      );
    });
  });
}

/// Traductor de prueba: antepone «ES: » y recuerda el idioma de origen.
class _TraductorFalso implements Traductor {
  String? de;

  @override
  Future<String?> identificar(String texto) async => null;

  @override
  Future<List<String>?> traducir(
    List<String> frases, {
    required String de,
    required String a,
  }) async {
    this.de = de;
    return [for (final f in frases) 'ES: $f'];
  }
}
