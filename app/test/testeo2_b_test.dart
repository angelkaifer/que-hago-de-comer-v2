import 'package:datos/datos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/ajustes/plan_avisos.dart';
import 'package:que_hago_de_comer/hoy/que_comisteis.dart';

import 'ayudantes.dart';

/// Repositorios en memoria mínimos para el motor de propuestas.
class _Comensales implements RepositorioComensales {
  _Comensales(this.datos);
  final List<Comensal> datos;
  @override
  Future<List<Comensal>> todos({bool soloActivos = true}) async => datos;
  @override
  Future<Comensal> guardar(Comensal comensal) async => comensal;
}

class _Recetas implements RepositorioRecetas {
  _Recetas(this.datos);
  final List<Receta> datos;
  @override
  Future<List<Receta>> todas({bool conArchivadas = false}) async => datos;
  @override
  Future<Receta?> porId(int id) async =>
      datos.where((r) => r.id == id).firstOrNull;
  @override
  Future<Receta?> porUrl(String url) async => null;
  @override
  Future<Receta> guardar(Receta receta) async => receta;
  @override
  Future<List<IngredienteBase>> ingredientesBase() async => const [];
}

class _Gustos implements RepositorioGustos {
  _Gustos(this.datos);
  final Map<(int, int), GustoReceta> datos;
  @override
  Future<Map<(int, int), GustoReceta>> porReceta() async => datos;
  @override
  Future<Map<(int, int), GustoIngrediente>> porIngrediente() async => const {};
  @override
  Future<void> fijarPorReceta(int c, int r, GustoReceta? g) async {}
  @override
  Future<void> fijarPorIngrediente(int c, int b, GustoIngrediente? g) async {}
}

class _Comidas implements RepositorioComidas {
  @override
  Future<List<Comida>> entre(Dia desde, Dia hasta) async => const [];
  @override
  Future<Comida?> en(Dia dia, Momento momento) async => null;
  @override
  Future<Map<int, Dia>> ultimaVezPorReceta() async => const {};
  @override
  Future<void> guardar(Comida comida) async {}
  @override
  Future<void> anadir(Comida comida) async {}
  @override
  Future<void> borrarPlato(Dia dia, Momento momento, int recetaId) async {}
  @override
  Future<void> borrar(Dia dia, Momento momento) async {}
  @override
  Future<List<DiaEspecial>> diasEspecialesDesde(Dia desde) async => const [];
  @override
  Future<void> guardarDiaEspecial(DiaEspecial dia) async {}
  @override
  Future<void> borrarDiaEspecial(Dia dia, Momento? momento) async {}
}

Receta _receta(
  int id, {
  GrupoPlato grupo = GrupoPlato.otro,
  Set<Alergeno> alergenos = const {},
  Set<TipoDieta> dietas = const {},
  List<String> ingredientes = const [],
}) => Receta(
  id: id,
  titulo: 'Receta $id',
  grupo: grupo,
  minutos: 30,
  raciones: 4,
  alergenos: alergenos,
  dietasQueCumple: dietas,
  ingredientes: [for (final i in ingredientes) LineaIngrediente(texto: i)],
);

