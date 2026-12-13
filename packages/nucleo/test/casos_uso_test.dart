import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

import 'fakes.dart';

void main() {
  late MemoriaComensales comensales;
  late MemoriaRecetas recetas;
  late MemoriaGustos gustos;
  late MemoriaComidas comidas;
  late RelojFijo reloj;

  setUp(() async {
    comensales = MemoriaComensales();
    recetas = MemoriaRecetas();
    gustos = MemoriaGustos();
    comidas = MemoriaComidas();
    reloj = RelojFijo(DateTime(2026, 12, 11, 13));
    await comensales.guardar(Comensal(id: 0, nombre: 'Carmen'));
    await comensales.guardar(
      Comensal(
        id: 0,
        nombre: 'Lucía',
        alergenos: {Alergeno.frutosCascara},
        dietas: [Dieta(tipo: TipoDieta.vegetariana)],
      ),
    );
  });

  group('PedirPropuestas', () {
    PedirPropuestas caso() => PedirPropuestas(
      reloj: reloj,
      comensales: comensales,
      recetas: recetas,
      gustos: gustos,
      comidas: comidas,
    );

    test('usa la hora para el momento y el historial reciente', () async {
      await recetas.guardar(receta(0, grupo: GrupoPlato.legumbre, cena: false));
      await recetas.guardar(
        receta(0, grupo: GrupoPlato.verdura, dietas: {TipoDieta.vegetariana}),
      );
      await recetas.guardar(
        receta(0, grupo: GrupoPlato.pasta, dietas: {TipoDieta.vegetariana}),
      );
      await comidas.guardar(
        Comida(
          dia: Dia(2026, 12, 10),
          momento: Momento.cena,
          recetaId: 2,
          comensales: const {1, 2},
        ),
      );
      await gustos.fijarPorReceta(1, 3, GustoReceta.leGusta);

      final soloCarmen = await caso()(presentes: {1});
      expect(soloCarmen.propuestas.map((p) => p.receta.id), [3, 1, 2]);

      // Común + aparte: las principales son las del resto; Lucía tiene
      // opciones válidas entre ellas (3 y 2), así que no hay apartado, y
      // la 3, que gusta y podrían comer todos, va primera y destacada.
      final ambas = await caso()(presentes: {1, 2});
      expect(ambas.propuestas.map((p) => p.receta.id), [3, 1, 2]);
      expect(ambas.destacadaParaTodosId, 3);
      expect(ambas.apartes, isEmpty);

      reloj.valor = DateTime(2026, 12, 11, 21);
      final cena = await caso()(presentes: {1});
      expect(cena.propuestas.map((p) => p.receta.id), isNot(contains(1)));
    });

    test('exige presentes que existan', () async {
      expect(() => caso()(presentes: {}), throwsA(isA<ErrorDominio>()));
      expect(() => caso()(presentes: {9}), throwsA(isA<ErrorDominio>()));
    });

    test('respeta los días especiales guardados', () async {
      await comensales.guardar(
        Comensal(
          id: 1,
          nombre: 'Carmen',
          dietas: [
            Dieta(
              tipo: TipoDieta.sinCerdo,
              flexibilidad: Flexibilidad.flexible,
            ),
          ],
        ),
      );
      await recetas.guardar(receta(0, grupo: GrupoPlato.carne));
      expect((await caso()(presentes: {1})).propuestas, isEmpty);
      await comidas.guardarDiaEspecial(
        DiaEspecial(dia: Dia(2026, 12, 11), motivo: 'Cumpleaños'),
      );
      expect((await caso()(presentes: {1})).propuestas, hasLength(1));
    });
  });

  group('RegistrarComida', () {
    RegistrarComida caso() => RegistrarComida(
      comensales: comensales,
      recetas: recetas,
      comidas: comidas,
    );

    test('apunta y permite cambiar el mismo día', () async {
      await recetas.guardar(receta(0, dietas: {TipoDieta.vegetariana}));
      await recetas.guardar(receta(0, dietas: {TipoDieta.vegetariana}));
      final hoy = Dia(2026, 12, 11);
      final antes = await caso()(
        dia: hoy,
        momento: Momento.comida,
        recetaId: 1,
        presentes: {1, 2},
      );
      expect(antes, isNull);
      final previa = await caso()(
        dia: hoy,
        momento: Momento.comida,
        recetaId: 2,
        presentes: {1, 2},
      );
      expect(previa!.recetaId, 1);
      expect(comidas.datos.single.recetaId, 2);
      expect((await comidas.en(hoy, Momento.comida))!.comensales, {1, 2});
      expect(await comidas.ultimaVezPorReceta(), {2: hoy});

      final deshacer = DeshacerComida(comidas);
      await deshacer(hoy, Momento.comida, previa);
      expect(comidas.datos.single.recetaId, 1);
      await deshacer(hoy, Momento.comida, null);
      expect(comidas.datos, isEmpty);
    });

    test('con dieta estricta solo cambia a recetas que la cumplan', () async {
      await recetas.guardar(receta(0, grupo: GrupoPlato.carne));
      expect(
        () => caso()(
          dia: Dia(2026, 12, 11),
          momento: Momento.comida,
          recetaId: 1,
          presentes: {2},
        ),
        throwsA(
          isA<ErrorDominio>().having(
            (e) => e.mensaje,
            'mensaje',
            contains('vegetariana'),
          ),
        ),
      );
      await caso()(
        dia: Dia(2026, 12, 11),
        momento: Momento.comida,
        recetaId: 1,
        presentes: {1},
      );
    });

    test('nunca apunta algo inseguro para un alérgico', () async {
      await recetas.guardar(
        receta(
          0,
          alergenos: {Alergeno.frutosCascara},
          dietas: {TipoDieta.vegetariana},
        ),
      );
      await recetas.guardar(
        receta(0, revisados: false, dietas: {TipoDieta.vegetariana}),
      );
      final hoy = Dia(2026, 12, 11);
      for (final id in [1, 2, 99]) {
        expect(
          () => caso()(
            dia: hoy,
            momento: Momento.cena,
            recetaId: id,
            presentes: {2},
          ),
          throwsA(isA<ErrorDominio>()),
        );
      }
      expect(
        () => caso()(
          dia: hoy,
          momento: Momento.cena,
          recetaId: 1,
          presentes: {7},
        ),
        throwsA(isA<ErrorDominio>()),
      );
    });
  });

  group('Guardar y valorar', () {
    test('GuardarReceta enlaza ingredientes con el catálogo', () async {
      recetas.catalogo.add(IngredienteBase(id: 1, nombre: 'cebolla'));
      final guardada = await GuardarReceta(recetas)(
        receta(
          0,
          ingredientes: [
            LineaIngrediente(texto: '2 cebollas'),
            LineaIngrediente(texto: 'Un poco de comino'),
          ],
        ),
      );
      expect(guardada.id, 1);
      expect(guardada.ingredientes.map((l) => l.baseId), [1, null]);
      expect(guardada.bases, {1});
      expect(await recetas.porUrl('x'), isNull);
    });

    test('GuardarComensal y Valorar delegan en los repositorios', () async {
      final nuevo = await GuardarComensal(comensales)(
        Comensal(id: 0, nombre: 'Pablo'),
      );
      expect(nuevo.id, 3);
      final valorar = Valorar(gustos);
      await valorar.receta(3, 1, GustoReceta.noLeGusta);
      await valorar.ingrediente(3, 1, GustoIngrediente.noLoCome);
      expect(gustos.recetas[(3, 1)], GustoReceta.noLeGusta);
      expect(gustos.ingredientes[(3, 1)], GustoIngrediente.noLoCome);
      await valorar.receta(3, 1, null);
      await valorar.ingrediente(3, 1, null);
      expect(gustos.recetas, isEmpty);
      expect(gustos.ingredientes, isEmpty);
      final archivado = nuevo.copiar(activo: false);
      await comensales.guardar(archivado);
      expect((await comensales.todos()).map((c) => c.nombre), [
        'Carmen',
        'Lucía',
      ]);
    });
  });

  group('aprendizaje conectado', () {
    late MemoriaSenales senales;
    late MemoriaRestos restos;
    late MemoriaDespensa despensa;
    final hoy = Dia(2026, 12, 11);

    setUp(() async {
      senales = MemoriaSenales();
      restos = MemoriaRestos();
      despensa = MemoriaDespensa();
      for (final g in [
        GrupoPlato.legumbre,
        GrupoPlato.pasta,
        GrupoPlato.verdura,
        GrupoPlato.arroz,
      ]) {
        await recetas.guardar(receta(0, grupo: g));
      }
    });

    PedirPropuestas pedir() => PedirPropuestas(
      reloj: reloj,
      comensales: comensales,
      recetas: recetas,
      gustos: gustos,
      comidas: comidas,
      senales: senales,
      despensa: despensa,
      restos: restos,
    );

    RegistrarComida apuntar() => RegistrarComida(
      comensales: comensales,
      recetas: recetas,
      comidas: comidas,
      senales: senales,
    );

    test('lo enseñado se guarda por rondas sin contar como opinión', () async {
      final r1 = await pedir()(presentes: {1});
      expect(r1.propuestas, hasLength(3));
      final vistos = {for (final p in r1.propuestas) p.receta.id};
      await pedir()(presentes: {1}, yaMostradas: vistos);
      expect(senales.vistas.map((m) => m.ronda).toSet(), {1, 2});
      expect(senales.vistas.first.posicion, 1);
      expect(senales.vistas.first.momento, Momento.comida);
      expect(senales.datos, isEmpty);
    });

    test('tres veces enseñada sin elegir deja «pasada» una vez', () async {
      for (var i = 0; i < 4; i++) {
        await pedir()(presentes: {1});
      }
      final pasadas = senales.datos.where((s) => s.tipo == TipoSenal.pasada);
      expect(pasadas, hasLength(3));
      expect(pasadas.map((s) => s.comensalId).toSet(), {1});
    });

    test('elegir, pedir y cambiar dejan su señal', () async {
      final r = await pedir()(presentes: {1});
      final elegida = r.propuestas.first.receta.id;
      await apuntar()(
        dia: hoy,
        momento: Momento.comida,
        recetaId: elegida,
        presentes: {1},
      );
      expect(senales.datos.single.tipo, TipoSenal.elegida);
      expect(senales.vistas.first.elegida, isTrue);

      final otra = r.propuestas.map((p) => p.receta.id).toSet();
      final pedida = [1, 2, 3, 4].firstWhere((id) => !otra.contains(id));
      await apuntar()(
        dia: hoy,
        momento: Momento.comida,
        recetaId: pedida,
        presentes: {1},
      );
      expect(senales.datos.map((s) => (s.recetaId, s.tipo)), [
        (elegida, TipoSenal.elegida),
        (elegida, TipoSenal.cambiada),
        (pedida, TipoSenal.pedida),
      ]);

      // Volver a apuntar lo mismo no repite señales.
      await apuntar()(
        dia: hoy,
        momento: Momento.comida,
        recetaId: pedida,
        presentes: {1},
      );
      expect(senales.datos, hasLength(3));
    });

    test('«Hoy no» y cocinada se anotan para quienes comen', () async {
      final gesto = AnotarGesto(senales);
      await gesto.hoyNo(1, {1, 2}, hoy);
      await gesto.cocinada(2, {1}, hoy);
      expect(senales.datos.map((s) => (s.comensalId, s.recetaId, s.tipo)), [
        (1, 1, TipoSenal.hoyNo),
        (2, 1, TipoSenal.hoyNo),
        (1, 2, TipoSenal.cocinada),
      ]);
      final r = await pedir()(presentes: {1});
      expect(r.propuestas.first.receta.id, isNot(1));
    });

    test(
      'el resto en la nevera, la despensa y el nivel llegan al motor',
      () async {
        await recetas.guardar(receta(5, grupo: GrupoPlato.carne, minutos: 120));
        restos.datos.add(
          Resto(
            id: 1,
            recetaId: 1,
            raciones: 2,
            lugar: LugarResto.nevera,
            guardadoEl: hoy,
            caducaEl: hoy.sumar(2),
          ),
        );
        restos.datos.add(
          Resto(
            id: 2,
            recetaId: 2,
            raciones: 2,
            lugar: LugarResto.nevera,
            guardadoEl: hoy.sumar(-5),
            caducaEl: hoy.sumar(-3),
            estado: EstadoResto.comido,
          ),
        );
        final r = await pedir()(
          presentes: {1},
          nivelCocinero: NivelCocina.pasoAPaso,
        );
        expect(r.descartes[Filtro.conResto], 1);
        expect(r.propuestas.map((p) => p.receta.id), isNot(contains(1)));
        expect(r.propuestas.map((p) => p.receta.id), isNot(contains(5)));
      },
    );

    test('«Sorpréndeme» pide una novedad', () async {
      final r = await pedir()(presentes: {1}, sorprendeme: true);
      expect(r.propuestas.where((p) => p.paraProbar), hasLength(1));
      expect(senales.vistas.where((m) => m.paraProbar), hasLength(1));
    });
  });
}
