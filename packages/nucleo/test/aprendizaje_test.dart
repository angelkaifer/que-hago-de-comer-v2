import 'dart:math' as math;

import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

final hoy = Dia(2026, 12, 10);

Receta receta(int id, GrupoPlato grupo, [List<int> bases = const []]) => Receta(
  id: id,
  titulo: 'Receta $id',
  grupo: grupo,
  minutos: 30,
  raciones: 4,
  ingredientes: [
    for (final b in bases) LineaIngrediente(texto: 'Base $b', baseId: b),
  ],
);

Senal senal(int c, int r, TipoSenal t, [int haceDias = 0]) =>
    Senal(comensalId: c, recetaId: r, tipo: t, fecha: hoy.sumar(-haceDias));

void main() {
  group('Senal', () {
    test('se olvida a la mitad en su vida media', () {
      expect(senal(1, 1, TipoSenal.gusta).olvido(hoy), 1);
      expect(senal(1, 1, TipoSenal.gusta, 180).olvido(hoy), closeTo(0.5, 1e-9));
      expect(senal(1, 1, TipoSenal.hoyNo, 6).olvido(hoy), closeTo(0.25, 1e-9));
    });

    test('una fecha futura cuenta entera', () {
      expect(senal(1, 1, TipoSenal.gusta, -3).olvido(hoy), 1);
    });

    test('solo «Hoy no» es de contexto', () {
      expect(TipoSenal.values.where((t) => t.esContexto), [TipoSenal.hoyNo]);
    });
  });

  group('ModeloGustos', () {
    final recetas = [
      receta(1, GrupoPlato.legumbre, [10]),
      receta(2, GrupoPlato.legumbre, [10]),
      receta(3, GrupoPlato.pescado, [20]),
      receta(4, GrupoPlato.legumbre, [10]),
    ];

    test('sin datos usa la popularidad como previa', () {
      final m = ModeloGustos.calcular(
        senales: const [],
        recetas: recetas,
        comensales: const [1],
        hoy: hoy,
        popularidad: const {3: 0.4},
      );
      expect(m.afinidad(1, 1), 0);
      expect(m.afinidad(1, 3), closeTo(0.4, 1e-9));
      expect(m.confianza(1, 3), 0);
    });

    test('la evidencia se mezcla con la previa (k = 2)', () {
      final m = ModeloGustos.calcular(
        senales: [senal(1, 1, TipoSenal.encanta)],
        recetas: recetas,
        comensales: const [1],
        hoy: hoy,
      );
      // Lo que encanta propaga a recetas con el mismo ingrediente y grupo.
      expect(m.previa(1, 2), closeTo(1, 1e-9));
      expect(m.afinidad(1, 2), closeTo(1, 1e-9));
      // Sin nada en común, nada que deducir.
      expect(m.afinidad(1, 3), 0);
      expect(m.confianza(1, 1), 3);
    });

    test('la receta aprende de su propio grupo', () {
      final pocas = ModeloGustos.calcular(
        senales: [senal(1, 3, TipoSenal.gusta)],
        recetas: [receta(3, GrupoPlato.pescado)],
        comensales: const [1],
        hoy: hoy,
        popularidad: const {3: 0},
        k: 2,
      );
      expect(pocas.afinidad(1, 3), closeTo(0.7, 1e-9));
      final conPrevia = ModeloGustos.calcular(
        senales: [senal(1, 3, TipoSenal.elegida)],
        recetas: [receta(3, GrupoPlato.pescado), receta(5, GrupoPlato.carne)],
        comensales: const [1],
        hoy: hoy,
      );
      // previa = 0.3 (su propio grupo); (0.3·1 + 2·0.3) / (1 + 2).
      expect(conPrevia.afinidad(1, 3), closeTo(0.3, 1e-9));
    });

    test('lo negativo se propaga con doble fuerza', () {
      final m = ModeloGustos.calcular(
        senales: [senal(1, 1, TipoSenal.gusta), senal(1, 2, TipoSenal.noGusta)],
        recetas: recetas,
        comensales: const [1],
        hoy: hoy,
      );
      // (0.7·2 − 1·3·2) / (2 + 6)
      expect(m.previa(1, 4), closeTo(-0.575, 1e-9));
    });

    test('«Hoy no» solo afecta al contexto', () {
      final m = ModeloGustos.calcular(
        senales: [senal(1, 3, TipoSenal.hoyNo)],
        recetas: recetas,
        comensales: const [1],
        hoy: hoy,
      );
      expect(m.contexto(1, 3), closeTo(-0.5, 1e-9));
      expect(m.afinidad(1, 3), 0);
      expect(m.confianza(1, 3), 0);
    });

    group('comensales que coinciden', () {
      final seis = [for (var i = 1; i <= 6; i++) receta(i, GrupoPlato.otro)];
      final patron = [
        TipoSenal.encanta,
        TipoSenal.noGusta,
        TipoSenal.gusta,
        TipoSenal.encanta,
        TipoSenal.noGusta,
        TipoSenal.gusta,
      ];
      List<Senal> igual(int c, int n) => [
        for (var i = 0; i < n; i++) senal(c, i + 1, patron[i]),
      ];
      List<Senal> contrario(int c) => [
        for (var i = 0; i < 6; i++)
          senal(
            c,
            i + 1,
            patron[i] == TipoSenal.noGusta
                ? TipoSenal.encanta
                : TipoSenal.noGusta,
          ),
      ];

      test('gustos parecidos se recomiendan entre sí', () {
        final m = ModeloGustos.calcular(
          senales: [
            ...igual(1, 6),
            ...igual(2, 6),
            senal(2, 7, TipoSenal.encanta),
          ],
          recetas: [...seis, receta(7, GrupoPlato.pescado)],
          comensales: const [1, 2],
          hoy: hoy,
        );
        expect(m.coincidencia(1, 2), closeTo(1, 1e-9));
        expect(m.coincidencia(2, 1), closeTo(1, 1e-9));
        expect(m.previa(1, 7), closeTo(1, 1e-9));
      });

      test('gustos opuestos no se usan', () {
        final m = ModeloGustos.calcular(
          senales: [
            ...igual(1, 6),
            ...contrario(2),
            senal(2, 7, TipoSenal.encanta),
          ],
          recetas: [...seis, receta(7, GrupoPlato.pescado)],
          comensales: const [1, 2],
          hoy: hoy,
        );
        expect(m.coincidencia(1, 2), lessThan(0));
        expect(m.previa(1, 7), 0);
      });

      test('hacen falta al menos cinco recetas en común', () {
        final m = ModeloGustos.calcular(
          senales: [...igual(1, 4), ...igual(2, 4)],
          recetas: seis,
          comensales: const [1, 2],
          hoy: hoy,
        );
        expect(m.coincidencia(1, 2), 0);
      });

      test('sin variación no hay correlación', () {
        final m = ModeloGustos.calcular(
          senales: [
            for (var i = 1; i <= 6; i++) senal(1, i, TipoSenal.gusta),
            ...igual(2, 6),
          ],
          recetas: seis,
          comensales: const [1, 2],
          hoy: hoy,
        );
        expect(m.coincidencia(1, 2), 0);
      });
    });
  });

  group('Armonia', () {
    final gustos = {(1, 1): 0.8, (2, 1): 0.2, (1, 2): 1.0, (2, 2): -1.0};
    double afinidad(int c, int r) => gustos[(c, r)] ?? 0;

    test('reparte el turno hacia quien menos ha disfrutado', () {
      final a = Armonia.calcular(
        comidas: [
          (dia: hoy.sumar(-1), recetaId: 1, presentes: {1, 2}),
          // Fuera de la ventana de 7 días.
          (dia: hoy.sumar(-8), recetaId: 2, presentes: {1, 2}),
          // Futura: no cuenta.
          (dia: hoy.sumar(1), recetaId: 2, presentes: {1, 2}),
        ],
        afinidad: afinidad,
        comensales: const [1, 2, 3],
        hoy: hoy,
      );
      expect(a.disfrute, {1: 0.8, 2: 0.2});
      expect(a.alfa, closeTo(0.5, 1e-9));
      expect(a.indice, closeTo(0.2, 1e-9));
      expect(a.peso(1), 1);
      expect(a.peso(2), closeTo(1.3, 1e-9));
      expect(a.peso(3), 1);
      // 0.5 · (0.6 + 1.3·0.4) / 2.3 + 0.5 · 0.4
      expect(
        a.puntuar({1: 0.6, 2: 0.4}),
        closeTo(0.5 * 1.12 / 2.3 + 0.2, 1e-9),
      );
    });

    test('alfa y turno tienen tope', () {
      final a = Armonia.calcular(
        comidas: [
          (dia: hoy, recetaId: 2, presentes: {1, 2}),
        ],
        afinidad: afinidad,
        comensales: const [1, 2],
        hoy: hoy,
      );
      expect(a.alfa, Armonia.alfaMaximo);
      expect(a.peso(2), 1 + Armonia.turnoMaximo);
    });

    test('sin historial es una media con un poco de veto', () {
      final a = Armonia.calcular(
        comidas: const [],
        afinidad: afinidad,
        comensales: const [1, 2],
        hoy: hoy,
      );
      expect(a.disfrute, isEmpty);
      expect(a.indice, isNull);
      expect(a.alfa, Armonia.alfaMinimo);
      expect(a.peso(1), 1);
      expect(a.puntuar(const {}), 0);
      expect(a.puntuar({1: 1, 2: 0}), closeTo(0.8 * 0.5, 1e-9));
    });
  });

  group('Termometro', () {
    const cansados = IndiciosCansancio(
      otrasTres: 1,
      primeraIgnorada: 1,
      hoyNo: 1,
      pocaVariedad: 1,
      diasSinNovedad: 1,
      indecision: 1,
    );

    test('valor ponderado y acotado', () {
      expect(Termometro.valor(const IndiciosCansancio()), 0);
      expect(Termometro.valor(cansados), closeTo(1, 1e-9));
      expect(
        Termometro.valor(const IndiciosCansancio(otrasTres: 5)),
        closeTo(0.3, 1e-9),
      );
    });

    test('el umbral se adapta a la familia y al fin de semana', () {
      expect(Termometro.umbral(), closeTo(0.6, 1e-9));
      expect(Termometro.umbral(exitoNovedades: 1), closeTo(0.4, 1e-9));
      expect(Termometro.umbral(exitoNovedades: 0), closeTo(0.8, 1e-9));
      expect(Termometro.umbral(finDeSemana: true), closeTo(0.5, 1e-9));
      expect(
        Termometro.umbral(exitoNovedades: 1, finDeSemana: true),
        closeTo(0.35, 1e-9),
      );
    });

    test('propone probar solo con cansancio y tras la espera', () {
      expect(
        Termometro.tocaProbar(indicios: cansados, peticionesDesdeNovedad: 2),
        isFalse,
      );
      expect(
        Termometro.tocaProbar(indicios: cansados, peticionesDesdeNovedad: 3),
        isTrue,
      );
      expect(
        Termometro.tocaProbar(
          indicios: const IndiciosCansancio(otrasTres: 1),
          peticionesDesdeNovedad: 10,
        ),
        isFalse,
      );
      expect(
        Termometro.tocaProbar(
          indicios: const IndiciosCansancio(),
          peticionesDesdeNovedad: 0,
          sorprendeme: true,
        ),
        isTrue,
      );
    });
  });

  group('Descubrimiento', () {
    test('el premio baja con cada vez que se cocina', () {
      expect(
        premioDescubrimiento(0, 1),
        closeTo(0.5 * math.sqrt(math.log(2)), 1e-9),
      );
      expect(
        premioDescubrimiento(3, 50),
        lessThan(premioDescubrimiento(0, 50)),
      );
    });

    test('la calibración repone los grupos que faltan', () {
      final i = impulsoCalibracion(
        {GrupoPlato.legumbre: 2, GrupoPlato.pescado: 2},
        {GrupoPlato.legumbre: 2},
      );
      expect(i[GrupoPlato.legumbre], 0);
      expect(i[GrupoPlato.pescado], closeTo(0.25, 1e-9));
      expect(impulsoCalibracion(const {}, const {}), isEmpty);
      expect(impulsoCalibracion({GrupoPlato.sopa: 1}, const {}), {
        GrupoPlato.sopa: 0.5,
      });
    });
  });
}
