import 'package:datos/datos.dart';
import 'package:datos/src/semilla/facetas.dart';
import 'package:datos/src/semilla/fotos.dart';
import 'package:datos/src/semilla/recetas.dart';
import 'package:datos/src/semilla/semilla.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

const _marca = '2026-12-09T10:00:00.000Z';
String _marcaFija() => _marca;

class _RelojFijo implements Reloj {
  _RelojFijo(this._ahora);
  final DateTime _ahora;
  @override
  DateTime ahora() => _ahora;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late BaseDatos db;
  late RepositorioComensalesSql comensales;
  late RepositorioRecetasSql recetas;
  late RepositorioGustosSql gustos;
  late RepositorioComidasSql comidas;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    comensales = RepositorioComensalesSql(db, _marcaFija);
    recetas = RepositorioRecetasSql(db, _marcaFija);
    gustos = RepositorioGustosSql(db);
    comidas = RepositorioComidasSql(db, _marcaFija);
  });
  tearDown(() => db.close());

  Receta nueva(
    String titulo, {
    int id = 0,
    String? url,
    List<String> pasos = const ['Cuece la pasta.', 'Escúrrela.'],
  }) => Receta(
    id: id,
    titulo: titulo,
    urlOrigen: url,
    grupo: GrupoPlato.pasta,
    minutos: 20,
    raciones: 2,
    alergenos: {Alergeno.gluten},
    dietasQueCumple: {TipoDieta.vegetariana},
    ingredientes: [LineaIngrediente(texto: '200 g de pasta')],
    pasos: pasos,
  );

  group('semilla', () {
    test('siembra el recetario inicial una sola vez', () async {
      expect(await sembrar(db, _marcaFija), isTrue);
      expect(await sembrar(db, _marcaFija), isFalse);
      final todas = await recetas.todas();
      expect(todas, hasLength(recetasSemilla.length));
      expect(todas.length, greaterThanOrEqualTo(120));
      expect(todas.every((r) => r.origen == OrigenReceta.semilla), isTrue);
    });

    test('cubre todos los grupos, comida y cena', () async {
      await sembrar(db, _marcaFija);
      final todas = await recetas.todas();
      final grupos = todas.map((r) => r.grupo).toSet();
      expect(
        grupos,
        containsAll(GrupoPlato.values.where((g) => g != GrupoPlato.otro)),
      );
      expect(todas.where((r) => r.aptaCena).length, greaterThan(20));
      expect(todas.where((r) => r.aptaComida).length, greaterThan(40));
    });

    test('enlaza casi todas las líneas con un ingrediente base', () async {
      await sembrar(db, _marcaFija);
      final lineas = [for (final r in await recetas.todas()) ...r.ingredientes];
      final enlazadas = lineas.where((l) => l.baseId != null).length;
      expect(enlazadas / lineas.length, greaterThan(0.9));
    });

    test('las recetas vegetarianas no nombran carne ni pescado', () async {
      const prohibidas = [
        'pollo',
        'ternera',
        'cerdo',
        'chorizo',
        'jamón',
        'jamon',
        'bacon',
        'atún',
        'atun',
        'merluza',
        'gambas',
        'bacalao',
        'salmón',
        'morcilla',
        'carne',
        'lomo',
        'panceta',
        'calamar',
        'mejillones',
        'sardinas',
      ];
      for (final s in recetasSemilla) {
        final dietas = dietasDeducidas({
          for (final a in s.alergenos) Alergeno.values.byName(a),
        }, s.carne);
        if (!dietas.contains(TipoDieta.vegetariana)) continue;
        final texto = ' ${s.ingredientes.join(' ').toLowerCase()}';
        for (final p in prohibidas) {
          // Por palabras: «repollo» no lleva pollo.
          expect(texto.contains(' $p'), isFalse, reason: '${s.titulo}: $p');
        }
      }
    });

    test(
      'los alérgenos declarados cubren los que delatan los ingredientes',
      () {
        for (final s in recetasSemilla) {
          final declarados = {
            for (final a in s.alergenos) Alergeno.values.byName(a),
          };
          expect(
            sugerirAlergenos(s.ingredientes).difference(declarados),
            isEmpty,
            reason: s.titulo,
          );
        }
      },
    );

    test('títulos únicos y temporada de los platos claros', () async {
      final titulos = {for (final s in recetasSemilla) s.titulo};
      expect(titulos, hasLength(recetasSemilla.length));
      await sembrar(db, _marcaFija);
      final todas = await recetas.todas();
      Temporada de(String t) =>
          todas.firstWhere((r) => r.titulo == t).temporada;
      expect(de('Gazpacho andaluz'), Temporada.calor);
      expect(de('Cocido madrileño'), Temporada.frio);
      expect(de('Tortilla de patatas'), Temporada.todoElAno);
    });

    test(
      'pone al día una base con la semilla anterior sin pisar nada',
      () async {
        await sembrar(db, _marcaFija);
        // Simula una base de la versión 1: sin la segunda tanda, con un plato
        // de serie editado y otro archivado.
        final todas = await recetas.todas();
        final escalivada = todas.firstWhere((r) => r.titulo == 'Escalivada');
        await db.customStatement('DELETE FROM recetas WHERE id = ?', [
          escalivada.id,
        ]);
        final gazpacho = todas.firstWhere(
          (r) => r.titulo == 'Gazpacho andaluz',
        );
        await recetas.guardar(
          gazpacho.copiar(temporada: Temporada.todoElAno, nota: 'Sin pepino'),
        );
        final lentejas = todas.firstWhere(
          (r) => r.titulo == 'Lentejas estofadas',
        );
        await recetas.guardar(lentejas.copiar(archivada: true));
        await db.customStatement(
          "UPDATE ajustes SET valor = '1' WHERE clave = 'version_semilla'",
        );

        expect(await sembrar(db, _marcaFija), isTrue);
        expect(await sembrar(db, _marcaFija), isFalse);
        final despues = await recetas.todas(conArchivadas: true);
        expect(despues, hasLength(recetasSemilla.length));
        expect(despues.where((r) => r.titulo == 'Escalivada'), hasLength(1));
        final g = despues.firstWhere((r) => r.titulo == 'Gazpacho andaluz');
        expect(g.nota, 'Sin pepino');
        expect(g.temporada, Temporada.calor);
        expect(
          despues.firstWhere((r) => r.titulo == 'Lentejas estofadas').archivada,
          isTrue,
        );
      },
    );

    test('añade a las recetas de serie los alérgenos que les faltan', () async {
      await sembrar(db, _marcaFija);
      final todas = await recetas.todas();
      // Simula una instalación antigua: la lasaña sin gluten ni lácteos
      // declarados y marcada como apta sin gluten, editada por el usuario.
      final lasana = todas.firstWhere((r) => r.titulo == 'Lasaña de carne');
      expect(lasana.alergenos, containsAll([Alergeno.gluten]));
      await recetas.guardar(
        lasana.copiar(
          alergenos: {Alergeno.sulfitos},
          dietasQueCumple: {TipoDieta.sinGluten, TipoDieta.sinCerdo},
          nota: 'Con bechamel de mi madre',
        ),
      );
      await db.customStatement(
        "UPDATE ajustes SET valor = '2' WHERE clave = 'version_semilla'",
      );

      expect(await sembrar(db, _marcaFija), isTrue);
      final l = (await recetas.todas()).firstWhere(
        (r) => r.titulo == 'Lasaña de carne',
      );
      expect(l.alergenos, containsAll(lasana.alergenos));
      expect(l.alergenos, contains(Alergeno.sulfitos));
      expect(l.dietasQueCumple, isNot(contains(TipoDieta.sinGluten)));
      expect(l.dietasQueCumple, contains(TipoDieta.sinCerdo));
      expect(l.nota, 'Con bechamel de mi madre');
    });

    test('no reescribe una receta de serie que ya está al día', () {
      final s = recetasSemilla.first;
      final r = recetaDeSemilla(s, const []);
      expect(identical(ponerAlDia(r, r), r), isTrue);
    });

    test(
      'todas las recetas de serie tienen estilo, técnica y formato',
      () async {
        // Las anteriores traen sus facetas en el mapa; las de la
        // ampliación las declaran en la propia receta de la semilla.
        expect(
          facetasSemilla.keys.toSet(),
          isNot(contains('Arepas de queso colombianas')),
        );
        for (final s in recetasSemilla) {
          expect(
            facetasSemilla.containsKey(s.titulo) ||
                (s.estilo != null && s.tecnica != null && s.formato != null),
            isTrue,
            reason: s.titulo,
          );
        }
        await sembrar(db, _marcaFija);
        final todas = await recetas.todas();
        expect(todas.where((r) => r.estilo == null), isEmpty);
        final cocido = todas.firstWhere((r) => r.titulo == 'Cocido madrileño');
        expect(cocido.estilo, Estilo.cuchara);
        expect(cocido.tecnica, Tecnica.cocido);
        expect(cocido.formato, Formato.unico);
        // Los 11 estilos tienen platos.
        expect({for (final r in todas) r.estilo}, Estilo.values.toSet());
      },
    );

    test(
      'al actualizar completa las facetas sin pisar las del usuario',
      () async {
        await sembrar(db, _marcaFija);
        final todas = await recetas.todas();
        final gazpacho = todas.firstWhere(
          (r) => r.titulo == 'Gazpacho andaluz',
        );
        await db.customStatement(
          'UPDATE recetas SET estilo = NULL, tecnica = NULL, formato = NULL',
        );
        await recetas.guardar(
          (await recetas.todas())
              .firstWhere((r) => r.id == gazpacho.id)
              .copiar(estilo: Estilo.ensaladas),
        );
        await db.customStatement(
          "UPDATE ajustes SET valor = '3' WHERE clave = 'version_semilla'",
        );
        expect(await sembrar(db, _marcaFija), isTrue);
        final despues = await recetas.todas();
        final g = despues.firstWhere((r) => r.id == gazpacho.id);
        expect(g.estilo, Estilo.ensaladas);
        expect(g.tecnica, Tecnica.crudo);
        expect(despues.where((r) => r.estilo == null), isEmpty);
      },
    );

    test('clave de la foto de una receta de serie', () {
      expect(claveFoto('Lentejas estofadas'), 'lentejas-estofadas');
      expect(
        claveFoto('Salmón a la plancha, con ensalada'),
        'salmon-a-la-plancha-con-ensalada',
      );
      expect(
        claveFoto('Albóndigas en salsa (caseras)'),
        'albondigas-en-salsa-caseras',
      );
      expect(claveFoto('Lasaña'), 'lasana');
      expect(fotoSemilla('Plato que no existe'), isNull);
    });

    test('deduce dietas de alérgenos y carne', () {
      expect(dietasDeducidas({}, ''), {
        TipoDieta.vegetariana,
        TipoDieta.vegana,
        TipoDieta.sinCerdo,
        TipoDieta.sinGluten,
        TipoDieta.sinLactosa,
      });
      expect(dietasDeducidas({Alergeno.huevo, Alergeno.gluten}, ''), {
        TipoDieta.vegetariana,
        TipoDieta.sinCerdo,
        TipoDieta.sinLactosa,
      });
      expect(dietasDeducidas({Alergeno.pescado}, ''), {
        TipoDieta.sinCerdo,
        TipoDieta.sinGluten,
        TipoDieta.sinLactosa,
      });
      expect(dietasDeducidas({Alergeno.lacteos}, 'cerdo'), {
        TipoDieta.sinGluten,
      });
    });

    test('rechaza datos de semilla inválidos', () {
      expect(
        () => recetaDeSemilla(
          const SemillaReceta('X', 'pasta', 10, 'x', [], '', ['a'], ['b']),
          const [],
        ),
        throwsArgumentError,
      );
      expect(
        () => recetaDeSemilla(
          const SemillaReceta('X', 'pasta', 10, 'c', [], 'pez', ['a'], ['b']),
          const [],
        ),
        throwsArgumentError,
      );
    });
  });

  group('recetas', () {
    test('guarda, lee, actualiza y busca por url', () async {
      final r = await recetas.guardar(nueva('Macarrones'));
      expect(r.id, isNonZero);
      expect(r.pasos, ['Cuece la pasta.', 'Escúrrela.']);
      expect(r.alergenos, {Alergeno.gluten});
      final cambiada = await recetas.guardar(
        nueva('Macarrones gratinados', id: r.id, pasos: ['Gratina.']),
      );
      expect(cambiada.titulo, 'Macarrones gratinados');
      expect(cambiada.pasos, ['Gratina.']);
      expect(await recetas.porId(999), isNull);
      expect(await recetas.porUrl('https://ejemplo.org/x'), isNull);
      final importada = await recetas.guardar(
        nueva('Importada', url: 'https://ejemplo.org/x'),
      );
      expect((await recetas.porUrl('https://ejemplo.org/x'))!.id, importada.id);
    });

    test('oculta las archivadas salvo que se pidan', () async {
      final r = await recetas.guardar(nueva('Vieja'));
      await recetas.guardar(r.copiar(archivada: true));
      expect(await recetas.todas(), isEmpty);
      expect(await recetas.todas(conArchivadas: true), hasLength(1));
    });

    test('ingrediente base con el mismo nombre no se duplica', () async {
      final a = await recetas.guardarIngredienteBase(
        IngredienteBase(id: 0, nombre: 'Puerro', sinonimos: ['puerros']),
      );
      final b = await recetas.guardarIngredienteBase(
        IngredienteBase(id: 0, nombre: 'puerro'),
      );
      expect(a, b);
      final base = (await recetas.ingredientesBase()).single;
      expect(base.sinonimos, ['puerros']);
    });

    test('no deja borrar una receta con comidas registradas', () async {
      final r = await recetas.guardar(nueva('Usada'));
      await comidas.guardar(
        Comida(
          dia: Dia.parse('2026-12-01'),
          momento: Momento.comida,
          recetaId: r.id,
          comensales: {
            (await comensales.guardar(Comensal(id: 0, nombre: 'X'))).id,
          },
        ),
      );
      expect(
        () => db.customStatement('DELETE FROM recetas WHERE id = ?', [r.id]),
        throwsA(anything),
      );
    });
  });

  group('comensales y gustos', () {
    test('guarda alergias y dietas y las reemplaza al editar', () async {
      final c = await comensales.guardar(
        Comensal(
          id: 0,
          nombre: 'Lucía',
          alergenos: {Alergeno.huevo},
          dietas: [
            Dieta(
              tipo: TipoDieta.vegetariana,
              flexibilidad: Flexibilidad.flexible,
              libreFinesDeSemana: true,
              desde: Dia.parse('2026-12-01'),
            ),
          ],
        ),
      );
      var leido = (await comensales.todos()).single;
      expect(leido.alergenos, {Alergeno.huevo});
      expect(leido.dietas.single.libreFinesDeSemana, isTrue);
      expect(leido.dietas.single.desde, Dia.parse('2026-12-01'));
      expect(leido.dietas.single.hasta, isNull);
      await comensales.guardar(
        c.copiar(alergenos: {}, dietas: [], activo: false),
      );
      expect(await comensales.todos(), isEmpty);
      leido = (await comensales.todos(soloActivos: false)).single;
      expect(leido.alergenos, isEmpty);
      expect(leido.dietas, isEmpty);
    });

    test('fija y quita gustos; se borran en cascada', () async {
      final c = await comensales.guardar(Comensal(id: 0, nombre: 'Pablo'));
      final r = await recetas.guardar(nueva('Pasta'));
      final b = await recetas.guardarIngredienteBase(
        IngredienteBase(id: 0, nombre: 'pasta'),
      );
      await gustos.fijarPorReceta(c.id, r.id, GustoReceta.leGusta);
      await gustos.fijarPorReceta(c.id, r.id, GustoReceta.noLeGusta);
      await gustos.fijarPorIngrediente(c.id, b, GustoIngrediente.noLoCome);
      expect(await gustos.porReceta(), {(c.id, r.id): GustoReceta.noLeGusta});
      expect(await gustos.porIngrediente(), {
        (c.id, b): GustoIngrediente.noLoCome,
      });
      await gustos.fijarPorReceta(c.id, r.id, null);
      await gustos.fijarPorIngrediente(c.id, b, null);
      expect(await gustos.porReceta(), isEmpty);
      expect(await gustos.porIngrediente(), isEmpty);
      await gustos.fijarPorReceta(c.id, r.id, GustoReceta.leGusta);
      await db.customStatement('DELETE FROM comensales WHERE id = ?', [c.id]);
      expect(await gustos.porReceta(), isEmpty);
    });
  });

  group('comidas', () {
    test('una por hueco; la última reemplaza', () async {
      final a = await recetas.guardar(nueva('A'));
      final b = await recetas.guardar(nueva('B'));
      final c = await comensales.guardar(Comensal(id: 0, nombre: 'Ana'));
      final dia = Dia.parse('2026-12-08');
      Comida comida(int receta) => Comida(
        dia: dia,
        momento: Momento.cena,
        recetaId: receta,
        comensales: {c.id},
      );
      await comidas.guardar(comida(a.id));
      await comidas.guardar(comida(b.id));
      final guardada = (await comidas.en(dia, Momento.cena))!;
      expect(guardada.recetaId, b.id);
      expect(guardada.comensales, {c.id});
      expect(await comidas.en(dia, Momento.comida), isNull);
      await comidas.guardar(
        Comida(
          dia: Dia.parse('2026-12-01'),
          momento: Momento.comida,
          recetaId: b.id,
          comensales: {c.id},
        ),
      );
      expect(
        await comidas.entre(Dia.parse('2026-12-01'), Dia.parse('2026-12-31')),
        hasLength(2),
      );
      expect(await comidas.ultimaVezPorReceta(), {b.id: dia});
      await comidas.borrar(dia, Momento.cena);
      expect(await comidas.en(dia, Momento.cena), isNull);
    });

    test('días especiales: uno por día y momento', () async {
      final dia = Dia.parse('2026-12-24');
      await comidas.guardarDiaEspecial(DiaEspecial(dia: dia, motivo: 'A'));
      await comidas.guardarDiaEspecial(DiaEspecial(dia: dia, motivo: 'B'));
      await comidas.guardarDiaEspecial(
        DiaEspecial(dia: dia, momento: Momento.cena, motivo: 'Nochebuena'),
      );
      final dias = await comidas.diasEspecialesDesde(Dia.parse('2026-12-20'));
      expect(dias, hasLength(2));
      expect(dias.where((d) => d.momento == null).single.motivo, 'B');
      await comidas.borrarDiaEspecial(dia, Momento.cena);
      expect(
        await comidas.diasEspecialesDesde(Dia.parse('2026-12-20')),
        hasLength(1),
      );
      expect(
        await comidas.diasEspecialesDesde(Dia.parse('2026-12-25')),
        isEmpty,
      );
    });
  });

  test('ajustes: lee, escribe y reemplaza', () async {
    final ajustes = RepositorioAjustesSql(db);
    expect(await ajustes.leer('tema'), isNull);
    await ajustes.escribir('tema', 'oscuro');
    await ajustes.escribir('tema', 'claro');
    expect(await ajustes.leer('tema'), 'claro');
  });

  test('de extremo a extremo: propone 3 platos de la semilla', () async {
    await sembrar(db, _marcaFija);
    final c = await comensales.guardar(
      Comensal(
        id: 0,
        nombre: 'Lucía',
        alergenos: {Alergeno.gluten},
        dietas: [
          Dieta(
            tipo: TipoDieta.vegetariana,
            flexibilidad: Flexibilidad.estricta,
          ),
        ],
      ),
    );
    final pedir = PedirPropuestas(
      comensales: comensales,
      recetas: recetas,
      gustos: gustos,
      comidas: comidas,
      reloj: _RelojFijo(DateTime(2026, 12, 9, 12)),
    );
    final resultado = await pedir(momento: Momento.comida, presentes: {c.id});
    final propuestas = resultado.propuestas;
    expect(propuestas, hasLength(3));
    final todas = {for (final r in await recetas.todas()) r.id: r};
    for (final p in propuestas) {
      final r = todas[p.receta.id]!;
      expect(r.alergenos, isNot(contains(Alergeno.gluten)));
      expect(r.dietasQueCumple, contains(TipoDieta.vegetariana));
      expect(r.aptaComida, isTrue);
    }
    expect(propuestas.map((p) => p.receta.grupo).toSet(), hasLength(3));
  });

  group('copia', () {
    test('exporta y restaura todo, también en otra base', () async {
      await sembrar(db, _marcaFija);
      final c = await comensales.guardar(
        Comensal(id: 0, nombre: 'Ana', alergenos: {Alergeno.huevo}),
      );
      final receta = (await recetas.todas()).first;
      await gustos.fijarPorReceta(c.id, receta.id, GustoReceta.leGusta);
      await comidas.guardar(
        Comida(
          dia: Dia.parse('2026-12-08'),
          momento: Momento.cena,
          recetaId: receta.id,
          comensales: {c.id},
        ),
      );
      final json = await CopiaDatos(db).exportar(DateTime.utc(2026, 12, 9));
      expect(json, contains('"formato": "que-hago-de-comer"'));

      final otra = BaseDatos(NativeDatabase.memory());
      addTearDown(otra.close);
      await sembrar(otra, _marcaFija);
      await CopiaDatos(otra).restaurar(json);
      expect((await RepositorioComensalesSql(otra).todos()).single.alergenos, {
        Alergeno.huevo,
      });
      expect(await RepositorioGustosSql(otra).porReceta(), {
        (c.id, receta.id): GustoReceta.leGusta,
      });
      expect(await RepositorioComidasSql(otra).ultimaVezPorReceta(), {
        receta.id: Dia.parse('2026-12-08'),
      });
      expect(
        await RepositorioRecetasSql(otra).todas(),
        hasLength(recetasSemilla.length),
      );
    });

    test(
      'rechaza ficheros ajenos, versiones nuevas y copias dañadas',
      () async {
        await sembrar(db, _marcaFija);
        final copia = CopiaDatos(db);
        for (final mala in [
          'no es json',
          '{"formato": "otra"}',
          '{"formato": "que-hago-de-comer", "esquema": 99, "tablas": {}}',
          '{"formato": "que-hago-de-comer", "esquema": 1, '
              '"tablas": {"comensales": [{"no_existe": 1}]}}',
        ]) {
          await expectLater(
            copia.restaurar(mala),
            throwsA(isA<ErrorDominio>()),
          );
        }
        expect(await recetas.todas(), hasLength(recetasSemilla.length));
      },
    );

    test('borrar todo deja solo el recetario inicial', () async {
      await sembrar(db, _marcaFija);
      await comensales.guardar(Comensal(id: 0, nombre: 'Ana'));
      await recetas.guardar(nueva('Mía'));
      await CopiaDatos(db).borrarTodo(_marcaFija);
      expect(await comensales.todos(), isEmpty);
      expect(await recetas.todas(), hasLength(recetasSemilla.length));
    });
  });
}
