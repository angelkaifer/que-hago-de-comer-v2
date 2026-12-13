// Guiones de serie: masas, bocadillos y platos del mundo.

import 'guiones.dart';

const _huevoAlDia = 'Se come recién hecho: los platos con huevo no se guardan.';
const _horno = 'Saca la bandeja con guantes de horno.';

/// Guiones de masas, bocadillos y platos del mundo.
const guionesOtros = <G>[
  G(
    'Pizza casera de verduras',
    40,
    [
      '1 base de pizza',
      '200 g de tomate triturado',
      '1 pimiento rojo',
      '150 g de champiñones',
      '200 g de mozzarella',
      '1 cdta. de orégano',
      '2 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Bandeja de horno, papel de horno, cazo pequeño.',
    o: 'Horno al máximo y tomate reducido: base crujiente y no empapada.',
    [
      F(
        'Preparar',
        '15 min',
        'Horno al máximo; tomate reducido; verdura en láminas.',
        [
          P('Enciende el horno a 250 °C (o al máximo).', f: 'Horno 250 °C'),
          P(
            'Reduce el tomate con sal y orégano durante 6 minutos.',
            i: ['200 g de tomate', 'orégano'],
            f: 'Medio',
            m: 6,
            t: 'reducir',
            c: 'espeso, sin agua.',
          ),
          P(
            'Corta el pimiento en tiras y lamina los champiñones.',
            i: ['1 pimiento', '150 g de champiñones'],
            t: 'juliana',
            h: 'Lava la verdura bajo el grifo.',
          ),
        ],
      ),
      F('Hornear', '15 min', 'Tomate, verdura y mozzarella; 10-12 min abajo.', [
        P(
          'Extiende la base, el tomate, la verdura y la mozzarella troceada; riega con aceite.',
          i: ['1 base de pizza', '200 g de mozzarella', '2 cdas. de aceite'],
        ),
        P(
          'Hornea la pizza en la parte baja del horno a 250 °C durante 11 minutos.',
          m: 11,
          c: 'el borde está dorado y el queso burbujea.',
          hc: _horno,
          h: 'Si sobra, a la nevera en menos de 2 horas.',
        ),
      ]),
    ],
  ),
  G(
    'Empanada de atún',
    65,
    [
      '2 láminas de masa de empanada',
      '2 latas de atún (240 g)',
      '2 cebollas',
      '1 pimiento rojo',
      '200 g de tomate frito',
      '1 huevo para pintar',
      '3 cdas. de aceite de oliva',
    ],
    u: 'Bandeja de horno, papel de horno, sartén, pincel.',
    o: 'Relleno frío y escurrido: la masa no se empapa y se hornea bien por abajo.',
    [
      F(
        'Relleno',
        '25 min',
        'Cebolla y pimiento muy pochados; tomate; atún; enfriar.',
        [
          P(
            'Pocha la cebolla y el pimiento en juliana durante 18 minutos.',
            i: ['2 cebollas', '1 pimiento', '3 cdas. de aceite'],
            f: 'Medio-bajo',
            m: 18,
            t: 'pochar',
          ),
          P(
            'Añade el tomate y el atún escurrido y deja enfriar el relleno en un colador durante 15 minutos.',
            i: ['200 g de tomate frito', '2 latas de atún'],
            e: 'Relleno caliente o con aceite empapa la masa.',
          ),
        ],
      ),
      F(
        'Hornear',
        '35 min',
        'Montar, cerrar y pintar con huevo; 190 °C 30 min.',
        [
          P(
            'Enciende el horno a 190 °C. Extiende una lámina, pon el relleno dejando borde y cubre con la otra. Cierra haciendo un cordón.',
            i: ['2 láminas de masa'],
            f: 'Horno 190 °C',
          ),
          P(
            'Haz un agujero en el centro y pinta con huevo batido.',
            i: ['1 huevo'],
            h: 'Lávate las manos después de cascar el huevo.',
          ),
          P(
            'Hornea la empanada a 190 °C durante 30 minutos.',
            m: 30,
            c: 'dorada por arriba y por abajo.',
            hc: _horno,
          ),
          P(
            'Deja templar la empanada 10 minutos antes de cortarla.',
            m: 10,
            t: 'reposar',
            h: 'Lleva atún y huevo: tenla en la nevera si no se come enseguida y cómela ese día.',
          ),
        ],
      ),
    ],
  ),
  G(
    'Quiche de verduras',
    55,
    [
      '1 lámina de masa quebrada',
      '3 huevos',
      '200 ml de nata para cocinar',
      '1 calabacín',
      '1 puerro',
      '80 g de queso rallado',
      '2 cdas. de aceite de oliva',
      'Sal y pimienta al gusto',
    ],
    u: 'Molde de tarta de 24 cm, papel de horno, legumbres secas para el peso, sartén.',
    o: 'Hornear la masa en blanco antes del relleno: no queda cruda por abajo.',
    [
      F(
        'Masa',
        '15 min',
        'Forrar molde; pinchar; hornear en blanco 12 min con peso.',
        [
          P(
            'Enciende el horno a 190 °C. Forra el molde con la masa y pincha el fondo.',
            i: ['1 lámina de masa quebrada'],
            f: 'Horno 190 °C',
          ),
          P(
            'Cubre la masa con papel y legumbres secas y hornéala en blanco a 190 °C durante 12 minutos.',
            m: 12,
            w: 'El peso evita que la masa suba.',
          ),
        ],
      ),
      F(
        'Relleno',
        '12 min',
        'Puerro y calabacín pochados; huevo, nata, queso y sal.',
        [
          P(
            'Pocha el puerro y el calabacín en dados durante 8 minutos.',
            i: ['1 puerro', '1 calabacín', '2 cdas. de aceite'],
            f: 'Medio',
            m: 8,
            t: 'pochar',
            h: 'Lava bien el puerro: guarda tierra entre capas.',
          ),
          P(
            'Bate los huevos con la nata, el queso, sal y pimienta y mezcla con la verdura.',
            i: ['3 huevos', '200 ml de nata', '80 g de queso'],
            h: 'Lávate las manos después de cascar los huevos.',
          ),
        ],
      ),
      F('Hornear', '30 min', 'Rellenar; 180 °C 25-30 min; templar.', [
        P(
          'Quita el papel y las legumbres, vierte el relleno y hornea a 180 °C durante 27 minutos.',
          m: 27,
          c: 'el centro tiembla apenas al mover el molde.',
          t: 'cuajar',
          hc: _horno,
        ),
        P(
          'Deja templar la quiche 10 minutos antes de cortarla.',
          m: 10,
          t: 'reposar',
          h: _huevoAlDia,
        ),
      ]),
    ],
  ),
  G(
    'Sándwiches calientes de jamón y queso',
    10,
    [
      '8 rebanadas de pan de molde',
      '4 lonchas de jamón cocido',
      '4 lonchas de queso',
      '20 g de mantequilla',
    ],
    u: 'Sartén grande o sandwichera, espátula.',
    o: 'Mantequilla por fuera y fuego medio: dorado fuera y queso fundido dentro.',
    [
      F('Montar', '3 min', 'Pan, queso, jamón, queso; mantequilla por fuera.', [
        P(
          'Monta cada sándwich con jamón y queso y unta la mantequilla por las caras de fuera.',
          i: [
            '8 rebanadas de pan',
            '4 lonchas de jamón',
            '4 lonchas de queso',
            '20 g de mantequilla',
          ],
        ),
      ]),
      F('Tostar', '6 min', 'Fuego medio, 2-3 min por lado apretando.', [
        P(
          'Dóralos a fuego medio apretando con la espátula durante 3 minutos.',
          f: 'Medio',
          m: 3,
          c: 'dorado por abajo.',
          e: 'Fuego fuerte: se quema fuera y el queso sigue frío.',
        ),
        P(
          'Dales la vuelta a los sándwiches y termina de dorarlos durante 2 minutos.',
          m: 2,
          t: 'dar la vuelta',
          c: 'el queso asoma fundido por los bordes.',
        ),
      ]),
    ],
  ),
  G(
    'Tosta de aguacate y huevo',
    12,
    [
      '4 rebanadas de pan',
      '2 aguacates maduros',
      '4 huevos',
      '1/2 limón',
      '2 cdas. de aceite de oliva',
      'Sal y pimienta al gusto',
    ],
    u: 'Tostadora o sartén, cazo, espumadera, taza pequeña.',
    o: 'Aguacate con limón para que no se oscurezca y huevo escalfado con yema líquida.',
    [
      F(
        'Base',
        '5 min',
        'Tostar pan; aguacate machacado con limón, sal y aceite.',
        [
          P(
            'Tuesta el pan durante 3 minutos.',
            i: ['4 rebanadas de pan'],
            m: 3,
          ),
          P(
            'Machaca el aguacate con el zumo de limón, sal, pimienta y el aceite, y úntalo.',
            i: ['2 aguacates', '1/2 limón', '2 cdas. de aceite'],
          ),
        ],
      ),
      F('Huevo', '5 min', 'Escalfar en agua que apenas tiembla 3 min.', [
        P(
          'Calienta agua hasta que apenas tiemble, remuévela en remolino y escalfa los huevos, muy frescos, desde una taza durante 3 minutos.',
          i: ['4 huevos'],
          f: 'Medio-bajo',
          m: 3,
          t: 'escalfar',
          h: 'Lávate las manos después de cascar los huevos.',
        ),
        P(
          'Pon los huevos escalfados sobre las tostas y sirve.',
          h: _huevoAlDia,
        ),
      ]),
    ],
  ),
  G(
    'Wok de verduras y tofu',
    20,
    [
      '400 g de tofu firme',
      '1 pimiento rojo',
      '1 zanahoria',
      '1 calabacín',
      '200 g de brócoli',
      '3 cdas. de salsa de soja',
      '1 cda. de semillas de sésamo',
      '3 cdas. de aceite de girasol',
    ],
    u: 'Wok o sartén grande, paño limpio.',
    o: 'Todo cortado antes de encender y fuego muy fuerte en tandas.',
    [
      F('Preparar', '8 min', 'Secar el tofu; cortar todo en tiras finas.', [
        P(
          'Seca el tofu con un paño y córtalo en dados; corta la verdura en tiras finas.',
          i: [
            '400 g de tofu',
            '1 pimiento',
            '1 zanahoria',
            '1 calabacín',
            '200 g de brócoli',
          ],
          t: 'juliana',
          h: 'Lava la verdura bajo el grifo.',
        ),
      ]),
      F('Saltear', '10 min', 'Tofu dorado; verdura en tandas; soja y sésamo.', [
        P(
          'Dora el tofu durante 5 minutos y sácalo.',
          i: ['2 cdas. de aceite'],
          f: 'Fuerte',
          m: 5,
          t: 'saltear',
        ),
        P(
          'Saltea la verdura, primero zanahoria y brócoli, luego el resto durante 4 minutos.',
          i: ['1 cda. de aceite'],
          m: 4,
          t: 'saltear',
          c: 'brillante y crujiente.',
        ),
        P(
          'Vuelve el tofu a la sartén, añade la soja y el sésamo, mezcla durante 1 minuto y sirve.',
          i: ['3 cdas. de salsa de soja', '1 cda. de sésamo'],
          m: 1,
          h: 'Si sobra, a la nevera en menos de 2 horas.',
        ),
      ]),
    ],
  ),
  G(
    'Cuscús con verduras',
    25,
    [
      '300 g de cuscús',
      '1 calabacín',
      '1 zanahoria',
      '1 pimiento rojo',
      '200 g de garbanzos cocidos',
      '1 cdta. de comino',
      '300 ml de agua hirviendo',
      '4 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Bol con tapa o plato, sartén, tenedor.',
    o: 'Mismo volumen de agua hirviendo que de cuscús y soltarlo con tenedor.',
    [
      F(
        'Cuscús',
        '8 min',
        'Cuscús con sal y aceite; agua hirviendo; tapar 5 min; soltar.',
        [
          P(
            'Pon el cuscús en un bol con sal y 1 cda. de aceite, vierte el agua hirviendo y tapa.',
            i: ['300 g de cuscús', '300 ml de agua'],
            m: 5,
            w: 'Se hidrata con el vapor, sin cocerlo.',
          ),
          P(
            'Suelta el cuscús hidratado con un tenedor.',
            e: 'Con cuchara se apelmaza.',
          ),
        ],
      ),
      F(
        'Verdura',
        '12 min',
        'Verdura en dados salteada con comino; garbanzos; mezclar.',
        [
          P(
            'Saltea la verdura en dados con el resto del aceite y el comino durante 7 minutos.',
            i: [
              '1 calabacín',
              '1 zanahoria',
              '1 pimiento',
              '3 cdas. de aceite',
              '1 cdta. de comino',
            ],
            f: 'Fuerte',
            m: 7,
            t: 'saltear',
            h: 'Lava la verdura bajo el grifo.',
          ),
          P(
            'Añade los garbanzos enjuagados, mezcla con el cuscús, calienta durante 2 minutos y sirve.',
            i: ['200 g de garbanzos'],
            m: 2,
            h: 'Si sobra, a la nevera en menos de 2 horas.',
          ),
        ],
      ),
    ],
  ),
  G(
    'Empanadillas de atún',
    40,
    [
      '16 obleas de empanadilla',
      '2 latas de atún (240 g)',
      '2 huevos',
      '4 cdas. de tomate frito',
      '500 ml de aceite para freír',
    ],
    u: 'Cazo, sartén honda o cazo de freír, tenedor, espumadera, papel de cocina.',
    o: 'Poco relleno, bien sellado con tenedor y aceite caliente.',
    [
      F('Relleno', '12 min', 'Huevo cocido picado; atún; tomate.', [
        P(
          'Cuece los huevos 10 minutos, enfríalos y pícalos.',
          i: ['2 huevos'],
          m: 10,
          h: 'Lávate las manos después de tocar los huevos crudos.',
        ),
        P(
          'Mezcla el huevo con el atún escurrido y el tomate.',
          i: ['2 latas de atún', '4 cdas. de tomate frito'],
        ),
      ]),
      F(
        'Formar',
        '10 min',
        'Una cucharada por oblea; cerrar y sellar con tenedor.',
        [
          P(
            'Pon una cucharadita de relleno en cada oblea, dobla y sella el borde con un tenedor.',
            i: ['16 obleas'],
            e: 'Con mucho relleno se abren al freír.',
          ),
        ],
      ),
      F('Freír', '15 min', 'Aceite a 175 °C; 1-2 min por lado; escurrir.', [
        P(
          'Fríe las empanadillas en tandas durante 2 minutos por cada lado.',
          i: ['500 ml de aceite'],
          f: 'Medio-alto',
          m: 2,
          c: 'doradas y con burbujitas en la masa.',
          t: 'freír',
          hc: 'Aceite caliente: échalas despacio y no dejes el cazo solo.',
        ),
        P('Escurre sobre papel y sirve.', h: _huevoAlDia),
      ]),
    ],
  ),
];
