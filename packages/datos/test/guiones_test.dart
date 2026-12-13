import 'package:datos/datos.dart';
import 'package:datos/src/semilla/guiones.dart';
import 'package:datos/src/semilla/recetas.dart';
import 'package:datos/src/semilla/semilla.dart';
import 'package:drift/native.dart';
import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

String _marca() => '2026-12-10T10:00:00.000Z';

void main() {
  final porTitulo = {for (final s in recetasSemilla) s.titulo: s};

  test('todas las recetas de la semilla tienen guion por fases', () {
    // Las anteriores, guion escrito por fases; las de la ampliación,
    // guion de una fase con sus pasos claros al sembrar.
    expect([
      for (final s in recetasSemilla)
        if (s.estilo == null && !guionesSemilla.containsKey(s.titulo)) s.titulo,
    ], isEmpty);
    for (final s in recetasSemilla) {
      expect(recetaDeSemilla(s, const []).guion, isNotNull, reason: s.titulo);
    }
  });

  test('cada guion corresponde a una receta de la semilla', () {
    expect(guionesSemilla, isNotEmpty);
    for (final t in guionesSemilla.keys) {
      expect(porTitulo, contains(t), reason: t);
    }
  });

  test('los guiones son válidos y tienen tiempo e ingredientes', () {
    for (final g in guionesSemilla.values) {
      final guion = g.aGuion();
      expect(g.minutos, greaterThan(0), reason: g.titulo);
      expect(g.ingredientes, isNotEmpty, reason: g.titulo);
      expect(guion.pasosPlanos, isNotEmpty, reason: g.titulo);
      expect(GuionReceta.desdeTexto(guion.aTexto()).aTexto(), guion.aTexto());
    }
  });

  test(
    'cada paso con temporizador dice su tiempo y el horno su temperatura',
    () {
      // El paso se lee también suelto (lista plana y voz): la acción lleva
      // el tiempo del temporizador y, si es de horno, la temperatura.
      final tiempo = RegExp(r'\d|minuto|hora|noche anterior|día anterior');
      final horno = RegExp(r'\b(hornea\w*|gratina\w*|asa|asar)\b');
      for (final g in guionesSemilla.values) {
        for (final fase in g.fases) {
          for (final p in fase.p) {
            if (p.m != null) {
              expect(
                tiempo.hasMatch(p.a),
                isTrue,
                reason: '${g.titulo}: ${p.a}',
              );
            }
            if (horno.hasMatch(p.a) && !p.a.contains('plancha')) {
              expect(
                p.a.contains('°C') || p.a.contains('grill'),
                isTrue,
                reason: '${g.titulo}: ${p.a}',
              );
            }
          }
        }
      }
    },
  );

  test('cada técnica de los pasos está en el glosario', () {
    for (final g in guionesSemilla.values) {
      for (final t in g.aGuion().tecnicas) {
        expect(glosarioCocina, contains(t), reason: '${g.titulo}: $t');
      }
    }
  });

  test('los ingredientes no traen alérgenos sin declarar', () {
    for (final g in guionesSemilla.values) {
      final declarados = {
        for (final a in porTitulo[g.titulo]!.alergenos)
          Alergeno.values.byName(a),
      };
      expect(
        sugerirAlergenos(g.ingredientes).difference(declarados),
        isEmpty,
        reason: g.titulo,
      );
    }
  });

  test('pescado, marisco y huevo no se recomiendan para guardar', () {
    final guardar = RegExp(
      r'si sobra|aguanta(n)? \d+ días|para el día siguiente',
      caseSensitive: false,
    );
    for (final g in guionesSemilla.values) {
      final s = porTitulo[g.titulo]!;
      final delicado = s.alergenos.any(
        (a) => const {'pescado', 'crustaceos', 'moluscos', 'huevo'}.contains(a),
      );
      if (!delicado) continue;
      for (final p in g.aGuion().pasos) {
        for (final texto in [p.accion, ?p.higiene, ?p.higieneCritica]) {
          expect(
            guardar.hasMatch(texto),
            isFalse,
            reason: '${g.titulo}: $texto',
          );
        }
      }
    }
  });

  group('al sembrar', () {
    late BaseDatos db;
    late RepositorioRecetasSql recetas;
    setUp(() {
      db = BaseDatos(NativeDatabase.memory());
      recetas = RepositorioRecetasSql(db, _marca);
    });
    tearDown(() => db.close());

    test('las recetas con guion lo guardan con sus cantidades', () async {
      await sembrar(db, _marca);
      final tortilla = (await recetas.todas()).firstWhere(
        (r) => r.titulo == 'Tortilla de patatas',
      );
      expect(tortilla.guion, isNotNull);
      expect(tortilla.minutos, guionesSemilla['Tortilla de patatas']!.minutos);
      expect(tortilla.pasos, tortilla.guion!.pasosPlanos);
      expect(
        tortilla.ingredientes.first.texto,
        guionesSemilla['Tortilla de patatas']!.ingredientes.first,
      );
    });

    test('pone el guion a las recetas sin tocar y respeta las editadas', () {
      const s = SemillaReceta(
        'Tortilla de patatas',
        'huevo',
        40,
        'cc',
        ['huevo'],
        '',
        ['6 huevos', '700 g de patatas'],
        ['Confita.', 'Cuaja.'],
      );
      final corta = recetaDeSemilla(s, const [], conGuion: false);
      final nueva = recetaDeSemilla(s, const []);
      expect(corta.guion, isNull);
      final puesta = ponerAlDia(corta, nueva, corta: s);
      expect(puesta.guion, isNotNull);
      expect(puesta.pasos, nueva.pasos);
      expect(puesta.minutos, nueva.minutos);
      final editada = corta.copiar(pasos: ['Mi manera.']);
      expect(ponerAlDia(editada, nueva, corta: s).guion, isNull);
      expect(ponerAlDia(editada, nueva, corta: s).pasos, ['Mi manera.']);
      expect(identical(ponerAlDia(puesta, nueva, corta: s), puesta), isTrue);
    });
  });
}
