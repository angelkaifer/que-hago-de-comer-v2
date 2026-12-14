import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

Receta _receta(int id, Coste coste) => Receta(
  id: id,
  titulo: 'Plato $id',
  grupo: GrupoPlato.verdura,
  minutos: 20,
  raciones: 4,
  coste: coste,
  ingredientes: [LineaIngrediente(texto: 'Verduras')],
  pasos: const ['Cocina.'],
);

void main() {
  group('presupuesto de la compra', () {
    test('ajustado sube lo barato y baja lo caro, sin descartar', () {
      expect(PresupuestoCompra.ajustado.ajuste(Coste.barato), greaterThan(0));
      expect(PresupuestoCompra.ajustado.ajuste(Coste.caro), lessThan(0));
      expect(PresupuestoCompra.ajustado.ajuste(Coste.medio), 0);
      expect(PresupuestoCompra.ajustado.ajuste(null), 0);
      expect(PresupuestoCompra.holgado.ajuste(Coste.caro), 0);
      expect(PresupuestoCompra.normal.ajuste(Coste.caro), lessThan(0));
    });

    test('el menú con presupuesto ajustado prefiere el plato barato', () {
      final recetas = [_receta(1, Coste.caro), _receta(2, Coste.barato)];
      final menu = generarMenu(
        recetas: recetas,
        comensales: const [],
        patron: PatronAlimentario.mediterraneo,
        desde: Dia(2026, 1, 5),
        dias: 1,
        presupuesto: PresupuestoCompra.ajustado,
      );
      expect(menu.huecos.first.recetaId, 2);
    });

    test('las pistas de alérgenos conocen panecillo, masa y hummus', () {
      expect(sugerirAlergenos(['4 panecillos']), contains(Alergeno.gluten));
      expect(
        sugerirAlergenos(['400 g de masa de pizza']),
        contains(Alergeno.gluten),
      );
      expect(sugerirAlergenos(['200 g de hummus']), contains(Alergeno.sesamo));
      expect(sugerirAlergenos(['100 g de panceta']), isEmpty);
    });
  });
}
