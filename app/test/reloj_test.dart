@Tags(['diag'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:que_hago_de_comer/comun/reloj.dart';

void main() {
  test('al volver a primer plano el reloj se renueva y avisa', () {
    final contenedor = ProviderContainer();
    addTearDown(contenedor.dispose);
    var avisos = 0;
    contenedor.listen(relojProvider, (_, _) => avisos++);
    final antes = contenedor.read(relojProvider);
    contenedor.read(despertaresProvider.notifier).despertar();
    final despues = contenedor.read(relojProvider);
    expect(identical(antes, despues), isFalse);
    expect(avisos, 1);
    expect(
      despues.ahora().difference(DateTime.now()).inMinutes.abs(),
      lessThan(1),
    );
  });
}
