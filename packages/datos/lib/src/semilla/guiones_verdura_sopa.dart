// Guiones de serie: verduras, sopas y cremas.

import 'guiones.dart';

const _lavar = 'Lava la verdura bajo el grifo antes de cortarla.';
const _sobra = 'Si sobra, a la nevera en menos de 2 horas; aguanta 3 días.';
const _triturarCaliente =
    'Tritura en caliente con el vaso a medio llenar y el tapón entreabierto: el vapor puede hacer saltar la tapa.';
const _huevoAlDia = 'Se come recién hecho: los platos con huevo no se guardan.';

/// Guiones de verduras, sopas y cremas.
const guionesVerduraSopa = <G>[
  G(
    'Menestra de verduras',
    40,
    [
      '200 g de judías verdes',
      '200 g de guisantes',
      '2 zanahorias',
      '4 alcachofas',
      '100 g de jamón serrano en taquitos',
      '1 cebolla',
      '4 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Olla grande, cuenco con agua y hielo, sartén.',
    o: 'Cada verdura cocida su tiempo y cortada en frío para que siga verde y firme.',
    [
      F(
        'Cocer',
        '20 min',
        'Alcachofa 12 min; zanahoria y judías 8 min; guisantes 4 min; enfriar.',
        [
          P(
            'Limpia las alcachofas y córtalas en cuartos; cuécelas en agua con sal durante 12 minutos.',
            i: ['4 alcachofas'],
            f: 'Medio',
            m: 12,
            h: _lavar,
          ),
          P(
            'Cuece en otra olla la zanahoria en rodajas y las judías troceadas durante 8 minutos; añade los guisantes al final.',
            i: ['2 zanahorias', '200 g de judías', '200 g de guisantes'],
            m: 8,
            t: 'escaldar',
            c: 'tiernas pero con un punto firme.',
          ),
          P(
            'Escurre y pasa la verdura a agua con hielo.',
            w: 'Corta la cocción y fija el color.',
          ),
        ],
      ),
      F('Rehogar', '10 min', 'Cebolla y jamón; toda la verdura 3 min.', [
        P(
          'Pocha la cebolla picada, añade el jamón y rehoga todo junto durante 6 minutos.',
          i: ['1 cebolla', '100 g de jamón', '4 cdas. de aceite'],
          f: 'Medio',
          m: 6,
          t: 'pochar',
        ),
        P(
          'Añade la verdura escurrida y rehoga durante 3 minutos.',
          m: 3,
          t: 'rehogar',
          h: _sobra,
        ),
      ]),
    ],
  ),
  G(
    'Pisto con huevo',
    50,
    [
      '1 berenjena',
      '1 calabacín',
      '1 pimiento rojo',
      '1 pimiento verde',
      '1 cebolla',
      '400 g de tomate triturado',
      '4 huevos',
      '5 cdas. de aceite de oliva',
      '1 cdta. de azúcar',
      'Sal al gusto',
    ],
    u: 'Sartén honda o cazuela, sartén pequeña.',
    o: 'Cada verdura entra a su tiempo y el tomate reduce hasta no tener agua.',
    [
      F(
        'Verdura',
        '25 min',
        'Cebolla y pimientos 10 min; berenjena 8; calabacín 6.',
        [
          P(
            'Pocha la cebolla y los pimientos en dados durante 10 minutos.',
            i: ['1 cebolla', '2 pimientos', '4 cdas. de aceite'],
            f: 'Medio',
            m: 10,
            t: 'pochar',
            h: _lavar,
          ),
          P(
            'Añade la berenjena en dados y rehógala durante 8 minutos.',
            i: ['1 berenjena'],
            m: 8,
            t: 'picar en dados',
          ),
          P(
            'Añade el calabacín en dados y rehógalo durante 6 minutos.',
            i: ['1 calabacín'],
            m: 6,
          ),
        ],
      ),
      F('Tomate', '15 min', 'Tomate, azúcar y sal; reducir.', [
        P(
          'Añade el tomate, el azúcar y la sal y deja reducir durante 15 minutos.',
          i: ['400 g de tomate', '1 cdta. de azúcar'],
          f: 'Bajo',
          m: 15,
          t: 'reducir',
          c: 'espeso y el aceite asoma por los bordes.',
        ),
      ]),
      F('Huevo', '4 min', 'Huevos fritos encima.', [
        P(
          'Fríe los huevos durante 1 minuto y sírvelos sobre el pisto.',
          i: ['4 huevos', '1 cda. de aceite'],
          m: 1,
          t: 'freír',
          h: 'Lávate las manos después de cascar los huevos.',
        ),
        P('Sirve enseguida.', h: _huevoAlDia),
      ]),
    ],
  ),
  G(
    'Judías verdes con patata',
    30,
    [
      '600 g de judías verdes',
      '3 patatas',
      '2 dientes de ajo',
      '1 cdta. de pimentón dulce',
      '4 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Olla, sartén pequeña, colador.',
    o: 'Judías y patata cocidas juntas y refrito de ajo y pimentón por encima.',
    [
      F('Cocer', '20 min', 'Patata cascada y judías en agua con sal 18 min.', [
        P(
          'Quita las puntas y los hilos de las judías y trocéalas.',
          i: ['600 g de judías'],
          h: _lavar,
        ),
        P(
          'Cuece las patatas cascadas y las judías en agua con sal durante 18 minutos.',
          i: ['3 patatas'],
          f: 'Medio',
          m: 18,
          t: 'cascar',
          c: 'la patata se pincha fácil.',
        ),
      ]),
      F('Refrito', '3 min', 'Ajo laminado; fuera del fuego, pimentón; regar.', [
        P(
          'Dora el ajo laminado durante 2 minutos, aparta del fuego, añade el pimentón y riega las judías escurridas.',
          i: ['2 ajos', '4 cdas. de aceite', '1 cdta. de pimentón'],
          m: 2,
          e: 'El pimentón en el fuego se quema.',
          h: _sobra,
        ),
      ]),
    ],
  ),
  G(
    'Ensalada mixta',
    20,
    [
      '1 lechuga',
      '2 tomates',
      '1/2 cebolla',
      '2 huevos',
      '1 lata de atún (120 g)',
      '1 lata pequeña de maíz',
      '12 aceitunas',
      '4 cdas. de aceite de oliva',
      '1 cda. de vinagre',
      'Sal al gusto',
    ],
    u: 'Cazo, ensaladera, centrifugadora de lechuga (opcional).',
    o: 'Lechuga bien seca y aliño al final.',
    [
      F('Huevos', '12 min', 'Huevos 10 min; agua fría; pelar.', [
        P(
          'Cuece los huevos 10 minutos y enfríalos.',
          i: ['2 huevos'],
          m: 10,
          h: 'Lávate las manos después de tocar los huevos crudos.',
        ),
      ]),
      F('Montar', '8 min', 'Lavar y secar; montar; aliñar al servir.', [
        P(
          'Lava y seca bien la lechuga; corta tomate y cebolla.',
          i: ['1 lechuga', '2 tomates', '1/2 cebolla'],
          t: 'juliana',
          w: 'Mojada, el aliño resbala.',
          h: _lavar,
        ),
        P(
          'Añade el atún, el maíz, las aceitunas y el huevo en cuartos.',
          i: ['1 lata de atún', 'maíz', '12 aceitunas'],
        ),
        P(
          'Aliña al servir.',
          i: ['4 cdas. de aceite', '1 cda. de vinagre'],
          t: 'emulsionar',
          hc: 'Lleva huevo y atún: en la nevera hasta servir y no la dejes al sol.',
        ),
      ]),
    ],
  ),
  G(
    'Coliflor gratinada',
    40,
    [
      '1 coliflor',
      '40 g de mantequilla',
      '40 g de harina',
      '500 ml de leche',
      '80 g de queso rallado',
      'Sal y nuez moscada al gusto',
    ],
    u: 'Olla, cazo, varillas, fuente de horno.',
    o: 'Coliflor bien escurrida para que la bechamel no se agüe.',
    [
      F(
        'Coliflor',
        '12 min',
        'Ramilletes en agua con sal 8-10 min; escurrir bien.',
        [
          P(
            'Separa la coliflor en ramilletes y cuécela en agua con sal durante 9 minutos.',
            i: ['1 coliflor'],
            f: 'Medio',
            m: 9,
            c: 'se pincha pero no se deshace.',
            h: _lavar,
          ),
          P('Escúrrela muy bien y pásala a la fuente.'),
        ],
      ),
      F(
        'Bechamel',
        '10 min',
        'Mantequilla y harina; leche poco a poco; nuez moscada.',
        [
          P(
            'Haz la bechamel: mantequilla y harina 2 minutos, luego la leche poco a poco, unos 8 minutos en total. Sal y nuez moscada.',
            i: ['40 g de mantequilla', '40 g de harina', '500 ml de leche'],
            m: 8,
            t: 'bechamel',
          ),
        ],
      ),
      F('Gratinar', '12 min', 'Cubrir; queso; 220 °C con grill 10 min.', [
        P(
          'Enciende el grill a 220 °C. Cubre la coliflor con la bechamel y el queso.',
          i: ['80 g de queso'],
          f: 'Horno 220 °C, grill',
        ),
        P(
          'Gratina la coliflor con el grill a 220 °C durante 10 minutos.',
          m: 10,
          t: 'gratinar',
          c: 'dorada y burbujeante.',
          hc: 'Saca la fuente con guantes de horno.',
          h: _sobra,
        ),
      ]),
    ],
  ),
  G(
    'Berenjenas rellenas',
    65,
    [
      '2 berenjenas',
      '300 g de carne picada de ternera',
      '1 cebolla',
      '200 g de tomate frito',
      '80 g de queso rallado',
      '4 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Bandeja de horno, sartén, cuchara.',
    o: 'Asar las berenjenas antes: la pulpa se vacía fácil y va al relleno.',
    [
      F(
        'Asar',
        '30 min',
        'Berenjenas partidas con cortes; 200 °C 25 min; vaciar.',
        [
          P(
            'Enciende el horno a 200 °C. Parte las berenjenas a lo largo, haz cortes en la pulpa, sala y riega con aceite.',
            i: ['2 berenjenas', '2 cdas. de aceite'],
            f: 'Horno 200 °C',
          ),
          P(
            'Asa las berenjenas boca arriba a 200 °C durante 25 minutos.',
            m: 25,
            t: 'asar',
            c: 'la pulpa está blanda.',
          ),
          P('Vacía la pulpa con una cuchara dejando 1 cm en la piel.'),
        ],
      ),
      F('Relleno', '15 min', 'Cebolla; carne; pulpa y tomate.', [
        P(
          'Pocha la cebolla picada durante 6 minutos.',
          i: ['1 cebolla', '2 cdas. de aceite'],
          f: 'Medio',
          m: 6,
          t: 'pochar',
        ),
        P(
          'Añade la carne y dórala; luego la pulpa picada y el tomate, y rehoga todo junto durante 8 minutos.',
          i: ['300 g de carne', '200 g de tomate frito'],
          f: 'Fuerte',
          m: 8,
          t: 'sellar',
          hc: 'Carne cruda: lávate las manos y la tabla después.',
        ),
      ]),
      F('Gratinar', '12 min', 'Rellenar; queso; gratinar 10 min.', [
        P(
          'Rellena las berenjenas, cubre con queso y gratina a 200 °C durante 10 minutos.',
          i: ['80 g de queso'],
          m: 10,
          t: 'gratinar',
          h: _sobra,
        ),
      ]),
    ],
  ),
  G(
    'Espinacas a la catalana',
    20,
    [
      '600 g de espinacas frescas',
      '40 g de pasas',
      '40 g de piñones',
      '2 dientes de ajo',
      '4 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Olla o sartén grande, cuenco.',
    o: 'Pasas hidratadas y piñones tostados sin quemar.',
    [
      F('Preparar', '10 min', 'Pasas en agua tibia; espinacas lavadas.', [
        P(
          'Pon las pasas en agua tibia durante 10 minutos.',
          i: ['40 g de pasas'],
          m: 10,
          w: 'Se hinchan y quedan jugosas.',
        ),
        P('Lava bien las espinacas.', i: ['600 g de espinacas'], h: _lavar),
      ]),
      F(
        'Saltear',
        '8 min',
        'Ajo y piñones dorados; pasas; espinacas hasta que bajen.',
        [
          P(
            'Dora el ajo laminado y los piñones en el aceite durante 2 minutos.',
            i: ['2 ajos', '40 g de piñones', '4 cdas. de aceite'],
            f: 'Medio',
            m: 2,
            c: 'los piñones están dorados claros.',
            e: 'Se queman en segundos.',
          ),
          P(
            'Añade las pasas escurridas y las espinacas a puñados, sala y saltea durante 4 minutos.',
            f: 'Fuerte',
            m: 4,
            t: 'saltear',
            c: 'han bajado y brillan.',
            h: _sobra,
          ),
        ],
      ),
    ],
  ),
  G(
    'Tofu salteado con brócoli',
    25,
    [
      '400 g de tofu firme',
      '1 brócoli',
      '1 zanahoria',
      '3 cdas. de salsa de soja',
      '1 cda. de semillas de sésamo',
      '3 cdas. de aceite de girasol',
    ],
    u: 'Wok o sartén grande, paño limpio.',
    o: 'Tofu bien seco y dorado antes de mezclarlo.',
    [
      F(
        'Tofu',
        '10 min',
        'Escurrir y secar; dados dorados a fuego fuerte; sacar.',
        [
          P(
            'Escurre el tofu, sécalo con un paño apretando y córtalo en dados.',
            i: ['400 g de tofu'],
            w: 'Seco se dora; mojado se rompe.',
          ),
          P(
            'Dóralo en el aceite sin moverlo mucho durante 6 minutos y sácalo.',
            i: ['2 cdas. de aceite'],
            f: 'Fuerte',
            m: 6,
            c: 'dorado por varias caras.',
            t: 'saltear',
          ),
        ],
      ),
      F(
        'Verdura',
        '8 min',
        'Brócoli y zanahoria salteados; tofu, soja y sésamo.',
        [
          P(
            'Saltea el brócoli en ramilletes pequeños y la zanahoria en juliana durante 5 minutos.',
            i: ['1 brócoli', '1 zanahoria', '1 cda. de aceite'],
            f: 'Fuerte',
            m: 5,
            t: 'saltear',
            h: _lavar,
          ),
          P(
            'Vuelve el tofu, añade la soja y el sésamo y mezcla durante 1 minuto.',
            i: ['3 cdas. de salsa de soja', '1 cda. de sésamo'],
            m: 1,
            h: _sobra,
          ),
        ],
      ),
    ],
  ),
  G(
    'Pimientos rellenos de carne',
    65,
    [
      '4 pimientos rojos',
      '400 g de carne picada de ternera',
      '1 cebolla',
      '100 g de arroz cocido',
      '200 g de tomate triturado',
      '4 cdas. de aceite de oliva',
      'Sal y pimienta al gusto',
    ],
    u: 'Fuente de horno honda, sartén, cuchillo pequeño.',
    o: 'Relleno ya cocinado: en el horno solo se asa el pimiento.',
    [
      F(
        'Relleno',
        '15 min',
        'Cebolla; carne dorada; arroz y la mitad del tomate.',
        [
          P(
            'Pocha la cebolla picada durante 6 minutos.',
            i: ['1 cebolla', '2 cdas. de aceite'],
            f: 'Medio',
            m: 6,
            t: 'pochar',
          ),
          P(
            'Añade la carne salpimentada y dórala durante 5 minutos.',
            i: ['400 g de carne'],
            f: 'Fuerte',
            m: 5,
            t: 'sellar',
            hc: 'Carne cruda: lávate las manos y la tabla después.',
          ),
          P(
            'Añade el arroz cocido y la mitad del tomate y rehoga durante 2 minutos.',
            i: ['100 g de arroz cocido', '100 g de tomate'],
            m: 2,
          ),
        ],
      ),
      F(
        'Hornear',
        '45 min',
        'Vaciar pimientos; rellenar; tomate y aceite; 190 °C 40 min.',
        [
          P(
            'Enciende el horno a 190 °C. Corta la tapa de los pimientos y quita las semillas.',
            i: ['4 pimientos'],
            f: 'Horno 190 °C',
            h: _lavar,
          ),
          P(
            'Rellénalos, ponles la tapa y el resto del tomate alrededor con un chorro de aceite.',
            i: ['100 g de tomate', '2 cdas. de aceite'],
          ),
          P(
            'Hornea los pimientos rellenos a 190 °C durante 40 minutos.',
            m: 40,
            t: 'asar',
            c: 'la piel está arrugada y el pimiento blando.',
            h: _sobra,
          ),
        ],
      ),
    ],
  ),
  G(
    'Alcachofas con jamón',
    40,
    [
      '12 alcachofas',
      '100 g de jamón serrano en taquitos',
      '2 dientes de ajo',
      '1 limón',
      '4 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Olla, bol con agua y limón, sartén.',
    o: 'Limpiar hasta el corazón tierno y no dejar que se oxiden.',
    [
      F(
        'Limpiar',
        '15 min',
        'Quitar hojas duras y puntas; mitades a agua con limón.',
        [
          P(
            'Quita las hojas duras exteriores hasta llegar a las claras, corta las puntas y pela el tallo.',
            i: ['12 alcachofas'],
            h: _lavar,
          ),
          P(
            'Pártelas por la mitad y échalas en agua con el zumo del limón.',
            i: ['1 limón'],
            w: 'Sin limón se ennegrecen en minutos.',
          ),
        ],
      ),
      F('Cocer', '18 min', 'Cocer en agua con sal 15 min; escurrir.', [
        P(
          'Cuécelas en agua con sal durante 15 minutos.',
          f: 'Medio',
          m: 15,
          c: 'un cuchillo entra sin esfuerzo en la base.',
        ),
      ]),
      F('Saltear', '5 min', 'Ajo y jamón; alcachofas 3 min.', [
        P(
          'Dora el ajo laminado y el jamón; añade las alcachofas escurridas y saltea durante 3 minutos.',
          i: ['2 ajos', '100 g de jamón', '4 cdas. de aceite'],
          f: 'Medio-alto',
          m: 3,
          t: 'saltear',
          h: _sobra,
        ),
      ]),
    ],
  ),
  G(
    'Calabacines rellenos',
    50,
    [
      '2 calabacines',
      '300 g de carne picada',
      '1 cebolla',
      '3 cdas. de tomate frito',
      '60 g de queso rallado',
      '3 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Bandeja de horno, sartén, cuchara.',
    o: 'Precocinar las barcas para que el calabacín quede tierno.',
    [
      F('Barcas', '15 min', 'Partir y vaciar; hornear las barcas 10 min.', [
        P(
          'Enciende el horno a 200 °C. Parte los calabacines a lo largo y vacíalos dejando 1 cm.',
          i: ['2 calabacines'],
          f: 'Horno 200 °C',
          h: _lavar,
        ),
        P(
          'Sala las barcas de calabacín y hornéalas a 200 °C durante 10 minutos.',
          m: 10,
          t: 'asar',
        ),
      ]),
      F('Relleno', '12 min', 'Cebolla y pulpa picada; carne; tomate.', [
        P(
          'Pocha la cebolla y la pulpa picada durante 6 minutos.',
          i: ['1 cebolla', '3 cdas. de aceite'],
          f: 'Medio',
          m: 6,
          t: 'pochar',
        ),
        P(
          'Añade la carne y dórala; luego el tomate, y rehoga todo junto durante 5 minutos.',
          i: ['300 g de carne', '3 cdas. de tomate frito'],
          f: 'Fuerte',
          m: 5,
          t: 'sellar',
          hc: 'Carne cruda: lávate las manos y la tabla después.',
        ),
      ]),
      F('Gratinar', '12 min', 'Rellenar; queso; gratinar.', [
        P(
          'Rellena las barcas, cubre con el queso y gratina a 200 °C durante 10 minutos.',
          i: ['60 g de queso'],
          m: 10,
          t: 'gratinar',
          h: _sobra,
        ),
      ]),
    ],
  ),
  G(
    'Ensalada de patata',
    30,
    [
      '4 patatas',
      '2 huevos',
      '1 lata de atún (120 g)',
      '1/2 cebolla',
      '12 aceitunas',
      '4 cdas. de aceite de oliva',
      '1 cda. de vinagre',
      'Sal al gusto',
    ],
    u: 'Olla, cazo, ensaladera.',
    o: 'Patata cocida con piel y aliñada aún templada: absorbe el aliño.',
    [
      F('Cocer', '25 min', 'Patatas con piel 20-25 min; huevos 10 min.', [
        P(
          'Cuece las patatas con piel en agua con sal durante 22 minutos.',
          i: ['4 patatas'],
          f: 'Medio',
          m: 22,
          c: 'se pinchan sin resistencia.',
          w: 'Con piel no se empapan de agua.',
        ),
        P(
          'Cuece los huevos 10 minutos en otro cazo y enfríalos.',
          i: ['2 huevos'],
          m: 10,
          h: 'Lávate las manos después de tocar los huevos crudos.',
        ),
      ]),
      F(
        'Montar',
        '5 min',
        'Pelar y trocear templadas; aliñar; añadir el resto.',
        [
          P(
            'Pela y trocea las patatas templadas y alíñalas.',
            i: ['4 cdas. de aceite', '1 cda. de vinagre'],
            t: 'emulsionar',
          ),
          P(
            'Añade la cebolla picada, el atún, las aceitunas y el huevo.',
            i: ['1/2 cebolla', '1 lata de atún', '12 aceitunas'],
            hc: 'Lleva huevo y atún: a la nevera en cuanto esté fría y cómela ese día.',
          ),
        ],
      ),
    ],
  ),
  G(
    'Boniato asado con verduras',
    45,
    [
      '2 boniatos',
      '1 pimiento rojo',
      '1 cebolla morada',
      '1 calabacín',
      '1 ramita de romero',
      '4 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Bandeja de horno grande, papel de horno.',
    o: 'Trozos del mismo tamaño y bandeja sin amontonar.',
    [
      F('Preparar', '10 min', 'Trozos iguales con aceite, sal y romero.', [
        P(
          'Enciende el horno a 210 °C. Corta el boniato con piel y la verdura en trozos iguales.',
          i: ['2 boniatos', '1 pimiento', '1 cebolla', '1 calabacín'],
          f: 'Horno 210 °C',
          h: _lavar,
        ),
        P(
          'Mézclalos con el aceite, la sal y el romero y repártelos en una capa.',
          i: ['4 cdas. de aceite', 'romero'],
          e: 'Amontonados se cuecen al vapor y no se doran.',
        ),
      ]),
      F('Asar', '35 min', '210 °C 30-35 min, removiendo a mitad.', [
        P(
          'Asa el boniato con la verdura a 210 °C durante 32 minutos, removiendo a mitad de tiempo.',
          m: 32,
          t: 'asar',
          c: 'el boniato está tierno y con bordes tostados.',
          h: _sobra,
        ),
      ]),
    ],
  ),
  G(
    'Repollo rehogado con patatas',
    35,
    [
      '1/2 repollo',
      '3 patatas',
      '3 dientes de ajo',
      '1 cdta. de pimentón dulce',
      '4 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Olla, sartén grande, colador.',
    o: 'Repollo cocido justo y rehogado con ajo y pimentón.',
    [
      F('Cocer', '20 min', 'Repollo en tiras y patata cascada 18 min.', [
        P(
          'Corta el repollo en tiras y lávalo.',
          i: ['1/2 repollo'],
          t: 'juliana',
          h: _lavar,
        ),
        P(
          'Cuece el repollo con las patatas cascadas en agua con sal durante 18 minutos y escúrrelo bien.',
          i: ['3 patatas'],
          f: 'Medio',
          m: 18,
          t: 'cascar',
        ),
      ]),
      F(
        'Rehogar',
        '6 min',
        'Ajo laminado; pimentón fuera del fuego; rehogar 3 min.',
        [
          P(
            'Dora el ajo laminado durante 2 minutos; aparta del fuego y añade el pimentón.',
            i: ['3 ajos', '4 cdas. de aceite', '1 cdta. de pimentón'],
            m: 2,
          ),
          P(
            'Añade el repollo y la patata y rehoga durante 3 minutos.',
            m: 3,
            t: 'rehogar',
            h: _sobra,
          ),
        ],
      ),
    ],
  ),
  G(
    'Champiñones al ajillo',
    15,
    [
      '500 g de champiñones',
      '4 dientes de ajo',
      '1 manojo de perejil fresco',
      '1 guindilla (opcional)',
      '4 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Sartén grande, paño.',
    o: 'Champiñón limpio con paño y fuego fuerte para que se dore.',
    [
      F('Preparar', '5 min', 'Limpiar con paño; laminar; ajo laminado.', [
        P(
          'Limpia los champiñones con un paño húmedo y córtalos en láminas.',
          i: ['500 g de champiñones'],
          w: 'Bajo el grifo absorben agua y no se doran.',
        ),
      ]),
      F(
        'Saltear',
        '8 min',
        'Fuego fuerte; ajo y guindilla al final; perejil.',
        [
          P(
            'Saltea los champiñones en el aceite con sal durante 6 minutos.',
            i: ['4 cdas. de aceite'],
            f: 'Fuerte',
            m: 6,
            t: 'saltear',
            c: 'han soltado el agua y están dorados.',
          ),
          P(
            'Añade el ajo laminado y la guindilla 1 minuto, y el perejil al final.',
            i: ['4 ajos', 'perejil', 'guindilla'],
            m: 1,
            e: 'El ajo desde el principio se quema.',
            h: _sobra,
          ),
        ],
      ),
    ],
  ),
  G(
    'Escalivada',
    70,
    [
      '2 berenjenas',
      '2 pimientos rojos',
      '2 cebollas',
      '5 cdas. de aceite de oliva virgen extra',
      'Sal al gusto',
    ],
    u: 'Bandeja de horno, papel de aluminio o bol con tapa.',
    o: 'Asar enteras y sudar tapadas: la piel sale sola.',
    [
      F(
        'Asar',
        '60 min',
        'Verdura entera con aceite; 200 °C 50-60 min dando vueltas.',
        [
          P(
            'Enciende el horno a 200 °C. Unta la verdura entera con aceite.',
            i: [
              '2 berenjenas',
              '2 pimientos',
              '2 cebollas',
              '2 cdas. de aceite',
            ],
            f: 'Horno 200 °C',
            h: _lavar,
          ),
          P(
            'Asa la verdura entera a 200 °C durante 55 minutos, dándole la vuelta a mitad de tiempo.',
            m: 55,
            t: 'asar',
            c: 'la piel está tostada y la carne cede al apretar.',
          ),
        ],
      ),
      F('Pelar', '15 min', 'Tapar 10 min; pelar; tiras; aceite y sal.', [
        P(
          'Tapa la verdura caliente y déjala sudar durante 10 minutos para pelarla mejor.',
          m: 10,
          w: 'El vapor despega la piel.',
        ),
        P(
          'Pela, quita semillas y corta en tiras. Aliña con aceite y sal.',
          i: ['3 cdas. de aceite'],
          h: _sobra,
        ),
      ]),
    ],
  ),
  G(
    'Brócoli gratinado',
    30,
    [
      '1 brócoli',
      '200 ml de nata para cocinar',
      '80 g de queso rallado',
      'Sal y nuez moscada al gusto',
    ],
    u: 'Olla, fuente de horno.',
    o: 'Brócoli al punto y bien escurrido antes de gratinar.',
    [
      F('Cocer', '8 min', 'Ramilletes en agua con sal 5 min; escurrir.', [
        P(
          'Cuece los ramilletes en agua hirviendo con sal durante 5 minutos.',
          i: ['1 brócoli'],
          f: 'Fuerte',
          m: 5,
          t: 'escaldar',
          c: 'verde intenso y firme.',
          h: _lavar,
        ),
      ]),
      F(
        'Gratinar',
        '12 min',
        'Nata con sal y nuez moscada; queso; grill 10 min.',
        [
          P(
            'Enciende el grill a 220 °C. Pon el brócoli en la fuente, cubre con la nata sazonada y el queso.',
            i: ['200 ml de nata', '80 g de queso'],
            f: 'Horno 220 °C, grill',
          ),
          P(
            'Gratina el brócoli con el grill a 220 °C durante 10 minutos.',
            m: 10,
            t: 'gratinar',
            h: _sobra,
          ),
        ],
      ),
    ],
  ),
  G(
    'Crema de calabaza',
    35,
    [
      '800 g de calabaza',
      '1 puerro',
      '1 patata',
      '1 l de caldo de verduras',
      '3 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Olla, batidora.',
    o: 'Puerro pochado para dar dulzor y la patata para la textura.',
    [
      F('Pochar', '8 min', 'Puerro en rodajas pochado.', [
        P(
          'Lava bien el puerro, córtalo en rodajas y póchalo durante 6 minutos.',
          i: ['1 puerro', '3 cdas. de aceite'],
          f: 'Medio',
          m: 6,
          t: 'pochar',
          h: 'El puerro guarda tierra entre capas: ábrelo y lávalo bajo el grifo.',
        ),
      ]),
      F('Cocer', '22 min', 'Calabaza y patata con el caldo 20 min; triturar.', [
        P(
          'Añade la calabaza y la patata en trozos y el caldo, sala y cuece durante 20 minutos.',
          i: ['800 g de calabaza', '1 patata', '1 l de caldo'],
          f: 'Medio',
          m: 20,
          c: 'todo se aplasta con la cuchara.',
        ),
        P(
          'Tritura hasta que quede fina.',
          t: 'triturar',
          hc: _triturarCaliente,
          h: _sobra,
        ),
      ]),
    ],
  ),
  G(
    'Crema de calabacín',
    30,
    [
      '3 calabacines',
      '1 cebolla',
      '1 patata',
      '2 quesitos',
      '700 ml de agua',
      '3 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Olla, batidora.',
    o: 'Poca agua: el calabacín suelta mucha.',
    [
      F('Pochar', '8 min', 'Cebolla pochada; calabacín 3 min.', [
        P(
          'Pocha la cebolla picada durante 6 minutos.',
          i: ['1 cebolla', '3 cdas. de aceite'],
          f: 'Medio',
          m: 6,
          t: 'pochar',
        ),
        P(
          'Añade el calabacín con piel en trozos y rehoga durante 3 minutos.',
          i: ['3 calabacines'],
          m: 3,
          t: 'rehogar',
          h: _lavar,
        ),
      ]),
      F(
        'Cocer',
        '20 min',
        'Patata y agua justa 15 min; triturar con los quesitos.',
        [
          P(
            'Añade la patata y el agua justa para cubrir, sala y cuece durante 15 minutos.',
            i: ['1 patata', '700 ml de agua'],
            m: 15,
            e: 'Con mucha agua queda aguada.',
          ),
          P(
            'Tritura con los quesitos.',
            i: ['2 quesitos'],
            t: 'triturar',
            hc: _triturarCaliente,
            h: _sobra,
          ),
        ],
      ),
    ],
  ),
  G(
    'Salmorejo',
    20,
    [
      '1 kg de tomates pera maduros',
      '200 g de pan del día anterior',
      '1 diente de ajo pequeño',
      '120 ml de aceite de oliva virgen extra',
      '2 huevos',
      '50 g de jamón serrano en taquitos',
      'Sal al gusto',
    ],
    u: 'Batidora de vaso, colador fino, cazo.',
    o: 'Emulsionar el aceite poco a poco: queda espeso como una crema.',
    [
      F('Huevos', '12 min', 'Huevos cocidos 10 min.', [
        P(
          'Cuece los huevos 10 minutos y enfríalos.',
          i: ['2 huevos'],
          m: 10,
          h: 'Lávate las manos después de tocar los huevos crudos.',
        ),
      ]),
      F('Triturar', '8 min', 'Tomate, pan, ajo y sal; aceite en hilo; colar.', [
        P(
          'Tritura los tomates lavados con el ajo y la sal; añade el pan en trozos y deja que se empape durante 5 minutos.',
          i: ['1 kg de tomates', '200 g de pan', '1 ajo'],
          m: 5,
          t: 'triturar',
          h: _lavar,
        ),
        P(
          'Con la batidora en marcha, añade el aceite en hilo.',
          i: ['120 ml de aceite'],
          t: 'emulsionar',
          c: 'se vuelve naranja claro y espeso.',
        ),
        P(
          'Sírvelo muy frío con el huevo picado y el jamón.',
          i: ['50 g de jamón'],
          h: _huevoAlDia,
        ),
      ]),
    ],
  ),
  G(
    'Sopa castellana',
    35,
    [
      '1,5 l de caldo de carne o de pollo',
      '150 g de pan duro en rebanadas finas',
      '4 dientes de ajo',
      '100 g de jamón serrano en taquitos',
      '1 cda. de pimentón dulce',
      '4 huevos',
      '4 cdas. de aceite de oliva',
    ],
    u: 'Cazuela de barro o normal, cazo con el caldo.',
    o: 'Pan tostado en el aceite de ajo y huevos escalfados en la propia sopa.',
    [
      F(
        'Base',
        '10 min',
        'Ajo laminado y jamón; pan; pimentón fuera del fuego.',
        [
          P(
            'Dora el ajo laminado y el jamón en el aceite durante 3 minutos.',
            i: ['4 ajos', '100 g de jamón', '4 cdas. de aceite'],
            f: 'Medio',
            m: 3,
          ),
          P(
            'Añade el pan y dóralo un poco durante 2 minutos; aparta del fuego y añade el pimentón.',
            i: ['150 g de pan', '1 cda. de pimentón'],
            m: 2,
            e: 'El pimentón en el fuego se quema.',
          ),
        ],
      ),
      F('Sopa', '20 min', 'Caldo caliente 15 min; huevos escalfados 3-4 min.', [
        P(
          'Añade el caldo caliente y cuece suave durante 15 minutos.',
          i: ['1,5 l de caldo'],
          f: 'Bajo',
          m: 15,
          t: 'cocer a fuego suave',
        ),
        P(
          'Casca los huevos en la sopa y deja que cuajen sin remover durante 4 minutos.',
          i: ['4 huevos'],
          m: 4,
          t: 'escalfar',
          c: 'la clara está blanca.',
          h: _huevoAlDia,
        ),
      ]),
    ],
  ),
  G(
    'Crema de verduras',
    35,
    [
      '2 puerros',
      '2 zanahorias',
      '1 calabacín',
      '1 rama de apio',
      '2 patatas',
      '1 l de agua',
      '3 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Olla, batidora.',
    o: 'Pochar antes la verdura: la crema sabe a verdura y no a agua.',
    [
      F('Pochar', '10 min', 'Puerro, zanahoria y apio pochados.', [
        P(
          'Pocha el puerro, la zanahoria y el apio en trozos durante 8 minutos.',
          i: [
            '2 puerros',
            '2 zanahorias',
            '1 rama de apio',
            '3 cdas. de aceite',
          ],
          f: 'Medio',
          m: 8,
          t: 'pochar',
          h: _lavar,
        ),
      ]),
      F('Cocer', '22 min', 'Calabacín, patata y agua 20 min; triturar.', [
        P(
          'Añade el calabacín, las patatas y el agua, sala y cuece durante 20 minutos.',
          i: ['1 calabacín', '2 patatas', '1 l de agua'],
          f: 'Medio',
          m: 20,
        ),
        P(
          'Tritura hasta que quede fina.',
          t: 'triturar',
          hc: _triturarCaliente,
          h: _sobra,
        ),
      ]),
    ],
  ),
  G(
    'Crema de puerros',
    35,
    [
      '4 puerros',
      '2 patatas',
      '100 ml de nata para cocinar',
      '1 l de caldo de verduras',
      '3 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Olla, batidora.',
    o: 'Puerro bien lavado y pochado sin color.',
    [
      F('Pochar', '10 min', 'Puerro en rodajas pochado sin dorar.', [
        P(
          'Abre los puerros, lávalos bien y pocha en rodajas durante 8 minutos.',
          i: ['4 puerros', '3 cdas. de aceite'],
          f: 'Medio-bajo',
          m: 8,
          t: 'pochar',
          h: 'El puerro guarda tierra entre capas: lávalo bien.',
        ),
      ]),
      F('Cocer', '22 min', 'Patata y caldo 18 min; triturar con la nata.', [
        P(
          'Añade las patatas y el caldo, sala y cuece durante 18 minutos.',
          i: ['2 patatas', '1 l de caldo'],
          m: 18,
        ),
        P(
          'Tritura con la nata.',
          i: ['100 ml de nata'],
          t: 'triturar',
          hc: _triturarCaliente,
          h: _sobra,
        ),
      ]),
    ],
  ),
  G(
    'Sopa de pescado',
    50,
    [
      '300 g de merluza',
      '200 g de gambas',
      '1 cebolla',
      '1 tomate maduro',
      '1,5 l de caldo de pescado',
      '4 rebanadas de pan',
      '4 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Olla, cazo.',
    o: 'Caldo con las cáscaras y el pescado solo al final.',
    [
      F(
        'Caldo',
        '15 min',
        'Tostar cáscaras de gamba y cocerlas en el caldo; colar.',
        [
          P(
            'Pela las gambas y guarda la carne en la nevera.',
            i: ['200 g de gambas'],
            hc: 'Pescado y marisco crudos: en la nevera hasta usarlos y lávate las manos después.',
          ),
          P(
            'Tuesta cabezas y cáscaras con 1 cda. de aceite, añade el caldo y cuece; cuela.',
            i: ['1,5 l de caldo'],
            m: 10,
          ),
        ],
      ),
      F(
        'Sopa',
        '25 min',
        'Sofrito; caldo 10 min; pan; merluza y gambas al final.',
        [
          P(
            'Pocha la cebolla y añade el tomate rallado durante 10 minutos.',
            i: ['1 cebolla', '1 tomate', '3 cdas. de aceite'],
            f: 'Medio',
            m: 10,
            t: 'sofreír',
          ),
          P(
            'Añade el caldo colado y el pan en trozos; cuece durante 10 minutos.',
            i: ['4 rebanadas de pan'],
            m: 10,
            t: 'cocer a fuego suave',
          ),
          P(
            'Añade la merluza en trozos y las gambas y cuece durante 3 minutos.',
            i: ['300 g de merluza'],
            m: 3,
            c: 'el pescado está blanco.',
            h: 'Se sirve recién hecha: el pescado no se guarda para otro día.',
          ),
        ],
      ),
    ],
  ),
  G(
    'Caldo de pollo con fideos',
    100,
    [
      '1 carcasa de pollo',
      '1 muslo de pollo',
      '1 puerro',
      '1 zanahoria',
      '1 rama de apio',
      '100 g de fideos finos',
      '2,5 l de agua fría',
      'Sal al gusto',
    ],
    u: 'Olla grande, espumadera, colador fino.',
    o: 'Empezar en agua fría, espumar y hervor muy suave: caldo limpio y sabroso.',
    [
      F(
        'Caldo',
        '90 min',
        'Pollo y verdura en agua fría; espumar; 1 h 20 min suave.',
        [
          P(
            'Pon la carcasa, el muslo, el puerro, la zanahoria y el apio en la olla con el agua fría.',
            i: [
              '1 carcasa',
              '1 muslo',
              '1 puerro',
              '1 zanahoria',
              '1 rama de apio',
              '2,5 l de agua',
            ],
            f: 'Fuerte',
            hc: 'Pollo crudo: lávate las manos y la tabla antes de tocar otra cosa.',
          ),
          P(
            'Cuando hierva, quita la espuma, baja el fuego al mínimo y cuece el caldo durante 1 hora y 20 minutos.',
            f: 'Mínimo',
            m: 80,
            t: 'cocer a fuego suave',
            w: 'A borbotones el caldo se enturbia.',
          ),
          P('Cuela, sala y desmiga la carne del muslo.'),
        ],
      ),
      F('Fideos', '5 min', 'Fideos 3-4 min; carne desmigada.', [
        P(
          'Cuece los fideos en el caldo durante 4 minutos y añade la carne desmigada.',
          i: ['100 g de fideos'],
          m: 4,
          h: 'El caldo que sobre, a la nevera en menos de 2 horas; congelado aguanta 3 meses.',
        ),
      ]),
    ],
  ),
  G(
    'Ajoblanco',
    15,
    [
      '150 g de almendras crudas peladas',
      '100 g de pan del día anterior',
      '1 diente de ajo',
      '750 ml de agua muy fría',
      '100 ml de aceite de oliva virgen extra',
      '2 cdas. de vinagre de Jerez',
      'Sal al gusto',
      'Uvas para servir',
    ],
    u: 'Batidora de vaso, colador fino.',
    o: 'Almendra bien triturada y aceite emulsionado: blanco y sedoso.',
    [
      F(
        'Triturar',
        '10 min',
        'Pan remojado; almendra, ajo y sal; aceite en hilo; agua; vinagre.',
        [
          P(
            'Remoja el pan en un vaso de agua durante 5 minutos y escúrrelo.',
            i: ['100 g de pan'],
          ),
          P(
            'Tritura las almendras con el ajo, el pan y la sal durante 2 minutos.',
            i: ['150 g de almendras', '1 ajo'],
            t: 'triturar',
            m: 2,
          ),
          P(
            'Con la batidora en marcha añade el aceite en hilo, luego el agua y el vinagre.',
            i: ['100 ml de aceite', '750 ml de agua', '2 cdas. de vinagre'],
            t: 'emulsionar',
            c: 'blanco, liso y sin grumos.',
          ),
        ],
      ),
      F('Servir', '5 min', 'Muy frío, con uvas.', [
        P(
          'Enfríalo tapado en la nevera al menos 1 hora y sírvelo muy frío con uvas peladas.',
          i: ['uvas'],
          h: 'Guárdalo en la nevera y tómalo en 2 días.',
        ),
      ]),
    ],
  ),
  G(
    'Crema de zanahoria y jengibre',
    30,
    [
      '600 g de zanahorias',
      '1 cebolla',
      '1 trozo de jengibre fresco (2 cm)',
      '1 l de caldo de verduras',
      '3 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Olla, batidora, rallador.',
    o: 'Jengibre rallado al pochar: perfuma sin picar demasiado.',
    [
      F('Pochar', '8 min', 'Cebolla y jengibre rallado.', [
        P(
          'Pocha la cebolla picada con el jengibre pelado y rallado durante 6 minutos.',
          i: ['1 cebolla', 'jengibre', '3 cdas. de aceite'],
          f: 'Medio',
          m: 6,
          t: 'pochar',
        ),
      ]),
      F('Cocer', '20 min', 'Zanahoria y caldo 18 min; triturar.', [
        P(
          'Añade la zanahoria en rodajas y el caldo, sala y cuece durante 18 minutos.',
          i: ['600 g de zanahorias', '1 l de caldo'],
          m: 18,
          c: 'la zanahoria se aplasta fácil.',
          h: _lavar,
        ),
        P(
          'Tritura la crema hasta que quede fina.',
          t: 'triturar',
          hc: _triturarCaliente,
          h: _sobra,
        ),
      ]),
    ],
  ),
  G(
    'Vichyssoise',
    40,
    [
      '4 puerros (solo lo blanco)',
      '2 patatas',
      '40 g de mantequilla',
      '200 ml de nata para cocinar',
      '1 l de caldo de verduras',
      'Sal al gusto',
    ],
    u: 'Olla, batidora, colador fino.',
    o: 'Puerro pochado en mantequilla sin color; se toma fría.',
    [
      F('Pochar', '10 min', 'Lo blanco del puerro en mantequilla sin dorar.', [
        P(
          'Lava bien lo blanco del puerro y pocha en rodajas en la mantequilla durante 10 minutos.',
          i: ['4 puerros', '40 g de mantequilla'],
          f: 'Bajo',
          m: 10,
          t: 'pochar',
          e: 'Si toma color, la crema deja de ser blanca.',
          h: 'El puerro guarda tierra entre capas: lávalo bien.',
        ),
      ]),
      F(
        'Cocer',
        '25 min',
        'Patata y caldo 20 min; triturar con nata; enfriar.',
        [
          P(
            'Añade las patatas y el caldo, sala y cuece durante 20 minutos.',
            i: ['2 patatas', '1 l de caldo'],
            m: 20,
          ),
          P(
            'Tritura con la nata y cuela.',
            i: ['200 ml de nata'],
            t: 'triturar',
            hc: _triturarCaliente,
          ),
          P(
            'Enfríala tapada en la nevera durante 2 horas y sírvela fría.',
            h: 'Enfríala deprisa: a la nevera en cuanto deje de humear.',
          ),
        ],
      ),
    ],
  ),
];
