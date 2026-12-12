import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

void main() {
  group('Momento.para', () {
    test('a primera hora propone la comida', () {
      expect(Momento.para(DateTime(2026, 12, 11, 0, 0)), Momento.comida);
    });

    test('justo antes del corte sigue siendo comida', () {
      expect(Momento.para(DateTime(2026, 12, 11, 16, 59)), Momento.comida);
    });

    test('desde las 17:00 propone la cena', () {
      expect(Momento.para(DateTime(2026, 12, 11, 17, 0)), Momento.cena);
    });

    test('a última hora sigue siendo cena', () {
      expect(Momento.para(DateTime(2026, 12, 11, 23, 59)), Momento.cena);
    });
  });
}
