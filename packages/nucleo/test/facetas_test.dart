import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

import 'fakes.dart';
import 'motor_test.dart' show proponerCon, viernes;

Receta _con(int id, GrupoPlato grupo, {Estilo? estilo, Tecnica? tecnica}) =>
    receta(id, grupo: grupo).copiar(estilo: estilo, tecnica: tecnica);

void main() {
  group('inferirFacetas', () {
    test('por el título', () {
      final f = inferirFacetas(titulo: 'Lentejas de la abuela');
      expect(f.estilo, Estilo.cuchara);
      expect(f.formato, Formato.unico);
      expect(inferirFacetas(titulo: 'Gazpacho').estilo, Estilo.sopas);
      expect(inferirFacetas(titulo: 'Gazpacho').tecnica, Tecnica.crudo);
      expect(inferirFacetas(titulo: 'Lasaña').estilo, Estilo.italiana);
      expect(inferirFacetas(titulo: 'Pollo al curry').estilo, Estilo.delMundo);
      expect(
        inferirFacetas(titulo: 'Tortilla de patatas').estilo,
        Estilo.casera,
      );
      expect(
        inferirFacetas(titulo: 'Croquetas de jamón').formato,
        Formato.ligero,
      );
    });

    test('por los pasos y el grupo cuando el título no dice nada', () {
      final f = inferirFacetas(
        titulo: 'Lo de los martes',
        pasos: ['Hornea 30 minutos a 200 °C.'],
        grupo: GrupoPlato.carne,
      );
      expect(f.estilo, isNull);
      expect(f.tecnica, Tecnica.horno);
      expect(f.formato, Formato.segundo);
      expect(
        inferirFacetas(titulo: 'Plato raro', grupo: GrupoPlato.arroz).estilo,
        Estilo.arroces,
      );
      final nada = inferirFacetas(titulo: 'Plato raro', minutos: 60);
      expect(nada.estilo, isNull);
      expect(nada.tecnica, isNull);
      expect(nada.formato, isNull);
      expect(
        inferirFacetas(titulo: 'Plato raro', minutos: 10).formato,
        Formato.ligero,
      );
      expect(
        inferirFacetas(titulo: 'Plato raro', grupo: GrupoPlato.verdura).formato,
        Formato.primero,
      );
    });

    test('una receta completa solo las facetas que le faltan', () {
      final r = Receta(
        id: 0,
        titulo: 'Lentejas viudas',
        grupo: GrupoPlato.legumbre,
        minutos: 40,
        raciones: 4,
        pasos: ['Guisa las lentejas a fuego suave.'],
        formato: Formato.primero,
      ).conFacetasDeducidas();
      expect(r.estilo, Estilo.cuchara);
      expect(r.tecnica, Tecnica.guisado);
      expect(r.formato, Formato.primero);
      expect(identical(r.conFacetasDeducidas(), r), isTrue);
    });

    test('etiquetas y copias', () {
      expect(Estilo.picar.etiqueta, 'Para picar y cenas rápidas');
      expect(Tecnica.plancha.etiqueta, 'Plancha o brasa');
      expect(Formato.unico.etiqueta, 'Plato único');
      final r = _con(
        1,
        GrupoPlato.pasta,
        estilo: Estilo.italiana,
      ).copiar(titulo: 'Otra');
      expect(r.estilo, Estilo.italiana);
      expect(r.version('V').estilo, Estilo.italiana);
    });
  });

  group('variedad por estilo y técnica', () {
    test('no repite estilo de hoy o ayer', () {
      final r = proponerCon(
        recetas: [
          _con(1, GrupoPlato.legumbre, estilo: Estilo.cuchara),
          _con(2, GrupoPlato.verdura, estilo: Estilo.horno),
          _con(9, GrupoPlato.carne, estilo: Estilo.cuchara),
        ],
        historial: [
          Comida(
            dia: viernes.sumar(-1),
            momento: Momento.cena,
            recetaId: 9,
            comensales: {1},
          ),
        ],
        cuantas: 1,
      );
      expect(r.propuestas.single.receta.id, 2);
    });

    test('no repite técnica en comida y cena', () {
      final r = proponerCon(
        momento: Momento.cena,
        recetas: [
          _con(1, GrupoPlato.carne, tecnica: Tecnica.frito),
          _con(2, GrupoPlato.verdura, tecnica: Tecnica.horno),
          _con(9, GrupoPlato.huevo, tecnica: Tecnica.frito),
        ],
        historial: [
          Comida(
            dia: viernes,
            momento: Momento.comida,
            recetaId: 9,
            comensales: {1},
          ),
        ],
        cuantas: 1,
      );
      expect(r.propuestas.single.receta.id, 2);
    });

    test('las tres propuestas son de estilos distintos si se puede', () {
      final r = proponerCon(
        recetas: [
          _con(1, GrupoPlato.legumbre, estilo: Estilo.cuchara),
          _con(2, GrupoPlato.carne, estilo: Estilo.cuchara),
          _con(3, GrupoPlato.pasta, estilo: Estilo.italiana),
          _con(4, GrupoPlato.verdura, estilo: Estilo.horno),
        ],
      );
      expect([for (final p in r.propuestas) p.receta.id], [1, 3, 4]);
      final pocas = proponerCon(
        recetas: [
          _con(1, GrupoPlato.legumbre, estilo: Estilo.cuchara),
          _con(2, GrupoPlato.carne, estilo: Estilo.cuchara),
        ],
      );
      expect(pocas.propuestas, hasLength(2));
    });
  });
}
