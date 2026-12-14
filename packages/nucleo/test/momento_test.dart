import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

void main() {
  group('Momento.para (franjas del testeo 27, punto 20)', () {
    test('de madrugada es la cena del día anterior', () {
      expect(Momento.para(DateTime(2026, 12, 11, 0, 0)), Momento.cena);
      expect(Momento.para(DateTime(2026, 12, 11, 3, 59)), Momento.cena);
      expect(Dia.delMomento(DateTime(2026, 12, 11, 3, 59)), Dia(2026, 12, 10));
    });

    test('04:00-18:30 es comida, también a las 17:48', () {
      expect(Momento.para(DateTime(2026, 12, 11, 4, 0)), Momento.comida);
      expect(Momento.para(DateTime(2026, 12, 11, 17, 48)), Momento.comida);
      expect(Momento.para(DateTime(2026, 12, 11, 18, 29)), Momento.comida);
      expect(Dia.delMomento(DateTime(2026, 12, 11, 17, 48)), Dia(2026, 12, 11));
    });

    test('desde las 18:30 es cena', () {
      expect(Momento.para(DateTime(2026, 12, 11, 18, 30)), Momento.cena);
      expect(Momento.para(DateTime(2026, 12, 11, 23, 59)), Momento.cena);
    });
  });
}
