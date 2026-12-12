import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

void main() {
  group('tocaRecordar', () {
    test('se muestra cada vez más espaciado y luego cada 32', () {
      final veces = [
        for (var v = 1; v <= 130; v++)
          if (tocaRecordar(v)) v,
      ];
      expect(veces, [1, 2, 4, 8, 16, 32, 64, 96, 128]);
    });

    test('el hueco entre la 8.ª y la 9.ª vista es mayor que al principio', () {
      final veces = [
        for (var v = 1; v <= 300; v++)
          if (tocaRecordar(v)) v,
      ];
      expect(veces[8] - veces[7], greaterThan(veces[1] - veces[0]));
    });

    test('rechaza veces menores que 1', () {
      expect(() => tocaRecordar(0), throwsArgumentError);
    });
  });

  group('ultimaAnotacion', () {
    test('devuelve la última línea sin la fecha', () {
      expect(
        ultimaAnotacion('3/12: Menos sal\n10/12: Menos ajo y más horno'),
        'Menos ajo y más horno',
      );
    });

    test('sin fecha o sin nota', () {
      expect(
        ultimaAnotacion('La abuela la hacía con laurel'),
        contains('laurel'),
      );
      expect(ultimaAnotacion(null), isNull);
      expect(ultimaAnotacion('  \n '), isNull);
    });
  });
}
