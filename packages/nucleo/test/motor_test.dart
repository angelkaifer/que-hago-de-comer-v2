import 'dart:math';

import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

import 'fakes.dart';

final viernes = Dia(2026, 12, 11);
final sabado = Dia(2026, 12, 12);

Comensal persona(
  int id, {
  Set<Alergeno> alergenos = const {},
  List<Dieta> dietas = const [],
}) => Comensal(id: id, nombre: 'P$id', alergenos: alergenos, dietas: dietas);

ResultadoPropuestas proponerCon({
  required List<Receta> recetas,
  List<Comensal>? presentes,
  Dia? dia,
  Momento momento = Momento.comida,
  List<Comida> historial = const [],
  Map<int, Dia> ultimaVez = const {},
  Map<(int, int), GustoReceta> gustosReceta = const {},
  Map<(int, int), GustoIngrediente> gustosIngrediente = const {},
  List<IngredienteBase> ingredientesBase = const [],
  List<DiaEspecial> diasEspeciales = const [],
  int? minutos,
  Set<int> yaMostradas = const {},
  int cuantas = 3,
}) => proponer(
  EntradaMotor(
    dia: dia ?? viernes,
    momento: momento,
    presentes: presentes ?? [persona(1)],
    recetas: recetas,
    historial: historial,
    ultimaVez: ultimaVez,
    gustosReceta: gustosReceta,
    gustosIngrediente: gustosIngrediente,
    ingredientesBase: ingredientesBase,
    diasEspeciales: diasEspeciales,
    minutosMaximos: minutos,
    yaMostradas: yaMostradas,
  ),
  cuantas: cuantas,
);

List<int> ids(ResultadoPropuestas r) =>
    r.propuestas.map((p) => p.receta.id).toList();

