import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

Receta _receta({
  int id = 1,
  GrupoPlato grupo = GrupoPlato.legumbre,
  Set<Alergeno> alergenos = const {},
  Estilo? estilo,
}) => Receta(
  id: id,
  titulo: 'Plato $id',
  grupo: grupo,
  minutos: 30,
  raciones: 4,
  aptaComida: true,
  aptaCena: true,
  origen: OrigenReceta.propia,
  alergenos: alergenos,
  estilo: estilo,
);

void main() {
  final martes = Dia.parse('2026-12-08');

  group('conservación', () {
    test('se deduce del plato, siempre la más prudente', () {
      expect(conservacionDe(_receta()), TipoConservacion.general);
      expect(
        conservacionDe(_receta(grupo: GrupoPlato.arroz)),
        TipoConservacion.arroz,
      );
      expect(
        conservacionDe(_receta(estilo: Estilo.ensaladas)),
        TipoConservacion.ensalada,
      );
      expect(
        conservacionDe(_receta(alergenos: {Alergeno.huevo})),
        TipoConservacion.huevo,
      );
      expect(
        conservacionDe(
          _receta(grupo: GrupoPlato.arroz, alergenos: {Alergeno.moluscos}),
        ),
        TipoConservacion.pescado,
      );
      expect(TipoConservacion.pescado.sensible, isTrue);
      expect(TipoConservacion.huevo.sensible, isTrue);
      expect(TipoConservacion.general.sensible, isFalse);
    });

    test('plazos fijos: 3 días en nevera, también el arroz; 90 congelado', () {
      final lentejas = guardarResto(
        receta: _receta(),
        cantidad: CantidadResto.unaODos,
        lugar: LugarResto.nevera,
        hoy: martes,
      )!;
      expect(lentejas.caducaEl, Dia.parse('2026-12-11'));
      expect(lentejas.raciones, 1.5);
      final arroz = guardarResto(
        receta: _receta(grupo: GrupoPlato.arroz),
        cantidad: CantidadResto.poco,
        lugar: LugarResto.nevera,
        hoy: martes,
      )!;
      expect(arroz.caducaEl, Dia.parse('2026-12-11'));
      final congelado = guardarResto(
        receta: _receta(),
        cantidad: CantidadResto.mas,
        lugar: LugarResto.congelador,
        hoy: martes,
      )!;
      expect(congelado.caducaEl, martes.sumar(90));
      final ensalada = guardarResto(
        receta: _receta(estilo: Estilo.ensaladas),
        cantidad: CantidadResto.poco,
        lugar: LugarResto.nevera,
        hoy: martes,
      )!;
      expect(ensalada.caducaEl, martes);
    });

    test('nada sobra, nada se guarda', () {
      expect(
        guardarResto(
          receta: _receta(),
          cantidad: CantidadResto.nada,
          lugar: LugarResto.nevera,
          hoy: martes,
        ),
        isNull,
      );
    });

    test('pescado y huevo se guardan con plazos cortos', () {
      for (final (r, nevera, congelador) in [
        (_receta(alergenos: {Alergeno.pescado}), 2, 90),
        (_receta(alergenos: {Alergeno.huevo}), 3, 60),
      ]) {
        for (final (lugar, dias) in [
          (LugarResto.nevera, nevera),
          (LugarResto.congelador, congelador),
        ]) {
          final resto = guardarResto(
            receta: r,
            cantidad: CantidadResto.poco,
            lugar: lugar,
            hoy: martes,
          )!;
          expect(resto.caducaEl, martes.sumar(dias));
        }
      }
    });

    test('la ensalada no se congela', () {
      expect(
        () => guardarResto(
          receta: _receta(estilo: Estilo.ensaladas),
          cantidad: CantidadResto.poco,
          lugar: LugarResto.congelador,
          hoy: martes,
        ),
        throwsA(isA<ErrorDominio>()),
      );
    });
  });

  group('ciclo', () {
    final r = guardarResto(
      receta: _receta(),
      cantidad: CantidadResto.unaODos,
      lugar: LugarResto.nevera,
      hoy: martes,
    )!;

    test('vigente hasta el plazo; luego vencido', () {
      expect(r.vigenteEn(Dia.parse('2026-12-11')), isTrue);
      expect(r.diasQuedan(Dia.parse('2026-12-10')), 1);
      expect(r.vencidoEn(Dia.parse('2026-12-12')), isTrue);
      expect(restosParaProponer([r], Dia.parse('2026-12-12')), isEmpty);
    });

    test('primero lo que caduca antes', () {
      final arroz = guardarResto(
        id: 2,
        receta: _receta(id: 2, grupo: GrupoPlato.arroz),
        cantidad: CantidadResto.poco,
        lugar: LugarResto.nevera,
        hoy: martes.sumar(-1),
      )!;
      expect(restosParaProponer([r, arroz], martes).first, same(arroz));
    });

    test('sin respuesta, a los 2 días del plazo se da por tirado', () {
      expect(cierresAutomaticos([r], Dia.parse('2026-12-12')), isEmpty);
      final cerrados = cierresAutomaticos([r], Dia.parse('2026-12-13'));
      expect(cerrados.single.estado, EstadoResto.tiradoSinConfirmar);
      expect(cerrados.single.cerradoEl, Dia.parse('2026-12-13'));
      final comido = r.cerrar(EstadoResto.comido, martes);
      expect(cierresAutomaticos([comido], Dia.parse('2026-12-20')), isEmpty);
    });

    test('cerrar exige un estado final y datos válidos', () {
      expect(
        () => r.cerrar(EstadoResto.pendiente, martes),
        throwsA(isA<ErrorDominio>()),
      );
      expect(
        () => Resto(
          id: 0,
          recetaId: 1,
          raciones: 0,
          lugar: LugarResto.nevera,
          guardadoEl: martes,
          caducaEl: martes,
        ),
        throwsA(isA<ErrorDominio>()),
      );
      expect(
        () => Resto(
          id: 0,
          recetaId: 1,
          raciones: 1,
          lugar: LugarResto.nevera,
          guardadoEl: martes,
          caducaEl: martes.sumar(-1),
        ),
        throwsA(isA<ErrorDominio>()),
      );
    });
  });

  test('un resto hereda los alérgenos de su receta', () {
    final receta = _receta(alergenos: {Alergeno.gluten});
    expect(
      quienesNoPueden(receta, {
        1: {Alergeno.gluten},
        2: {},
        3: {Alergeno.lacteos},
      }),
      {1},
    );
  });

  test('el ahorro solo cuenta lo confirmado como comido', () {
    final recetas = {1: _receta(), 2: _receta(id: 2, grupo: GrupoPlato.carne)};
    Resto resto(int receta, EstadoResto e, String dia) => Resto(
      id: 0,
      recetaId: receta,
      raciones: 1.5,
      lugar: LugarResto.nevera,
      guardadoEl: martes,
      caducaEl: martes.sumar(3),
    ).cerrar(e, Dia.parse(dia));
    final restos = [
      resto(1, EstadoResto.comido, '2026-12-09'),
      resto(2, EstadoResto.comido, '2026-12-10'),
      resto(1, EstadoResto.tirado, '2026-12-10'),
      resto(1, EstadoResto.tiradoSinConfirmar, '2026-12-13'),
      resto(1, EstadoResto.comido, '2026-11-30'),
    ];
    final r = resumirRestos(
      restos,
      recetas,
      desde: Dia.parse('2026-12-01'),
      hasta: Dia.parse('2026-12-31'),
    );
    expect(r.racionesComidas, 3);
    expect(r.racionesTiradas, 3);
    expect(r.euros, closeTo(1.5 * 1.2 + 1.5 * 2.8, 0.001));
    expect(r.kilos, closeTo(0.9, 0.001));
  });

  test('si suele sobrar, propone una ración menos', () {
    expect(racionesSugeridas([true, true], 4), isNull);
    expect(racionesSugeridas([true, false, true, true], 4), 3);
    expect(
      racionesSugeridas([true, true, true, false, false, true], 4),
      isNull,
    );
    expect(racionesSugeridas([true, true, true], 1), isNull);
  });

  test('raciones de más y respuesta prevista', () {
    expect(racionesDeMas(4, 3), 1);
    expect(racionesDeMas(4, 4), 0);
    expect(racionesDeMas(4, 0), 0);
    expect(cantidadPrevista(0), CantidadResto.nada);
    expect(cantidadPrevista(2), CantidadResto.unaODos);
    expect(cantidadPrevista(3), CantidadResto.mas);
  });

  group('comer parte de un resto', () {
    final dia = Dia.parse('2026-12-11');
    final resto = Resto(
      id: 7,
      recetaId: 1,
      raciones: 3,
      lugar: LugarResto.nevera,
      guardadoEl: Dia.parse('2026-12-10'),
      caducaEl: Dia.parse('2026-12-13'),
    );

    test('si se acaba, cuenta todo lo que había', () {
      final r = comerParte(
        resto,
        personas: 1,
        dia: dia,
        momento: Momento.cena,
        acabado: true,
      );
      expect(r.queda, isNull);
      expect(r.comido.id, 7);
      expect(r.comido.raciones, 3);
      expect(r.comido.estado, EstadoResto.comido);
      expect(r.comido.comidoEn, Momento.cena);
    });

    test('si queda algo, cada persona es una ración', () {
      final r = comerParte(
        resto,
        personas: 2,
        dia: dia,
        momento: Momento.comida,
        acabado: false,
      );
      expect(r.comido.id, 0);
      expect(r.comido.raciones, 2);
      expect(r.comido.estado, EstadoResto.comido);
      expect(r.queda!.id, 7);
      expect(r.queda!.raciones, 1);
      expect(r.queda!.estado, EstadoResto.pendiente);
      expect(r.queda!.caducaEl, resto.caducaEl);
    });

    test('más personas que raciones: se acabó', () {
      final r = comerParte(
        resto,
        personas: 4,
        dia: dia,
        momento: Momento.comida,
        acabado: false,
      );
      expect(r.queda, isNull);
      expect(r.comido.raciones, 3);
    });

    test('sin nadie o ya cerrado, error', () {
      expect(
        () => comerParte(
          resto,
          personas: 0,
          dia: dia,
          momento: Momento.comida,
          acabado: true,
        ),
        throwsA(isA<ErrorDominio>()),
      );
      expect(
        () => comerParte(
          resto.cerrar(EstadoResto.tirado, dia),
          personas: 1,
          dia: dia,
          momento: Momento.comida,
          acabado: true,
        ),
        throwsA(isA<ErrorDominio>()),
      );
    });

    test('último día', () {
      expect(ultimoDiaEn([resto], Dia.parse('2026-12-13')), [resto]);
      expect(ultimoDiaEn([resto], Dia.parse('2026-12-12')), isEmpty);
    });
  });
}
