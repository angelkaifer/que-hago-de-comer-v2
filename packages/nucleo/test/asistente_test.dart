import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

PasoGuiado paso(
  String accion, {
  int? m,
  String? f,
  List<String> i = const [],
  String? t,
}) => PasoGuiado(
  accion: accion,
  minutos: m,
  fuego: f,
  ingredientes: i,
  tecnica: t,
);

GuionReceta guion(List<List<PasoGuiado>> fases, {List<String>? titulos}) =>
    GuionReceta(
      fases: [
        for (final (n, f) in fases.indexed)
          FaseGuion(
            titulo: titulos?[n] ?? 'Fase $n',
            tiempo: '10 min',
            resumen: 'Resumen $n',
            pasos: f,
          ),
      ],
    );

final lentejas = guion([
  [
    paso('Lava las lentejas.', i: ['400 g de lentejas']),
    paso('Pica la cebolla y el pimiento.', i: ['1 cebolla', '1 pimiento']),
    paso('Pela las patatas y cáscalas.', i: ['2 patatas']),
  ],
  [
    paso('Pocha la verdura en la olla.', m: 8, f: 'Medio'),
    paso(
      'Añade las lentejas y el agua fría y deja que se haga despacio.',
      m: 30,
      f: 'Bajo',
    ),
    paso('Añade las patatas y sigue cociendo.', m: 15, f: 'Bajo'),
  ],
]);

