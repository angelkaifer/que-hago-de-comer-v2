import 'dart:convert';

import 'package:datos/datos.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

String _marca() => '2026-12-13T10:00:00.000Z';

/// Correcciones del primer testeo con la app en la mano: filtros
/// directos de dieta sobre el recetario de serie y copia de datos de
/// ida y vuelta con datos sintéticos declarados.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('filtros de dieta sobre las 400: solo devuelve lo que cumple', () async {
    final db = BaseDatos(NativeDatabase.memory());
    addTearDown(db.close);
    await sembrar(db, _marca);
    final recetas = await RepositorioRecetasSql(db).todas();
    expect(recetas, hasLength(400));
    final fichas = fichasRecetario(
      recetas: recetas,
      comensales: const [],
      hoy: Dia(2026, 12, 13),
    );

    List<Receta> filtradas(Set<FiltroRecetario> filtros) => [
      for (final f in filtrarRecetario(
        fichas,
        filtros: filtros,
        hoy: Dia(2026, 12, 13),
      ))
        f.receta,
    ];

    // Cada filtro devuelve solo recetas que cumplen según lo apuntado,
    // y devuelve bastantes para ser útil (no una lista vacía).
    final sinGluten = filtradas({FiltroRecetario.sinGluten});
    expect(sinGluten.length, greaterThan(50));
    for (final r in sinGluten) {
      expect(
        r.dietasQueCumple,
        contains(TipoDieta.sinGluten),
        reason: r.titulo,
      );
      expect(r.alergenos, isNot(contains(Alergeno.gluten)), reason: r.titulo);
    }
    final veganas = filtradas({FiltroRecetario.vegana});
    expect(veganas.length, greaterThan(20));
    for (final r in veganas) {
      expect(r.dietasQueCumple, contains(TipoDieta.vegana), reason: r.titulo);
      expect(
        r.alergenos.intersection(const {
          Alergeno.huevo,
          Alergeno.lacteos,
          Alergeno.pescado,
          Alergeno.crustaceos,
          Alergeno.moluscos,
        }),
        isEmpty,
        reason: r.titulo,
      );
    }
    final vegetarianas = filtradas({FiltroRecetario.vegetariana});
    expect(vegetarianas.length, greaterThan(veganas.length));
    for (final r in vegetarianas) {
      expect(
        r.dietasQueCumple,
        contains(TipoDieta.vegetariana),
        reason: r.titulo,
      );
    }
    final sinCerdo = filtradas({FiltroRecetario.sinCerdo});
    expect(sinCerdo.length, greaterThan(200));
    for (final r in sinCerdo) {
      expect(r.dietasQueCumple, contains(TipoDieta.sinCerdo), reason: r.titulo);
    }
    // Combinables: vegana y sin gluten es subconjunto de cada una.
    final ambas = filtradas({
      FiltroRecetario.vegana,
      FiltroRecetario.sinGluten,
    });
    expect(ambas, isNotEmpty);
    expect(ambas.length, lessThanOrEqualTo(veganas.length));
    expect(ambas.length, lessThanOrEqualTo(sinGluten.length));
    for (final r in ambas) {
      expect(
        r.dietasQueCumple,
        containsAll([TipoDieta.vegana, TipoDieta.sinGluten]),
        reason: r.titulo,
      );
    }
  });

  test('copia ida y vuelta con datos sintéticos: igualdad total', () async {
    // Datos sintéticos de simulación, declarados como tales: una
    // familia inventada, una receta propia, gustos, una comida, gasto
    // de un ticket simulado y despensa.
    final db = BaseDatos(NativeDatabase.memory());
    addTearDown(db.close);
    await sembrar(db, _marca);
    final comensales = RepositorioComensalesSql(db);
    final ana = await comensales.guardar(
      Comensal(
        id: 0,
        nombre: 'Ana (simulación)',
        alergenos: {Alergeno.gluten},
        dietas: [Dieta(tipo: TipoDieta.sinCerdo)],
      ),
    );
    final luis = await comensales.guardar(
      Comensal(id: 0, nombre: 'Luis (simulación)'),
    );
    final recetas = RepositorioRecetasSql(db);
    final propia = await recetas.guardar(
      Receta(
        id: 0,
        titulo: 'Plato de simulación',
        grupo: GrupoPlato.otro,
        minutos: 15,
        raciones: 2,
        origen: OrigenReceta.propia,
        ingredientes: [LineaIngrediente(texto: '2 huevos')],
        pasos: const ['Batir y cuajar.'],
      ),
    );
    await RepositorioGustosSql(db)
        .fijarPorReceta(ana.id, propia.id, GustoReceta.leEncanta);
    await RepositorioComidasSql(db).guardar(
      Comida(
        dia: Dia.parse('2026-12-12'),
        momento: Momento.cena,
        recetaId: propia.id,
        comensales: {ana.id, luis.id},
      ),
    );
    await RepositorioComprasSql(db).anotarGastos([
      Gasto(
        id: 0,
        dia: Dia.parse('2026-12-12'),
        importe: 3.25,
        categoria: CategoriaGasto.lacteosHuevos,
        texto: 'HUEVOS (ticket simulado)',
      ),
    ]);
    await RepositorioAjustesSql(db).escribir('tema', 'automatico');

    final copia = CopiaDatos(db);
    final json1 = await copia.exportar(DateTime.utc(2026, 12, 13, 10));

    // Se borra todo (queda solo la semilla) y se importa la copia.
    await copia.borrarTodo(_marca);
    expect(await comensales.todos(), isEmpty);
    await copia.restaurar(json1);

    // Segunda exportación: las tablas deben ser idénticas a las de la
    // primera (solo cambia la marca de tiempo de la copia).
    final json2 = await copia.exportar(DateTime.utc(2026, 12, 13, 11));
    Object? tablas(String json) =>
        (jsonDecode(json) as Map<String, Object?>)['tablas'];
    expect(tablas(json2), tablas(json1));

    // Y lo que se ve coincide con lo sintético que entró.
    final familia = await comensales.todos();
    expect(
      familia.map((c) => c.nombre),
      containsAll(['Ana (simulación)', 'Luis (simulación)']),
    );
    expect(familia.firstWhere((c) => c.id == ana.id).alergenos, {
      Alergeno.gluten,
    });
    expect(
      (await recetas.todas()).where((r) => r.titulo == 'Plato de simulación'),
      hasLength(1),
    );
    expect(await RepositorioComprasSql(db).gastos(), hasLength(1));
    expect(await RepositorioAjustesSql(db).leer('tema'), 'automatico');
  });
}
