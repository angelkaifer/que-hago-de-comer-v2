import 'package:datos/src/semilla/recetas.dart';
import 'package:datos/src/semilla/semilla.dart';
import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

/// Guardarraíl de la semilla: lo que el texto de ingredientes delata
/// tiene que estar declarado, según lo apuntado en cada receta.
///
/// Nació de una auditoría por familias: un bocadillo con panecillos y
/// una pizza con masa de pizza no declaraban gluten, así que la dieta
/// sin gluten deducida los dejaba pasar para una persona celíaca.
void main() {
  group('auditoría de la semilla', () {
    test('pan, panecillos y masa de pizza declaran gluten', () {
      for (final s in recetasSemilla) {
        final texto = s.ingredientes.map(normalizar).join(' | ');
        final conGluten = RegExp(
          r'(^|[^a-zñ])(pan|panecillo|panecillos|masa de pizza)($|[^a-zñ])',
        ).hasMatch(texto);
        if (conGluten) {
          expect(s.alergenos, contains('gluten'), reason: s.titulo);
        }
      }
    });

    test('el hummus declara sésamo según lo apuntado', () {
      for (final s in recetasSemilla) {
        final texto = s.ingredientes.map(normalizar).join(' | ');
        if (texto.contains('hummus')) {
          expect(s.alergenos, contains('sesamo'), reason: s.titulo);
        }
      }
    });

    test('ninguna receta con cerdo en el texto se declara sin cerdo', () {
      const cerdo = [
        'cerdo',
        'jamon',
        'chorizo',
        'panceta',
        'bacon',
        'morcilla',
        'tocino',
        'sobrasada',
        'butifarra',
        'longaniza',
        'carrillada',
        'codillo',
        'chistorra',
      ];
      for (final s in recetasSemilla) {
        final texto = s.ingredientes.map(normalizar).join(' | ');
        final lleva = cerdo.any(
          (p) =>
              RegExp('(^|[^a-zñ])${RegExp.escape(p)}s?(\$|[^a-zñ])')
                  .hasMatch(texto),
        );
        if (lleva) expect(s.carne, 'cerdo', reason: s.titulo);
      }
    });

    test('miel al principio de la línea rompe la dieta vegana', () {
      const s = SemillaReceta(
        'Tostada de prueba',
        'otro',
        10,
        'n',
        [],
        '',
        ['Miel para servir', 'Pan sin gluten'],
        ['Sirve.'],
      );
      final receta = recetaDeSemilla(s, const [], conGuion: false);
      expect(receta.dietasQueCumple, isNot(contains(TipoDieta.vegana)));
      expect(receta.dietasQueCumple, contains(TipoDieta.vegetariana));
    });

    test('caldo de pollo rompe vegetariana y vegana', () {
      const s = SemillaReceta(
        'Sopa de prueba',
        'sopa',
        20,
        'n',
        [],
        '',
        ['1 l de caldo de pollo', 'Verduras'],
        ['Cuece.'],
      );
      final receta = recetaDeSemilla(s, const [], conGuion: false);
      expect(receta.dietasQueCumple, isNot(contains(TipoDieta.vegana)));
      expect(receta.dietasQueCumple, isNot(contains(TipoDieta.vegetariana)));
    });
  });
}
