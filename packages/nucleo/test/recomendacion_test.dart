import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

import 'fakes.dart';

final hoy = Dia(2026, 12, 11);

Comensal persona(int id) => Comensal(id: id, nombre: 'P$id');

Receta conBases(int id, List<int> bases, {GrupoPlato? grupo}) => receta(
  id,
  grupo: grupo ?? GrupoPlato.values[id % GrupoPlato.values.length],
  ingredientes: [
    for (final b in bases) LineaIngrediente(texto: 'Base $b', baseId: b),
  ],
);

Aprendizaje aprender({
  required List<Receta> recetas,
  List<int> comensales = const [1],
  Map<(int, int), GustoReceta> gustos = const {},
  List<Senal> senales = const [],
  List<Comida> comidas = const [],
  List<PropuestaMostrada> mostradas = const [],
  bool sorprendeme = false,
}) => prepararAprendizaje(
  senales: senales,
  gustos: gustos,
  recetas: recetas,
  comensales: comensales,
  comidas: comidas,
  mostradas: mostradas,
  hoy: hoy,
  sorprendeme: sorprendeme,
);

ResultadoPropuestas proponerCon(
  List<Receta> recetas, {
  List<Comensal>? presentes,
  Aprendizaje? aprendizaje,
  Set<int> conResto = const {},
  DespensaProbable? despensa,
  NivelCocina? nivel,
  List<Comida> historial = const [],
  Map<int, Dia> ultimaVez = const {},
}) => proponer(
  EntradaMotor(
    dia: hoy,
    momento: Momento.comida,
    presentes: presentes ?? [persona(1)],
    recetas: recetas,
    historial: historial,
    ultimaVez: ultimaVez,
    aprendizaje: aprendizaje,
    conResto: conResto,
    despensa: despensa,
    nivelCocinero: nivel,
  ),
);

List<int> ids(ResultadoPropuestas r) =>
    r.propuestas.map((p) => p.receta.id).toList();