void main() {
  group('R1 candidatas', () {
    test('descarta archivadas y las que no sirven para el momento', () {
      final r = proponerCon(
        momento: Momento.cena,
        recetas: [
          receta(1, archivada: true),
          receta(2, cena: false),
          receta(3),
        ],
      );
      expect(ids(r), [3]);
    });
  });

  group('R2 filtros duros', () {
    test('alérgeno de un presente', () {
      final r = proponerCon(
        presentes: [
          persona(1, alergenos: {Alergeno.frutosCascara}),
        ],
        recetas: [
          receta(1, alergenos: {Alergeno.frutosCascara}),
          receta(2, grupo: GrupoPlato.pasta),
        ],
      );
      expect(ids(r), [2]);
      expect(r.descartes[Filtro.alergeno], 1);
    });

    test('alérgenos sin revisar solo filtran si alguien tiene alergias', () {
      final sinRevisar = [receta(1, revisados: false)];
      expect(ids(proponerCon(recetas: sinRevisar)), [1]);
      final r = proponerCon(
        presentes: [
          persona(1, alergenos: {Alergeno.huevo}),
        ],
        recetas: sinRevisar,
      );
      expect(r.propuestas, isEmpty);
      expect(r.filtroPrincipal, Filtro.alergenosSinRevisar);
    });

    test('dieta estricta filtra; flexible solo fuera de sus excepciones', () {
      final recetas = [
        receta(1, dietas: {TipoDieta.vegetariana}),
        receta(2, grupo: GrupoPlato.carne),
      ];
      final estricta = persona(1, dietas: [Dieta(tipo: TipoDieta.vegetariana)]);
      expect(ids(proponerCon(presentes: [estricta], recetas: recetas)), [1]);

      final flexible = persona(
        1,
        dietas: [
          Dieta(
            tipo: TipoDieta.vegetariana,
            flexibilidad: Flexibilidad.flexible,
            libreFinesDeSemana: true,
          ),
        ],
      );
      expect(ids(proponerCon(presentes: [flexible], recetas: recetas)), [1]);
      final finde = proponerCon(
        presentes: [flexible],
        recetas: recetas,
        dia: sabado,
      );
      expect(ids(finde), [1, 2], reason: 'se prefiere la que cumple la dieta');
      final especial = proponerCon(
        presentes: [flexible],
        recetas: recetas,
        diasEspeciales: [DiaEspecial(dia: viernes)],
      );
      expect(ids(especial), containsAll([1, 2]));
    });

    test('ingrediente que alguien no come', () {
      final r = proponerCon(
        recetas: [
          receta(
            1,
            ingredientes: [LineaIngrediente(texto: 'cebolla', baseId: 7)],
          ),
          receta(2, grupo: GrupoPlato.arroz),
        ],
        gustosIngrediente: {(1, 7): GustoIngrediente.noLoCome},
      );
      expect(ids(r), [2]);
      expect(r.descartes[Filtro.ingredienteRechazado], 1);
    });

    test('tiempo, ya comida hoy y ya mostrada', () {
      final r = proponerCon(
        momento: Momento.cena,
        minutos: 20,
        recetas: [
          receta(1, minutos: 45),
          receta(2, grupo: GrupoPlato.arroz),
          receta(3, grupo: GrupoPlato.pasta, minutos: 15),
          receta(4, grupo: GrupoPlato.sopa, minutos: 10),
        ].map((r) => r.id == 2 ? receta(2, minutos: 10) : r).toList(),
        historial: [
          Comida(
            dia: viernes,
            momento: Momento.comida,
            recetaId: 2,
            comensales: const {1},
          ),
        ],
        yaMostradas: {3},
      );
      expect(ids(r), [4]);
      expect(r.descartes, {
        Filtro.tiempo: 1,
        Filtro.yaComidaHoy: 1,
        Filtro.yaMostrada: 1,
      });
    });

    test('sin descartes no hay filtro principal', () {
      expect(proponerCon(recetas: [receta(1)]).filtroPrincipal, isNull);
    });
  });

  group('R3 puntuación', () {
    test('gusto por receta suma y resta por comensal presente', () {
      final r = proponerCon(
        presentes: [persona(1), persona(2)],
        recetas: [
          receta(1, grupo: GrupoPlato.pasta),
          receta(2, grupo: GrupoPlato.arroz),
          receta(3, grupo: GrupoPlato.sopa),
        ],
        gustosReceta: {
          (1, 1): GustoReceta.leGusta,
          (2, 1): GustoReceta.leGusta,
          (1, 3): GustoReceta.noLeGusta,
        },
      );
      expect(ids(r), [1, 2, 3]);
      expect(r.propuestas.first.puntuacion, 4 + 3 + 3);
      final motivo = r.propuestas.first.motivos.first as LeGusta;
      expect(motivo.nombres, ['P1', 'P2']);
    });

    test('el gusto por receta manda sobre el de ingrediente', () {
      final linea = LineaIngrediente(texto: 'cebolla', baseId: 7);
      final r = proponerCon(
        recetas: [
          receta(1, ingredientes: [linea]),
        ],
        gustosReceta: {(1, 1): GustoReceta.leGusta},
        gustosIngrediente: {(1, 7): GustoIngrediente.noLeGusta},
      );
      expect(r.propuestas.single.puntuacion, 4 + 3);
    });

    test('gustos por ingrediente suman y restan con tope', () {
      final lineas = [
        for (var b = 1; b <= 5; b++) LineaIngrediente(texto: 'i$b', baseId: b),
      ];
      final r = proponerCon(
        recetas: [
          receta(1, ingredientes: lineas),
          receta(
            2,
            grupo: GrupoPlato.pasta,
            ingredientes: lineas.take(1).toList(),
          ),
        ],
        gustosIngrediente: {
          for (var b = 1; b <= 5; b++) (1, b): GustoIngrediente.noLeGusta,
          (1, 9): GustoIngrediente.leGusta,
        },
      );
      final porId = {for (final p in r.propuestas) p.receta.id: p.puntuacion};
      expect(porId[1], 4 - 6, reason: 'cinco rechazos topan en -6');
      expect(porId[2], 4 - 2);
      final gusta = proponerCon(
        recetas: [
          receta(1, ingredientes: [LineaIngrediente(texto: 'x', baseId: 9)]),
        ],
        gustosIngrediente: {(1, 9): GustoIngrediente.leGusta},
      );
      expect(gusta.propuestas.single.puntuacion, 4 + 1);
    });

    test('plato reciente resta y olvidado suma con tope', () {
      final r = proponerCon(
        recetas: [
          receta(1, grupo: GrupoPlato.pasta),
          receta(2, grupo: GrupoPlato.arroz),
          receta(3, grupo: GrupoPlato.sopa),
        ],
        ultimaVez: {
          1: viernes.sumar(-3),
          2: viernes.sumar(-12),
          3: viernes.sumar(-90),
        },
      );
      final porId = {for (final p in r.propuestas) p.receta.id: p};
      expect(porId[1]!.puntuacion, -10);
      expect(porId[2]!.puntuacion, 4);
      expect(porId[3]!.puntuacion, 10);
      expect((porId[2]!.motivos.single as HaceTiempo).dias, 12);
      expect(porId[1]!.motivos, isEmpty);
    });

    test('grupo e ingrediente repetidos de los últimos dos días restan', () {
      final merluza = LineaIngrediente(texto: 'merluza', baseId: 5);
      final sal = LineaIngrediente(texto: 'sal', baseId: 6);
      final ayer = receta(
        10,
        grupo: GrupoPlato.pescado,
        ingredientes: [merluza, sal],
      );
      final r = proponerCon(
        recetas: [
          ayer,
          receta(1, grupo: GrupoPlato.pescado),
          receta(2, grupo: GrupoPlato.arroz, ingredientes: [merluza]),
          receta(3, grupo: GrupoPlato.pasta, ingredientes: [sal]),
        ],
        ingredientesBase: [
          IngredienteBase(id: 5, nombre: 'merluza'),
          IngredienteBase(id: 6, nombre: 'sal', basico: true),
        ],
        historial: [
          Comida(
            dia: viernes.sumar(-1),
            momento: Momento.cena,
            recetaId: 10,
            comensales: const {1},
          ),
          Comida(
            dia: viernes.sumar(-5),
            momento: Momento.cena,
            recetaId: 2,
            comensales: const {1},
          ),
        ],
        ultimaVez: {10: viernes.sumar(-1)},
        cuantas: 5,
      );
      final porId = {for (final p in r.propuestas) p.receta.id: p};
      expect(porId[3]!.puntuacion, 4, reason: 'la sal es básica');
      expect(porId[3]!.motivos.last, isA<VariaGrupo>());
      expect(porId[2]!.puntuacion, 4 - 3);
      expect(porId[1]!.puntuacion, 4 - 5, reason: 'mismo grupo que ayer');
    });

    test('dieta flexible relajada que no se cumple resta', () {
      final flexible = persona(
        1,
        dietas: [
          Dieta(tipo: TipoDieta.sinCerdo, flexibilidad: Flexibilidad.flexible),
        ],
      );
      final r = proponerCon(
        presentes: [flexible],
        recetas: [receta(1)],
        diasEspeciales: [DiaEspecial(dia: viernes)],
      );
      expect(r.propuestas.single.puntuacion, 4 - 3);
    });
  });

  group('R4 selección', () {
    test('tres como máximo, sin repetir grupo y desempate por id', () {
      final r = proponerCon(
        recetas: [
          receta(5, grupo: GrupoPlato.pasta),
          receta(4, grupo: GrupoPlato.pasta),
          receta(3, grupo: GrupoPlato.arroz),
          receta(2, grupo: GrupoPlato.sopa),
          receta(1, grupo: GrupoPlato.carne),
        ],
      );
      expect(ids(r), [1, 2, 3]);
    });

    test('si no hay tres grupos devuelve las que haya', () {
      final r = proponerCon(
        recetas: [
          receta(1, grupo: GrupoPlato.pasta),
          receta(2, grupo: GrupoPlato.pasta),
        ],
      );
      expect(ids(r), [1]);
    });
  });

  group('Propiedades', () {
    test('nunca propone alérgenos de presentes ni repite grupo', () {
      final azar = Random(42);
      for (var vuelta = 0; vuelta < 200; vuelta++) {
        final recetas = [
          for (var i = 1; i <= 30; i++)
            receta(
              i,
              grupo: GrupoPlato.values[azar.nextInt(GrupoPlato.values.length)],
              alergenos: {
                for (final a in Alergeno.values)
                  if (azar.nextInt(10) == 0) a,
              },
              revisados: azar.nextBool(),
            ),
        ];
        final presentes = [
          for (var c = 1; c <= 3; c++)
            persona(
              c,
              alergenos: {
                for (final a in Alergeno.values)
                  if (azar.nextInt(14) == 0) a,
              },
            ),
        ];
        final r = proponerCon(recetas: recetas, presentes: presentes);
        final alergias = presentes.expand((c) => c.alergenos).toSet();
        for (final p in r.propuestas) {
          expect(p.receta.alergenos.intersection(alergias), isEmpty);
          if (alergias.isNotEmpty) expect(p.receta.alergenosRevisados, isTrue);
        }
        final grupos = r.propuestas.map((p) => p.receta.grupo).toSet();
        expect(grupos.length, r.propuestas.length);
        expect(r.propuestas.length, lessThanOrEqualTo(3));
      }
    });

    test('2.000 recetas se puntúan en menos de 100 ms', () {
      final recetas = [
        for (var i = 1; i <= 2000; i++)
          receta(i, grupo: GrupoPlato.values[i % GrupoPlato.values.length]),
      ];
      final reloj = Stopwatch()..start();
      proponerCon(recetas: recetas, presentes: [persona(1), persona(2)]);
      expect(reloj.elapsedMilliseconds, lessThan(100));
    });
  });
}
