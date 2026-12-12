import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

Comida _comida(String dia, int receta, [Momento m = Momento.comida]) =>
    Comida(dia: Dia.parse(dia), momento: m, recetaId: receta, comensales: {1});

void main() {
  final receta = Receta(
    id: 1,
    titulo: 'Lentejas',
    grupo: GrupoPlato.legumbre,
    minutos: 40,
    raciones: 4,
  );
  final hoy = Dia.parse('2026-12-11');

  Resto resto(String guardado, EstadoResto estado, String cerrado) =>
      guardarResto(
        receta: receta,
        cantidad: CantidadResto.unaODos,
        lugar: LugarResto.nevera,
        hoy: Dia.parse(guardado),
      )!.cerrar(estado, Dia.parse(cerrado));

  test('cuenta variedad, estrella, racha y compara restos', () {
    final r = resumirMes(
      [
        _comida('2026-11-30', 2),
        _comida('2026-12-01', 1),
        _comida('2026-12-09', 1),
        _comida('2026-12-10', 2),
        _comida('2026-12-10', 1, Momento.cena),
        _comida('2026-12-11', 3),
      ],
      [
        resto('2026-11-20', EstadoResto.comido, '2026-11-21'),
        resto('2026-12-08', EstadoResto.comido, '2026-12-09'),
        resto('2026-12-08', EstadoResto.comido, '2026-12-10'),
        resto('2026-12-08', EstadoResto.tirado, '2026-12-10'),
      ],
      {1: receta},
      hoy,
    );
    expect(r.comidas, 5);
    expect(r.platosDistintos, 3);
    expect(r.estrellaId, 1);
    expect(r.vecesEstrella, 3);
    expect(r.diasSeguidos, 3);
    expect(r.restos.racionesComidas, 3);
    expect(r.restos.racionesTiradas, 1.5);
    expect(r.mejoraRestos, 1.5);
    expect(r.kilosAprovechados, closeTo(0.9, 1e-9));
    expect(r.vacio, isFalse);
  });

  test('sin nada apuntado está vacío; sin repetir no hay estrella', () {
    expect(resumirMes(const [], const [], const {}, hoy).vacio, isTrue);
    final r = resumirMes(
      [_comida('2026-12-09', 1), _comida('2026-12-10', 2)],
      const [],
      const {},
      hoy,
    );
    expect(r.estrellaId, isNull);
    expect(r.vecesEstrella, 0);
    expect(r.diasSeguidos, 2);
  });
}