void main() {
  final recetas = [
    for (var i = 1; i <= 6; i++) conBases(i, [i]),
  ];

  test('la opinión actual cuenta como señal de hoy', () {
    final s = senalesDeOpiniones({
      (1, 2): GustoReceta.leEncanta,
      (1, 3): GustoReceta.leGusta,
      (2, 3): GustoReceta.noLeGusta,
    }, hoy);
    expect(
      {for (final x in s) (x.comensalId, x.recetaId): x.tipo},
      {
        (1, 2): TipoSenal.encanta,
        (1, 3): TipoSenal.gusta,
        (2, 3): TipoSenal.noGusta,
      },
    );
    expect(s.every((x) => x.fecha == hoy), isTrue);
  });

  group('afinidad y combinación justa', () {
    test('lo que le encanta sube y lo que no le gusta baja', () {
      final ap = aprender(
        recetas: recetas,
        gustos: {(1, 4): GustoReceta.leEncanta, (1, 1): GustoReceta.noLeGusta},
      );
      final r = proponerCon(recetas, aprendizaje: ap);
      expect(ids(r).first, 4);
      expect(ids(r), isNot(contains(1)));
      expect(r.propuestas.first.motivos.first, isA<LeGusta>());
    });

    test('lo que alguien odia cae aunque a otro le encante', () {
      final ap = aprender(
        recetas: recetas,
        comensales: [1, 2],
        gustos: {
          (1, 2): GustoReceta.leEncanta,
          (2, 2): GustoReceta.noLeGusta,
          (1, 3): GustoReceta.leGusta,
          (2, 3): GustoReceta.leGusta,
        },
      );
      final r = proponerCon(
        recetas,
        presentes: [persona(1), persona(2)],
        aprendizaje: ap,
      );
      expect(ids(r).first, 3);
      expect(ids(r).indexOf(2), anyOf(-1, greaterThan(0)));
    });

    test('a quien va por detrás esta semana «le toca»', () {
      // P2 se ha comido toda la semana platos que no le gustan.
      final comidas = [
        for (var d = 1; d <= 4; d++)
          Comida(
            dia: hoy.sumar(-d),
            momento: Momento.comida,
            recetaId: 1,
            comensales: const {1, 2},
          ),
      ];
      final ap = aprender(
        recetas: recetas,
        comensales: [1, 2],
        comidas: comidas,
        gustos: {
          (1, 1): GustoReceta.leEncanta,
          (2, 1): GustoReceta.noLeGusta,
          (2, 5): GustoReceta.leEncanta,
        },
      );
      expect(ap.armonia.peso(2), greaterThan(ap.armonia.peso(1)));
      final r = proponerCon(
        recetas,
        presentes: [persona(1), persona(2)],
        aprendizaje: ap,
        historial: comidas,
      );
      final cinco = r.propuestas.firstWhere((p) => p.receta.id == 5);
      expect(cinco.motivos.whereType<LeToca>().single.nombre, 'P2');
    });

    test('«Hoy no» la aparta unos días sin cambiar el gusto de fondo', () {
      final base = aprender(
        recetas: recetas,
        gustos: {(1, 4): GustoReceta.leEncanta},
      );
      final hoyNo = aprender(
        recetas: recetas,
        gustos: {(1, 4): GustoReceta.leEncanta},
        senales: [
          Senal(comensalId: 1, recetaId: 4, tipo: TipoSenal.hoyNo, fecha: hoy),
        ],
      );
      expect(hoyNo.afinidad(1, 4), lessThan(base.afinidad(1, 4)));
      expect(hoyNo.modelo.afinidad(1, 4), base.modelo.afinidad(1, 4));
    });

    test('el estilo ayuda a deducir gustos', () {
      final asado = conBases(1, [1]).copiar(estilo: Estilo.horno);
      final otroAsado = conBases(2, [2]).copiar(estilo: Estilo.horno);
      final sopa = conBases(3, [3]).copiar(estilo: Estilo.sopas);
      final ap = aprender(
        recetas: [asado, otroAsado, sopa],
        gustos: {(1, 1): GustoReceta.leEncanta},
      );
      expect(ap.modelo.previa(1, 2), greaterThan(ap.modelo.previa(1, 3)));
    });
  });

  group('contexto del día', () {
    test('el plato con resto en la nevera no se propone y su tipo cuenta '
        'como reciente', () {
      final mismas = [
        conBases(1, [1], grupo: GrupoPlato.legumbre),
        conBases(2, [2], grupo: GrupoPlato.legumbre),
        conBases(3, [3], grupo: GrupoPlato.pasta),
      ];
      final r = proponerCon(mismas, conResto: {1});
      expect(ids(r), isNot(contains(1)));
      expect(r.descartes[Filtro.conResto], 1);
      expect(ids(r).first, 3);
    });

    test('la temporada suma un poco o resta un poco', () {
      final caldo = receta(
        1,
        grupo: GrupoPlato.sopa,
      ).copiar(temporada: Temporada.frio);
      final gazpacho = receta(
        2,
        grupo: GrupoPlato.verdura,
      ).copiar(temporada: Temporada.calor);
      final siempre = receta(3, grupo: GrupoPlato.pasta);
      final r = proponerCon([caldo, gazpacho, siempre]);
      expect(ids(r), [1, 3, 2]);
    });

    test('la despensa solo cuenta si hay datos', () {
      final catalogo = [
        for (var b = 1; b <= 3; b++) IngredienteBase(id: b, nombre: 'b$b'),
      ];
      final dos = [
        conBases(1, [1]),
        conBases(2, [2, 3]),
      ];
      final sinDatos = proponerCon(
        dos,
        despensa: DespensaProbable(articulos: [], catalogo: catalogo, hoy: hoy),
      );
      final conDatos = proponerCon(
        dos,
        despensa: DespensaProbable(
          articulos: [
            ArticuloDespensa(
              baseId: 2,
              estado: EstadoDespensa.tengo,
              fecha: hoy,
            ),
            ArticuloDespensa(
              baseId: 3,
              estado: EstadoDespensa.tengo,
              fecha: hoy,
            ),
          ],
          catalogo: catalogo,
          hoy: hoy,
        ),
      );
      expect(
        sinDatos.propuestas.map((p) => p.puntuacion).toSet(),
        hasLength(1),
      );
      expect(ids(conDatos).first, 2);
      expect(conDatos.propuestas.first.motivos.whereType<EnCasa>(), isNotEmpty);
    });

    test('lo dudoso de la despensa se pregunta', () {
      final catalogo = [IngredienteBase(id: 1, nombre: 'nata')];
      final r = proponerCon(
        [
          conBases(1, [1]),
        ],
        despensa: DespensaProbable(
          articulos: [
            ArticuloDespensa(
              baseId: 1,
              estado: EstadoDespensa.tengo,
              fecha: hoy,
              confianza: 0.5,
            ),
          ],
          catalogo: catalogo,
          hoy: hoy,
        ),
      );
      expect(r.propuestas.single.preguntar, [1]);
    });

    test('quien cocina paso a paso recibe antes lo sencillo', () {
      final largo = receta(1, minutos: 120, grupo: GrupoPlato.sopa);
      final corto = receta(2, grupo: GrupoPlato.pasta);
      expect(ids(proponerCon([largo, corto])).first, 1);
      final r = proponerCon([largo, corto], nivel: NivelCocina.pasoAPaso);
      expect(ids(r).first, 2);
      expect(r.propuestas.first.motivos.whereType<Facil>(), isNotEmpty);
      expect(esExigente(largo), isTrue);
    });
  });

  group('cansancio y «Para probar»', () {
    final muchas = [
      for (var i = 1; i <= 9; i++) conBases(i, [i]),
    ];
    final comidas = [
      for (var d = 1; d <= 25; d++)
        Comida(
          dia: hoy.sumar(-d),
          momento: Momento.comida,
          recetaId: 1 + d % 3,
          comensales: const {1},
        ),
    ];

    test('sin cansancio, tres opciones conocidas', () {
      final ap = aprender(recetas: muchas, comidas: comidas);
      expect(ap.paraProbar, isFalse);
      final r = proponerCon(muchas, aprendizaje: ap);
      expect(r.propuestas.where((p) => p.paraProbar), isEmpty);
    });

    test('«Sorpréndeme» pone una novedad en tercer lugar', () {
      final ap = aprender(recetas: muchas, comidas: comidas, sorprendeme: true);
      final r = proponerCon(muchas, aprendizaje: ap);
      expect(r.propuestas.last.paraProbar, isTrue);
      expect(r.propuestas.last.motivos.first, isA<NuncaHecha>());
      expect(ap.vecesCocinada[r.propuestas.last.receta.id] ?? 0, lessThan(2));
    });

    test('pedir «otras tres» a menudo calienta el termómetro', () {
      final mostradas = [
        for (var d = 1; d <= 6; d++)
          for (final ronda in [1, 2])
            PropuestaMostrada(
              dia: hoy.sumar(-d),
              momento: Momento.comida,
              recetaId: d,
              posicion: 1,
              ronda: ronda,
            ),
      ];
      final ap = aprender(
        recetas: muchas,
        comidas: comidas,
        mostradas: mostradas,
        senales: [
          for (var i = 0; i < 3; i++)
            Senal(
              comensalId: 1,
              recetaId: i + 1,
              tipo: TipoSenal.hoyNo,
              fecha: hoy,
            ),
        ],
      );
      expect(ap.cansancio, greaterThan(Termometro.umbralBase));
      expect(ap.paraProbar, isTrue);
    });

    test('tras una novedad espera antes de proponer otra', () {
      final mostradas = [
        for (var d = 1; d <= 6; d++)
          PropuestaMostrada(
            dia: hoy.sumar(-d),
            momento: Momento.comida,
            recetaId: d,
            posicion: 1,
            ronda: 2,
            paraProbar: d == 1,
          ),
      ];
      final i = indiciosDe(
        mostradas: mostradas,
        senales: const [],
        comidas: comidas,
        primeraVez: const {},
        grupos: const {},
        hoy: hoy,
      );
      expect(i.otrasTres, 1);
      final ap = aprender(
        recetas: muchas,
        comidas: comidas,
        mostradas: mostradas,
      );
      expect(ap.paraProbar, isFalse);
    });

    test('la calibración empuja el tipo que falta tras 20 comidas', () {
      final legumbre = conBases(1, [1], grupo: GrupoPlato.legumbre);
      final pasta = conBases(2, [2], grupo: GrupoPlato.pasta);
      final historia = [
        for (var d = 15; d <= 40; d++)
          Comida(
            dia: hoy.sumar(-d),
            momento: Momento.comida,
            recetaId: d.isEven ? 1 : 2,
            comensales: const {1},
          ),
        for (var d = 1; d <= 10; d++)
          Comida(
            dia: hoy.sumar(-d),
            momento: Momento.cena,
            recetaId: 2,
            comensales: const {1},
          ),
      ];
      final ap = aprender(recetas: [legumbre, pasta], comidas: historia);
      expect(ap.calibracion[GrupoPlato.legumbre], greaterThan(0));
      final r = proponerCon([legumbre, pasta], aprendizaje: ap);
      expect(
        r.propuestas.firstWhere((p) => p.receta.id == 1).motivos,
        contains(isA<FaltaTipo>()),
      );
    });
  });
}
