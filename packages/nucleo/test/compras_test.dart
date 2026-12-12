import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

final _catalogo = [
  IngredienteBase(id: 1, nombre: 'leche'),
  IngredienteBase(id: 2, nombre: 'pechuga de pollo', sinonimos: ['pollo']),
  IngredienteBase(id: 3, nombre: 'tomate'),
  IngredienteBase(id: 4, nombre: 'merluza'),
];

void main() {
  group('clasificarProducto', () {
    test('separa comida, menaje, droguería y líneas que no son producto', () {
      expect(clasificarProducto('LECHE ENT 1L'), (
        DestinoLinea.gasto,
        CategoriaGasto.lacteosHuevos,
      ));
      expect(clasificarProducto('SERVILLETAS 100U'), (
        DestinoLinea.gasto,
        CategoriaGasto.menaje,
      ));
      expect(clasificarProducto('PAPEL COCINA 2R').$2, CategoriaGasto.menaje);
      expect(clasificarProducto('SARTEN 24CM').$2, CategoriaGasto.menaje);
      expect(clasificarProducto('CUBIERTOS 24P').$2, CategoriaGasto.menaje);
      expect(clasificarProducto('DETERGENTE LIQ').$1, DestinoLinea.drogueria);
      expect(clasificarProducto('BOLSAS BASURA').$1, DestinoLinea.drogueria);
      expect(clasificarProducto('TOTAL').$1, DestinoLinea.ninguno);
      expect(clasificarProducto('').$1, DestinoLinea.ninguno);
    });

    test('gana la palabra más larga y respeta el inicio de palabra', () {
      expect(clasificarProducto('TOMATE FRITO').$2, CategoriaGasto.despensa);
      expect(clasificarProducto('TOMATE PERA').$2, CategoriaGasto.frutaVerdura);
      expect(clasificarProducto('AGUACATE').$2, CategoriaGasto.frutaVerdura);
      expect(clasificarProducto('AGUA MINERAL').$2, CategoriaGasto.bebidas);
      expect(clasificarProducto('GELATINA FRESA').$1, DestinoLinea.gasto);
      expect(
        clasificarProducto('MERLUZA CONGELADA').$2,
        CategoriaGasto.congelados,
      );
      expect(clasificarProducto('COSA RARA').$2, CategoriaGasto.otros);
    });

    test('un ingrediente reconocido nunca es droguería', () {
      expect(
        clasificarProducto('LIMPIA POLLO', baseId: 2).$1,
        DestinoLinea.gasto,
      );
    });
  });

  group('leerTicket', () {
    test('lee precios, quita totales y une precios sueltos', () {
      const texto = '''
MERCADONA S.A.
LECHE ENT 1L 0,95
PECHUGA POLLO
4,50
DETERGENTE 3,20
SERVILLETAS 1,10 €
TOTAL 9,75
TARJETA 9,75
''';
      final todas = leerTicket(texto, _catalogo);
      final lineas = [...todas.where((l) => !l.revisar)];
      expect(lineas.map((l) => l.texto), [
        'LECHE ENT 1L',
        'PECHUGA POLLO',
        'DETERGENTE',
        'SERVILLETAS',
      ]);
      expect(lineas[0].importe, 0.95);
      expect(lineas[0].baseId, 1);
      expect(lineas[1].importe, 4.5);
      expect(lineas[1].categoria, CategoriaGasto.carne);
      expect(lineas[2].destino, DestinoLinea.drogueria);
      expect(lineas[3].categoria, CategoriaGasto.menaje);
      // Nada se pierde en silencio: lo que no es producto, a los datos.
      final ticket = analizarTicket(texto, _catalogo);
      expect(ticket.datos, ['MERCADONA S.A.', 'TOTAL 9,75', 'TARJETA 9,75']);
      expect(ticket.tienda, 'MERCADONA S.A.');
      expect(ticket.total, 9.75);
      expect(ticket.cuadra, isTrue);
      expect(ticket.moneda, 'EUR');

      final gastos = gastosDeTicket(todas, Dia(2026, 12, 10));
      expect(gastos.map((g) => g.importe), [0.95, 4.5, 1.1]);
    });

    test('teléfono, fecha y operación van a los datos; lee las unidades', () {
      const texto = '''
TELEFONO: 964234
22/03/2022 19:07 OP
2 AGUA MINERAL 0,90
1C COLOMBIA ALU 3,15
''';
      final lineas = leerTicket(texto, _catalogo);
      final productos = [...lineas.where((l) => !l.revisar)];
      expect(productos.map((l) => (l.texto, l.unidades, l.importe)), [
        ('AGUA MINERAL', 2, 0.9),
        ('COLOMBIA ALU', 1, 3.15),
      ]);
      final ticket = analizarTicket(texto, _catalogo, hoy: Dia(2026, 12, 11));
      expect(ticket.datos, ['TELEFONO: 964234', '22/03/2022 19:07 OP']);
      expect(ticket.fecha, Dia(2022, 3, 22));
      expect(ticket.tienda, isNull);
      expect(ticket.total, isNull);
    });

    test('rehace los renglones juntando lo que está a la misma altura', () {
      // El OCR devuelve primero la columna de nombres y luego la de precios.
      final texto = renglonesDeTicket(const [
        Linea('2 AGUA MINERAL', x: 10, y: 100, alto: 20),
        Linea('LECHE ENT 1L', x: 10, y: 130, alto: 20),
        Linea('0,90', x: 300, y: 102, alto: 20),
        Linea('0,95', x: 300, y: 131, alto: 20),
      ]);
      expect(texto, '2 AGUA MINERAL 0,90\nLECHE ENT 1L 0,95');
      expect(renglonesDeTicket(const [Linea('A'), Linea('B')]), 'A\nB');
    });

    test('las correcciones de la casa mandan', () {
      final lineas = leerTicket(
        'MERCADONA S.A.\nLIMPIA CRISTALES 2,00',
        _catalogo,
        aprendido: {
          claveTicket('MERCADONA S.A.'): (
            destino: DestinoLinea.ninguno,
            categoria: CategoriaGasto.otros,
          ),
          claveTicket('LIMPIA CRISTALES'): (
            destino: DestinoLinea.gasto,
            categoria: CategoriaGasto.menaje,
          ),
        },
      );
      expect(lineas.single.categoria, CategoriaGasto.menaje);
      expect(lineas.single.copiar(importe: 3).importe, 3);
      expect(
        lineas.single
            .copiar(
              destino: DestinoLinea.drogueria,
              categoria: CategoriaGasto.otros,
            )
            .destino,
        DestinoLinea.drogueria,
      );
    });

    test('claveTicket ignora cifras y tildes', () {
      expect(claveTicket('LECHE ENT 1L'), claveTicket('Leche ent 6L'));
      expect(claveTicket('Plátano 1,2kg'), 'platano kg');
    });
  });

  group('gasto', () {
    final dic = Dia(2026, 12, 3);
    final nov = Dia(2026, 11, 20);
    Gasto g(Dia dia, double importe, CategoriaGasto c, {int? baseId}) => Gasto(
      id: 0,
      dia: dia,
      texto: 'x',
      categoria: c,
      importe: importe,
      baseId: baseId,
    );

    test('resume por partida y compara con el mes anterior', () {
      final gastos = [
        g(dic, 10, CategoriaGasto.carne),
        g(dic, 4, CategoriaGasto.frutaVerdura),
        g(dic, 6, CategoriaGasto.carne),
        g(nov, 10, CategoriaGasto.carne),
        Gasto(
          id: 0,
          dia: dic,
          texto: 'leche',
          categoria: CategoriaGasto.lacteosHuevos,
          importe: 1,
          tipo: TipoGasto.merma,
        ),
      ];
      final r = resumirGasto(gastos, 2026, 12);
      expect(r.total, 20);
      expect(r.porCategoria.keys.first, CategoriaGasto.carne);
      expect(r.porCategoria[CategoriaGasto.carne], 16);
      expect(r.totalAnterior, 10);
      expect(r.variacion, 1);
      expect(r.mermas, 1);
      expect(resumirGasto(gastos, 2026, 11).variacion, isNull);
      expect(
        resumirGasto(
          [g(Dia(2025, 12, 1), 5, CategoriaGasto.pan)],
          2026,
          1,
        ).totalAnterior,
        5,
      );
    });

    test('la merma se valora al último precio pagado', () {
      final precios = ultimosPrecios([
        g(nov, 1.2, CategoriaGasto.lacteosHuevos, baseId: 1),
        g(dic, 0.95, CategoriaGasto.lacteosHuevos, baseId: 1),
        g(dic, 3, CategoriaGasto.otros),
      ]);
      expect(precios, {1: 0.95});
      final merma = mermaDe(_catalogo.first, precios, dic)!;
      expect(merma.importe, 0.95);
      expect(merma.tipo, TipoGasto.merma);
      expect(merma.categoria, CategoriaGasto.lacteosHuevos);
      expect(mermaDe(_catalogo[2], precios, dic), isNull);
    });

    test('no admite importes negativos ni texto vacío', () {
      expect(
        () => g(dic, -1, CategoriaGasto.otros),
        throwsA(isA<ErrorDominio>()),
      );
      expect(
        () => Gasto(
          id: 0,
          dia: dic,
          texto: ' ',
          categoria: CategoriaGasto.otros,
          importe: 1,
        ),
        throwsA(isA<ErrorDominio>()),
      );
    });
  });

  group('lista de la compra', () {
    test('reconoce sección e ingrediente y no repite', () {
      final leche = articuloDeTexto('Leche', _catalogo);
      expect(leche.seccion, CategoriaGasto.lacteosHuevos);
      expect(leche.baseId, 1);
      final nuevos = sinRepetir(
        [leche],
        [
          articuloDeTexto('leche entera', _catalogo),
          articuloDeTexto('Servilletas', _catalogo),
          articuloDeTexto('servilletas', _catalogo),
          articuloDeTexto('tomates', _catalogo, origen: OrigenLista.receta),
        ],
      );
      expect(nuevos.map((a) => a.texto), ['Servilletas', 'tomates']);
      expect(nuevos.last.origen, OrigenLista.receta);
      // Lo que ya está en el carro no bloquea volver a apuntarlo.
      expect(sinRepetir([leche.marcar(comprado: true)], [leche]), hasLength(1));
    });

    test('ordena por secciones y deja lo comprado al final', () {
      final lista = ordenarParaTienda([
        articuloDeTexto('servilletas', _catalogo),
        articuloDeTexto('tomate', _catalogo).marcar(comprado: true),
        articuloDeTexto('yogures', _catalogo),
        articuloDeTexto('manzanas', _catalogo),
        articuloDeTexto('leche', _catalogo),
      ]);
      expect(lista.map((a) => a.texto), [
        'manzanas',
        'leche',
        'yogures',
        'servilletas',
        'tomate',
      ]);
    });
  });

  group('separarArticulos', () {
    test('parte lo dictado sin comas si cada parte es un producto', () {
      expect(separarArticulos('carne servilletas', _catalogo), [
        'carne',
        'servilletas',
      ]);
      expect(separarArticulos('leche tomates merluza', _catalogo), [
        'leche',
        'tomates',
        'merluza',
      ]);
      expect(separarArticulos('Pollo y huevos; pan\ndetergente', _catalogo), [
        'Pollo',
        'huevos',
        'pan',
        'detergente',
      ]);
    });

    test('saca los productos y deja aparte lo que no reconoce', () {
      expect(separarArticulos('Carne servilleta turbo tres mil', _catalogo), [
        'Carne',
        'servilleta',
        'turbo tres mil',
      ]);
      expect(
        separarArticulos(
          'Arroz el perro huesudo tomate que no para de ladrar',
          _catalogo,
        ),
        ['Arroz', 'el perro huesudo', 'tomate', 'que no para de ladrar'],
      );
    });

    test('lo largo o desconocido va sin sección, salvo si se aprendió', () {
      expect(
        articuloDeTexto('que no para de ladrar', _catalogo).seccion,
        CategoriaGasto.otros,
      );
      expect(
        articuloDeTexto('turbo tres mil', _catalogo).seccion,
        CategoriaGasto.otros,
      );
      expect(
        articuloDeTexto(
          'turbo tres mil',
          _catalogo,
          aprendidas: {claveTicket('turbo tres mil'): CategoriaGasto.menaje},
        ).seccion,
        CategoriaGasto.menaje,
      );
    });

    test('deja enteros los nombres compuestos o desconocidos', () {
      expect(separarArticulos('pechuga de pollo', _catalogo), [
        'pechuga de pollo',
      ]);
      expect(separarArticulos('2 kg patatas', _catalogo), ['2 kg patatas']);
      expect(separarArticulos('leche entera', _catalogo), ['leche entera']);
      expect(separarArticulos('leche', _catalogo), ['leche']);
      expect(separarArticulos(' , ', _catalogo), isEmpty);
    });
  });
  group('tickets de cualquier sitio', () {
    test('ticket inglés: se traduce, en libras y con descuento', () {
      const texto = '''
TESCO
Superstore Main Street
WHOLE MILK 2L 1.45
CHICKEN BREAST 4.50
Clubcard saving -0.50
TOMATOES 0.456 kg
0.456 kg @ £2.20/kg 1.00
TOTAL £6.45
VISA £6.45
VAT NO 220430231
''';
      final ticket = analizarTicket(texto, _catalogo, hoy: Dia(2026, 12, 11));
      expect(ticket.idioma, Idioma.en);
      expect(ticket.moneda, 'GBP');
      expect(ticket.tienda, 'TESCO');
      final productos = [...ticket.lineas.where((l) => !l.revisar)];
      expect(productos.map((l) => (l.texto, l.importe, l.baseId)), [
        ('leche entera 2L', 1.45, 1),
        ('pechuga de pollo', 4.0, 2),
        ('tomate 0.456 kg', 1.0, 3),
      ]);
      expect(productos.first.original, 'WHOLE MILK 2L');
      expect(ticket.total, 6.45);
      expect(ticket.cuadra, isTrue);
      expect(ticket.datos, contains('VAT NO 220430231'));
    });

    test('ticket alemán con fecha y suma que no cuadra', () {
      const texto = '''
REWE Markt GmbH
MILCH 1,09
BROT 2,49
SUMME 4,58
BAR 5,00
RÜCKGELD 0,42
Datum 21.11.26
''';
      final ticket = analizarTicket(texto, _catalogo, hoy: Dia(2026, 12, 11));
      expect(ticket.idioma, Idioma.de);
      expect(ticket.moneda, 'EUR');
      expect(ticket.fecha, Dia(2026, 11, 21));
      final productos = [...ticket.lineas.where((l) => !l.revisar)];
      expect(productos.map((l) => l.texto), ['leche', 'pan']);
      expect(ticket.total, 4.58);
      expect(ticket.diferencia, 1.0);
      expect(ticket.cuadra, isFalse);
    });

    test('lo extranjero que no se reconoce va a revisar, no se pierde', () {
      const texto =
          'the shop\nTHANK YOU\nFLORP WIDGET 3.00\nTOTAL 3.00\n'
          'CASH 5.00\nCHANGE 2.00';
      final ticket = analizarTicket(texto, _catalogo);
      expect(ticket.idioma, Idioma.en);
      final revisar = ticket.lineas.where((l) => l.revisar).toList();
      expect(revisar.single.texto, 'FLORP WIDGET');
      expect(revisar.single.importe, 3.0);
    });

    test('importes con separador de miles y fecha futura descartada', () {
      final ticket = analizarTicket(
        'TELEVISOR 1.234,56\n01/01/2030\n',
        _catalogo,
        hoy: Dia(2026, 12, 11),
      );
      expect(ticket.lineas.first.importe, 1234.56);
      expect(ticket.fecha, isNull);
    });
  });
}
