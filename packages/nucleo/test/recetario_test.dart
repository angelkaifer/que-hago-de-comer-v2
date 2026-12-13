import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

final hoy = Dia(2026, 12, 10);

final catalogo = [
  IngredienteBase(id: 1, nombre: 'huevo', sinonimos: ['huevos']),
  IngredienteBase(id: 2, nombre: 'calabacin'),
  IngredienteBase(id: 3, nombre: 'merluza'),
  IngredienteBase(id: 4, nombre: 'harina'),
];

Receta receta(
  int id,
  String titulo,
  List<int> bases, {
  int minutos = 20,
  Set<Alergeno> alergenos = const {},
  Set<TipoDieta> dietas = const {},
}) => Receta(
  id: id,
  titulo: titulo,
  grupo: GrupoPlato.otro,
  minutos: minutos,
  raciones: 4,
  alergenos: alergenos,
  dietasQueCumple: dietas,
  ingredientes: [
    for (final b in bases)
      LineaIngrediente(texto: '1 ${catalogo[b - 1].nombre}', baseId: b),
  ],
);

void main() {
  final tortilla = receta(
    1,
    'Tortilla de calabacín',
    [1, 2],
    alergenos: {Alergeno.huevo},
    dietas: {TipoDieta.vegetariana},
  );
  final merluza = receta(
    2,
    'Merluza rebozada',
    [3, 4, 1],
    minutos: 45,
    alergenos: {Alergeno.pescado, Alergeno.gluten, Alergeno.huevo},
  );
  final crema = receta(
    3,
    'Crema de calabacín',
    [2],
    dietas: {TipoDieta.vegetariana, TipoDieta.vegana},
  );
  final recetas = [tortilla, merluza, crema];
  final carmen = Comensal(id: 1, nombre: 'Carmen');
  final lucia = Comensal(id: 2, nombre: 'Lucía', alergenos: {Alergeno.gluten});
  final pablo = Comensal(
    id: 3,
    nombre: 'Pablo',
    dietas: [Dieta(tipo: TipoDieta.vegetariana)],
  );
  final familia = [carmen, lucia, pablo];
  final gustos = {
    (1, 1): GustoReceta.leGusta,
    (2, 1): GustoReceta.leGusta,
    (1, 2): GustoReceta.leGusta,
    (3, 2): GustoReceta.noLeGusta,
  };
  final despensa = DespensaProbable(
    articulos: [
      ArticuloDespensa(baseId: 1, estado: EstadoDespensa.tengo, fecha: hoy),
      ArticuloDespensa(baseId: 2, estado: EstadoDespensa.tengo, fecha: hoy),
    ],
    catalogo: catalogo,
    hoy: hoy,
  );

  List<FichaRecetario> fichas({DespensaProbable? con}) => fichasRecetario(
    recetas: recetas,
    comensales: familia,
    gustos: gustos,
    ultimaVez: {1: hoy.sumar(-3), 2: hoy.sumar(-40)},
    despensa: con,
    catalogo: catalogo,
    hoy: hoy,
  );

  test('la ficha cruza gustos, alergias, dietas, historial y despensa', () {
    final [t, m, c] = fichas(con: despensa);
    expect(t.gustan, ['Carmen', 'Lucía']);
    expect(t.aptaParaTodos, isTrue);
    expect(t.diasDesde(hoy), 3);
    expect(t.cobertura, 1);
    expect(m.choques, {
      'Lucía': {Alergeno.gluten},
    });
    expect(m.dietasRotas, ['Pablo']);
    expect(m.noGustan, ['Pablo']);
    expect(m.faltan, ['merluza', 'harina']);
    expect(m.aptaParaTodos, isFalse);
    expect(c.ultimaVez, isNull);
    expect(c.diasDesde(hoy), isNull);
  });

  test('sin despensa no hay cobertura ni «te falta»', () {
    final m = fichas()[1];
    expect(m.cobertura, isNull);
    expect(m.faltan, isEmpty);
    expect(m.cumple(FiltroRecetario.conLoQueHay, hoy), isFalse);
  });

  test('filtros rápidos combinados', () {
    final todas = fichas(con: despensa);
    List<String> con(Set<FiltroRecetario> f) => [
      for (final x in filtrarRecetario(todas, filtros: f, hoy: hoy))
        x.receta.titulo,
    ];
    expect(con({FiltroRecetario.aptasParaTodos}), [
      'Crema de calabacín',
      'Tortilla de calabacín',
    ]);
    expect(con({FiltroRecetario.gustanATodos}), ['Tortilla de calabacín']);
    expect(con({FiltroRecetario.haceTiempo}), [
      'Crema de calabacín',
      'Merluza rebozada',
    ]);
    expect(con({FiltroRecetario.conLoQueHay}), [
      'Crema de calabacín',
      'Tortilla de calabacín',
    ]);
  });

  test('órdenes con su sentido por defecto y el contrario', () {
    final todas = fichas(con: despensa);
    List<String> por(OrdenRecetario o, [bool? asc]) => [
      for (final x in filtrarRecetario(
        todas,
        orden: o,
        ascendente: asc,
        hoy: hoy,
      ))
        x.receta.titulo,
    ];
    expect(por(OrdenRecetario.alfabetico).first, 'Crema de calabacín');
    expect(
      por(OrdenRecetario.alfabetico, false).first,
      'Tortilla de calabacín',
    );
    expect(por(OrdenRecetario.gustarMas).first, 'Tortilla de calabacín');
    expect(por(OrdenRecetario.tiempo).first, 'Merluza rebozada');
    expect(por(OrdenRecetario.tiempo, true).last, 'Merluza rebozada');
    expect(OrdenRecetario.alfabetico.ascendentePorDefecto, isTrue);
    expect(OrdenRecetario.tiempo.ascendentePorDefecto, isFalse);
    expect(FiltroRecetario.haceTiempo.etiqueta, 'Hace tiempo que no coméis');
  });

  test('«hace tiempo que no coméis» antepone lo olvidado que gusta', () {
    final r = recetas.first;
    FichaRecetario f(int? dias, {int gustan = 0, int noGustan = 0}) =>
        FichaRecetario(
          receta: r,
          gustan: List.filled(gustan, 'A'),
          noGustan: List.filled(noGustan, 'B'),
          ultimaVez: dias == null ? null : hoy.sumar(-dias),
        );
    expect(f(null).olvido(hoy), diasOlvidoMaximo);
    expect(f(400).olvido(hoy), diasOlvidoMaximo);
    expect(f(40, gustan: 2).olvido(hoy), 60);
    expect(f(40, noGustan: 1).olvido(hoy), 20);
    expect(f(10).gusto, 0);
    final orden = filtrarRecetario(
      [f(40, noGustan: 1), f(40, gustan: 2), f(35)],
      filtros: {FiltroRecetario.haceTiempo},
      hoy: hoy,
    );
    expect([for (final x in orden) x.olvido(hoy)], [60, 35, 20]);
  });

  test('filtros directos de dieta: solo lo que cumple, combinables', () {
    final conCerdo = receta(
      4,
      'Lomo con patatas',
      [2],
      dietas: {TipoDieta.sinGluten},
    );
    final veganaSinGluten = receta(
      5,
      'Ensalada de calabacín',
      [2],
      dietas: {
        TipoDieta.vegana,
        TipoDieta.vegetariana,
        TipoDieta.sinGluten,
        TipoDieta.sinCerdo,
      },
    );
    // Apuntada como sin gluten pero con gluten en alérgenos: fuera.
    final contradictoria = receta(
      6,
      'Pan de la casa',
      [4],
      alergenos: {Alergeno.gluten},
      dietas: {TipoDieta.sinGluten, TipoDieta.vegana, TipoDieta.vegetariana},
    );
    final todas = fichasRecetario(
      recetas: [...recetas, conCerdo, veganaSinGluten, contradictoria],
      comensales: const [],
      hoy: hoy,
    );
    List<String> titulos(Set<FiltroRecetario> filtros) => [
      for (final f in filtrarRecetario(todas, filtros: filtros, hoy: hoy))
        f.receta.titulo,
    ];
    expect(titulos({FiltroRecetario.sinGluten}), [
      'Ensalada de calabacín',
      'Lomo con patatas',
    ]);
    // El pan con gluten sí es vegano y vegetariano: solo contradice
    // el filtro sin gluten.
    expect(titulos({FiltroRecetario.vegana}), [
      'Crema de calabacín',
      'Ensalada de calabacín',
      'Pan de la casa',
    ]);
    expect(titulos({FiltroRecetario.vegetariana}), [
      'Crema de calabacín',
      'Ensalada de calabacín',
      'Pan de la casa',
      'Tortilla de calabacín',
    ]);
    expect(titulos({FiltroRecetario.sinCerdo}), ['Ensalada de calabacín']);
    // Combinados con «y»: vegana y sin gluten a la vez.
    expect(titulos({FiltroRecetario.vegana, FiltroRecetario.sinGluten}), [
      'Ensalada de calabacín',
    ]);
    expect(titulos({FiltroRecetario.vegetariana, FiltroRecetario.sinCerdo}), [
      'Ensalada de calabacín',
    ]);
  });

  test('buscar por ingredientes, con sinónimos o texto libre', () {
    List<String> busca(List<String> t) => [
      for (final r in conIngredientes(recetas, t, catalogo)) r.titulo,
    ];
    expect(busca(['Calabacín', 'huevos']), ['Tortilla de calabacín']);
    expect(busca(['calabacin']), hasLength(2));
    expect(busca(['merl']), ['Merluza rebozada']);
    expect(busca(['trufa']), isEmpty);
    expect(busca([' ']), hasLength(3));
  });

  test('con aprendizaje, «le encanta» y lo deducido cuentan como gusto', () {
    final opiniones = {
      (1, 3): GustoReceta.leEncanta,
      (2, 3): GustoReceta.leEncanta,
      (3, 3): GustoReceta.leEncanta,
      (3, 2): GustoReceta.noLeGusta,
    };
    final ap = prepararAprendizaje(
      senales: const [],
      gustos: opiniones,
      recetas: recetas,
      comensales: [1, 2, 3],
      comidas: const [],
      hoy: hoy,
    );
    final con = fichasRecetario(
      recetas: recetas,
      comensales: familia,
      gustos: opiniones,
      hoy: hoy,
      aprendizaje: ap,
    );
    expect(con[2].gustan, ['Carmen', 'Lucía', 'Pablo']);
    expect(con[2].gusto, greaterThan(0.5));
    expect(con[1].noGustan, ['Pablo']);
    expect(con[1].gusto, lessThan(con[2].gusto));
    expect(con[0].afinidad, isNotNull);
    final sin = fichasRecetario(
      recetas: recetas,
      comensales: const [],
      hoy: hoy,
      aprendizaje: ap,
    );
    expect(sin.first.afinidad, isNull);
  });
}
