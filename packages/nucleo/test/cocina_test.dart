import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

void main() {
  group('separarCantidad', () {
    test('entiende cantidades mixtas con fracción', () {
      expect(separarCantidad('1½ cdas. de aceite'), (
        cantidad: '1½ cdas.',
        nombre: 'aceite',
      ));
      expect(escalarIngrediente('1½ vasos de agua', 2), '3 vasos de agua');
      expect(separarCantidad('½ cdta. de pimentón'), (
        cantidad: '½ cdta.',
        nombre: 'pimentón',
      ));
    });

    test('cantidad con unidad y «de»', () {
      expect(separarCantidad('700 g de patatas'), (
        cantidad: '700 g',
        nombre: 'patatas',
      ));
      expect(separarCantidad('2 dientes de ajo'), (
        cantidad: '2 dientes',
        nombre: 'ajo',
      ));
      expect(separarCantidad('1,5 l de caldo'), (
        cantidad: '1,5 l',
        nombre: 'caldo',
      ));
      expect(separarCantidad('½ vaso de vino blanco'), (
        cantidad: '½ vaso',
        nombre: 'vino blanco',
      ));
    });

    test('cantidad sin unidad', () {
      expect(separarCantidad('6 huevos'), (cantidad: '6', nombre: 'huevos'));
      expect(separarCantidad('1 cebolla (opcional)'), (
        cantidad: '1',
        nombre: 'cebolla (opcional)',
      ));
    });

    test('sin cantidad o solo número', () {
      expect(separarCantidad(' Sal '), (cantidad: '', nombre: 'Sal'));
      expect(separarCantidad('3'), (cantidad: '', nombre: '3'));
      expect(separarCantidad('gambas al gusto'), (
        cantidad: '',
        nombre: 'gambas al gusto',
      ));
    });
  });

  group('duracionEnPaso', () {
    test('minutos, rangos y segundos', () {
      expect(
        duracionEnPaso('Póchalas unos 20 minutos.'),
        const Duration(minutes: 20),
      );
      expect(duracionEnPaso('Hornea 5 min'), const Duration(minutes: 5));
      expect(
        duracionEnPaso('Cuece 15-20 minutos'),
        const Duration(minutes: 20),
      );
      expect(duracionEnPaso('Deja 2 o 3 minutos'), const Duration(minutes: 3));
      expect(duracionEnPaso('Bate 30 segundos'), const Duration(seconds: 30));
      expect(duracionEnPaso('Reposa 1,5 minutos'), const Duration(seconds: 90));
    });

    test('horas en palabras', () {
      expect(duracionEnPaso('Cuece una hora'), const Duration(hours: 1));
      expect(
        duracionEnPaso('Guisa 1 hora y media'),
        const Duration(minutes: 90),
      );
      expect(
        duracionEnPaso('Deja media hora en la nevera'),
        const Duration(minutes: 30),
      );
      expect(duracionEnPaso('Asa cinco minutos'), const Duration(minutes: 5));
    });

    test('sin tiempo', () {
      expect(duracionEnPaso('Bate los huevos con sal.'), isNull);
      expect(duracionEnPaso('Añade 2 huevos'), isNull);
      expect(duracionEnPaso('Espera 0 minutos'), isNull);
    });
  });

  group('ingredientesDelPaso', () {
    const ingredientes = [
      '700 g de patatas',
      '6 huevos',
      '1 cebolla (opcional)',
      '200 ml de aceite de oliva virgen extra',
      'Sal',
      'Pimientos rojos',
    ];

    test('singular, plural y tildes', () {
      expect(
        ingredientesDelPaso(
          'Pela las patatas y pica la cebolla.',
          ingredientes,
        ),
        [0, 2],
      );
      expect(ingredientesDelPaso('Bate el huevo con la sal.', ingredientes), [
        1,
        4,
      ]);
      expect(ingredientesDelPaso('Póchalas en el ACEITE.', ingredientes), [3]);
      expect(ingredientesDelPaso('Asa el pimiento.', ingredientes), [5]);
    });

    test('no confunde palabras que empiezan igual', () {
      expect(ingredientesDelPaso('Sirve con salsa.', ingredientes), isEmpty);
      expect(ingredientesDelPaso('Sirve caliente.', const ['2']), isEmpty);
    });
  });
}