void main() {
  final hoy = DateTime(2026, 12, 14, 13);

  group('10: común + aparte grande', () {
    test('ninguna principal vale para dos: un solo apartado compartido '
        'con tres opciones', () async {
      final comensales = [
        Comensal(id: 1, nombre: 'Carmen'),
        Comensal(id: 2, nombre: 'Lucía', alergenos: {Alergeno.gluten}),
        Comensal(
          id: 3,
          nombre: 'Omar',
          dietas: [Dieta(tipo: TipoDieta.sinCerdo)],
        ),
      ];
      final recetas = [
        // Principales que le encantan a Carmen: con gluten y cerdo.
        for (var i = 1; i <= 6; i++)
          _receta(
            i,
            grupo: GrupoPlato.values[i % GrupoPlato.values.length],
            alergenos: {Alergeno.gluten},
          ),
        // Apartes sin gluten y sin cerdo.
        for (var i = 7; i <= 15; i++)
          _receta(
            i,
            grupo: GrupoPlato.values[i % GrupoPlato.values.length],
            dietas: {TipoDieta.sinCerdo, TipoDieta.sinGluten},
          ),
      ];
      final pedir = PedirPropuestas(
        reloj: RelojFijo(hoy),
        comensales: _Comensales(comensales),
        recetas: _Recetas(recetas),
        gustos: _Gustos({
          for (var i = 1; i <= 6; i++) (1, i): GustoReceta.leEncanta,
        }),
        comidas: _Comidas(),
      );
      final resultado = await pedir(presentes: {1, 2, 3});
      expect(resultado.propuestas, hasLength(3));
      expect(
        resultado.propuestas.every(
          (p) => p.receta.alergenos.contains(Alergeno.gluten),
        ),
        isTrue,
      );
      // Un solo apartado para Lucía y Omar, con sus tres opciones.
      expect(resultado.apartes, hasLength(1));
      final aparte = resultado.apartes.single;
      expect(aparte.nombres, ['Lucía', 'Omar']);
      expect(aparte.propuestas, hasLength(3));
      for (final p in aparte.propuestas) {
        expect(p.receta.alergenos, isNot(contains(Alergeno.gluten)));
        expect(p.receta.dietasQueCumple, contains(TipoDieta.sinCerdo));
      }
    });

    test('la que gusta y pueden comer todos va primera y destacada', () async {
      final comensales = [
        Comensal(id: 1, nombre: 'Carmen'),
        Comensal(id: 2, nombre: 'Lucía', alergenos: {Alergeno.gluten}),
      ];
      final recetas = [
        _receta(1, grupo: GrupoPlato.pasta, alergenos: {Alergeno.gluten}),
        _receta(2, grupo: GrupoPlato.legumbre, dietas: {TipoDieta.sinGluten}),
        _receta(3, grupo: GrupoPlato.carne, alergenos: {Alergeno.gluten}),
        _receta(4, grupo: GrupoPlato.pescado, alergenos: {Alergeno.gluten}),
        _receta(5, grupo: GrupoPlato.verdura, dietas: {TipoDieta.sinGluten}),
        _receta(6, grupo: GrupoPlato.sopa, dietas: {TipoDieta.sinGluten}),
      ];
      final pedir = PedirPropuestas(
        reloj: RelojFijo(hoy),
        comensales: _Comensales(comensales),
        recetas: _Recetas(recetas),
        gustos: _Gustos({
          (1, 1): GustoReceta.leEncanta,
          (1, 2): GustoReceta.leGusta,
          (1, 3): GustoReceta.leEncanta,
        }),
        comidas: _Comidas(),
      );
      final resultado = await pedir(presentes: {1, 2});
      // Lucía tiene opción válida (la 2): no hay apartado.
      expect(resultado.apartes, isEmpty);
      expect(resultado.destacadaParaTodosId, 2);
      expect(resultado.propuestas.first.receta.id, 2);
    });

    test('límite de platos: 2 general, más con >2 casos especiales', () {
      final dia = Dia.de(hoy);
      Comensal especial(int id) =>
          Comensal(id: id, nombre: 'P$id', alergenos: {Alergeno.gluten});
      expect(limitePlatos([Comensal(id: 1, nombre: 'Carmen')], dia), 2);
      expect(limitePlatos([especial(1), especial(2)], dia), 2);
      expect(limitePlatos([especial(1), especial(2), especial(3)], dia), 4);
    });
  });

  group('16-17+28: dietas por comensal', () {
    test('decisiones sin sin gluten ni sin lactosa', () {
      expect(TipoDieta.decisiones, [
        TipoDieta.vegetariana,
        TipoDieta.vegana,
        TipoDieta.sinCerdo,
      ]);
    });

    test('dieta propia: evita ingredientes y exige decisiones', () {
      final dieta = DietaPropia(
        comensalId: 2,
        nombre: 'Sin cebolla',
        evitar: ['cebolla'],
        exige: {TipoDieta.vegetariana},
      );
      expect(
        dieta.admite(
          ingredientes: ['1 cebolla', '2 huevos'],
          dietasQueCumple: {TipoDieta.vegetariana},
        ),
        isFalse,
      );
      expect(
        dieta.admite(ingredientes: ['2 huevos'], dietasQueCumple: const {}),
        isFalse,
      );
      expect(
        dieta.admite(
          ingredientes: ['2 huevos'],
          dietasQueCumple: {TipoDieta.vegetariana},
        ),
        isTrue,
      );
      // Guardada y leída vuelve igual.
      expect(DietaPropia.desde(dieta.aDatos()), dieta);
    });

    test('la dieta vegana de un comensal filtra las ideas', () async {
      final pedir = PedirPropuestas(
        reloj: RelojFijo(hoy),
        comensales: _Comensales([
          Comensal(id: 1, nombre: 'Carmen'),
          Comensal(id: 2, nombre: 'Lucía'),
        ]),
        recetas: _Recetas([
          for (var i = 1; i <= 9; i++)
            _receta(
              i,
              grupo: GrupoPlato.values[i % GrupoPlato.values.length],
              dietas: {if (i > 6) TipoDieta.vegana},
            ),
        ]),
        gustos: _Gustos({
          for (var i = 1; i <= 6; i++) (1, i): GustoReceta.leEncanta,
        }),
        comidas: _Comidas(),
      );
      final resultado = await pedir(
        presentes: {1, 2},
        patronesPorComensal: {2: PatronAlimentario.vegano},
      );
      // Las principales son de Carmen; ninguna vale para Lucía, así que
      // tiene su apartado con platos veganos.
      expect(resultado.apartes, hasLength(1));
      expect(resultado.apartes.single.nombres, ['Lucía']);
      for (final p in resultado.apartes.single.propuestas) {
        expect(p.receta.dietasQueCumple, contains(TipoDieta.vegana));
      }
    });

    test('menú comida y cena según gustos y dieta de cada comensal', () {
      final familia = [
        Comensal(id: 1, nombre: 'Carmen'),
        Comensal(
          id: 2,
          nombre: 'Omar',
          dietas: [Dieta(tipo: TipoDieta.sinCerdo)],
        ),
      ];
      final recetas = [
        for (var i = 1; i <= 30; i++)
          _receta(
            i,
            grupo: GrupoPlato.values[i % GrupoPlato.values.length],
            dietas: {if (i.isEven) TipoDieta.sinCerdo},
            ingredientes: [if (i == 2) '1 cebolla'],
          ),
      ];
      final menu = generarMenu(
        recetas: recetas,
        comensales: familia,
        patron: PatronAlimentario.mediterraneo,
        desde: Dia.de(hoy),
        dias: 7,
        dietasPropias: [
          DietaPropia(
            comensalId: 1,
            nombre: 'Sin cebolla',
            evitar: ['cebolla'],
          ),
        ],
        patronesPorComensal: {2: PatronAlimentario.vegetariano},
        gustos: {(1, 4): GustoReceta.leEncanta},
      );
      expect(menu.huecos, hasLength(14));
      final porId = {for (final r in recetas) r.id: r};
      for (final hueco in menu.huecos) {
        final receta = porId[hueco.recetaId];
        if (receta == null) continue;
        expect(receta.dietasQueCumple, contains(TipoDieta.sinCerdo));
        expect(receta.id, isNot(2));
      }
    });
  });

  group('31: recién creado no pregunta', () {
    (Dia, Momento)? preguntar({
      required DateTime ahora,
      required Dia creado,
      Set<(Dia, Momento)> apuntados = const {},
    }) => huecoQuePreguntar(
      ahora: ahora,
      horaComida: HoraDia(12, 30),
      horaCena: HoraDia(20, 0),
      perfilCreado: creado,
      apuntados: apuntados,
      respondidos: const {},
    );

    test('el día de crear el perfil no pregunta por ayer', () {
      expect(preguntar(ahora: hoy, creado: Dia.de(hoy)), isNull);
    });

    test('pasada la hora fijada sin usar la app, pregunta', () {
      final creado = Dia.de(hoy).sumar(-3);
      expect(preguntar(ahora: hoy, creado: creado), (
        Dia.de(hoy),
        Momento.comida,
      ));
      // Antes de la hora de la comida, pregunta por la cena de ayer.
      expect(preguntar(ahora: DateTime(2026, 12, 14, 10), creado: creado), (
        Dia.de(hoy).sumar(-1),
        Momento.cena,
      ));
    });

    test('si se apuntó a su hora, no pregunta por ese hueco', () {
      final creado = Dia.de(hoy).sumar(-3);
      final hueco = preguntar(
        ahora: hoy,
        creado: creado,
        apuntados: {(Dia.de(hoy), Momento.comida)},
      );
      expect(hueco, (Dia.de(hoy).sumar(-1), Momento.cena));
    });
  });

  test('33: quién no puede comerlo, por nombre y motivo', () {
    final fuera = quienesNoPuedenComer(
      _receta(1, alergenos: {Alergeno.gluten}),
      familia.map((c) => c.copiar(id: c.nombre == 'Carmen' ? 1 : 2)).toList(),
      Dia.de(hoy),
    );
    expect(fuera, hasLength(1));
    expect(fuera.single.$1.nombre, 'Lucía');
    expect(fuera.single.$2, contains('gluten'));
  });

  testWidgets('31+12: sin pregunta al crear y otra cosa es comimos fuera', (
    tester,
  ) async {
    final db = await abrir(tester, hoy, comensales: familia);
    expect(find.textContaining('¿Qué comisteis?'), findsNothing);
    // Aviso permanente en Ajustes > Avisos hacia alimentar el modelo.
    await tocar(tester, find.byTooltip('Ajustes'));
    await buscar(tester, find.text('Alimentar lo que la app aprende'));
    await tocar(tester, find.text('Alimentar lo que la app aprende'));
    // Testeo 4: primero el centro de bloques; «¿qué comisteis?» va debajo.
    await buscar(tester, find.text('Otra cosa'));
    expect(find.text('Otra cosa'), findsOneWidget);
    await tocar(tester, find.text('Otra cosa'));
    await tester.enterText(
      find.byType(TextField).last,
      'Un plato que no existe en casa',
    );
    await tester.pump();
    await tocar(tester, find.text('Apuntarlo'));
    expect(find.text('No está en el recetario'), findsOneWidget);
    expect(find.text('Crear la receta'), findsOneWidget);
    await tocar(tester, find.text('No, comimos fuera'));
    final guardado = await tester.runAsync(
      () => RepositorioAjustesSql(db).leer('que_comisteis'),
    );
    expect(guardado, contains('"tipo":"fuera"'));
  });

  testWidgets('33: apuntar con gluten avisa y añade el aparte de Lucía', (
    tester,
  ) async {
    await abrir(tester, hoy, comensales: familia);
    await buscar(tester, find.text('Añadir un plato'));
    await tocar(tester, find.text('Añadir un plato'));
    await tester.enterText(
      find.byType(TextField).first,
      'Espaguetis a la boloñesa',
    );
    await asentar(tester);
    await tocar(
      tester,
      find.widgetWithText(ListTile, 'Espaguetis a la boloñesa').first,
    );
    expect(find.textContaining('Lucía no podría comerlo'), findsOneWidget);
    expect(find.textContaining('segundo plato para Lucía'), findsOneWidget);
    await tocar(tester, find.text('Añadir un plato para Lucía'));
    await tester.enterText(find.byType(TextField).first, 'Lentejas estofadas');
    await asentar(tester);
    await tocar(
      tester,
      find.widgetWithText(ListTile, 'Lentejas estofadas').first,
    );
    expect(find.textContaining('segundo plato de la elección'), findsWidgets);
    await buscar(tester, find.textContaining('Plato aparte para Lucía'));
    expect(find.textContaining('Plato aparte para Lucía'), findsOneWidget);
  });

  testWidgets('16-17+37: dietas por comensal y dieta propia', (tester) async {
    final db = await abrir(tester, hoy, comensales: familia);
    await buscar(tester, find.text('Menú de la semana'));
    await tocar(tester, find.text('Menú de la semana').first);
    await buscar(
      tester,
      find.textContaining('Decisiones alimenticias y dietas, por comensal'),
    );
    expect(
      find.textContaining('Decisiones alimenticias y dietas, por comensal'),
      findsOneWidget,
    );
    await buscar(tester, find.text('Dietas por comensal'));
    await tocar(tester, find.text('Dietas por comensal'));
    expect(find.text('Cada comensal, su dieta'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'Sin gluten'), findsNothing);
    expect(find.widgetWithText(FilterChip, 'Sin lactosa'), findsNothing);
    await tocar(tester, find.widgetWithText(FilterChip, 'Vegetariana').first);
    final comensales = await tester.runAsync(
      () => RepositorioComensalesSql(db).todos(),
    );
    expect(
      comensales!.first.dietas.map((d) => d.tipo),
      contains(TipoDieta.vegetariana),
    );
    await buscar(tester, find.text('Crear dieta propia').first);
    await tocar(tester, find.text('Crear dieta propia').first);
    await tester.enterText(find.byType(TextField).first, 'Sin cebolla');
    await tester.enterText(find.byType(TextField).last, 'cebolla');
    await tocar(tester, find.text('Crear dieta'));
    expect(find.text('Sin cebolla'), findsWidgets);
    final guardado = await tester.runAsync(
      () => RepositorioAjustesSql(db).leer('dietas_propias'),
    );
    expect(guardado, contains('Sin cebolla'));
  });

  testWidgets('28: menú fijado enseña el plato sin «Dame 3 ideas»', (
    tester,
  ) async {
    await abrir(tester, hoy, comensales: familia);
    await buscar(tester, find.text('Menú de la semana'));
    await tocar(tester, find.text('Menú de la semana').first);
    // Testeo 4: «Crear mi menú así» propone y enciende el menú.
    await buscar(tester, find.text('Crear mi menú así'));
    await tocar(tester, find.text('Crear mi menú así'));
    await buscar(tester, find.textContaining('Menú programado: Encendido'));
    expect(find.textContaining('Menú programado: Encendido'), findsOneWidget);
    await tester.tapAt(const Offset(28, 28));
    await asentar(tester);
    await buscar(tester, find.textContaining('Menú programado de hoy'));
    expect(find.textContaining('Menú programado de hoy'), findsOneWidget);
    expect(find.text('Dame tres ideas'), findsNothing);
  });
}
