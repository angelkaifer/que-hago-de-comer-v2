import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

import 'fakes.dart';

void main() {
  final desde = Dia(2026, 12, 14);
  final familia = [
    Comensal(id: 1, nombre: 'Carmen'),
    Comensal(id: 2, nombre: 'Lucía', alergenos: {Alergeno.gluten}),
    Comensal(
      id: 3,
      nombre: 'Omar',
      dietas: [Dieta(tipo: TipoDieta.sinCerdo)],
    ),
  ];
  final recetas = [
    for (var i = 1; i <= 60; i++)
      receta(
        i,
        grupo: GrupoPlato.values[i % GrupoPlato.values.length],
        minutos: 20 + i % 40,
        alergenos: i % 5 == 0 ? {Alergeno.gluten} : const {},
        dietas: {
          if (i % 3 != 0) TipoDieta.sinCerdo,
          if (i % 4 != 0) TipoDieta.sinGluten,
          if (i % 2 == 0) TipoDieta.vegetariana,
          if (i % 4 == 0) TipoDieta.vegana,
        },
      ),
  ];

  test(
    'cada patrón cita organismo en descripción y aviso, no en el nombre',
    () {
      for (final patron in PatronAlimentario.values) {
        expect(patron.nombre, isNot(contains('AESAN')));
        expect(patron.nombre, isNot(contains('NHLBI')));
        expect(patron.nombre, isNot(contains('MedlinePlus')));
        expect(patron.nombre, isNot(contains('Nórdico de Ministros')));
        expect(patron.descripcion.length, greaterThan(80));
        expect(patron.aviso.length, greaterThan(50));
        expect(patron.fuenteUrl, startsWith('https://'));
      }
      // Sin cerdo y sin gluten son restricciones, no patrones.
      expect(
        PatronAlimentario.values.map((p) => p.nombre.toLowerCase()),
        isNot(contains('sin cerdo')),
      );
      expect(
        PatronAlimentario.values.map((p) => p.nombre.toLowerCase()),
        isNot(contains('sin gluten')),
      );
    },
  );

  test('menú de semana: 14 huecos seguros y sin repetir plato', () {
    final menu = generarMenu(
      recetas: recetas,
      comensales: familia,
      patron: PatronAlimentario.mediterraneo,
      desde: desde,
      dias: 7,
    );
    expect(menu.huecos, hasLength(14));
    final ids = [for (final h in menu.huecos) h.recetaId];
    expect(ids, everyElement(isNotNull));
    expect(ids.toSet(), hasLength(14));
    final porId = {for (final r in recetas) r.id: r};
    for (final h in menu.huecos) {
      expect(esSeguraPara(porId[h.recetaId]!, familia, h.dia), isTrue);
    }
  });

  test('menú de mes y de día salen del mismo generador', () {
    final mes = generarMenu(
      recetas: recetas,
      comensales: familia,
      patron: PatronAlimentario.pocaSal,
      desde: desde,
      dias: 30,
    );
    expect(mes.huecos, hasLength(60));
    final dia = generarMenu(
      recetas: recetas,
      comensales: familia,
      patron: PatronAlimentario.nordico,
      desde: desde,
      dias: 1,
    );
    expect(dia.huecos, hasLength(2));
  });

  test('patrón vegano solo propone platos veganos según lo apuntado', () {
    final menu = generarMenu(
      recetas: recetas,
      comensales: familia,
      patron: PatronAlimentario.vegano,
      desde: desde,
      dias: 7,
    );
    final porId = {for (final r in recetas) r.id: r};
    for (final h in menu.huecos) {
      if (h.recetaId != null) {
        expect(porId[h.recetaId]!.dietasQueCumple, contains(TipoDieta.vegana));
      }
    }
  });

  test('saltarse un día o un plato no rompe ni rehace el resto', () {
    final menu = generarMenu(
      recetas: recetas,
      comensales: familia,
      patron: PatronAlimentario.atlantico,
      desde: desde,
      dias: 7,
    );
    final saltado = menu
        .saltar(desde.sumar(2))
        .saltar(desde.sumar(3), momento: Momento.cena);
    expect(saltado.hueco(desde.sumar(2), Momento.comida)!.saltado, isTrue);
    expect(saltado.hueco(desde.sumar(2), Momento.cena)!.saltado, isTrue);
    expect(saltado.hueco(desde.sumar(3), Momento.cena)!.saltado, isTrue);
    expect(saltado.hueco(desde.sumar(3), Momento.comida)!.saltado, isFalse);
    for (var i = 0; i < menu.huecos.length; i++) {
      expect(saltado.huecos[i].recetaId, menu.huecos[i].recetaId);
    }
    // Regenerar conserva los saltos.
    final regenerado = generarMenu(
      recetas: recetas,
      comensales: familia,
      patron: PatronAlimentario.atlantico,
      desde: desde,
      dias: 7,
      conservar: saltado,
    );
    expect(regenerado.hueco(desde.sumar(2), Momento.comida)!.saltado, isTrue);
    // Y el menú guardado vuelve igual.
    final leido = MenuPropuesto.desde(saltado.aDatos())!;
    expect(leido.patron, saltado.patron);
    expect(leido.huecos.length, saltado.huecos.length);
    expect(leido.hueco(desde.sumar(2), Momento.cena)!.saltado, isTrue);
  });

  test(
    'común + aparte: plato propio para quien no encaja en la común',
    () async {
      final comensales = MemoriaComensales();
      await comensales.guardar(Comensal(id: 1, nombre: 'Carmen'));
      await comensales.guardar(
        Comensal(id: 2, nombre: 'Lucía', alergenos: {Alergeno.gluten}),
      );
      final repoRecetas = MemoriaRecetas();
      // Platos con gluten que a Carmen le encantan y sin gluten normales.
      for (var i = 1; i <= 12; i++) {
        await repoRecetas.guardar(
          receta(
            i,
            grupo: GrupoPlato.values[i % GrupoPlato.values.length],
            alergenos: i <= 6 ? {Alergeno.gluten} : const {},
            dietas: i <= 6 ? const {} : {TipoDieta.sinGluten},
          ),
        );
      }
      final gustos = MemoriaGustos();
      for (var i = 1; i <= 6; i++) {
        await gustos.fijarPorReceta(1, i, GustoReceta.leEncanta);
      }
      for (var i = 7; i <= 12; i++) {
        await gustos.fijarPorReceta(2, i, GustoReceta.leEncanta);
      }
      final pedir = PedirPropuestas(
        reloj: RelojFijo(DateTime(2026, 12, 14, 13)),
        comensales: comensales,
        recetas: repoRecetas,
        gustos: gustos,
        comidas: MemoriaComidas(),
      );
      final resultado = await pedir(presentes: {1, 2});
      expect(resultado.propuestas, isNotEmpty);
      // La común es la del resto: puede llevar gluten, y por eso Lucía
      // tiene su plato aparte sin gluten.
      expect(
        resultado.propuestas.any(
          (p) => p.receta.alergenos.contains(Alergeno.gluten),
        ),
        isTrue,
      );
      final aparte = resultado.aparte;
      expect(aparte, isNotNull);
      expect(aparte!.nombre, 'Lucía');
      expect(
        aparte.propuesta.receta.alergenos,
        isNot(contains(Alergeno.gluten)),
      );
    },
  );
}
