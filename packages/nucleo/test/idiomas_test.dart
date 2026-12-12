import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

void main() {
  group('detectar idioma', () {
    test('receta inglesa', () {
      expect(
        detectarIdioma(
          'Ingredients\n2 cups of flour\nMix the flour with '
          'the eggs until smooth.',
        ).idioma,
        Idioma.en,
      );
    });

    test('ticket alemán', () {
      expect(
        detectarIdioma(
          'REWE\nMILCH 1,09\nBROT 2,49\nSUMME 3,58\nBAR 5,00\n'
          'RÜCKGELD 1,42\nMwSt',
        ).idioma,
        Idioma.de,
      );
    });

    test('francés e italiano', () {
      expect(
        detectarIdioma('Mélanger la farine avec les œufs et le lait.').idioma,
        Idioma.fr,
      );
      expect(
        detectarIdioma(
          'Unire la farina con le uova e il latte nella '
          'ciotola.',
        ).idioma,
        Idioma.it,
      );
    });

    test('español por defecto y otros alfabetos', () {
      expect(detectarIdioma('Lentejas con chorizo').idioma, Idioma.es);
      expect(detectarIdioma('').idioma, Idioma.es);
      expect(detectarIdioma('牛奶 鸡蛋 面包').idioma, Idioma.otroAlfabeto);
    });

    test('solo alimentos en otro idioma', () {
      expect(detectarIdioma('mleko\nchleb\njajka').idioma, Idioma.otroLatino);
    });
  });

  group('traducir línea', () {
    String t(String l, [Idioma i = Idioma.en]) => traducirLinea(l, i).texto;

    test('medidas inglesas a métricas o caseras', () {
      expect(t('2 cups flour'), '480 ml harina');
      expect(t('1 1/2 tbsp olive oil'), '1,5 cda. aceite de oliva');
      expect(t('8 oz butter'), '225 g mantequilla');
      expect(t('1 lb chicken breast'), '455 g pechuga de pollo');
      expect(t('2 cloves garlic'), '2 dientes de ajo');
      expect(t('½ tsp salt'), '0,5 cdta. sal');
      expect(t('5 cups water'), '1,2 l agua');
    });

    test('cabeceras y grados', () {
      expect(t('Ingredients:'), 'Ingredientes');
      expect(t('Method'), 'Elaboración');
      expect(t('Zubereitung', Idioma.de), 'Elaboración');
      expect(t('Bake at 350°F for 20 minutes'), contains('175 °C'));
    });

    test('alimentos en varios idiomas', () {
      expect(t('Milch', Idioma.de), 'leche');
      expect(t('lait entier', Idioma.fr), 'leche entera');
      expect(t('3 uova', Idioma.it), '3 huevo');
      expect(t('eggs and milk'), 'huevo y leche');
    });

    test('lo desconocido se cuenta y se deja', () {
      final l = traducirLinea('Whisk gently', Idioma.en);
      expect(l.texto, 'Whisk gently');
      expect(l.sinTraducir, 2);
      expect(l.traducida, isFalse);
    });

    test('en español no se toca', () {
      expect(t('2 tazas de harina', Idioma.es), '2 tazas de harina');
    });
  });
}
