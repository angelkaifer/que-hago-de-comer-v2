import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/ajustes/plan_avisos.dart';
import 'package:que_hago_de_comer/hoy/eleccion.dart';
import 'package:que_hago_de_comer/hoy/que_comisteis.dart';

import 'ayudantes.dart';

Receta _receta(
  int id, {
  Set<Alergeno> alergenos = const {},
  Set<TipoDieta> dietas = const {},
}) => Receta(
  id: id,
  titulo: 'Receta $id',
  grupo: GrupoPlato.values[id % GrupoPlato.values.length],
  minutos: 30,
  raciones: 4,
  alergenos: alergenos,
  dietasQueCumple: dietas,
);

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

void main() {
  final dia = Dia(2026, 12, 14);
  final carmen = Comensal(id: 1, nombre: 'Carmen');
  final celiaca = Comensal(
    id: 2,
    nombre: 'Celiaca',
    alergenos: {Alergeno.gluten},
  );

  group('1: ingredientes por comensales del plato', () {
    test('el común cuenta a quienes lo comen y el aparte solo a ella', () {
      final comunConGluten = _receta(1, alergenos: {Alergeno.gluten});
      final aparteSinGluten = _receta(2, dietas: {TipoDieta.sinGluten});
      expect(
        comensalesDelPlato(
          comunConGluten,
          presentes: [carmen, celiaca],
          dia: dia,
        ),
        1,
      );
      expect(
        comensalesDelPlato(
          aparteSinGluten,
          presentes: [carmen, celiaca],
          dia: dia,
          eleccion: EleccionPlatos(
            dia: dia,
            momento: Momento.comida,
            platos: const [
              PlatoElegido(
                recetaId: 2,
                titulo: 'Receta 2',
                paraIds: [2],
                paraNombres: ['Celiaca'],
                especial: true,
              ),
            ],
          ),
        ),
        1,
      );
      expect(
        comensalesDelPlato(
          aparteSinGluten,
          presentes: [carmen, celiaca],
          dia: dia,
        ),
        2,
      );
    });
  });

  group('3 y 4: aparte sin gluten y Para Celiaca en la común', () {
    PedirPropuestas pedir(
      List<Receta> recetas,
      Map<(int, int), GustoReceta> g,
    ) => PedirPropuestas(
      reloj: RelojFijo(DateTime(2026, 12, 14, 13)),
      comensales: _Comensales([carmen, celiaca]),
      recetas: _Recetas(recetas),
      gustos: _Gustos(g),
      comidas: _Comidas(),
    );

    test('ninguna común sin gluten: apartado Para Celiaca con 3', () async {
      final recetas = [
        for (var i = 1; i <= 6; i++) _receta(i, alergenos: {Alergeno.gluten}),
        for (var i = 7; i <= 15; i++) _receta(i, dietas: {TipoDieta.sinGluten}),
      ];
      final r = await pedir(recetas, {
        for (var i = 1; i <= 6; i++) (1, i): GustoReceta.leEncanta,
      })(presentes: {1, 2});
      expect(r.apartes, hasLength(1));
      expect(r.apartes.single.nombres, ['Celiaca']);
      expect(r.apartes.single.propuestas, hasLength(3));
      for (final p in r.apartes.single.propuestas) {
        expect(p.receta.alergenos, isNot(contains(Alergeno.gluten)));
      }
      expect(r.encajanEnComun, isEmpty);
    });

    test('una común le vale: encaja en la común sin apartado', () async {
      final recetas = [
        for (var i = 1; i <= 9; i++)
          _receta(
            i,
            alergenos: i == 1 ? const {} : {Alergeno.gluten},
            dietas: i == 1 ? {TipoDieta.sinGluten} : const {},
          ),
      ];
      final r = await pedir(recetas, {
        (1, 1): GustoReceta.leEncanta,
        for (var i = 2; i <= 9; i++) (1, i): GustoReceta.leGusta,
      })(presentes: {1, 2});
      expect(r.apartes, isEmpty);
      expect(r.encajanEnComun.single.nombre, 'Celiaca');
      expect(r.encajanEnComun.single.titulos, contains('Receta 1'));
    });

    test('dieta sin gluten estricta también tiene su aparte', () async {
      final celiacaDieta = Comensal(
        id: 2,
        nombre: 'Celiaca',
        dietas: [Dieta(tipo: TipoDieta.sinGluten)],
      );
      final recetas = [
        for (var i = 1; i <= 6; i++) _receta(i, alergenos: {Alergeno.gluten}),
        for (var i = 7; i <= 15; i++) _receta(i, dietas: {TipoDieta.sinGluten}),
      ];
      final r = await PedirPropuestas(
        reloj: RelojFijo(DateTime(2026, 12, 14, 13)),
        comensales: _Comensales([carmen, celiacaDieta]),
        recetas: _Recetas(recetas),
        gustos: _Gustos({
          for (var i = 1; i <= 6; i++) (1, i): GustoReceta.leEncanta,
        }),
        comidas: _Comidas(),
      )(presentes: {1, 2});
      expect(r.apartes.single.nombres, ['Celiaca']);
      for (final p in r.apartes.single.propuestas) {
        expect(p.receta.dietasQueCumple, contains(TipoDieta.sinGluten));
      }
    });
  });

  group('5: habéis comido por tramos fijos', () {
    test('el hueco sale del tramo ya pasado, sin selector', () {
      final comida = HoraDia(14, 0);
      final cena = HoraDia(21, 0);
      expect(
        huecoTramoFijo(
          ahora: DateTime(2026, 12, 14, 9),
          horaComida: comida,
          horaCena: cena,
        ),
        (Dia(2026, 12, 13), Momento.cena),
      );
      expect(
        huecoTramoFijo(
          ahora: DateTime(2026, 12, 14, 16),
          horaComida: comida,
          horaCena: cena,
        ),
        (Dia(2026, 12, 14), Momento.comida),
      );
      expect(
        huecoTramoFijo(
          ahora: DateTime(2026, 12, 14, 22),
          horaComida: comida,
          horaCena: cena,
        ),
        (Dia(2026, 12, 14), Momento.cena),
      );
    });
  });

  group('2 y 5: iconos centrados y sin selector comida/cena', () {
    testWidgets('Ideas de hoy sin selector y pestañas centradas', (
      tester,
    ) async {
      await abrir(
        tester,
        DateTime(2026, 12, 14, 13),
        comensales: [
          Comensal(id: 0, nombre: 'Carmen'),
          Comensal(id: 0, nombre: 'Celiaca'),
        ],
      );
      expect(find.byType(SegmentedButton<Momento>), findsNothing);
      await buscar(tester, find.text('Para la comida de hoy'));
      expect(find.text('Para la comida de hoy'), findsOneWidget);
      // Icono de cada pestaña centrado sobre su etiqueta.
      for (final etiqueta in ['Ideas de hoy', 'Recetario', 'Dietas']) {
        final texto = find.text(etiqueta).last;
        final centroTexto = tester.getCenter(texto).dx;
        final iconos = find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byType(Icon),
        );
        final centros = [
          for (var i = 0; i < iconos.evaluate().length; i++)
            tester.getCenter(iconos.at(i)).dx,
        ];
        expect(
          centros.any((c) => (c - centroTexto).abs() < 6),
          isTrue,
          reason: 'icono de $etiqueta centrado sobre su etiqueta',
        );
      }
    });
  });
}
