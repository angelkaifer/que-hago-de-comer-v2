import 'dart:io';

import 'package:test/test.dart';

/// Vigila la regla de arquitectura: el núcleo no depende de nada externo.
void main() {
  test('el núcleo no declara Flutter, drift ni clientes HTTP', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final prohibido in ['flutter', 'drift', 'sqlite3', 'http:', 'dio']) {
      expect(
        RegExp('^\\s+$prohibido', multiLine: true).hasMatch(pubspec),
        isFalse,
        reason: 'nucleo/pubspec.yaml no puede depender de $prohibido',
      );
    }
  });

  test('ningún fichero del núcleo llama a DateTime.now()', () {
    final ficheros = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final fichero in ficheros) {
      final codigo = fichero.readAsLinesSync().where(
        (linea) => !linea.trimLeft().startsWith('//'),
      );
      expect(
        codigo.any((linea) => linea.contains('DateTime.now()')),
        isFalse,
        reason: '${fichero.path} debe usar el puerto Reloj',
      );
    }
  });
}
