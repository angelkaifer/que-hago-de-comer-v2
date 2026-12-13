import 'package:datos/datos.dart';
import 'package:datos/src/semilla/alias.dart';
import 'package:datos/src/semilla/recetas.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

String _marca() => '2026-12-13T10:00:00.000Z';

void main() {
  group('alias locales', () {
    test('las 402 recetas llevan alias y los de a mano existen', () {
      expect(recetasSemilla, hasLength(402));
      final titulos = {for (final s in recetasSemilla) s.titulo};
      for (final titulo in aliasAMano.keys) {
        expect(titulos, contains(titulo), reason: titulo);
      }
      for (final s in recetasSemilla) {
        final alias = aliasDe(s.titulo);
        expect(alias, isNotEmpty, reason: s.titulo);
        expect(
          alias.map((a) => a.toLowerCase()),
          isNot(contains(s.titulo.toLowerCase())),
          reason: s.titulo,
        );
      }
    });

    test('el buscador encuentra por alias, también sin acentos', () async {
      final db = BaseDatos(NativeDatabase.memory());
      addTearDown(db.close);
      await sembrar(db, _marca);
      final todas = await RepositorioRecetasSql(db, _marca).todas();
      expect(todas, hasLength(402));
      expect(todas.every((r) => r.alias.isNotEmpty), isTrue);

      List<String> buscar(String texto) => [
        for (final r in todas)
          if (r.coincideConBusqueda(texto)) r.titulo,
      ];
      // La palabra de otro sitio encuentra el plato de aquí.
      expect(buscar('papas'), contains('Tortilla de patatas'));
      expect(buscar('frijoles'), contains('Alubias blancas con verduras'));
      expect(buscar('palta'), isNotEmpty);
      expect(buscar('chancho'), isNotEmpty);
      expect(buscar('choclo'), contains('Pastel de choclo chileno'));
      // Nombre corto sin gentilicio y sin acentos.
      expect(
        buscar('arepas de queso'),
        contains('Arepas de queso colombianas'),
      );
      expect(buscar('tajin de pollo'), isNotEmpty);
      expect(buscar('puchero andaluz'), contains('Puchero'));
      expect(buscar('magro con tomate'), contains('Carne con tomate'));
      expect(buscar('tortilla espanola'), contains('Tortilla de patatas'));
    });
  });
}
