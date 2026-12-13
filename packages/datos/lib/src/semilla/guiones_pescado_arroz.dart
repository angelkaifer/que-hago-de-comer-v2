// Guiones de serie: pescado, marisco y arroces.

import 'guiones.dart';

const _pescadoAlDia =
    'Se sirve recién hecho: el pescado no se guarda para otro día.';
const _mariscoAlDia =
    'Se sirve recién hecho: el marisco no se guarda para otro día.';
const _manosPescado =
    'Pescado crudo: en la nevera hasta usarlo; lávate las manos y la tabla después.';
const _arrozFrio =
    'El arroz cocido no debe quedarse a temperatura ambiente: si sobra, a la nevera en menos de 2 horas.';

/// Guiones de pescado, marisco y arroces.
const guionesPescadoArroz = <G>[
  G(
    'Salmón al horno con verduras',
    35,
    [
      '4 lomos de salmón (600 g)',
      '1 calabacín',
      '1 pimiento rojo',
      '1 cebolla',
      '1 limón',
      '4 cdas. de aceite de oliva',
      'Sal y pimienta al gusto',
    ],
    u: 'Bandeja de horno, papel de horno, tabla.',
    o: 'La verdura entra antes; el salmón, solo los últimos 10-12 minutos.',
    [
      F(
        'Verdura',
        '20 min',
        'Verdura en tiras con aceite y sal; 200 °C 15 min.',
        [
          P(
            'Enciende el horno a 200 °C. Corta la verdura en tiras y repártela en la bandeja con aceite y sal.',
            i: ['1 calabacín', '1 pimiento', '1 cebolla', '4 cdas. de aceite'],
            f: 'Horno 200 °C',
            t: 'juliana',
          ),
          P(
            'Hornea la verdura sola a 200 °C durante 15 minutos.',
            m: 15,
            c: 'empieza a dorarse por los bordes.',
            t: 'asar',
          ),
        ],
      ),
      F('Salmón', '12 min', 'Salmón encima con limón; 10-12 min.', [
        P(
          'Coloca el salmón sobre la verdura, sala y pon rodajas de limón encima.',
          i: ['4 lomos de salmón', '1 limón'],
          hc: _manosPescado,
        ),
        P(
          'Hornea el salmón sobre la verdura a 200 °C durante 11 minutos.',
          m: 11,
          c: 'se separa en lascas y el centro está rosado claro, no translúcido.',
          e: 'Un par de minutos de más y queda seco.',
          h: _pescadoAlDia,
        ),
      ]),
    ],
  ),
  G(
    'Bacalao a la vizcaína',
    55,
    [
      '4 lomos de bacalao desalado (700 g)',
      '2 cebollas',
      '4 pimientos choriceros',
      '1 tomate maduro',
      '6 cdas. de aceite de oliva',
      '200 ml de agua',
    ],
    u: 'Cazuela de barro o baja, batidora, cazo.',
    o: 'Salsa de cebolla muy pochada y carne de choricero, pasada por la batidora.',
    [
      F(
        'Choriceros',
        '20 min',
        'Hidratar choriceros en agua caliente y raspar la carne.',
        [
          P(
            'Quita las semillas a los choriceros y ponlos en remojo en agua caliente durante 20 minutos.',
            i: ['4 pimientos choriceros'],
            m: 20,
          ),
          P(
            'Saca los choriceros del agua y raspa su carne con una cucharilla.',
            w: 'La piel amarga; solo se usa la carne.',
          ),
        ],
      ),
      F(
        'Salsa',
        '30 min',
        'Cebolla muy pochada; tomate; choricero; triturar.',
        [
          P(
            'Pocha la cebolla en juliana muy despacio durante 20 minutos.',
            i: ['2 cebollas', '4 cdas. de aceite'],
            f: 'Bajo',
            m: 20,
            t: 'pochar',
            c: 'está dorada clara y muy blanda.',
          ),
          P(
            'Añade el tomate en trozos, la carne de choricero y el agua, cuece durante 8 minutos y tritura la salsa.',
            i: ['1 tomate', '200 ml de agua'],
            m: 8,
            t: 'triturar',
          ),
        ],
      ),
      F('Bacalao', '10 min', 'Bacalao en la salsa, piel arriba, 8 min suave.', [
        P(
          'Pon el bacalao en la salsa con la piel hacia arriba y un hilo de aceite.',
          i: ['4 lomos de bacalao'],
          hc: 'El bacalao se desala siempre en la nevera, cambiando el agua cada 8 horas.',
          t: 'desalar',
        ),
        P(
          'Cuece el bacalao en la salsa, tapado y a fuego suave, durante 8 minutos.',
          f: 'Bajo',
          m: 8,
          c: 'las lascas se separan al tocarlas.',
          w: 'El bacalao ya trae sal: prueba antes de salar.',
          h: _pescadoAlDia,
        ),
      ]),
    ],
  ),
  G(
    'Dorada a la espalda',
    30,
    [
      '2 doradas abiertas a la espalda (800 g cada una)',
      '4 dientes de ajo',
      '1 cda. de vinagre',
      '1 manojo de perejil fresco',
      '6 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Bandeja de horno, sartén pequeña.',
    o: 'Horno fuerte y corto, y refrito de ajo con vinagre por encima al servir.',
    [
      F('Horno', '18 min', 'Doradas abiertas, piel abajo; 220 °C 12-15 min.', [
        P(
          'Enciende el horno a 220 °C. Pon las doradas abiertas con la piel abajo, sal y un hilo de aceite.',
          i: ['2 doradas'],
          f: 'Horno 220 °C',
          hc: _manosPescado,
        ),
        P(
          'Hornea las doradas a 220 °C durante 13 minutos.',
          m: 13,
          c: 'la carne junto a la espina está blanca y se separa.',
          t: 'asar',
        ),
      ]),
      F(
        'Refrito',
        '5 min',
        'Ajo laminado dorado claro; fuera del fuego, vinagre y perejil.',
        [
          P(
            'Dora el ajo laminado en el aceite durante 2 minutos.',
            i: ['4 ajos', '6 cdas. de aceite'],
            f: 'Medio',
            m: 2,
            c: 'dorado claro.',
            e: 'Oscuro amarga.',
          ),
          P(
            'Fuera del fuego añade el vinagre y el perejil y riega el pescado.',
            i: ['1 cda. de vinagre', 'perejil'],
            hc: 'Aparta la sartén del fuego antes del vinagre: salpica.',
            h: _pescadoAlDia,
          ),
        ],
      ),
    ],
  ),
  G(
    'Sardinas a la plancha con ensalada',
    20,
    [
      '1 kg de sardinas limpias',
      '1 lechuga',
      '2 tomates',
      '1/2 cebolla',
      '4 cdas. de aceite de oliva',
      '1 cda. de vinagre',
      'Sal gorda al gusto',
    ],
    u: 'Plancha o sartén grande, ensaladera.',
    o: 'Plancha muy caliente y no tocarlas hasta que se despeguen.',
    [
      F('Ensalada', '8 min', 'Lavar y trocear; aliñar al servir.', [
        P(
          'Lava la lechuga y los tomates. Trocéalos con la cebolla en juliana.',
          i: ['1 lechuga', '2 tomates', '1/2 cebolla'],
          t: 'juliana',
          h: 'Lava la verdura cruda bajo el grifo.',
        ),
        P(
          'Aliña la ensalada justo antes de servir.',
          i: ['3 cdas. de aceite', '1 cda. de vinagre'],
          t: 'emulsionar',
        ),
      ]),
      F('Sardinas', '8 min', 'Sal gorda; plancha fuerte 2-3 min por lado.', [
        P(
          'Sala las sardinas con sal gorda y unta la plancha con el resto del aceite.',
          i: ['1 kg de sardinas'],
          f: 'Fuerte',
          hc: _manosPescado,
        ),
        P(
          'Haz las sardinas sin moverlas durante 3 minutos y dales la vuelta cuando se despeguen de la plancha.',
          m: 3,
          c: 'la piel está tostada y se despegan solas.',
          t: 'a la plancha',
          h: _pescadoAlDia,
        ),
      ]),
    ],
  ),
  G(
    'Atún encebollado',
    35,
    [
      '600 g de atún fresco en tacos',
      '3 cebollas',
      '100 ml de vino blanco',
      '1 hoja de laurel',
      '5 cdas. de aceite de oliva',
      'Sal y pimienta al gusto',
    ],
    u: 'Cazuela ancha, tabla.',
    o: 'Mucha cebolla pochada despacio; el atún, poco tiempo para que no se seque.',
    [
      F(
        'Cebolla',
        '22 min',
        'Cebolla en juliana con laurel, fuego suave 20 min; vino.',
        [
          P(
            'Pocha la cebolla en juliana con el laurel durante 20 minutos.',
            i: ['3 cebollas', '5 cdas. de aceite', '1 laurel'],
            f: 'Bajo',
            m: 20,
            t: 'pochar',
            c: 'está dorada y muy blanda.',
          ),
          P(
            'Añade el vino y deja que se evapore durante 2 minutos.',
            i: ['100 ml de vino'],
            m: 2,
            t: 'reducir',
          ),
        ],
      ),
      F('Atún', '6 min', 'Atún salpimentado; 4-5 min tapado.', [
        P(
          'Añade el atún salpimentado, tapa y cocina durante 5 minutos.',
          i: ['600 g de atún'],
          f: 'Medio-bajo',
          m: 5,
          c: 'está opaco por fuera y rosado en el centro.',
          e: 'Hecho del todo queda seco como el de lata.',
          hc: _manosPescado,
          h: _pescadoAlDia,
        ),
      ]),
    ],
  ),
  G(
    'Calamares en su tinta',
    55,
    [
      '800 g de calamares limpios',
      '2 cebollas',
      '1 tomate maduro',
      '2 sobres de tinta de calamar',
      '1 rebanada de pan',
      '5 cdas. de aceite de oliva',
      '200 ml de agua',
      'Sal al gusto',
    ],
    u: 'Cazuela, batidora, tabla.',
    o: 'Salsa de cebolla y pan triturada con la tinta; calamar a fuego suave hasta que esté tierno.',
    [
      F(
        'Salsa',
        '20 min',
        'Freír pan; pochar cebolla; tomate; triturar con la tinta.',
        [
          P(
            'Fríe el pan en el aceite durante 2 minutos y resérvalo.',
            i: ['1 rebanada de pan', '5 cdas. de aceite'],
            m: 2,
            c: 'dorado.',
          ),
          P(
            'Pocha la cebolla picada y añade el tomate rallado; sofríe todo junto durante 15 minutos.',
            i: ['2 cebollas', '1 tomate'],
            f: 'Medio',
            m: 15,
            t: 'pochar',
          ),
          P(
            'Tritura el sofrito con el pan, la tinta y el agua.',
            i: ['2 sobres de tinta', '200 ml de agua'],
            t: 'triturar',
          ),
        ],
      ),
      F('Guisar', '30 min', 'Calamar en trozos en la salsa 25-30 min suave.', [
        P(
          'Corta los calamares en anillas o trozos y añádelos a la salsa. Sala.',
          i: ['800 g de calamares'],
          hc: 'Marisco crudo: en la nevera hasta usarlo y lávate las manos después.',
        ),
        P(
          'Cuece los calamares en su salsa, tapados y a fuego suave, durante 28 minutos.',
          f: 'Bajo',
          m: 28,
          t: 'cocer a fuego suave',
          c: 'el calamar se corta con el canto de la cuchara.',
          e: 'A fuego fuerte se encoge y queda duro.',
          h: _mariscoAlDia,
        ),
      ]),
    ],
  ),
  G(
    'Pulpo a la gallega',
    55,
    [
      '1 pulpo de 1,5 kg congelado',
      '3 patatas',
      '1 cda. de pimentón dulce (o mitad picante)',
      '6 cdas. de aceite de oliva virgen extra',
      'Sal gorda al gusto',
    ],
    u: 'Olla grande, tijeras, plato de madera o fuente.',
    o: 'Pulpo congelado (más tierno), «asustarlo» tres veces y cocerlo sin sal.',
    [
      F('Descongelar', '24 h', 'Descongelar en la nevera la víspera.', [
        P(
          'Pasa el pulpo del congelador a la nevera un día antes, en un recipiente.',
          hc: 'Descongela siempre en la nevera, nunca en la encimera.',
        ),
      ]),
      F(
        'Cocer',
        '45 min',
        'Asustar 3 veces; 35-40 min; patatas en la misma agua.',
        [
          P(
            'Cuando el agua hierva, mete y saca el pulpo tres veces cogiéndolo por la cabeza.',
            f: 'Fuerte',
            w: 'Así los tentáculos se rizan y la piel no se rompe.',
          ),
          P(
            'Déjalo dentro del agua y cuece el pulpo durante 38 minutos.',
            f: 'Medio',
            m: 38,
            c: 'un pincho entra en lo más grueso sin resistencia.',
            t: 'cocer a fuego suave',
          ),
          P(
            'Sácalo y cuece en esa agua las patatas peladas en rodajas gruesas durante 18 minutos.',
            i: ['3 patatas'],
            m: 18,
            p: 'Mientras, corta el pulpo con tijeras en rodajas.',
          ),
        ],
      ),
      F('Servir', '3 min', 'Patata, pulpo, sal gorda, pimentón y aceite.', [
        P(
          'Sirve las patatas con el pulpo encima, sal gorda, pimentón y aceite.',
          i: ['pimentón', '6 cdas. de aceite'],
          h: _mariscoAlDia,
        ),
      ]),
    ],
  ),
  G(
    'Boquerones en vinagre',
    30,
    [
      '500 g de boquerones limpios en lomos',
      '250 ml de vinagre de vino blanco',
      '100 ml de agua',
      '2 dientes de ajo',
      '1 manojo de perejil fresco',
      '6 cdas. de aceite de oliva virgen extra',
      'Sal al gusto',
    ],
    u: 'Fuente de cristal con tapa, congelador.',
    o: 'Congelar antes siempre: es la única forma segura de comer pescado sin cocinar.',
    [
      F(
        'Congelar',
        '5 días',
        'Congelar los lomos al menos 5 días a -20 °C; descongelar en la nevera.',
        [
          P(
            'Congela los boquerones limpios al menos 5 días y descongélalos en la nevera.',
            hc: 'Pescado que se come sin cocinar: congélalo antes al menos 5 días a -20 °C (o compra lomos ya congelados) para eliminar el anisakis.',
          ),
        ],
      ),
      F(
        'Marinar',
        '4 h',
        'Lomos cubiertos de vinagre, agua y sal, 4 h en la nevera.',
        [
          P(
            'Lava los lomos en agua fría y colócalos en la fuente. Cubre con el vinagre, el agua y la sal, tapa y déjalos en la nevera unas 4 horas.',
            i: ['500 g de boquerones', '250 ml de vinagre', '100 ml de agua'],
            t: 'marinar',
            c: 'la carne está blanca de lado a lado (unas 4 horas).',
            h: 'Siempre tapados y en la nevera.',
          ),
        ],
      ),
      F('Aliñar', '5 min', 'Escurrir; ajo y perejil picados y aceite.', [
        P(
          'Escurre y aliña con el ajo y el perejil picados y el aceite.',
          i: ['2 ajos', 'perejil', '6 cdas. de aceite'],
          h: 'Se comen ese día; no los dejes fuera de la nevera.',
        ),
      ]),
    ],
  ),
  G(
    'Rape en salsa marinera',
    40,
    [
      '800 g de rape en rodajas',
      '200 g de gambas',
      '300 g de almejas',
      '1 cebolla',
      '2 dientes de ajo',
      '100 ml de vino blanco',
      '1 cda. de harina',
      '300 ml de caldo de pescado',
      '5 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Cazuela ancha, bol para purgar.',
    o: 'Salsa ligada con harina y el rape, las gambas y las almejas por orden de tiempo.',
    [
      F('Purgar', '30 min', 'Almejas en agua con sal en la nevera.', [
        P(
          'Pon las almejas en agua fría con sal en la nevera durante 30 minutos.',
          i: ['300 g de almejas'],
          m: 30,
          hc: 'Tira las almejas rotas o abiertas que no se cierran al golpearlas.',
        ),
      ]),
      F(
        'Salsa',
        '12 min',
        'Pochar cebolla y ajo; harina 1 min; vino y caldo.',
        [
          P(
            'Pocha la cebolla y el ajo picados durante 8 minutos.',
            i: ['1 cebolla', '2 ajos', '5 cdas. de aceite'],
            f: 'Medio',
            m: 8,
            t: 'pochar',
          ),
          P(
            'Añade la harina, remueve 1 minuto; luego el vino y el caldo poco a poco.',
            i: ['1 cda. de harina', '100 ml de vino', '300 ml de caldo'],
            m: 3,
            t: 'ligar',
            e: 'Todo el líquido de golpe hace grumos.',
          ),
        ],
      ),
      F(
        'Pescado',
        '10 min',
        'Rape 5 min; gambas y almejas tapado hasta que abran.',
        [
          P(
            'Añade el rape salado y cuece moviendo la cazuela durante 5 minutos.',
            i: ['800 g de rape'],
            f: 'Medio-bajo',
            m: 5,
            hc: _manosPescado,
          ),
          P(
            'Añade las gambas y las almejas, tapa y cuece durante 3 minutos.',
            i: ['200 g de gambas'],
            m: 3,
            c: 'las almejas se han abierto; tira las que sigan cerradas.',
            h: _pescadoAlDia,
          ),
        ],
      ),
    ],
  ),
  G(
    'Caballa al horno con patatas',
    45,
    [
      '4 caballas limpias',
      '3 patatas',
      '1 cebolla',
      '1 limón',
      '5 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Bandeja de horno, tabla.',
    o: 'Cama de patata hecha antes; la caballa solo los últimos 12 minutos.',
    [
      F(
        'Patatas',
        '30 min',
        'Patata y cebolla en rodajas finas; 200 °C 25 min.',
        [
          P(
            'Enciende el horno a 200 °C. Corta patata y cebolla en rodajas finas y repártelas con aceite y sal.',
            i: ['3 patatas', '1 cebolla', '4 cdas. de aceite'],
            f: 'Horno 200 °C',
          ),
          P(
            'Hornea las patatas con la cebolla a 200 °C durante 25 minutos.',
            m: 25,
            c: 'la patata se pincha fácil.',
            t: 'asar',
          ),
        ],
      ),
      F('Caballa', '12 min', 'Caballas encima con limón; 12 min.', [
        P(
          'Coloca las caballas con unos cortes en la piel, sal, limón y un hilo de aceite.',
          i: ['4 caballas', '1 limón'],
          hc: _manosPescado,
        ),
        P(
          'Hornea la caballa sobre las patatas a 200 °C durante 12 minutos.',
          m: 12,
          c: 'la carne junto a la espina se separa y está opaca.',
          h: _pescadoAlDia,
        ),
      ]),
    ],
  ),
  G(
    'Trucha a la navarra',
    25,
    [
      '4 truchas limpias',
      '8 lonchas de jamón serrano',
      '2 cdas. de harina',
      '6 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Sartén grande, plato llano.',
    o: 'Jamón dentro de la trucha y harina fina para que se dore sin pegarse.',
    [
      F('Preparar', '5 min', 'Jamón dentro; sal; enharinar.', [
        P(
          'Pon dos lonchas de jamón dentro de cada trucha y sala un poco por fuera.',
          i: ['4 truchas', '8 lonchas de jamón'],
          w: 'El jamón ya sala: poca sal.',
          hc: _manosPescado,
        ),
        P(
          'Pásalas por harina y sacude el sobrante.',
          i: ['2 cdas. de harina'],
          t: 'enharinar',
        ),
      ]),
      F('Freír', '12 min', 'Sartén media-alta; 5-6 min por lado.', [
        P(
          'Dora las truchas en el aceite durante 5 minutos.',
          i: ['6 cdas. de aceite'],
          f: 'Medio-alto',
          m: 5,
          c: 'la piel está dorada y crujiente.',
        ),
        P(
          'Dales la vuelta con cuidado y termina el otro lado durante 5 minutos.',
          m: 5,
          t: 'dar la vuelta',
          c: 'la carne junto a la espina se separa.',
          h: _pescadoAlDia,
        ),
      ]),
    ],
  ),
  G(
    'Merluza a la gallega',
    35,
    [
      '4 lomos de merluza (700 g)',
      '4 patatas',
      '1 cebolla',
      '3 dientes de ajo',
      '1 cdta. de pimentón dulce',
      '6 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Cazuela ancha, sartén pequeña.',
    o: 'Merluza cocida solo unos minutos sobre la patata y la ajada por encima.',
    [
      F('Patatas', '20 min', 'Patata en rodajas y cebolla cocidas 15 min.', [
        P(
          'Cuece las patatas en rodajas gruesas con la cebolla en cuartos en agua con sal durante 15 minutos.',
          i: ['4 patatas', '1 cebolla'],
          f: 'Medio',
          m: 15,
          c: 'casi tiernas.',
        ),
      ]),
      F('Merluza', '6 min', 'Merluza sobre la patata 5-6 min; escurrir.', [
        P(
          'Añade la merluza salada al agua y cuece suave durante 5 minutos.',
          i: ['4 lomos de merluza'],
          f: 'Bajo',
          m: 5,
          c: 'se separa en lascas.',
          hc: _manosPescado,
        ),
        P('Escurre y coloca en la fuente sobre la patata.'),
      ]),
      F('Ajada', '3 min', 'Ajo dorado; fuera del fuego, pimentón; regar.', [
        P(
          'Dora el ajo laminado en el aceite durante 2 minutos, aparta del fuego, añade el pimentón y riega la merluza.',
          i: ['3 ajos', '6 cdas. de aceite', '1 cdta. de pimentón'],
          m: 2,
          e: 'El pimentón en el fuego se quema.',
          h: _pescadoAlDia,
        ),
      ]),
    ],
  ),
  G(
    'Salmón a la plancha con ensalada',
    15,
    [
      '4 lomos de salmón (600 g)',
      '1 lechuga',
      '2 tomates',
      '1 aguacate',
      '4 cdas. de aceite de oliva',
      '1 cda. de vinagre',
      'Sal al gusto',
    ],
    u: 'Sartén antiadherente, ensaladera.',
    o: 'Empezar por la piel y no moverlo: piel crujiente y centro jugoso.',
    [
      F('Ensalada', '6 min', 'Lavar, trocear y aliñar al servir.', [
        P(
          'Lava y trocea la lechuga y los tomates; corta el aguacate en el último momento.',
          i: ['1 lechuga', '2 tomates', '1 aguacate'],
          h: 'Lava la verdura cruda bajo el grifo.',
        ),
      ]),
      F('Salmón', '8 min', 'Piel abajo 4-5 min; vuelta 2 min.', [
        P(
          'Sala el salmón y ponlo con la piel abajo en la sartén caliente con 1 cucharada de aceite durante 5 minutos.',
          i: ['4 lomos de salmón', '1 cda. de aceite'],
          f: 'Medio-alto',
          m: 5,
          t: 'a la plancha',
          c: 'la parte cocinada sube hasta la mitad del lomo.',
          hc: _manosPescado,
        ),
        P(
          'Dale la vuelta al salmón y termina de hacerlo durante 2 minutos.',
          m: 2,
          t: 'dar la vuelta',
          h: _pescadoAlDia,
        ),
        P(
          'Aliña la ensalada y sirve.',
          i: ['3 cdas. de aceite', '1 cda. de vinagre'],
          t: 'emulsionar',
        ),
      ]),
    ],
  ),
  G(
    'Sepia con guisantes',
    45,
    [
      '800 g de sepia limpia',
      '300 g de guisantes',
      '1 cebolla',
      '2 dientes de ajo',
      '100 ml de vino blanco',
      '5 cdas. de aceite de oliva',
      '200 ml de agua',
      'Sal al gusto',
    ],
    u: 'Cazuela con tapa, tabla.',
    o: 'Sepia marcada a fuego fuerte y luego guiso suave hasta que esté tierna.',
    [
      F('Sepia', '6 min', 'Trocear y saltear a fuego fuerte; sacar.', [
        P(
          'Corta la sepia en dados y saltéala con 2 cucharadas de aceite durante 4 minutos.',
          i: ['800 g de sepia'],
          f: 'Fuerte',
          m: 4,
          t: 'saltear',
          hc: 'Marisco crudo: en la nevera hasta usarlo y lávate las manos después.',
        ),
      ]),
      F(
        'Guiso',
        '35 min',
        'Pochar cebolla y ajo; vino; sepia y agua 20 min; guisantes 10 min.',
        [
          P(
            'Pocha la cebolla y el ajo picados en el resto del aceite durante 8 minutos.',
            i: ['1 cebolla', '2 ajos'],
            f: 'Medio',
            m: 8,
            t: 'pochar',
          ),
          P(
            'Añade el vino y redúcelo; vuelve la sepia con el agua y sal y cuece durante 20 minutos.',
            i: ['100 ml de vino', '200 ml de agua'],
            m: 20,
            t: 'cocer a fuego suave',
            c: 'la sepia está tierna.',
          ),
          P(
            'Añade los guisantes y cuece todo junto durante 10 minutos.',
            i: ['300 g de guisantes'],
            m: 10,
            h: _mariscoAlDia,
          ),
        ],
      ),
    ],
  ),
  G(
    'Croquetas de bacalao',
    75,
    [
      '250 g de bacalao desalado',
      '1/2 cebolla',
      '60 g de mantequilla',
      '80 g de harina',
      '600 ml de leche',
      '2 huevos',
      '150 g de pan rallado',
      '500 ml de aceite para freír',
      'Sal al gusto',
    ],
    u: 'Cazo, varillas, fuente, sartén honda o cazo de freír, espumadera.',
    o: 'Masa fina y fría de un día para otro (o al menos 2 horas) para poder formarlas.',
    [
      F(
        'Masa',
        '25 min',
        'Cebolla en mantequilla; bacalao desmigado; harina; leche hasta que se despegue.',
        [
          P(
            'Pocha la cebolla muy picada en la mantequilla durante 6 minutos.',
            i: ['1/2 cebolla', '60 g de mantequilla'],
            f: 'Medio-bajo',
            m: 6,
            t: 'pochar',
          ),
          P(
            'Añade el bacalao desmigado sin piel ni espinas y rehoga durante 2 minutos.',
            i: ['250 g de bacalao'],
            m: 2,
            t: 'rehogar',
            hc: 'El bacalao se desala siempre en la nevera.',
          ),
          P(
            'Añade la harina y remueve 2 minutos; incorpora la leche poco a poco, unos 15 minutos en total, hasta que la masa se despegue.',
            i: ['80 g de harina', '600 ml de leche'],
            m: 15,
            t: 'bechamel',
            c: 'la masa se despega de las paredes del cazo.',
          ),
        ],
      ),
      F('Enfriar', '2 h', 'Masa en fuente tapada a piel; 2 h en la nevera.', [
        P(
          'Extiende la masa en una fuente, tapa con film a piel y métela en la nevera al menos 2 horas.',
          w: 'Fría se forma sin pegarse.',
          h: 'A la nevera en cuanto deje de humear.',
        ),
      ]),
      F(
        'Formar y freír',
        '30 min',
        'Formar; huevo y pan rallado; freír en tandas a 180 °C.',
        [
          P(
            'Forma las croquetas y pásalas por huevo batido y pan rallado.',
            i: ['2 huevos', '150 g de pan rallado'],
            t: 'empanar',
            h: 'Lávate las manos después de tocar el huevo crudo.',
          ),
          P(
            'Fríe en tandas de 4-5 en aceite abundante.',
            i: ['500 ml de aceite'],
            f: 'Medio-alto',
            m: 2,
            c: 'están doradas por todos lados.',
            t: 'freír',
            e: 'Muchas a la vez enfrían el aceite y revientan.',
            hc: 'Aceite caliente: echa las croquetas despacio y no dejes el cazo solo.',
          ),
          P('Escurre sobre papel y sirve.', h: _pescadoAlDia),
        ],
      ),
    ],
  ),
  G(
    'Paella de verduras',
    55,
    [
      '400 g de arroz redondo',
      '1 pimiento rojo',
      '200 g de judías verdes',
      '2 alcachofas',
      '1 tomate maduro',
      '1 l de caldo de verduras caliente',
      '1 cdta. de pimentón dulce',
      'Unas hebras de azafrán',
      '5 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Paellera de 36-40 cm, cazo para el caldo.',
    o: 'Doble de caldo que de arroz, nada de remover y reposo final.',
    [
      F(
        'Verdura',
        '15 min',
        'Rehogar pimiento, judías y alcachofa; tomate y pimentón.',
        [
          P(
            'Limpia las alcachofas, córtalas en cuartos y frótalas con limón o déjalas en agua.',
            i: ['2 alcachofas'],
            w: 'Se oxidan y ennegrecen en minutos.',
          ),
          P(
            'Rehoga el pimiento en tiras, las judías troceadas y las alcachofas durante 8 minutos.',
            i: ['1 pimiento', '200 g de judías', '5 cdas. de aceite'],
            f: 'Medio',
            m: 8,
            t: 'sofreír',
          ),
          P(
            'Añade el tomate rallado y el pimentón y sofríe durante 4 minutos.',
            i: ['1 tomate', '1 cdta. de pimentón'],
            m: 4,
            t: 'sofreír',
          ),
        ],
      ),
      F(
        'Arroz',
        '25 min',
        'Nacarar arroz; caldo caliente con azafrán; 10 min fuerte + 8 suave.',
        [
          P(
            'Añade el arroz y remueve 1 minuto.',
            i: ['400 g de arroz'],
            m: 1,
            t: 'nacarar',
          ),
          P(
            'Vierte el caldo caliente con el azafrán, sala y reparte el arroz. Cuece a fuego fuerte durante 10 minutos sin remover.',
            i: ['1 l de caldo', 'azafrán'],
            f: 'Fuerte',
            m: 10,
          ),
          P(
            'Baja el fuego y deja que el arroz se seque durante 8 minutos.',
            f: 'Bajo',
            m: 8,
            c: 'no queda caldo y se oye crepitar el fondo.',
          ),
          P(
            'Apaga, tapa con un paño y deja reposar durante 5 minutos.',
            m: 5,
            t: 'reposar',
            h: _arrozFrio,
          ),
        ],
      ),
    ],
  ),
  G(
    'Arroz a la cubana',
    25,
    [
      '300 g de arroz largo',
      '4 huevos',
      '400 g de tomate frito',
      '2 dientes de ajo',
      '600 ml de agua',
      '6 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Cazo con tapa, sartén pequeña, espumadera.',
    o: 'Arroz blanco suelto (rehogado con ajo) y huevo frito con puntilla.',
    [
      F(
        'Arroz',
        '20 min',
        'Rehogar ajo y arroz; agua; 15 min tapado; reposar.',
        [
          P(
            'Rehoga los ajos enteros y el arroz con 1 cda. de aceite.',
            i: ['300 g de arroz', '2 ajos'],
            m: 1,
            t: 'nacarar',
          ),
          P(
            'Añade el agua y sal; cuando hierva, tapa, baja el fuego y cuece durante 15 minutos.',
            i: ['600 ml de agua'],
            f: 'Bajo',
            m: 15,
            c: 'no queda agua y el arroz está tierno.',
          ),
          P(
            'Reposa tapado durante 5 minutos.',
            m: 5,
            t: 'reposar',
            p: 'Calienta el tomate.',
          ),
        ],
      ),
      F('Huevos', '5 min', 'Freír los huevos con puntilla, de uno en uno.', [
        P(
          'Fríe los huevos en el resto del aceite muy caliente, echándoles aceite por encima con la espumadera durante 1 minuto.',
          i: ['4 huevos'],
          f: 'Fuerte',
          m: 1,
          c: 'la clara está cuajada con bordes dorados y la yema líquida.',
          t: 'freír',
          hc: 'Aceite caliente: casca el huevo en un plato y deslízalo desde cerca.',
          h: 'Lávate las manos después de cascar los huevos.',
        ),
        P(
          'Sirve el arroz con el tomate y el huevo.',
          i: ['400 g de tomate frito'],
          h: 'Se come al momento: el huevo frito no se guarda.',
        ),
      ]),
    ],
  ),
  G(
    'Arroz negro',
    50,
    [
      '400 g de arroz redondo',
      '400 g de calamar en dados',
      '200 g de gambas',
      '2 sobres de tinta de calamar',
      '1 cebolla',
      '1 tomate maduro',
      '1 l de caldo de pescado caliente',
      '5 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Paellera, cazo para el caldo.',
    o: 'Sofrito de calamar bien hecho y tinta disuelta en el caldo.',
    [
      F(
        'Sofrito',
        '15 min',
        'Marcar gambas y sacar; calamar; cebolla pochada; tomate.',
        [
          P(
            'Marca las gambas 1 minuto y sácalas.',
            i: ['200 g de gambas', '5 cdas. de aceite'],
            f: 'Fuerte',
            m: 1,
            hc: 'Marisco crudo: en la nevera hasta usarlo y lávate las manos después.',
          ),
          P(
            'Sofríe el calamar; añade la cebolla picada y pocha; luego el tomate rallado, 12 minutos en total.',
            i: ['400 g de calamar', '1 cebolla', '1 tomate'],
            f: 'Medio',
            m: 12,
            t: 'sofreír',
          ),
        ],
      ),
      F(
        'Arroz',
        '25 min',
        'Nacarar; caldo con tinta; 10 min fuerte + 8 suave; gambas; reposo.',
        [
          P(
            'Añade el arroz y remueve durante 1 minuto.',
            i: ['400 g de arroz'],
            m: 1,
            t: 'nacarar',
          ),
          P(
            'Disuelve la tinta en el caldo caliente y viértelo. Sala y cuece a fuego fuerte durante 10 minutos sin remover.',
            i: ['2 sobres de tinta', '1 l de caldo'],
            f: 'Fuerte',
            m: 10,
          ),
          P(
            'Baja el fuego, coloca las gambas encima y deja que el arroz se seque durante 8 minutos.',
            f: 'Bajo',
            m: 8,
            c: 'no queda caldo.',
          ),
          P(
            'Reposa tapado con un paño durante 5 minutos.',
            m: 5,
            t: 'reposar',
            h: _mariscoAlDia,
          ),
        ],
      ),
    ],
  ),
  G(
    'Risotto de champiñones',
    35,
    [
      '350 g de arroz para risotto (arborio o carnaroli)',
      '300 g de champiñones',
      '1 cebolla',
      '100 ml de vino blanco',
      '1 l de caldo de verduras caliente',
      '50 g de parmesano rallado',
      '30 g de mantequilla',
      '2 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Cazuela ancha, cazo con el caldo caliente al lado, cuchara de madera.',
    o: 'Caldo caliente cazo a cazo, removiendo; mantecar fuera del fuego.',
    [
      F(
        'Base',
        '10 min',
        'Champiñones salteados; cebolla pochada; nacarar arroz; vino.',
        [
          P(
            'Saltea los champiñones laminados durante 4 minutos y sácalos.',
            i: ['300 g de champiñones', '1 cda. de aceite'],
            f: 'Fuerte',
            m: 4,
            t: 'saltear',
          ),
          P(
            'Pocha la cebolla muy picada en el resto del aceite durante 5 minutos.',
            i: ['1 cebolla'],
            f: 'Medio',
            m: 5,
            t: 'pochar',
          ),
          P(
            'Añade el arroz, remueve 1 minuto y moja con el vino.',
            i: ['350 g de arroz', '100 ml de vino'],
            m: 1,
            t: 'nacarar',
          ),
        ],
      ),
      F(
        'Cocer',
        '18 min',
        'Caldo cazo a cazo removiendo 16-18 min; champiñones.',
        [
          P(
            'Añade el caldo de cazo en cazo, sin que se seque, removiendo a menudo durante 17 minutos.',
            i: ['1 l de caldo'],
            f: 'Medio',
            m: 17,
            c: 'el grano está tierno con un punto firme en el centro y el conjunto es cremoso.',
            w: 'Al remover el arroz suelta almidón y se vuelve cremoso.',
          ),
          P('Vuelve los champiñones reservados a la cazuela y sala.'),
        ],
      ),
      F(
        'Mantecar',
        '3 min',
        'Fuera del fuego, mantequilla y queso; reposar 2 min.',
        [
          P(
            'Aparta del fuego y mezcla con energía la mantequilla fría y el queso.',
            i: ['30 g de mantequilla', '50 g de parmesano'],
            t: 'emulsionar',
          ),
          P(
            'Reposa tapado y sirve durante 2 minutos.',
            m: 2,
            t: 'reposar',
            h: _arrozFrio,
          ),
        ],
      ),
    ],
  ),
  G(
    'Arroz tres delicias',
    25,
    [
      '300 g de arroz largo cocido y frío',
      '2 huevos',
      '100 g de jamón cocido',
      '100 g de guisantes',
      '1 zanahoria',
      '2 cdas. de salsa de soja',
      '3 cdas. de aceite de girasol',
    ],
    u: 'Wok o sartén grande, bol.',
    o: 'Arroz cocido del día anterior, bien frío: se saltea suelto.',
    [
      F(
        'Preparar',
        '8 min',
        'Tortilla fina en tiras; zanahoria en dados; jamón en dados.',
        [
          P(
            'Bate los huevos, cuaja una tortilla fina durante 2 minutos y córtala en tiras.',
            i: ['2 huevos'],
            m: 2,
            t: 'cuajar',
            h: 'Lávate las manos después de cascar los huevos.',
          ),
          P(
            'Corta la zanahoria y el jamón en dados pequeños.',
            i: ['1 zanahoria', '100 g de jamón'],
            t: 'picar en dados',
          ),
        ],
      ),
      F(
        'Saltear',
        '8 min',
        'Zanahoria y guisantes; arroz frío; jamón, huevo y soja.',
        [
          P(
            'Saltea la zanahoria y los guisantes en el aceite durante 3 minutos.',
            i: ['100 g de guisantes', '3 cdas. de aceite'],
            f: 'Fuerte',
            m: 3,
            t: 'saltear',
          ),
          P(
            'Añade el arroz y saltea separándolo durante 3 minutos.',
            i: ['300 g de arroz cocido'],
            m: 3,
            c: 'está caliente por todas partes y suelto.',
            hc: 'El arroz cocido debe venir de la nevera (como mucho de ayer), nunca de la encimera.',
          ),
          P(
            'Añade el jamón, el huevo y la soja, mezcla durante 1 minuto y sirve.',
            i: ['2 cdas. de salsa de soja'],
            m: 1,
            h: 'Se come al momento: lleva huevo y no se guarda.',
          ),
        ],
      ),
    ],
  ),
  G(
    'Arroz al horno',
    75,
    [
      '400 g de arroz redondo',
      '200 g de garbanzos cocidos',
      '2 morcillas de cebolla',
      '200 g de costilla de cerdo troceada',
      '1 patata',
      '1 tomate',
      '1 cabeza de ajos',
      '800 ml de caldo caliente',
      'Unas hebras de azafrán',
      '5 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Cazuela de barro o fuente honda de horno, sartén.',
    o: 'Todo dorado antes en la sartén y el horno muy caliente desde el principio.',
    [
      F(
        'Dorar',
        '20 min',
        'Costilla, morcilla, patata y tomate dorados; ajos enteros.',
        [
          P(
            'Enciende el horno a 220 °C. Dora la costilla salada en el aceite y pásala a la cazuela.',
            i: ['200 g de costilla', '5 cdas. de aceite'],
            f: 'Fuerte',
            m: 6,
            t: 'sellar',
            h: 'Lávate las manos tras tocar la carne cruda.',
          ),
          P(
            'Dora la patata en rodajas, el tomate en rodajas y la cabeza de ajos entera durante 6 minutos.',
            i: ['1 patata', '1 tomate', '1 cabeza de ajos'],
            m: 6,
          ),
          P('Marca la morcilla un minuto.', i: ['2 morcillas'], m: 1),
        ],
      ),
      F(
        'Hornear',
        '45 min',
        'Arroz y garbanzos en el aceite; montar; caldo; 220 °C 20-25 min.',
        [
          P(
            'Rehoga el arroz en el mismo aceite durante 1 minuto y repártelo en la cazuela con los garbanzos.',
            i: ['400 g de arroz', '200 g de garbanzos'],
            m: 1,
            t: 'nacarar',
          ),
          P(
            'Coloca encima la patata, el tomate, la morcilla y los ajos en el centro. Vierte el caldo caliente con azafrán y sal.',
            i: ['800 ml de caldo', 'azafrán'],
          ),
          P(
            'Hornea la cazuela a 220 °C durante 22 minutos.',
            f: 'Horno 220 °C',
            m: 22,
            c: 'el caldo se ha absorbido y la superficie está dorada.',
            t: 'asar',
            hc: 'Saca la cazuela con guantes: el barro guarda mucho calor.',
          ),
          P(
            'Reposa antes de servir durante 5 minutos.',
            m: 5,
            t: 'reposar',
            h: _arrozFrio,
          ),
        ],
      ),
    ],
  ),
  G(
    'Arroz caldoso de marisco',
    45,
    [
      '300 g de arroz redondo',
      '300 g de gambas',
      '300 g de mejillones',
      '200 g de calamar',
      '1 pimiento rojo',
      '1 tomate',
      '1,5 l de caldo de pescado caliente',
      'Unas hebras de azafrán',
      '5 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Cazuela honda, cazo para los mejillones.',
    o: 'Arroz con mucho caldo, servido en cuanto está: sigue haciéndose en el plato.',
    [
      F('Mejillones', '8 min', 'Limpiar y abrir al vapor; guardar el agua.', [
        P(
          'Limpia los mejillones y ábrelos tapados en un cazo con un dedo de agua durante 4 minutos. Guarda el agua colada.',
          i: ['300 g de mejillones'],
          m: 4,
          t: 'vapor',
          hc: 'Tira los mejillones rotos o que no se abran.',
        ),
      ]),
      F('Sofrito', '12 min', 'Marcar gambas; calamar y pimiento; tomate.', [
        P(
          'Marca las gambas durante 1 minuto y sácalas.',
          i: ['300 g de gambas', '5 cdas. de aceite'],
          f: 'Fuerte',
          m: 1,
          hc: 'Marisco crudo: en la nevera hasta usarlo y lávate las manos después.',
        ),
        P(
          'Sofríe el calamar y el pimiento picado; añade el tomate rallado y sofríe todo junto durante 10 minutos.',
          i: ['200 g de calamar', '1 pimiento', '1 tomate'],
          f: 'Medio',
          m: 10,
          t: 'sofreír',
        ),
      ]),
      F(
        'Arroz',
        '20 min',
        'Nacarar; caldo y agua de mejillones; 16 min; marisco al final.',
        [
          P(
            'Añade el arroz y remueve durante 1 minuto.',
            i: ['300 g de arroz'],
            m: 1,
            t: 'nacarar',
          ),
          P(
            'Añade el caldo caliente, el agua de los mejillones y el azafrán, sala y cuece durante 16 minutos.',
            i: ['1,5 l de caldo', 'azafrán'],
            f: 'Medio',
            m: 16,
            c: 'el grano está tierno y sigue habiendo caldo de sobra.',
          ),
          P(
            'Añade las gambas y los mejillones y sirve enseguida.',
            h: _mariscoAlDia,
          ),
        ],
      ),
    ],
  ),
  G(
    'Arroz con verduras y huevo',
    30,
    [
      '300 g de arroz cocido y frío',
      '2 huevos',
      '1 zanahoria',
      '1 calabacín',
      '100 g de guisantes',
      '2 cdas. de salsa de soja',
      '3 cdas. de aceite de girasol',
    ],
    u: 'Wok o sartén grande.',
    o: 'Verdura en dados pequeños a fuego fuerte y arroz frío del día anterior.',
    [
      F('Verdura', '8 min', 'Dados pequeños; saltear a fuego fuerte.', [
        P(
          'Corta la zanahoria y el calabacín en dados pequeños.',
          i: ['1 zanahoria', '1 calabacín'],
          t: 'picar en dados',
        ),
        P(
          'Saltea la verdura y los guisantes durante 5 minutos.',
          i: ['100 g de guisantes', '3 cdas. de aceite'],
          f: 'Fuerte',
          m: 5,
          t: 'saltear',
        ),
      ]),
      F('Arroz', '8 min', 'Huevo revuelto a un lado; arroz; soja.', [
        P(
          'Aparta la verdura a un lado, echa los huevos batidos y revuelve durante 1 minuto, hasta que cuajen.',
          i: ['2 huevos'],
          m: 1,
          t: 'cuajar',
          h: 'Lávate las manos después de cascar los huevos.',
        ),
        P(
          'Añade el arroz y la soja y saltea durante 3 minutos.',
          i: ['300 g de arroz cocido', '2 cdas. de salsa de soja'],
          m: 3,
          c: 'el arroz está caliente y suelto.',
          hc: 'El arroz cocido debe venir de la nevera (como mucho de ayer), nunca de la encimera.',
          h: 'Se come al momento: lleva huevo y no se guarda.',
        ),
      ]),
    ],
  ),
  G(
    'Arroz meloso de setas',
    40,
    [
      '300 g de arroz redondo',
      '400 g de setas variadas',
      '1 cebolla',
      '2 dientes de ajo',
      '100 ml de vino blanco',
      '1,2 l de caldo de verduras caliente',
      '4 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Cazuela ancha, cazo para el caldo.',
    o: 'Setas doradas aparte y caldo añadido en dos veces para que quede meloso.',
    [
      F('Setas', '8 min', 'Limpiar con un paño; saltear fuerte; sacar.', [
        P(
          'Limpia las setas con un paño húmedo, trocéalas y saltéalas con la mitad del aceite durante 5 minutos.',
          i: ['400 g de setas'],
          f: 'Fuerte',
          m: 5,
          t: 'saltear',
          w: 'Bajo el grifo se empapan y no se doran.',
        ),
      ]),
      F(
        'Arroz',
        '25 min',
        'Pochar cebolla y ajo; nacarar; vino; caldo en dos veces 18 min.',
        [
          P(
            'Pocha la cebolla y el ajo picados en el resto del aceite durante 6 minutos.',
            i: ['1 cebolla', '2 ajos'],
            f: 'Medio',
            m: 6,
            t: 'pochar',
          ),
          P(
            'Añade el arroz, remueve y moja con el vino durante 2 minutos.',
            i: ['300 g de arroz', '100 ml de vino'],
            m: 2,
            t: 'nacarar',
          ),
          P(
            'Añade dos tercios del caldo y sal; a los 10 minutos, el resto y las setas, y sigue cociendo 8 minutos más.',
            i: ['1,2 l de caldo'],
            f: 'Medio',
            m: 18,
            c: 'el grano está tierno y el caldo espeso como una crema.',
          ),
          P('Reposa 2 minutos.', m: 2, t: 'reposar', h: _arrozFrio),
        ],
      ),
    ],
  ),
  G(
    'Ensalada de arroz',
    25,
    [
      '250 g de arroz largo',
      '2 latas de atún (240 g)',
      '2 huevos',
      '1 pimiento rojo asado',
      '100 g de maíz',
      '12 aceitunas',
      '4 cdas. de aceite de oliva',
      '1 cda. de vinagre',
      'Sal al gusto',
    ],
    u: 'Cazo, colador, ensaladera.',
    o: 'Arroz bien escurrido y enfriado rápido bajo el grifo.',
    [
      F(
        'Cocer',
        '15 min',
        'Arroz 12 min en agua con sal; huevos 10 min; enfriar.',
        [
          P(
            'Cuece el arroz en agua abundante con sal durante 12 minutos.',
            i: ['250 g de arroz'],
            f: 'Medio',
            m: 12,
            c: 'tierno pero entero.',
            p: 'Cuece los huevos 10 minutos en otro cazo.',
          ),
          P(
            'Escúrrelo y enfríalo bajo el grifo; enfría también los huevos.',
            i: ['2 huevos'],
            hc: 'Enfría el arroz deprisa y guárdalo en la nevera si no lo comes enseguida.',
          ),
        ],
      ),
      F(
        'Montar',
        '8 min',
        'Mezclar con atún, pimiento, maíz, aceitunas y huevo; aliñar.',
        [
          P(
            'Mezcla el arroz con el atún, el pimiento en tiras, el maíz, las aceitunas y el huevo picado.',
            i: [
              '2 latas de atún',
              '1 pimiento asado',
              '100 g de maíz',
              '12 aceitunas',
            ],
          ),
          P(
            'Aliña y sirve fría.',
            i: ['4 cdas. de aceite', '1 cda. de vinagre'],
            t: 'emulsionar',
            h: 'Se come ese día y sin dejarla al sol: lleva atún y huevo.',
          ),
        ],
      ),
    ],
  ),
];
