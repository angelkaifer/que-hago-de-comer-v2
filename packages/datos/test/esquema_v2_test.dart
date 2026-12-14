import 'package:datos/datos.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

import 'drift/schema.dart';

String _marca() => '2026-12-10T10:00:00.000Z';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('migración', () {
    late SchemaVerifier verificador;
    setUpAll(() => verificador = SchemaVerifier(GeneratedHelper()));

    test('de la versión 1 a la actual conserva las recetas', () async {
      final esquema = await verificador.schemaAt(1);
      esquema.rawDatabase.execute(
        'INSERT INTO recetas (titulo, grupo, apta_comida, apta_cena, minutos, '
        'raciones, origen, alergenos_revisados, archivada, creada_en, '
        "actualizada_en) VALUES ('Lentejas', 'legumbre', 1, 0, 50, 4, "
        "'propia', 1, 0, 'x', 'x')",
      );
      final db = BaseDatos(esquema.newConnection());
      await verificador.migrateAndValidate(db, 11);
      final r = (await RepositorioRecetasSql(db, _marca).todas()).single;
      expect(r.titulo, 'Lentejas');
      expect(r.temporada, Temporada.todoElAno);
      expect(r.nota, isNull);
      expect(r.etiquetas, isEmpty);
      expect(await RepositorioDespensaSql(db).todo(), isEmpty);
      await db.close();
    });
  });

  test('de la versión 2 a la actual añade las facetas vacías', () async {
    final verificador = SchemaVerifier(GeneratedHelper());
    final esquema = await verificador.schemaAt(2);
    esquema.rawDatabase.execute(
      'INSERT INTO recetas (titulo, grupo, apta_comida, apta_cena, minutos, '
      'raciones, origen, alergenos_revisados, archivada, temporada, '
      "creada_en, actualizada_en) VALUES ('Lentejas', 'legumbre', 1, 0, 50, "
      "4, 'propia', 1, 0, 'frio', 'x', 'x')",
    );
    final db = BaseDatos(esquema.newConnection());
    await verificador.migrateAndValidate(db, 11);
    final r = (await RepositorioRecetasSql(db, _marca).todas()).single;
    expect(r.temporada, Temporada.frio);
    expect(r.estilo, isNull);
    await RepositorioRecetasSql(db, _marca).guardar(
      r.copiar(
        estilo: Estilo.cuchara,
        tecnica: Tecnica.guisado,
        formato: Formato.unico,
      ),
    );
    final g = (await RepositorioRecetasSql(db, _marca).todas()).single;
    expect(
      (g.estilo, g.tecnica, g.formato),
      (Estilo.cuchara, Tecnica.guisado, Formato.unico),
    );
    await db.close();
  });

  test('de la versión 3 a la 4: guion y nivel de cocina', () async {
    final verificador = SchemaVerifier(GeneratedHelper());
    final esquema = await verificador.schemaAt(3);
    esquema.rawDatabase
      ..execute(
        "INSERT INTO comensales (nombre, activo, creado_en) VALUES ('Ana', 1, 'x')",
      )
      ..execute(
        'INSERT INTO recetas (titulo, grupo, apta_comida, apta_cena, minutos, '
        'raciones, origen, alergenos_revisados, archivada, temporada, '
        "creada_en, actualizada_en) VALUES ('Lentejas', 'legumbre', 1, 0, 50, "
        "4, 'propia', 1, 0, 'frio', 'x', 'x')",
      );
    final db = BaseDatos(esquema.newConnection());
    await verificador.migrateAndValidate(db, 11);
    final recetas = RepositorioRecetasSql(db, _marca);
    final r = (await recetas.todas()).single;
    expect(r.guion, isNull);
    final guion = GuionReceta.desdeTexto(
      '{"f":[{"n":"Guisar","d":"40 min","r":"Todo a la olla.",'
      '"p":[{"a":"Guisa a fuego suave.","m":40}]}]}',
    );
    await recetas.guardar(r.copiar(guion: guion, pasos: guion.pasosPlanos));
    final g = (await recetas.todas()).single;
    expect(g.guion?.aTexto(), guion.aTexto());
    expect(g.pasos, ['Guisa a fuego suave. (40 min)']);
    final comensales = RepositorioComensalesSql(db, _marca);
    final ana = (await comensales.todos()).single;
    expect(ana.nivelCocina, isNull);
    await comensales.guardar(ana.copiar(nivelCocina: NivelCocina.pasoAPaso));
    expect(
      (await comensales.todos()).single.nivelCocina,
      NivelCocina.pasoAPaso,
    );
    await db.close();
  });

  test('de la versión 4 a la 5: restos y respuestas', () async {
    final verificador = SchemaVerifier(GeneratedHelper());
    final esquema = await verificador.schemaAt(4);
    esquema.rawDatabase.execute(
      'INSERT INTO recetas (titulo, grupo, apta_comida, apta_cena, minutos, '
      'raciones, origen, alergenos_revisados, archivada, temporada, '
      "creada_en, actualizada_en) VALUES ('Lentejas', 'legumbre', 1, 0, 50, "
      "4, 'propia', 1, 0, 'frio', 'x', 'x')",
    );
    final db = BaseDatos(esquema.newConnection());
    await verificador.migrateAndValidate(db, 11);
    final restos = RepositorioRestosSql(db);
    expect(await restos.todos(), isEmpty);
    final receta = (await RepositorioRecetasSql(db, _marca).todas()).single;
    final martes = Dia.parse('2026-12-08');
    final r = await restos.guardar(
      guardarResto(
        receta: receta,
        cantidad: CantidadResto.unaODos,
        lugar: LugarResto.nevera,
        hoy: martes,
      )!,
    );
    expect(r.id, greaterThan(0));
    await restos.guardar(r.cerrar(EstadoResto.comido, martes.sumar(1)));
    final leido = (await restos.todos()).single;
    expect(leido.estado, EstadoResto.comido);
    expect(leido.cerradoEl, martes.sumar(1));
    expect(leido.caducaEl, martes.sumar(3));
    await restos.anotarSobra(receta.id, martes, CantidadResto.unaODos);
    await restos.anotarSobra(receta.id, martes, CantidadResto.nada);
    await restos.anotarSobra(
      receta.id,
      martes,
      CantidadResto.mas,
      buscado: true,
    );
    expect(await restos.sobrasDe(receta.id), [true, false, false]);
    await db.close();
  });

  test('de la versión 5 a la 6: gasto, tickets y lista', () async {
    final verificador = SchemaVerifier(GeneratedHelper());
    final esquema = await verificador.schemaAt(5);
    esquema.rawDatabase.execute(
      'INSERT INTO ingredientes_base (nombre, sinonimos, basico) '
      "VALUES ('leche', '', 0)",
    );
    final db = BaseDatos(esquema.newConnection());
    await verificador.migrateAndValidate(db, 11);
    final compras = RepositorioComprasSql(db);
    final hoy = Dia(2026, 12, 10);
    final catalogo = await RepositorioRecetasSql(db, _marca).ingredientesBase();
    expect(await compras.gastos(), isEmpty);

    await compras.anotarGastos(
      gastosDeTicket(leerTicket('LECHE ENT 1L 0,95', catalogo), hoy),
    );
    final gasto = (await compras.gastos()).single;
    expect(gasto.importe, 0.95);
    expect(gasto.baseId, catalogo.single.id);
    expect(gasto.categoria, CategoriaGasto.lacteosHuevos);
    expect(gasto.dia, hoy);

    await compras.aprender(
      'limpia',
      DestinoLinea.drogueria,
      CategoriaGasto.otros,
    );
    await compras.aprender('limpia', DestinoLinea.gasto, CategoriaGasto.menaje);
    expect(
      (await compras.aprendido())['limpia']?.categoria,
      CategoriaGasto.menaje,
    );

    await compras.guardarArticulo(articuloDeTexto('leche', catalogo));
    final articulo = (await compras.lista()).single;
    expect(articulo.baseId, catalogo.single.id);
    await compras.guardarArticulo(articulo.marcar(comprado: true));
    expect((await compras.lista()).single.comprado, isTrue);
    await compras.borrarArticulo(articulo.id);
    expect(await compras.lista(), isEmpty);
    await db.close();
  });

  test('de la versión 7 a la 8: restos con la comida en que se comieron', () async {
    final verificador = SchemaVerifier(GeneratedHelper());
    final esquema = await verificador.schemaAt(7);
    esquema.rawDatabase
      ..execute(
        'INSERT INTO recetas (titulo, grupo, apta_comida, apta_cena, minutos, '
        'raciones, origen, alergenos_revisados, archivada, temporada, '
        "creada_en, actualizada_en) VALUES ('Lentejas', 'legumbre', 1, 0, 50, "
        "4, 'propia', 1, 0, 'frio', 'x', 'x')",
      )
      ..execute(
        'INSERT INTO restos (receta_id, raciones, lugar, guardado_el, '
        "caduca_el, buscado, estado) VALUES (1, 1.5, 'nevera', '2026-12-08', "
        "'2026-12-11', 0, 'pendiente')",
      );
    final db = BaseDatos(esquema.newConnection());
    await verificador.migrateAndValidate(db, 11);
    final restos = RepositorioRestosSql(db);
    final antiguo = (await restos.todos()).single;
    expect(antiguo.comidoEn, isNull);
    await restos.guardar(
      antiguo.cerrar(
        EstadoResto.comido,
        Dia(2026, 12, 9),
        momento: Momento.cena,
      ),
    );
    expect((await restos.todos()).single.comidoEn, Momento.cena);
    await db.close();
  });

  test('de la versión 6 a la 7: señales y propuestas enseñadas', () async {
    final verificador = SchemaVerifier(GeneratedHelper());
    final esquema = await verificador.schemaAt(6);
    final db = BaseDatos(esquema.newConnection());
    await verificador.migrateAndValidate(db, 11);
    final hoy = Dia(2026, 12, 10);
    final c = await RepositorioComensalesSql(
      db,
      _marca,
    ).guardar(Comensal(id: 0, nombre: 'Ana'));
    final r = await RepositorioRecetasSql(db, _marca).guardar(
      Receta(
        id: 0,
        titulo: 'Lentejas',
        grupo: GrupoPlato.legumbre,
        minutos: 40,
        raciones: 4,
      ),
    );
    final senales = RepositorioSenalesSql(db);
    expect(await senales.senales(desde: hoy.sumar(-30)), isEmpty);
    await senales.anotar(const []);
    await senales.anotar([
      Senal(
        comensalId: c.id,
        recetaId: r.id,
        tipo: TipoSenal.encanta,
        fecha: hoy.sumar(-40),
      ),
      Senal(
        comensalId: c.id,
        recetaId: r.id,
        tipo: TipoSenal.elegida,
        fecha: hoy,
      ),
    ]);
    final recientes = await senales.senales(desde: hoy.sumar(-30));
    expect(recientes.single.tipo, TipoSenal.elegida);
    expect(recientes.single.fecha, hoy);

    expect(await senales.marcarElegida(hoy, Momento.comida, r.id), isFalse);
    await senales.anotarMostradas(const []);
    await senales.anotarMostradas([
      for (final ronda in [1, 2])
        PropuestaMostrada(
          dia: hoy,
          momento: Momento.comida,
          recetaId: r.id,
          posicion: 3,
          ronda: ronda,
          paraProbar: ronda == 2,
          cansancio: 0.7,
        ),
    ]);
    expect(await senales.marcarElegida(hoy, Momento.cena, r.id), isFalse);
    expect(await senales.marcarElegida(hoy, Momento.comida, r.id), isTrue);
    final mostradas = await senales.mostradas(desde: hoy);
    expect(mostradas.map((m) => m.elegida), [false, true]);
    expect(mostradas.last.paraProbar, isTrue);
    expect(mostradas.last.cansancio, 0.7);
    expect(mostradas.last.posicion, 3);
    expect(await senales.mostradas(desde: hoy.sumar(1)), isEmpty);
    await db.close();
  });

  group('esquema 2', () {
    late BaseDatos db;
    late RepositorioRecetasSql recetas;
    setUp(() {
      db = BaseDatos(NativeDatabase.memory());
      recetas = RepositorioRecetasSql(db, _marca);
    });
    tearDown(() => db.close());

    test('nota, foto, temporada, etiquetas y versiones', () async {
      final base = await recetas.guardar(
        Receta(
          id: 0,
          titulo: 'Lentejas de la abuela',
          grupo: GrupoPlato.legumbre,
          minutos: 60,
          raciones: 4,
          nota: '  A Lucía, la zanahoria triturada.  ',
          foto: 'abc.jpg',
          temporada: Temporada.frio,
          etiquetas: {'Tupper', ' Domingo ', ''},
        ),
      );
      expect(base.nota, 'A Lucía, la zanahoria triturada.');
      expect(base.foto, 'abc.jpg');
      expect(base.temporada, Temporada.frio);
      expect(base.etiquetas, {'Tupper', 'Domingo'});
      final rapida = await recetas.guardar(base.version('Lentejas rápidas'));
      expect(rapida.versionDe, base.id);
      expect(rapida.etiquetas, {'Tupper', 'Domingo'});
      expect(rapida.foto, 'abc.jpg');
      expect(rapida.version('Otra').versionDe, base.id);
      await recetas.guardar(base.copiar(etiquetas: {'Tupper'}, sinFoto: true));
      final cambiada = (await recetas.porId(base.id))!;
      expect(cambiada.etiquetas, {'Tupper'});
      expect(cambiada.foto, isNull);
      expect(await recetas.etiquetas(), ['Domingo', 'Tupper']);
      await recetas.guardar(rapida.copiar(etiquetas: {}));
      expect(await recetas.etiquetas(), ['Tupper']);
    });

    test('despensa: fijar, reemplazar y olvidar', () async {
      await sembrar(db, _marca);
      final base = (await recetas.ingredientesBase()).first.id;
      final despensa = RepositorioDespensaSql(db);
      final hoy = Dia(2026, 12, 10);
      await despensa.fijar([
        ArticuloDespensa(
          baseId: base,
          estado: EstadoDespensa.tengo,
          fecha: hoy,
          fuente: FuenteDespensa.ticket,
        ),
      ]);
      await despensa.fijar([
        ArticuloDespensa(
          baseId: base,
          estado: EstadoDespensa.siempre,
          fecha: hoy,
          fuente: FuenteDespensa.arranque,
        ),
      ]);
      final a = (await despensa.todo()).single;
      expect(a.estado, EstadoDespensa.siempre);
      expect(a.fuente, FuenteDespensa.arranque);
      expect(a.fecha, hoy);
      expect(a.confianza, 0.95);
      await despensa.olvidar(base);
      expect(await despensa.todo(), isEmpty);
    });
  });
}