void main() {
  group('tipo de tarea', () {
    test('sin tiempo es activa; freír y saltear, siempre activas', () {
      expect(tipoDePaso(paso('Pica la cebolla.')), TipoTarea.activa);
      expect(
        tipoDePaso(paso('Fríe las patatas.', m: 10, f: 'Fuerte')),
        TipoTarea.activa,
      );
      expect(
        tipoDePaso(paso('Saltea removiendo.', m: 4, f: 'Fuerte')),
        TipoTarea.activa,
      );
    });

    test('horno, reposo y fuego suave largo son espera', () {
      expect(
        tipoDePaso(paso('Asa el pollo.', m: 50, f: 'Horno 200 °C')),
        TipoTarea.espera,
      );
      expect(tipoDePaso(paso('Deja reposar.', m: 5)), TipoTarea.espera);
      expect(
        tipoDePaso(paso('Guisa tapado.', m: 40, f: 'Bajo')),
        TipoTarea.espera,
      );
      expect(
        tipoDePaso(
          paso(
            'Lleva a ebullición y deja cocer.',
            m: 30,
            f: 'Fuerte y luego suave',
          ),
        ),
        TipoTarea.espera,
      );
      expect(
        tipoDePaso(paso('Tapa y espera.', m: 12, f: 'Suave')),
        TipoTarea.espera,
      );
    });

    test('fuego medio o hervor fuerte piden estar cerca', () {
      expect(
        tipoDePaso(paso('Pocha la cebolla.', m: 8, f: 'Medio')),
        TipoTarea.vigilada,
      );
      expect(
        tipoDePaso(paso('Cuece la pasta.', m: 9, f: 'Fuerte')),
        TipoTarea.vigilada,
      );
      expect(
        tipoDePaso(paso('Remueve de vez en cuando.', m: 20, f: 'Medio')),
        TipoTarea.vigilada,
      );
      expect(
        tipoDePaso(paso('Remueve de vez en cuando.', m: 20, f: 'Bajo')),
        TipoTarea.espera,
      );
      expect(tipoDePaso(paso('Cuaja el otro lado.', m: 1)), TipoTarea.activa);
    });

    test('solo se adelanta la preparación que no depende de nada', () {
      expect(esAdelantable(paso('Pica la cebolla.')), isTrue);
      expect(esAdelantable(paso('Bate los huevos en un bol.')), isTrue);
      expect(esAdelantable(paso('Pica la cebolla.', f: 'Medio')), isFalse);
      expect(esAdelantable(paso('Corta el pollo cocido en tiras.')), isFalse);
      expect(esAdelantable(paso('Mezcla la salsa con la pasta.')), isFalse);
      expect(esAdelantable(paso('Tritura la crema.')), isFalse);
      expect(esAdelantable(paso('Sirve caliente.')), isFalse);
    });
  });

  group('plan de tiempos', () {
    test('la preparación se hace justo a tiempo o durante las esperas', () {
      final plan = planificar(lentejas);
      final pelar = plan.tareas.singleWhere((t) => t.paso == 2);
      expect(pelar.adelantada, isTrue);
      expect(pelar.durante, 3);
      final pochar = plan.tareas.singleWhere((t) => t.paso == 3);
      expect(pochar.tipo, TipoTarea.vigilada);
      expect(pelar.inicio, pochar.inicio);
      expect(plan.total, lessThan(plan.enSerie));
      expect(plan.ahorro, plan.enSerie - plan.total);
      expect(plan.adelantadas, hasLength(1));
      expect(plan.activo, lessThan(plan.total));
      final orden = plan.tareas.map((t) => t.paso).toList();
      expect(orden.indexOf(1), lessThan(orden.indexOf(3)));
    });

    test('junto al fuego no se adelanta nada si se pide así', () {
      // Una preparación larga no cabe junto al fuego (más de 5 min).
      final g = guion([
        [
          paso('Pica la cebolla.', i: ['1 cebolla']),
          paso(
            'Pica el pimiento, el ajo, el apio y la zanahoria.',
            i: ['pimiento', 'ajo', 'apio', 'zanahoria'],
          ),
        ],
        [
          paso('Pocha la cebolla.', m: 8, f: 'Medio'),
          paso(
            'Añade el pimiento, el ajo, el apio y la zanahoria y guisa.',
            m: 20,
            f: 'Bajo',
          ),
        ],
      ]);
      final plan = planificar(g);
      final picar = plan.tareas.singleWhere((t) => t.paso == 1);
      expect(picar.adelantada, isFalse);
      expect(picar.duracion, 12);
    });

    test('lo crudo de origen animal se prepara después de la verdura', () {
      final g = guion([
        [
          paso('Corta el pollo en dados.', i: ['500 g de pollo']),
          paso('Pica la cebolla.', i: ['1 cebolla']),
        ],
        [paso('Saltea el pollo con la cebolla.', m: 8, f: 'Fuerte')],
      ]);
      final plan = planificar(g);
      expect(plan.tareas.map((t) => t.paso), [1, 0, 2]);
    });

    test('lo que no necesita nadie después se hace al final', () {
      final g = guion([
        [
          paso('Cuece la verdura.', m: 20, f: 'Bajo'),
          paso('Pica el perejil para decorar.', i: ['perejil']),
        ],
      ]);
      final plan = planificar(g);
      expect(plan.tareas.last.paso, 1);
      expect(plan.tareas.last.adelantada, isFalse);
    });

    test('aviso de horno 10 minutos antes y espera si no da tiempo', () {
      final g = guion([
        [
          paso('Pica la cebolla.', i: ['1 cebolla']),
          paso('Pocha la cebolla.', m: 15, f: 'Medio'),
          paso('Pásalo a la fuente.', f: 'Horno 180 °C'),
          paso('Hornea.', m: 20),
        ],
      ]);
      final plan = planificar(g);
      final horno = plan.tareas.singleWhere((t) => t.paso == 3);
      expect(plan.avisos.single.minuto, horno.inicio - 10);
      expect(plan.avisos.single.texto, contains('180 °C'));
      expect(plan.avisos.single.antesDePaso, 3);

      final corto = planificar(
        guion([
          [paso('Asa el pollo.', m: 40, f: 'Horno 200 °C')],
        ]),
      );
      expect(corto.avisos.single.minuto, 0);
      expect(corto.tareas.single.inicio, 10);
      expect(corto.avisos.single.texto, contains('200 °C'));

      final sinGrados = planificar(
        guion([
          [paso('Asa el pollo.', m: 40, f: 'Horno')],
        ]),
      );
      expect(sinGrados.avisos.single.texto, isNot(contains('°C')));
    });

    test('si la receta ya enciende el horno a tiempo, no hay aviso', () {
      final g = guion([
        [
          paso('Enciende el horno a 200 °C.'),
          paso('Cuece la pasta.', m: 12, f: 'Fuerte'),
          paso('Gratina.', m: 8, f: 'Horno 200 °C'),
        ],
      ]);
      expect(planificar(g).avisos, isEmpty);
    });

    test('la víspera va aparte, con sus horas', () {
      final g = guion(
        [
          [paso('Pon los garbanzos en agua.')],
          [paso('Cuece los garbanzos.', m: 120, f: 'Bajo')],
        ],
        titulos: ['La víspera', 'Cocer'],
      );
      final g2 = GuionReceta(
        fases: [
          FaseGuion(
            titulo: 'Remojo',
            tiempo: '12 h',
            resumen: 'Garbanzos en agua 12 h.',
            pasos: [paso('Pon los garbanzos en agua.')],
          ),
          ...g.fases.skip(1),
        ],
      );
      final plan = planificar(g);
      expect(plan.previas.single.titulo, 'La víspera');
      expect(plan.tareas.single.paso, 1);
      expect(planificar(g2).previas.single.horas, 12);
    });

    test('hora de empezar redondeada y tarea en cada minuto', () {
      final plan = planificar(lentejas);
      final empezar = plan.empezarPara(DateTime(2026, 12, 11, 14));
      expect(empezar.minute % 5, 0);
      // Diez minutos para servir antes de la hora de comer.
      expect(
        empezar.isAfter(
          DateTime(
            2026,
            12,
            11,
            14,
          ).subtract(Duration(minutes: plan.total + 15)),
        ),
        isTrue,
      );
      expect(
        empezar.isBefore(
          DateTime(2026, 12, 11, 14).subtract(Duration(minutes: plan.total)),
        ),
        isTrue,
      );
      final pochar = plan.tareas.singleWhere((t) => t.paso == 3);
      // Durante el pochado, lo que se hace con las manos es pelar.
      expect(plan.enMinuto(pochar.inicio)!.paso, 2);
      expect(plan.enMinuto(pochar.inicio + 6)!.paso, 3);
      expect(plan.enMinuto(999)!.paso, plan.tareas.last.paso);
      expect(PlanCocina(tareas: const [], enSerie: 0).enMinuto(0), isNull);
      final espera = plan.tareas.firstWhere((t) => t.tipo == TipoTarea.espera);
      expect(plan.enMinuto(espera.inicio + 5)!.paso, espera.paso);
    });

    test('el ritmo personal alarga lo estimado, no lo escrito', () {
      final normal = planificar(lentejas);
      final lento = planificar(lentejas, ritmo: 1.5);
      expect(lento.enSerie, greaterThan(normal.enSerie));
      final escrito = lento.tareas.singleWhere((t) => t.paso == 4);
      expect(escrito.duracion, 30);
      expect(escrito.estimada, isFalse);
    });
  });

  group('seguridad', () {
    Receta receta(List<String> lineas, {GuionReceta? g}) => Receta(
      id: 1,
      titulo: 'R',
      grupo: GrupoPlato.otro,
      minutos: 30,
      raciones: 4,
      ingredientes: [for (final l in lineas) LineaIngrediente(texto: l)],
      guion: g,
    );

    test('detecta lo crudo de origen animal, no lo cocinado o curado', () {
      expect(
        crudosDe(
          receta([
            '4 contramuslos de pollo',
            '300 g de carne picada de cerdo',
            '2 huevos',
            '100 g de jamón serrano',
            '1 lata de atún',
            '200 g de garbanzos cocidos',
          ]),
        ),
        {CrudoAnimal.ave, CrudoAnimal.picada, CrudoAnimal.huevo},
      );
      expect(
        crudosDe(
          receta([
            '1 lomo de merluza',
            '500 g de mejillones',
            '2 chuletas de cordero',
          ]),
        ),
        {CrudoAnimal.carne, CrudoAnimal.pescado, CrudoAnimal.marisco},
      );
      expect(crudosDe(receta(['1 cebolla'])), isEmpty);
    });

    test('avisos con fuente: antes, en el paso del punto y después', () {
      final g = guion([
        [
          paso('Corta el pollo.', i: ['pollo']),
          paso('Dora el pollo.', m: 8, f: 'Fuerte'),
          paso('Guisa el pollo con la salsa.', m: 25, f: 'Bajo'),
        ],
      ]);
      final avisos = seguridadDe(receta(['1 pollo', '2 huevos'], g: g));
      final antes = avisos.where((a) => a.momento == MomentoSeguridad.antes);
      expect(antes.map((a) => a.fuente), [
        FuenteSeguridad.aesan,
        FuenteSeguridad.madrid,
        FuenteSeguridad.madridSalud,
      ]);
      final punto = avisos.firstWhere((a) => a.texto.contains('74 °C'));
      expect(punto.momento, MomentoSeguridad.enPaso);
      expect(punto.paso, 2);
      expect(punto.fuente.url, startsWith('https://'));
      final huevo = avisos.firstWhere((a) => a.texto.contains('clara'));
      expect(huevo.momento, MomentoSeguridad.despues);
      expect(avisos.last.texto, contains('2 horas'));
      for (final c in CrudoAnimal.values) {
        final r = seguridadDe(
          receta([
            switch (c) {
              CrudoAnimal.ave => 'pollo',
              CrudoAnimal.picada => 'carne picada',
              CrudoAnimal.carne => 'lomo de cerdo',
              CrudoAnimal.pescado => 'merluza',
              CrudoAnimal.marisco => 'gambas',
              CrudoAnimal.huevo => 'huevo',
            },
          ]),
        );
        expect(r.where((a) => a.fuente == FuenteSeguridad.usda), hasLength(1));
      }
      expect(seguridadDe(receta(['1 cebolla'])), hasLength(1));
    });
  });

  group('órdenes de voz', () {
    test('órdenes cerradas', () {
      expect(interpretarOrden('Siguiente'), isA<Siguiente>());
      expect(interpretarOrden('ya está'), isA<Siguiente>());
      expect(interpretarOrden('Atrás'), isA<Atras>());
      expect(interpretarOrden('repite'), isA<Repite>());
      expect(interpretarOrden('¿Cuánto queda?'), isA<CuantoQueda>());
      expect(interpretarOrden('pausa'), isA<Pausa>());
      expect(interpretarOrden('¿Qué puedo decir?'), isA<Ayuda>());
      expect(interpretarOrden('¿Y ahora qué?'), isA<QueHagoMientras>());
      expect(interpretarOrden('qué hago mientras'), isA<QueHagoMientras>());
      expect(interpretarOrden(''), isNull);
      expect(interpretarOrden('me gusta el fútbol'), isNull);
    });

    test('tolera palabras de más alrededor de la orden', () {
      expect(interpretarOrden('Vale, siguiente paso'), isA<Siguiente>());
      expect(interpretarOrden('siguiente por favor'), isA<Siguiente>());
      expect(interpretarOrden('ya está hecho'), isA<Siguiente>());
      expect(interpretarOrden('Vuelve al paso anterior'), isA<Atras>());
      expect(interpretarOrden('vuelve a leer'), isA<Repite>());
      expect(interpretarOrden('repítelo otra vez'), isA<Repite>());
      expect(interpretarOrden('espera un momento'), isA<Pausa>());
      expect(interpretarOrden('para el tiempo'), isA<Pausa>());
      expect(interpretarOrden('necesito ayuda'), isA<Ayuda>());
      expect(interpretarOrden('Perdona'), isA<Repite>());
    });

    test('temporizadores con número o con palabras', () {
      int? min(String f) => switch (interpretarOrden(f)) {
        PonTemporizador(:final minutos) => minutos,
        _ => null,
      };
      expect(min('Pon 10 minutos'), 10);
      expect(min('pon un temporizador de cinco minutos'), 5);
      expect(min('avísame en veinticinco minutos'), 25);
      expect(min('pon media hora'), 30);
      expect(min('temporizador una hora'), 60);
      expect(min('pon cuarenta y cinco minutos'), 45);
      expect(min('pon mil horas'), isNull);
    });

    test('«¿cuánto…?» busca la línea del ingrediente', () {
      final orden = interpretarOrden('¿Cuánto aceite echo?');
      expect(orden, isA<Cantidad>());
      final q = (interpretarOrden('¿Cuánta harina?')! as Cantidad).ingrediente;
      expect(q, 'harina');
      final lineas = [
        '3 cdas. de aceite de oliva',
        '200 g de harina',
        '2 huevos',
      ];
      expect(lineaDeCantidad(q, lineas), '200 g de harina');
      expect(lineaDeCantidad('huevos', lineas), '2 huevos');
      expect(lineaDeCantidad('aceite de oliva', lineas), lineas.first);
      expect(lineaDeCantidad('azucar', lineas), isNull);
      expect(
        (interpretarOrden('cuántos huevos lleva')! as Cantidad).ingrediente,
        'huevos lleva',
      );
    });
  });

  group('orden del plan con lo que depende de lo anterior', () {
    List<int> orden(GuionReceta g) => [
      for (final t in planificar(g).tareas) t.paso,
    ];

    test('lo pelado se prepara antes de usar sus cabezas', () {
      final g = guion([
        [
          paso('Pela los langostinos y reserva la carne.', i: ['langostinos']),
          paso('Tuesta cabezas y cáscaras en el cazo.', i: ['aceite']),
          paso('Echa los langostinos y apaga.', i: ['langostinos']),
        ],
      ]);
      expect(orden(g), [0, 1, 2]);
    });

    test('un paso con pronombre usa lo que se acaba de preparar', () {
      final g = guion([
        [
          paso('Corta las patatas en bastones.', i: ['patatas']),
          paso('Fríelas a fuego medio.', m: 10, f: 'Medio', i: ['aceite']),
          paso('Ponlas sobre las patatas con el jamón.', i: ['jamón']),
        ],
      ]);
      expect(orden(g).first, 0);
    });

    test('aliñar necesita la ensalada lavada', () {
      final g = guion([
        [
          paso('Lava la lechuga y los tomates.', i: ['lechuga', 'tomates']),
          paso('Aliña justo antes de servir.', i: ['aceite']),
        ],
      ]);
      expect(orden(g), [0, 1]);
    });

    test('enjuagar y añadir a la olla no se adelanta', () {
      final p = paso('Enjuaga las alubias, añádelas con el agua.');
      expect(esAdelantable(p), isFalse);
    });

    test('mezclar con lo cocinado no se adelanta', () {
      expect(
        esAdelantable(paso('Bate los huevos y mezcla con la verdura.')),
        isFalse,
      );
      expect(esAdelantable(paso('Mezcla con los huevos batidos.')), isFalse);
    });

    test('lo que nada necesita después va al final, tras la espera', () {
      final g = guion([
        [
          paso('Asa la verdura.', m: 50, f: 'Horno 200 °C'),
          paso('Tapa la verdura caliente.', m: 10),
          paso('Pela y corta en tiras.'),
        ],
      ]);
      final tareas = planificar(g).tareas;
      final tapa = tareas.firstWhere((t) => t.paso == 1);
      final pela = tareas.firstWhere((t) => t.paso == 2);
      expect(pela.inicio, greaterThanOrEqualTo(tapa.inicio + tapa.duracion));
    });

    test('si lo enciende mucho antes, se avisa en el paso justo', () {
      final g = guion([
        [
          paso(
            'Enciende el horno a 200 °C. Pela y corta las patatas.',
            i: ['4 patatas'],
          ),
          paso('Fríe las patatas.', m: 25, f: 'Medio'),
          paso('Pica la cebolla.', i: ['1 cebolla']),
          paso('Gratina.', m: 10, f: 'Horno 200 °C'),
        ],
      ]);
      final plan = planificar(g);
      final horno = plan.tareas.singleWhere((t) => t.paso == 3);
      expect(plan.hornoMovido, 0);
      expect(plan.avisos.single.minuto, horno.inicio - 10);
      expect(plan.avisos.single.texto, contains('Enciende ahora el horno'));
      expect(plan.avisos.single.texto, contains('200 °C'));
      expect(
        sinEncenderHorno('Enciende el horno a 200 °C. pela las patatas.'),
        'Pela las patatas.',
      );
      expect(sinEncenderHorno('Enciende el horno.'), 'Enciende el horno.');
    });

    test('a 220 °C o más, el horno se enciende 15 minutos antes', () {
      final plan = planificar(
        guion([
          [
            paso('Pica la cebolla.', i: ['1 cebolla']),
            paso('Pocha la cebolla.', m: 20, f: 'Medio'),
            paso('Asa.', m: 30, f: 'Horno 230 °C'),
          ],
        ]),
      );
      final horno = plan.tareas.singleWhere((t) => t.paso == 2);
      expect(plan.avisos.single.minuto, horno.inicio - 15);
    });

    test('si la receta enciende el horno, no se repite el aviso', () {
      final g = guion([
        [
          paso('Enciende el horno a 200 °C. Unta la verdura con aceite.'),
          paso('Asa dándoles la vuelta a mitad.', m: 50, f: 'Horno 200 °C'),
        ],
      ]);
      final plan = planificar(g);
      expect(plan.avisos, isEmpty);
      expect(plan.tareas.firstWhere((t) => t.paso == 1).inicio, 10);
    });
  });

  test('a la misma hora va antes el fuego que lo que se hace mientras', () {
    final tareas = planificar(lentejas).tareas;
    final pocha = tareas.indexWhere((t) => t.texto.startsWith('Pocha'));
    final durante = tareas.indexWhere((t) => t.durante != null);
    expect(durante, greaterThan(pocha));
  });
}
