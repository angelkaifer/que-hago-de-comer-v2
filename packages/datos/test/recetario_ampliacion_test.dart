import 'dart:convert';
import 'dart:io';

import 'package:datos/datos.dart';
import 'package:datos/src/semilla/fotos.dart';
import 'package:datos/src/semilla/recetas.dart';
import 'package:datos/src/semilla/semilla.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

String _marca() => '2026-12-13T10:00:00.000Z';

/// Recetas de la ampliación: las que declaran estilo en la semilla
/// (las anteriores lo traen en el mapa de facetas).
List<SemillaReceta> get _nuevas => [
  for (final s in recetasSemilla)
    if (s.estilo != null) s,
];

int _bloque(String bloque) =>
    _nuevas.where((s) => s.bloques.contains(bloque)).length;

Set<TipoDieta> _dietas(SemillaReceta s) => dietasDeducidas({
  for (final a in s.alergenos) Alergeno.values.byName(a),
}, s.carne);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('ampliación del recetario', () {
    test('cuotas por bloque, con solapes declarados', () {
      // 124 anteriores + 279 nuevas = 403, con solapes entre bloques:
      // una arepa cuenta en Hispanoamérica y sin gluten, un tajín de
      // verduras en Marruecos y vegetal.
      expect(recetasSemilla, hasLength(403));
      expect(_nuevas, hasLength(279));
      expect(_bloque('espana'), 62);
      expect(_bloque('hispanoamerica'), 91);
      expect(_bloque('marroqui'), 50);
      expect(_bloque('vegetal'), 70);
      expect(_bloque('sinGluten'), 50);
      expect(_bloque('rapida'), 40);
      expect(_bloque('desayuno'), 30);
      expect(_bloque('celebracion'), 10);
    });

    test('sin duplicados y con ingredientes y pasos de verdad', () {
      final titulos = [for (final s in recetasSemilla) normalizar(s.titulo)];
      expect(titulos.toSet(), hasLength(titulos.length));
      for (final s in _nuevas) {
        expect(
          s.ingredientes.length,
          greaterThanOrEqualTo(4),
          reason: s.titulo,
        );
        expect(s.pasos.length, greaterThanOrEqualTo(3), reason: s.titulo);
        expect(s.ingredientes.every((i) => i.trim().isNotEmpty), isTrue);
        expect(s.pasos.every((p) => p.trim().isNotEmpty), isTrue);
        expect(s.minutos, inInclusiveRange(5, 180), reason: s.titulo);
        expect(s.momentos, isIn(['cc', 'c', 'n']), reason: s.titulo);
        expect(s.raciones, greaterThan(0), reason: s.titulo);
      }
    });

    test('cultura y coste presentes y válidos en las nuevas', () {
      for (final s in _nuevas) {
        expect(
          Cultura.values.map((c) => c.name),
          contains(s.cultura),
          reason: s.titulo,
        );
        expect(
          Coste.values.map((c) => c.name),
          contains(s.coste),
          reason: s.titulo,
        );
      }
      final culturas = {for (final s in _nuevas) s.cultura};
      expect(
        culturas,
        containsAll([
          'espana',
          'colombia',
          'venezuela',
          'ecuador',
          'peru',
          'cuba',
          'republicaDominicana',
          'mexico',
          'argentina',
          'chile',
          'bolivia',
          'marroqui',
          'mediterranea',
          'italia',
          'internacional',
        ]),
      );
    });

    test('los bloques cumplen lo que prometen', () {
      for (final s in _nuevas) {
        final dietas = _dietas(s);
        if (s.bloques.contains('vegetal')) {
          expect(dietas, contains(TipoDieta.vegetariana), reason: s.titulo);
        }
        if (s.bloques.contains('sinGluten')) {
          expect(s.alergenos, isNot(contains('gluten')), reason: s.titulo);
          expect(dietas, contains(TipoDieta.sinGluten), reason: s.titulo);
        }
        if (s.bloques.contains('rapida')) {
          expect(s.minutos, lessThanOrEqualTo(15), reason: s.titulo);
        }
        if (s.bloques.contains('desayuno')) {
          expect(s.aptaDesayuno, isTrue, reason: s.titulo);
        }
        if (s.bloques.contains('marroqui')) {
          expect(s.carne, isNot('cerdo'), reason: s.titulo);
          expect(dietas, contains(TipoDieta.sinCerdo), reason: s.titulo);
        }
        if (s.bloques.contains('hispanoamerica')) {
          expect(
            Cultura.hispanoamerica.map((c) => c.name),
            contains(s.cultura),
            reason: s.titulo,
          );
        }
        if (s.bloques.contains('espana')) {
          expect(s.cultura, 'espana', reason: s.titulo);
        }
      }
    });

    test('carne y cerdo declarados cuadran con los ingredientes', () {
      const cerdo = [
        'cerdo',
        'jamon',
        'chorizo',
        'panceta',
        'bacon',
        'morcilla',
        'salchicha',
      ];
      for (final s in _nuevas) {
        final texto = normalizar(s.ingredientes.join(' '));
        final llevaCerdo = cerdo.any(
          (p) => RegExp('(^|[^a-zñ])$p').hasMatch(texto),
        );
        if (llevaCerdo) {
          expect(s.carne, 'cerdo', reason: s.titulo);
        }
        if (s.carne == 'cerdo') {
          expect(llevaCerdo, isTrue, reason: s.titulo);
        }
        if (texto.contains(' miel')) {
          expect(
            recetaDeSemilla(s, const []).dietasQueCumple,
            isNot(contains(TipoDieta.vegana)),
            reason: s.titulo,
          );
        }
      }
    });

    test('al sembrar, cultura, coste y desayuno llegan a la receta', () async {
      final db = BaseDatos(NativeDatabase.memory());
      addTearDown(db.close);
      await sembrar(db, _marca);
      final todas = await RepositorioRecetasSql(db, _marca).todas();
      expect(todas, hasLength(recetasSemilla.length));
      expect(todas.every((r) => r.cultura != null), isTrue);
      expect(todas.every((r) => r.coste != null), isTrue);
      expect(todas.where((r) => r.aptaDesayuno), hasLength(30));
      expect(
        todas.where((r) => r.cultura == Cultura.marroqui),
        hasLength(51), // 50 nuevas y el cuscús anterior.
      );
      expect(
        todas
            .where((r) => r.cultura == Cultura.marroqui)
            .every((r) => r.dietasQueCumple.contains(TipoDieta.sinCerdo)),
        isTrue,
      );
      expect(
        todas.where((r) => Cultura.hispanoamerica.contains(r.cultura)).length,
        greaterThanOrEqualTo(90),
      );
      // Las nuevas sin foto honesta van sin foto: ninguna apunta a un
      // asset que no existe.
      for (final r in todas) {
        if (r.foto != null) {
          expect(clavesConFoto, contains(claveFoto(r.titulo)));
        }
      }
    });

    test('las 403 fotos están fijadas con licencia libre y crédito', () {
      final fijadas = jsonDecode(
        File('../../tool/recetas_fijadas.json').readAsStringSync(),
      ) as Map<String, Object?>;
      expect(fijadas, hasLength(403));
      final licenciaLibre = RegExp(
        r'^(cc0|public domain|pd|cc by(-sa)? [0-9.]+)',
        caseSensitive: false,
      );
      for (final r in recetasSemilla) {
        final clave = claveFoto(r.titulo);
        expect(fijadas, contains(clave), reason: r.titulo);
        final foto = fijadas[clave]! as Map<String, Object?>;
        expect(foto['autor'], isNotEmpty, reason: clave);
        expect(foto['url'], isNotEmpty, reason: clave);
        expect(
          licenciaLibre.hasMatch(foto['licencia']! as String),
          isTrue,
          reason: '$clave: ${foto['licencia']}',
        );
      }
    });

    test('cada foto de serie tiene crédito y fichero', () {
      final creditos = jsonDecode(
        File('../../app/assets/recetas/creditos.json').readAsStringSync(),
      ) as Map<String, Object?>;
      for (final clave in clavesConFoto) {
        expect(creditos, contains(clave), reason: clave);
        final credito = creditos[clave]! as Map<String, Object?>;
        expect(credito['autor'], isNotEmpty, reason: clave);
        expect(credito['licencia'], isNotEmpty, reason: clave);
        expect(
          File('../../app/assets/recetas/$clave.jpg').existsSync() ||
              File('../../app/assets/recetas/$clave.webp').existsSync(),
          isTrue,
          reason: clave,
        );
      }
    });
  });
}
