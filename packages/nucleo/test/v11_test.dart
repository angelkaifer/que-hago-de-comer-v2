import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

import 'fakes.dart';

void main() {
  group('escalarIngrediente', () {
    test('escala enteros, decimales y fracciones', () {
      expect(escalarIngrediente('400 g de lentejas', 0.5), '200 g de lentejas');
      expect(escalarIngrediente('1,5 kg de patatas', 2), '3 kg de patatas');
      expect(escalarIngrediente('3 huevos', 0.5), '1½ huevos');
      expect(escalarIngrediente('1/2 vaso de vino', 2), '1 vaso de vino');
      expect(escalarIngrediente('½ cebolla', 3), '1½ cebollas');
      expect(escalarIngrediente('2.5 l de agua', 1), '2.5 l de agua');
      expect(escalarIngrediente('8 dientes de ajo', 1.5), '12 dientes de ajo');
    });

    test('escribe como en la cocina: fracciones, gramos y singular', () {
      expect(escalarIngrediente('1 cebolla', 0.5), '½ cebolla');
      expect(escalarIngrediente('1 cebolla morada', 2), '2 cebollas moradas');
      expect(
        escalarIngrediente('2 patatas medianas (800 g)', 0.5),
        '1 patata mediana (400 g)',
      );
      expect(
        escalarIngrediente('1 coliflor (1,2 kg)', 0.5),
        '½ coliflor (600 g)',
      );
      expect(
        escalarIngrediente('2 calabacines (800 g cada uno)', 0.5),
        '1 calabacín (800 g cada uno)',
      );
      expect(escalarIngrediente('2 limones', 0.5), '1 limón');
      expect(escalarIngrediente('1 limón', 2), '2 limones');
      expect(escalarIngrediente('2 pimientos verdes', 0.5), '1 pimiento verde');
      expect(escalarIngrediente('4 nueces', 0.25), '1 nuez');
      expect(
        escalarIngrediente('1,5 l de agua fría', 0.5),
        '750 ml de agua fría',
      );
      expect(escalarIngrediente('1 kg de patatas', 0.4), '400 g de patatas');
      expect(escalarIngrediente('125 g de harina', 0.5), '65 g de harina');
      expect(escalarIngrediente('2 cdas. de aceite', 0.5), '1 cdas. de aceite');
      expect(escalarIngrediente('1 huevo', 0.1), '¼ huevo');
      expect(escalarIngrediente('3 huevos', 1 / 3 * 2), '2 huevos');
      expect(escalarIngrediente('1 vaso de vino', 1 / 3), '⅓ vaso de vino');
    });

    test('deja igual las líneas sin cantidad o con fracción inválida', () {
      expect(escalarIngrediente('Sal', 2), 'Sal');
      expect(escalarIngrediente('Aceite de oliva', 0.5), 'Aceite de oliva');
      expect(escalarIngrediente('1/0 raro', 2), '1/0 raro');
    });
  });

  group('Pesos.conDias', () {
    test('cambia solo las ventanas', () {
      final p = Pesos.porDefecto.conDias(plato: 14, grupo: 0);
      expect(p.diasPlatoReciente, 14);
      expect(p.diasGrupoRepetido, 0);
      expect(p.platoReciente, Pesos.porDefecto.platoReciente);
      expect(
        p.dietaRelajadaIncumplida,
        Pesos.porDefecto.dietaRelajadaIncumplida,
      );
    });

    test('rechaza valores fuera de rango', () {
      expect(
        () => Pesos.porDefecto.conDias(plato: 31, grupo: 2),
        throwsA(isA<ErrorDominio>()),
      );
      expect(
        () => Pesos.porDefecto.conDias(plato: 7, grupo: -1),
        throwsA(isA<ErrorDominio>()),
      );
    });
  });

  group('dietas con fechas', () {
    final lunes = Dia(2026, 12, 7);
    final domingo = Dia(2026, 12, 13);

    test('vigenteEn respeta los extremos y los abiertos', () {
      final d = Dieta(tipo: TipoDieta.vegana, desde: lunes, hasta: domingo);
      expect(d.vigenteEn(lunes), isTrue);
      expect(d.vigenteEn(domingo), isTrue);
      expect(d.vigenteEn(lunes.sumar(-1)), isFalse);
      expect(d.vigenteEn(domingo.sumar(1)), isFalse);
      expect(
        Dieta(tipo: TipoDieta.vegana, desde: lunes).vigenteEn(Dia(2030, 1, 1)),
        isTrue,
      );
      expect(Dieta(tipo: TipoDieta.vegana).vigenteEn(lunes), isTrue);
      expect(
        Dieta(tipo: TipoDieta.vegana, desde: lunes),
        isNot(Dieta(tipo: TipoDieta.vegana)),
      );
    });

    test('no puede terminar antes de empezar', () {
      expect(
        () => Dieta(tipo: TipoDieta.vegana, desde: domingo, hasta: lunes),
        throwsA(isA<ErrorDominio>()),
      );
    });

    test('fuera de fechas no filtra al proponer ni al apuntar', () async {
      final comensales = MemoriaComensales();
      final recetas = MemoriaRecetas();
      final comidas = MemoriaComidas();
      await comensales.guardar(
        Comensal(
          id: 0,
          nombre: 'Ana',
          dietas: [
            Dieta(
              tipo: TipoDieta.vegetariana,
              desde: Dia(2026, 12, 1),
              hasta: Dia(2026, 12, 10),
            ),
          ],
        ),
      );
      final carne = await recetas.guardar(receta(0, grupo: GrupoPlato.carne));
      Future<ResultadoPropuestas> pedir(DateTime ahora) => PedirPropuestas(
        reloj: RelojFijo(ahora),
        comensales: comensales,
        recetas: recetas,
        gustos: MemoriaGustos(),
        comidas: comidas,
      )(presentes: {1});
      expect((await pedir(DateTime(2026, 12, 9, 13))).propuestas, isEmpty);
      expect(
        (await pedir(DateTime(2026, 12, 11, 13))).propuestas,
        hasLength(1),
      );

      final apuntar = RegistrarComida(
        comensales: comensales,
        recetas: recetas,
        comidas: comidas,
      );
      await expectLater(
        apuntar(
          dia: Dia(2026, 12, 9),
          momento: Momento.comida,
          recetaId: carne.id,
          presentes: {1},
        ),
        throwsA(isA<ErrorDominio>()),
      );
      await apuntar(
        dia: Dia(2026, 12, 11),
        momento: Momento.comida,
        recetaId: carne.id,
        presentes: {1},
      );
    });
  });
}
