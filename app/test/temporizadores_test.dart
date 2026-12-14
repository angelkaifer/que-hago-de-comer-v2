@Tags(['diag'])
library;

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:que_hago_de_comer/cocina/temporizadores.dart';

void main() {
  test('cuentan contra la hora de fin, aunque la app se congele', () {
    var ahora = DateTime(2026, 12, 11, 13);
    withClock(Clock(() => ahora), () {
      final contenedor = ProviderContainer();
      addTearDown(contenedor.dispose);
      final sub = contenedor.listen(temporizadoresProvider, (_, _) {});
      addTearDown(sub.close);
      final relojes = contenedor.read(temporizadoresProvider.notifier);

      relojes.alternar(1, 'Lentejas', const Duration(minutes: 30));
      // Diez minutos en segundo plano sin un solo tic.
      ahora = ahora.add(const Duration(minutes: 10));
      expect(relojes.tic(), isEmpty);
      expect(relojes.lista.single.restante, const Duration(minutes: 20));

      // Pausa: deja de contar.
      relojes.alternar(1, 'Lentejas', const Duration(minutes: 30));
      ahora = ahora.add(const Duration(minutes: 5));
      relojes.tic();
      expect(relojes.lista.single.restante, const Duration(minutes: 20));
      expect(relojes.lista.single.enMarcha, isFalse);

      // Reanudar y pasarse: se avisa una sola vez.
      relojes.pausarTodos();
      ahora = ahora.add(const Duration(minutes: 25));
      final cumplidos = relojes.tic();
      expect(cumplidos.single.nombre, 'Lentejas');
      expect(relojes.lista.single.cumplido, isTrue);
      expect(relojes.lista.single.enMarcha, isFalse);
      expect(relojes.tic(), isEmpty);

      // Uno acabado vuelve a empezar entero.
      final otra = relojes.alternar(1, 'Lentejas', const Duration(minutes: 30));
      expect(otra.restante, const Duration(minutes: 30));
      relojes
        ..pausarTodos()
        ..quitar(1);
      expect(relojes.lista, isEmpty);
    });
  });
}
