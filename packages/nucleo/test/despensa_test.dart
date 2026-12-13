import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

import 'fakes.dart';

final hoy = Dia(2026, 12, 10);

final catalogo = [
  IngredienteBase(id: 1, nombre: 'sal', basico: true),
  IngredienteBase(id: 2, nombre: 'merluza'),
  IngredienteBase(id: 3, nombre: 'huevo'),
  IngredienteBase(id: 4, nombre: 'lenteja', sinonimos: ['lentejas']),
  IngredienteBase(id: 5, nombre: 'pollo', sinonimos: ['pechuga de pollo']),
  IngredienteBase(id: 6, nombre: 'tomate'),
];

Receta receta(int id, List<int> bases) => Receta(
  id: id,
  titulo: 'R$id',
  grupo: GrupoPlato.otro,
  minutos: 10,
  raciones: 2,
  ingredientes: [
    for (final b in bases) LineaIngrediente(texto: 'x', baseId: b),
  ],
);

ArticuloDespensa tengo(int base, int haceDias, {double? confianza}) =>
    ArticuloDespensa(
      baseId: base,
      estado: EstadoDespensa.tengo,
      fecha: hoy.sumar(-haceDias),
      fuente: FuenteDespensa.ticket,
      confianza: confianza,
    );

void main() {
  test('vida útil por tipo de ingrediente', () {
    expect(vidaUtilDias(catalogo[0]), 365);
    expect(vidaUtilDias(catalogo[1]), 2);
    expect(vidaUtilDias(catalogo[2]), 25);
    expect(vidaUtilDias(catalogo[3]), 180);
  });

  test('la confianza fuera de rango es un error', () {
    expect(
      () => ArticuloDespensa(
        baseId: 1,
        estado: EstadoDespensa.tengo,
        fecha: hoy,
        confianza: 2,
      ),
      throwsA(isA<ErrorDominio>()),
    );
  });

  group('DespensaProbable', () {
    final d = DespensaProbable(
      articulos: [
        ArticuloDespensa(
          baseId: 1,
          estado: EstadoDespensa.siempre,
          fecha: hoy.sumar(-400),
          fuente: FuenteDespensa.arranque,
        ),
        tengo(2, 2),
        tengo(3, 0),
        ArticuloDespensa(
          baseId: 4,
          estado: EstadoDespensa.noTengo,
          fecha: hoy.sumar(-1),
        ),
        ArticuloDespensa(
          baseId: 5,
          estado: EstadoDespensa.noTengo,
          fecha: hoy.sumar(-10),
        ),
        tengo(99, 0),
      ],
      catalogo: catalogo,
      hoy: hoy,
    );

    test('probabilidad con olvido', () {
      expect(d.probabilidad(1), 0.95);
      expect(d.probabilidad(2), closeTo(0.5, 1e-9));
      expect(d.probabilidad(3), 1);
      expect(d.probabilidad(4), 0);
      // «No tengo» de hace más de lo que dura: ya no es seguro.
      expect(d.probabilidad(5), 0.2);
      expect(d.probabilidad(6), isNull);
      expect(d.probabilidad(99), isNull);
      expect(d.conocidos, containsAll([1, 2, 3, 4, 5]));
      expect(d.articulo(3)!.fuente, FuenteDespensa.ticket);
    });

    test('certeza, cobertura y lo que falta', () {
      expect(d.certeza(1), Certeza.segura);
      expect(d.certeza(2), Certeza.dudosa);
      expect(d.certeza(4), Certeza.falta);
      expect(d.certeza(6), Certeza.falta);
      expect(d.cobertura(receta(1, [1, 3])), closeTo(0.975, 1e-9));
      expect(d.cobertura(receta(2, [])), isNull);
      expect(d.faltan(receta(3, [1, 2, 4, 6])), unorderedEquals([4, 6]));
    });

    test('pregunta por la duda que más recetas desbloquea', () {
      final otra = DespensaProbable(
        articulos: [tengo(2, 2), tengo(6, 4), tengo(5, 2)],
        catalogo: catalogo,
        hoy: hoy,
      );
      // tomate (0,71) es segura; merluza 0,5 y pollo 0,71 → solo merluza
      // y pollo… pollo a 2 días de 4 = 0,707 → segura.
      expect(
        otra.pregunta([
          receta(1, [2, 6]),
          receta(2, [2]),
        ]),
        2,
      );
      expect(
        otra.pregunta([
          receta(1, [6]),
        ]),
        isNull,
      );
      final empate = DespensaProbable(
        articulos: [tengo(2, 1), tengo(3, 25)],
        catalogo: catalogo,
        hoy: hoy,
      );
      // merluza 0,707 (segura); huevo 0,5 (dudosa).
      expect(
        empate.pregunta([
          receta(1, [2, 3]),
        ]),
        3,
      );
      final dos = DespensaProbable(
        articulos: [tengo(2, 2), tengo(3, 25, confianza: 0.9)],
        catalogo: catalogo,
        hoy: hoy,
      );
      // Ambas dudosas y en una receta: gana la más cercana a 0,5.
      expect(
        dos.pregunta([
          receta(1, [3, 2]),
        ]),
        2,
      );
    });

    test('al cocinar, lo que no es «siempre» pasa a «quizá queda»', () {
      final cambios = trasCocinar(receta(1, [1, 3]), d, hoy);
      expect(cambios.single.baseId, 3);
      expect(cambios.single.confianza, 0.3);
      expect(cambios.single.fuente, FuenteDespensa.cocinado);
    });
  });

  test('ingredientes en una compra dictada o en un ticket', () {
    expect(
      ingredientesEnCompra('He comprado pollo, tomates y huevos', catalogo),
      {5, 6, 3},
    );
    expect(
      ingredientesEnCompra(
        'MERCADONA\nHUEVOS L 12 2,35\nPECHUGA DE POLLO 4,10\nDETERGENTE 3,00\n',
        catalogo,
      ),
      {3, 5},
    );
    expect(ingredientesEnCompra('', catalogo), isEmpty);
  });

  group('GestionarDespensa', () {
    late MemoriaDespensa despensa;
    late MemoriaRecetas recetas;
    late GestionarDespensa caso;

    setUp(() {
      despensa = MemoriaDespensa();
      recetas = MemoriaRecetas()..catalogo.addAll(catalogo);
      caso = GestionarDespensa(despensa: despensa, recetas: recetas);
    });

    test('fijar «siempre» sustituye la lista anterior', () async {
      await caso.fijarSiempre({1, 4}, hoy);
      await caso.fijarSiempre({1, 3}, hoy);
      final estado = await caso.hoy(hoy);
      expect(estado.siempre.map((b) => b.id), [3, 1]);
      expect(despensa.datos.containsKey(4), isFalse);
    });

    test('la compra marca «tengo» sin tocar lo que es «siempre»', () async {
      await caso.fijarSiempre({3}, hoy);
      final vistos = await caso.apuntarCompra(
        'PECHUGA DE POLLO 4,50\nHUEVOS L 12 2,10\nTOMATE PERA',
        hoy,
        ticket: true,
      );
      expect(vistos.map((b) => b.nombre), ['huevo', 'pollo', 'tomate']);
      expect(despensa.datos[3]!.estado, EstadoDespensa.siempre);
      expect(despensa.datos[5]!.fuente, FuenteDespensa.ticket);
      final estado = await caso.hoy(hoy);
      expect(estado.con(Certeza.segura).map((b) => b.id), [3, 5, 6]);
    });

    test('responder a la pregunta y cocinar', () async {
      await caso.apuntarCompra('pollo, merluza', hoy);
      await caso.responder(2, hay: false, hoy: hoy);
      expect((await caso.hoy(hoy)).con(Certeza.falta).single.id, 2);
      final r = await recetas.guardar(receta(0, [1, 5]));
      await caso.cocinada(r.id, hoy);
      expect(despensa.datos[5]!.confianza, 0.3);
      expect((await caso.hoy(hoy)).con(Certeza.dudosa).single.id, 5);
      await caso.olvidar(5);
      expect(despensa.datos.containsKey(5), isFalse);
    });

    test('fijar «no tengo» marca, sustituye y se revierte', () async {
      await caso.fijarNoTengo({3, 4}, hoy);
      var estado = await caso.hoy(hoy);
      expect(estado.noTengo.map((b) => b.id), [3, 4]);
      expect(estado.con(Certeza.falta).map((b) => b.id), containsAll([3, 4]));
      // Desmarcar el 4 lo olvida: vuelve a saberse por compras/cocina.
      await caso.fijarNoTengo({3}, hoy);
      estado = await caso.hoy(hoy);
      expect(estado.noTengo.map((b) => b.id), [3]);
      expect(despensa.datos.containsKey(4), isFalse);
      // Y una compra posterior lo devuelve a «tengo».
      await caso.apuntarCompra('huevo', hoy);
      expect(despensa.datos[3]!.estado, EstadoDespensa.tengo);
    });

    test('sin datos de despensa, cocinar no inventa existencias', () async {
      final r = await recetas.guardar(receta(0, [5]));
      await caso.cocinada(r.id, hoy);
      expect((await caso.hoy(hoy)).vacia, isTrue);
    });
  });
}
