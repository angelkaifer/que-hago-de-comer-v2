// Guiones de serie: carnes y huevos.

import 'guiones.dart';

const _manosCarne =
    'Carne cruda: lávate las manos, la tabla y el cuchillo antes de tocar otra cosa.';
const _sobraCarne =
    'Si sobra, a la nevera en menos de 2 horas; aguanta 3 días.';
const _pollo =
    'El pollo se come bien hecho: al pinchar lo más grueso, el jugo sale transparente, sin nada rosado.';
const _huevoCrudo = 'Lávate las manos después de cascar los huevos.';
const _huevoAlDia = 'Se come recién hecho: los platos con huevo no se guardan.';

/// Guiones de carnes y huevos.
const guionesCarneHuevo = <G>[
  G(
    'Pollo al horno con patatas',
    70,
    [
      '1 pollo troceado (1,5 kg)',
      '4 patatas',
      '1 cebolla',
      '1 limón',
      '3 dientes de ajo',
      '5 cdas. de aceite de oliva',
      '1 cdta. de tomillo',
      '100 ml de agua',
      'Sal y pimienta al gusto',
    ],
    u: 'Bandeja de horno honda, cuchara para regar.',
    o: 'Piel hacia arriba, regar con su jugo a media cocción y gratinar al final.',
    [
      F(
        'Preparar',
        '10 min',
        'Cama de patata y cebolla; pollo salpimentado con ajo, limón y tomillo.',
        [
          P(
            'Enciende el horno a 200 °C. Corta patatas y cebolla en rodajas y repártelas en la bandeja con sal y aceite.',
            i: ['4 patatas', '1 cebolla'],
            f: 'Horno 200 °C',
          ),
          P(
            'Coloca encima el pollo salpimentado con la piel hacia arriba, los ajos aplastados, el limón en rodajas y el tomillo. Añade el agua.',
            i: ['1 pollo', '3 ajos', '1 limón', 'tomillo', '100 ml de agua'],
            hc: _manosCarne,
          ),
        ],
      ),
      F('Asar', '55 min', '200 °C 50 min regando a mitad; grill 5 min.', [
        P(
          'Asa el pollo sobre las patatas a 200 °C durante 50 minutos, regándolo con su jugo a mitad de tiempo.',
          m: 50,
          t: 'asar',
          c: 'la piel está dorada y las patatas tiernas.',
          hc: _pollo,
        ),
        P(
          'Gratina el pollo con el grill durante 5 minutos para que la piel quede crujiente.',
          m: 5,
          t: 'gratinar',
          h: _sobraCarne,
        ),
      ]),
    ],
  ),
  G(
    'Lomo a la plancha con pimientos',
    20,
    [
      '600 g de lomo de cerdo en filetes de 1 cm',
      '4 pimientos verdes italianos',
      '4 cdas. de aceite de oliva',
      'Sal gorda al gusto',
    ],
    u: 'Plancha o sartén grande.',
    o: 'Plancha muy caliente y filetes a temperatura ambiente unos minutos antes.',
    [
      F(
        'Pimientos',
        '10 min',
        'Pimientos enteros a fuego medio hasta arrugarse; sal gorda.',
        [
          P(
            'Fríe los pimientos enteros con la mitad del aceite, dándoles vueltas durante 8 minutos.',
            i: ['4 pimientos', '2 cdas. de aceite'],
            f: 'Medio',
            m: 8,
            c: 'la piel está arrugada y con ampollas.',
            t: 'freír',
          ),
        ],
      ),
      F('Lomo', '6 min', 'Plancha fuerte; 2 min por lado; sal al final.', [
        P(
          'Pon los filetes en la plancha muy caliente con 1 cucharada de aceite durante 2 minutos.',
          i: ['600 g de lomo'],
          f: 'Fuerte',
          m: 2,
          t: 'a la plancha',
          hc: _manosCarne,
        ),
        P(
          'Dales la vuelta a los filetes, hazlos durante 2 minutos más y sala al servir.',
          m: 2,
          t: 'dar la vuelta',
          c: 'el centro está blanco con un punto jugoso.',
          e: 'Más tiempo lo seca.',
          h: _sobraCarne,
        ),
      ]),
    ],
  ),
  G(
    'Ternera guisada con patatas',
    100,
    [
      '700 g de ternera para guisar (morcillo o aguja)',
      '4 patatas',
      '1 cebolla',
      '2 zanahorias',
      '150 ml de vino tinto',
      '1 hoja de laurel',
      '4 cdas. de aceite de oliva',
      '700 ml de agua',
      'Sal y pimienta al gusto',
    ],
    u: 'Olla o cazuela con tapa.',
    o: 'Sellar la carne en tandas y cocer suave hasta que se deshaga.',
    [
      F(
        'Sellar',
        '10 min',
        'Carne salpimentada en tandas a fuego fuerte; sacar.',
        [
          P(
            'Salpimenta la carne y dórala en tandas con el aceite durante 8 minutos.',
            i: ['700 g de ternera', '4 cdas. de aceite'],
            f: 'Fuerte',
            m: 8,
            c: 'tiene costra dorada por todos lados.',
            t: 'sellar',
            e: 'Toda a la vez suelta agua y se cuece gris.',
            hc: _manosCarne,
          ),
        ],
      ),
      F(
        'Sofrito',
        '12 min',
        'Cebolla y zanahoria pochadas; vino y raspar el fondo.',
        [
          P(
            'Pocha la cebolla y la zanahoria picadas en la misma olla durante 8 minutos.',
            i: ['1 cebolla', '2 zanahorias'],
            f: 'Medio',
            m: 8,
            t: 'pochar',
          ),
          P(
            'Añade el vino, raspa el fondo y deja reducir durante 3 minutos.',
            i: ['150 ml de vino'],
            m: 3,
            t: 'desglasar',
            c: 'ya no huele a alcohol.',
          ),
        ],
      ),
      F(
        'Guisar',
        '75 min',
        'Carne, agua y laurel 60 min suave; patatas 15-20 min.',
        [
          P(
            'Vuelve la carne a la olla con el agua y el laurel, tapa y guisa durante 1 hora.',
            i: ['700 ml de agua', '1 laurel'],
            f: 'Bajo',
            m: 60,
            t: 'cocer a fuego suave',
            c: 'la carne se parte con la cuchara.',
          ),
          P(
            'Añade las patatas cascadas y sal; cuece sin tapar durante 18 minutos.',
            i: ['4 patatas'],
            m: 18,
            t: 'cascar',
            h: _sobraCarne,
          ),
        ],
      ),
    ],
  ),
  G(
    'Hamburguesas caseras con ensalada',
    25,
    [
      '500 g de carne picada de ternera',
      '1 huevo',
      '2 cdas. de pan rallado',
      '1 lechuga',
      '2 tomates',
      '3 cdas. de aceite de oliva',
      'Sal y pimienta al gusto',
    ],
    u: 'Bol, sartén o plancha, ensaladera.',
    o: 'Amasar poco y hacer un hoyito en el centro para que no se abomben.',
    [
      F(
        'Formar',
        '8 min',
        'Carne, huevo, pan rallado y sal; 4 hamburguesas con hoyito.',
        [
          P(
            'Mezcla la carne con el huevo, el pan rallado, sal y pimienta, sin amasar de más.',
            i: ['500 g de carne', '1 huevo', '2 cdas. de pan rallado'],
            e: 'Amasar mucho las deja duras.',
            hc: _manosCarne,
          ),
          P(
            'Forma 4 hamburguesas de 2 cm y hunde el centro con el pulgar.',
            w: 'Al hacerse se hinchan por el centro.',
          ),
        ],
      ),
      F('Cocinar', '10 min', 'Plancha media-alta 4 min por lado.', [
        P(
          'Haz las hamburguesas en la plancha con 1 cucharada de aceite durante 4 minutos.',
          f: 'Medio-alto',
          m: 4,
          t: 'a la plancha',
        ),
        P(
          'Dales la vuelta una sola vez y termina durante 4 minutos.',
          m: 4,
          t: 'dar la vuelta',
          hc: 'La carne picada se hace hasta el centro: sin nada rosado dentro.',
        ),
      ]),
      F('Ensalada', '5 min', 'Lechuga y tomate lavados y aliñados.', [
        P(
          'Lava y trocea la lechuga y el tomate; aliña.',
          i: ['1 lechuga', '2 tomates'],
          h: 'Lava la verdura cruda bajo el grifo.',
        ),
      ]),
    ],
  ),
  G(
    'Pavo con verduras salteadas',
    25,
    [
      '500 g de pechuga de pavo en tiras',
      '1 pimiento rojo',
      '1 calabacín',
      '1 cebolla',
      '2 cdas. de salsa de soja',
      '3 cdas. de aceite de oliva',
      'Pimienta al gusto',
    ],
    u: 'Wok o sartén grande.',
    o: 'Fuego fuerte y tandas pequeñas: dorado, no cocido.',
    [
      F('Pavo', '6 min', 'Saltear el pavo fuerte y sacar.', [
        P(
          'Saltea el pavo con la mitad del aceite durante 5 minutos y sácalo.',
          i: ['500 g de pavo'],
          f: 'Fuerte',
          m: 5,
          c: 'dorado por fuera y blanco por dentro.',
          t: 'saltear',
          hc: _manosCarne,
        ),
      ]),
      F(
        'Verdura',
        '10 min',
        'Verdura en juliana salteada; volver el pavo con la soja.',
        [
          P(
            'Saltea la cebolla, el pimiento y el calabacín en juliana con el resto del aceite durante 6 minutos.',
            i: ['1 cebolla', '1 pimiento', '1 calabacín'],
            f: 'Fuerte',
            m: 6,
            t: 'juliana',
          ),
          P(
            'Vuelve el pavo, añade la soja y la pimienta y saltea 1 minuto.',
            i: ['2 cdas. de salsa de soja'],
            m: 1,
            w: 'La soja ya sala.',
            h: _sobraCarne,
          ),
        ],
      ),
    ],
  ),
  G(
    'Cordero asado',
    130,
    [
      '1,5 kg de paletilla de cordero',
      '4 patatas',
      '150 ml de vino blanco',
      '4 dientes de ajo',
      '150 ml de agua',
      '4 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Fuente de horno honda, cuchara para regar.',
    o: 'Horno moderado y largo, regando: la carne se separa del hueso.',
    [
      F(
        'Preparar',
        '10 min',
        'Patatas en rodajas; paletilla con sal, ajo, vino y agua.',
        [
          P(
            'Enciende el horno a 180 °C. Pon las patatas en rodajas en la fuente y encima la paletilla salada, piel abajo.',
            i: ['4 patatas', '1,5 kg de paletilla'],
            f: 'Horno 180 °C',
            hc: _manosCarne,
          ),
          P(
            'Añade los ajos aplastados, el vino, el agua y el aceite.',
            i: [
              '4 ajos',
              '150 ml de vino',
              '150 ml de agua',
              '4 cdas. de aceite',
            ],
          ),
        ],
      ),
      F(
        'Asar',
        '115 min',
        '60 min; dar la vuelta y regar; 50 min; subir a 220 °C 5 min.',
        [
          P(
            'Asa la paletilla con las patatas a 180 °C durante 1 hora, con la piel hacia abajo.',
            m: 60,
            t: 'asar',
          ),
          P(
            'Dale la vuelta a la paletilla, riégala con el jugo y sigue asando durante 50 minutos.',
            m: 50,
            t: 'dar la vuelta',
            c: 'la carne se separa del hueso.',
            e: 'Si se seca el fondo, añade un poco de agua caliente.',
          ),
          P(
            'Sube el horno a 220 °C y asa durante 5 minutos más para dorar la piel.',
            m: 5,
            h: _sobraCarne,
          ),
        ],
      ),
    ],
  ),
  G(
    'Pollo en pepitoria',
    65,
    [
      '1 pollo troceado (1,5 kg)',
      '1 cebolla',
      '2 dientes de ajo',
      '50 g de almendras crudas',
      '2 huevos',
      '150 ml de vino blanco',
      '1 cda. de harina',
      '400 ml de caldo de pollo',
      'Unas hebras de azafrán',
      '4 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Cazuela, mortero o picadora, cazo.',
    o: 'Majado de almendra, yema cocida y azafrán que espesa la salsa al final.',
    [
      F(
        'Dorar',
        '12 min',
        'Huevos a cocer; pollo enharinado y dorado; almendras y ajo fritos.',
        [
          P(
            'Cuece los huevos 10 minutos y enfríalos.',
            i: ['2 huevos'],
            m: 10,
            h: _huevoCrudo,
          ),
          P(
            'Sala y enharina el pollo y dóralo en el aceite durante 8 minutos; sácalo y resérvalo.',
            i: ['1 pollo', '1 cda. de harina'],
            f: 'Medio-alto',
            m: 8,
            t: 'enharinar',
            hc: _manosCarne,
          ),
          P(
            'Fríe las almendras y los ajos durante 2 minutos y sácalos.',
            i: ['50 g de almendras', '2 ajos'],
            m: 2,
            c: 'doradas claras.',
          ),
        ],
      ),
      F('Guisar', '40 min', 'Cebolla pochada; vino; pollo y caldo 35 min.', [
        P(
          'Pocha la cebolla picada en el mismo aceite durante 8 minutos.',
          i: ['1 cebolla'],
          f: 'Medio',
          m: 8,
          t: 'pochar',
        ),
        P(
          'Añade el vino y raspa el fondo; vuelve el pollo con el caldo y guisa durante 32 minutos.',
          i: ['150 ml de vino', '400 ml de caldo'],
          m: 32,
          t: 'cocer a fuego suave',
          hc: _pollo,
        ),
      ]),
      F(
        'Majado',
        '8 min',
        'Majar almendras, ajo, yemas y azafrán; ligar la salsa 5 min.',
        [
          P(
            'Maja las almendras, los ajos, las yemas cocidas y el azafrán con un poco de caldo.',
            i: ['azafrán'],
            t: 'majar',
          ),
          P(
            'Añádelo a la cazuela y cuece moviéndola durante 5 minutos.',
            m: 5,
            t: 'ligar',
            c: 'la salsa está espesa y dorada.',
            h: _huevoAlDia,
          ),
        ],
      ),
    ],
  ),
  G(
    'Pollo al limón',
    30,
    [
      '4 pechugas de pollo en filetes',
      '2 limones',
      '2 dientes de ajo',
      '1 cdta. de tomillo',
      '4 cdas. de aceite de oliva',
      '100 ml de agua',
      'Sal y pimienta al gusto',
    ],
    u: 'Sartén grande, rallador, exprimidor.',
    o: 'Ralladura y zumo al final, fuera del fuego fuerte, para que no amargue.',
    [
      F(
        'Marinar',
        '10 min',
        'Pollo con ralladura, ajo, tomillo y sal 10 min.',
        [
          P(
            'Mezcla el pollo con la ralladura de un limón, el ajo picado, el tomillo, sal y pimienta. Déjalo en la nevera durante 10 minutos.',
            i: ['4 pechugas', '2 ajos', 'tomillo'],
            m: 10,
            t: 'marinar',
            hc: _manosCarne,
          ),
        ],
      ),
      F('Cocinar', '12 min', 'Dorar 3-4 min por lado; zumo y agua 2 min.', [
        P(
          'Dora los filetes en el aceite durante 4 minutos.',
          i: ['4 cdas. de aceite'],
          f: 'Medio-alto',
          m: 4,
          t: 'a la plancha',
        ),
        P(
          'Dales la vuelta y dora el otro lado durante 4 minutos.',
          m: 4,
          t: 'dar la vuelta',
          hc: _pollo,
        ),
        P(
          'Añade el zumo de los limones y el agua; deja que espese durante 2 minutos.',
          i: ['2 limones', '100 ml de agua'],
          m: 2,
          t: 'reducir',
          h: _sobraCarne,
        ),
      ]),
    ],
  ),
  G(
    'Conejo al ajillo',
    50,
    [
      '1 conejo troceado (1,2 kg)',
      '1 cabeza de ajos',
      '150 ml de vino blanco',
      '1 ramita de romero',
      '6 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Cazuela ancha o sartén honda con tapa.',
    o: 'Conejo bien dorado y ajos enteros con piel que se confitan en el aceite.',
    [
      F('Dorar', '15 min', 'Conejo salado dorado en tandas con los ajos.', [
        P(
          'Sala el conejo y dóralo en el aceite con los ajos enteros sin pelar, algo aplastados durante 12 minutos.',
          i: ['1 conejo', '1 cabeza de ajos', '6 cdas. de aceite'],
          f: 'Medio-alto',
          m: 12,
          c: 'está dorado por todos lados.',
          t: 'sellar',
          hc: _manosCarne,
        ),
      ]),
      F('Guisar', '30 min', 'Vino y romero; tapado 25 min a fuego suave.', [
        P(
          'Añade el vino y el romero, raspa el fondo, tapa y guisa durante 25 minutos.',
          i: ['150 ml de vino', 'romero'],
          f: 'Bajo',
          m: 25,
          t: 'desglasar',
          c: 'la carne se separa del hueso y la salsa ha reducido.',
          h: _sobraCarne,
        ),
      ]),
    ],
  ),
  G(
    'Carrillada en salsa',
    160,
    [
      '1 kg de carrilleras de cerdo',
      '1 cebolla',
      '2 zanahorias',
      '1 puerro',
      '200 ml de vino tinto',
      '1 cda. de harina',
      '500 ml de agua',
      '4 cdas. de aceite de oliva',
      'Sal y pimienta al gusto',
    ],
    u: 'Olla con tapa (o exprés), batidora.',
    o: 'Cocción muy larga y suave y salsa de su verdura triturada.',
    [
      F('Sellar', '12 min', 'Carrilleras enharinadas y doradas; sacar.', [
        P(
          'Limpia la grasa exterior, salpimenta, enharina y dora las carrilleras durante 8 minutos.',
          i: ['1 kg de carrilleras', '1 cda. de harina', '4 cdas. de aceite'],
          f: 'Fuerte',
          m: 8,
          t: 'sellar',
          hc: _manosCarne,
        ),
      ]),
      F(
        'Guisar',
        '140 min',
        'Verdura pochada; vino; carne y agua 2 h 15 min suave.',
        [
          P(
            'Pocha la cebolla, la zanahoria y el puerro picados durante 10 minutos.',
            i: ['1 cebolla', '2 zanahorias', '1 puerro'],
            f: 'Medio',
            m: 10,
            t: 'pochar',
          ),
          P(
            'Añade el vino, raspa el fondo y reduce durante 3 minutos.',
            i: ['200 ml de vino'],
            m: 3,
            t: 'desglasar',
          ),
          P(
            'Vuelve las carrilleras a la olla con el agua, tapa y guisa a fuego suave durante 2 horas y 15 minutos.',
            i: ['500 ml de agua'],
            f: 'Bajo',
            m: 135,
            t: 'cocer a fuego suave',
            c: 'se deshacen al presionarlas con la cuchara.',
            p: 'En olla exprés, 40 minutos desde que suba la válvula.',
          ),
        ],
      ),
      F('Salsa', '5 min', 'Sacar la carne; triturar la salsa.', [
        P(
          'Saca la carne, tritura la salsa y vuelve a juntarlas.',
          t: 'triturar',
          h: _sobraCarne,
        ),
      ]),
    ],
  ),
  G(
    'Solomillo de cerdo a la mostaza',
    30,
    [
      '2 solomillos de cerdo (900 g)',
      '2 cdas. de mostaza',
      '200 ml de nata para cocinar',
      '2 cdas. de aceite de oliva',
      'Sal y pimienta al gusto',
    ],
    u: 'Sartén grande, tabla.',
    o: 'Solomillo sellado entero y terminado en la salsa, jugoso por dentro.',
    [
      F('Sellar', '8 min', 'Solomillos enteros dorados por todos lados.', [
        P(
          'Salpimenta los solomillos y dóralos enteros durante 6 minutos.',
          i: ['2 solomillos', '2 cdas. de aceite'],
          f: 'Fuerte',
          m: 6,
          t: 'sellar',
          hc: _manosCarne,
        ),
      ]),
      F(
        'Salsa',
        '15 min',
        'Bajar fuego; mostaza y nata; 10 min tapado; reposar y cortar.',
        [
          P(
            'Baja el fuego, añade la mostaza y la nata, tapa y cocina durante 10 minutos.',
            i: ['2 cdas. de mostaza', '200 ml de nata'],
            f: 'Bajo',
            m: 10,
            c: 'el centro está rosado pálido y jugoso.',
          ),
          P(
            'Saca la carne y déjala reposar 4 minutos antes de cortarla en medallones.',
            m: 4,
            t: 'reposar',
            w: 'Así no pierde el jugo al cortarla.',
            h: _sobraCarne,
          ),
        ],
      ),
    ],
  ),
  G(
    'Fajitas de pollo',
    25,
    [
      '2 pechugas de pollo en tiras',
      '1 pimiento rojo',
      '1 pimiento verde',
      '1 cebolla',
      '8 tortillas de trigo',
      '1 cdta. de comino',
      '1 cdta. de pimentón',
      '3 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Sartén grande, plato con paño para las tortillas.',
    o: 'Todo en tiras finas y a fuego fuerte; tortillas calientes.',
    [
      F('Saltear', '12 min', 'Pollo con especias salteado; verdura en tiras.', [
        P(
          'Mezcla el pollo con el comino, el pimentón y la sal, y saltéalo durante 5 minutos.',
          i: ['2 pechugas', '1 cdta. de comino', '1 cdta. de pimentón'],
          f: 'Fuerte',
          m: 5,
          t: 'saltear',
          hc: _pollo,
        ),
        P(
          'Saca el pollo y saltea la verdura en tiras durante 5 minutos.',
          i: ['1 pimiento rojo', '1 pimiento verde', '1 cebolla'],
          m: 5,
          t: 'juliana',
        ),
        P('Vuelve el pollo y mezcla durante 1 minuto.', m: 1),
      ]),
      F('Servir', '5 min', 'Calentar tortillas y rellenar.', [
        P(
          'Calienta las tortillas en una sartén seca durante 1 minuto y tápalas con un paño para que no se enfríen.',
          i: ['8 tortillas'],
          m: 1,
        ),
        P(
          'Rellena las tortillas calientes con el pollo y la verdura, enróllalas y sirve.',
          h: _sobraCarne,
        ),
      ]),
    ],
  ),
  G(
    'Salchichas al vino',
    25,
    [
      '12 salchichas frescas',
      '1 cebolla',
      '150 ml de vino blanco',
      '2 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Sartén con tapa.',
    o: 'Dorar, luego cocer tapadas en el vino para que se hagan por dentro.',
    [
      F('Dorar', '8 min', 'Pinchar y dorar las salchichas.', [
        P(
          'Pincha las salchichas y dóralas durante 6 minutos.',
          i: ['12 salchichas', '2 cdas. de aceite'],
          f: 'Medio',
          m: 6,
          w: 'Pinchadas no revientan.',
          hc: _manosCarne,
        ),
      ]),
      F('Vino', '15 min', 'Cebolla en juliana; vino; tapado 10 min.', [
        P(
          'Añade la cebolla en juliana y pocha durante 5 minutos.',
          i: ['1 cebolla'],
          m: 5,
          t: 'pochar',
        ),
        P(
          'Añade el vino, tapa y cocina durante 10 minutos.',
          i: ['150 ml de vino'],
          f: 'Bajo',
          m: 10,
          t: 'reducir',
          c: 'al cortar una, está blanca por dentro.',
          h: _sobraCarne,
        ),
      ]),
    ],
  ),
  G(
    'Pechugas de pollo rellenas',
    40,
    [
      '4 pechugas de pollo',
      '4 lonchas de jamón serrano',
      '4 lonchas de queso',
      '3 cdas. de aceite de oliva',
      'Sal y pimienta al gusto',
    ],
    u: 'Tabla, cuchillo afilado, palillos, sartén y fuente de horno.',
    o: 'Abrir en libro, rellenar, cerrar con palillos y terminar en el horno.',
    [
      F(
        'Rellenar',
        '10 min',
        'Abrir en libro; jamón y queso; cerrar con palillos.',
        [
          P(
            'Abre cada pechuga en libro, salpimenta y rellena con jamón y queso.',
            i: ['4 pechugas', '4 lonchas de jamón', '4 lonchas de queso'],
            hc: _manosCarne,
          ),
          P(
            'Cierra las pechugas rellenas con palillos para que no se salga el relleno.',
          ),
        ],
      ),
      F('Cocinar', '22 min', 'Dorar en sartén; horno 180 °C 15 min.', [
        P(
          'Enciende el horno a 180 °C. Dora las pechugas por los dos lados.',
          i: ['3 cdas. de aceite'],
          f: 'Medio-alto',
          m: 5,
          t: 'sellar',
        ),
        P(
          'Pasa las pechugas a la fuente y hornéalas a 180 °C durante 15 minutos.',
          f: 'Horno 180 °C',
          m: 15,
          hc: _pollo,
        ),
        P('Quita los palillos antes de servir.', h: _sobraCarne),
      ]),
    ],
  ),
  G(
    'Estofado de ternera con guisantes',
    120,
    [
      '800 g de ternera para guisar',
      '1 cebolla',
      '2 zanahorias',
      '200 g de guisantes',
      '2 patatas',
      '150 ml de vino tinto',
      '700 ml de agua',
      '4 cdas. de aceite de oliva',
      'Sal y pimienta al gusto',
    ],
    u: 'Olla con tapa.',
    o: 'Sellar bien la carne y cocer despacio; guisantes al final para que sigan verdes.',
    [
      F('Sellar', '10 min', 'Carne en tandas a fuego fuerte.', [
        P(
          'Salpimenta y dora la carne en tandas durante 8 minutos.',
          i: ['800 g de ternera', '4 cdas. de aceite'],
          f: 'Fuerte',
          m: 8,
          t: 'sellar',
          hc: _manosCarne,
        ),
      ]),
      F(
        'Guisar',
        '100 min',
        'Sofrito; vino; agua 75 min; patatas 15 min; guisantes 8 min.',
        [
          P(
            'Pocha la cebolla y la zanahoria picadas durante 8 minutos.',
            i: ['1 cebolla', '2 zanahorias'],
            f: 'Medio',
            m: 8,
            t: 'pochar',
          ),
          P(
            'Añade el vino y raspa el fondo; vuelve la carne con el agua y guisa durante 1 hora y 15 minutos.',
            i: ['150 ml de vino', '700 ml de agua'],
            f: 'Bajo',
            m: 75,
            t: 'cocer a fuego suave',
          ),
          P(
            'Añade las patatas cascadas y sal, y cuece durante 15 minutos.',
            i: ['2 patatas'],
            m: 15,
            t: 'cascar',
          ),
          P(
            'Añade los guisantes y cuece durante 8 minutos más.',
            i: ['200 g de guisantes'],
            m: 8,
            c: 'la carne está tierna y los guisantes verdes.',
            h: _sobraCarne,
          ),
        ],
      ),
    ],
  ),
  G(
    'Pavo al curry con arroz',
    35,
    [
      '600 g de pechuga de pavo en dados',
      '1 cebolla',
      '400 ml de leche de coco',
      '2 cdtas. de curry en polvo',
      '200 g de arroz basmati',
      '3 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Sartén honda, cazo con tapa.',
    o: 'Tostar el curry en el aceite unos segundos antes del coco.',
    [
      F('Arroz', '15 min', 'Arroz lavado; agua; 12 min tapado; reposo.', [
        P(
          'Lava el arroz y cuécelo con el doble de agua y sal, tapado a fuego bajo durante 12 minutos.',
          i: ['200 g de arroz'],
          f: 'Bajo',
          m: 12,
          p: 'Mientras, haz el curry.',
        ),
      ]),
      F('Curry', '20 min', 'Pavo dorado; cebolla; curry 30 s; coco 10 min.', [
        P(
          'Dora el pavo con sal durante 4 minutos y sácalo.',
          i: ['600 g de pavo', '3 cdas. de aceite'],
          f: 'Fuerte',
          m: 4,
          t: 'saltear',
          hc: _manosCarne,
        ),
        P(
          'Pocha la cebolla picada y añade el curry 30 segundos.',
          i: ['1 cebolla', '2 cdtas. de curry'],
          m: 6,
          t: 'pochar',
          e: 'El curry quemado amarga.',
        ),
        P(
          'Añade la leche de coco y el pavo, y cuece suave durante 10 minutos.',
          i: ['400 ml de leche de coco'],
          f: 'Bajo',
          m: 10,
          t: 'reducir',
          c: 'la salsa cubre la cuchara.',
          h: 'El arroz cocido no debe quedarse fuera: si sobra, a la nevera en menos de 2 horas.',
        ),
      ]),
    ],
  ),
  G(
    'Huevos rotos con jamón',
    30,
    [
      '4 patatas',
      '4 huevos',
      '100 g de jamón serrano',
      '500 ml de aceite de oliva para freír',
      'Sal al gusto',
    ],
    u: 'Sartén honda, espumadera, sartén pequeña para los huevos.',
    o: 'Patata frita en dos tiempos (blanda y luego crujiente) y huevo con la yema líquida.',
    [
      F(
        'Patatas',
        '20 min',
        'Patata en bastones; fritura suave 10 min; fuerte 3 min.',
        [
          P(
            'Corta las patatas en bastones o rodajas gruesas y sécalas con un paño.',
            i: ['4 patatas'],
          ),
          P(
            'Fríe las patatas a fuego medio durante 10 minutos.',
            i: ['500 ml de aceite'],
            f: 'Medio',
            m: 10,
            c: 'están blandas pero sin color.',
            t: 'confitar',
          ),
          P(
            'Sube el fuego y termina de freír las patatas durante 3 minutos.',
            f: 'Fuerte',
            m: 3,
            c: 'doradas y crujientes.',
            t: 'freír',
            hc: 'Aceite caliente: no dejes la sartén sola.',
          ),
        ],
      ),
      F(
        'Huevos',
        '5 min',
        'Freír huevos; romper sobre la patata con el jamón.',
        [
          P(
            'Fríe los huevos en 2 cucharadas de ese aceite durante 1 minuto.',
            i: ['4 huevos'],
            f: 'Fuerte',
            m: 1,
            c: 'clara cuajada con puntilla y yema líquida.',
            t: 'freír',
            h: _huevoCrudo,
          ),
          P(
            'Ponlos sobre las patatas con el jamón y rómpelos en la mesa.',
            i: ['100 g de jamón'],
            h: _huevoAlDia,
          ),
        ],
      ),
    ],
  ),
  G(
    'Revuelto de setas y gambas',
    15,
    [
      '6 huevos',
      '250 g de champiñones',
      '200 g de gambas peladas',
      '1 diente de ajo',
      '3 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Sartén antiadherente, bol.',
    o: 'Retirar del fuego cuando aún está jugoso: termina de cuajar en el plato.',
    [
      F('Saltear', '8 min', 'Champiñones con ajo; gambas 1 min.', [
        P(
          'Saltea los champiñones laminados con el ajo picado durante 5 minutos.',
          i: ['250 g de champiñones', '1 ajo', '3 cdas. de aceite'],
          f: 'Fuerte',
          m: 5,
          t: 'saltear',
        ),
        P(
          'Añade las gambas con sal y saltéalas durante 1 minuto.',
          i: ['200 g de gambas'],
          m: 1,
          c: 'están rosadas.',
          hc: 'Marisco crudo: en la nevera hasta usarlo y lávate las manos después.',
        ),
      ]),
      F(
        'Cuajar',
        '3 min',
        'Huevos batidos a fuego bajo removiendo; sacar jugoso.',
        [
          P(
            'Baja el fuego, añade los huevos batidos con sal y remueve despacio durante 2 minutos.',
            i: ['6 huevos'],
            f: 'Bajo',
            m: 2,
            c: 'cremoso y brillante, sin líquido suelto.',
            t: 'cuajar',
            e: 'A fuego fuerte queda seco y granuloso.',
            h: _huevoAlDia,
          ),
        ],
      ),
    ],
  ),
  G(
    'Huevos a la flamenca',
    35,
    [
      '8 huevos',
      '400 g de tomate frito',
      '100 g de guisantes',
      '1 chorizo',
      '100 g de jamón serrano en taquitos',
      '2 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Cazuelitas individuales de barro o una fuente de horno.',
    o: 'Salsa caliente antes de los huevos y horno solo hasta cuajar la clara.',
    [
      F('Base', '12 min', 'Chorizo y jamón; tomate y guisantes 8 min.', [
        P(
          'Enciende el horno a 200 °C. Sofríe el chorizo en rodajas y el jamón.',
          i: ['1 chorizo', '100 g de jamón', '2 cdas. de aceite'],
          f: 'Horno 200 °C',
          m: 3,
          t: 'sofreír',
        ),
        P(
          'Añade el tomate y los guisantes y calienta durante 8 minutos.',
          i: ['400 g de tomate', '100 g de guisantes'],
          m: 8,
        ),
      ]),
      F(
        'Horno',
        '12 min',
        'Reparte en cazuelitas; 2 huevos por persona; horno 8-10 min.',
        [
          P(
            'Reparte la salsa caliente y casca dos huevos en cada cazuelita.',
            i: ['8 huevos'],
            h: _huevoCrudo,
          ),
          P(
            'Hornea las cazuelitas a 200 °C durante 9 minutos, hasta que cuaje la clara.',
            m: 9,
            c: 'la clara está blanca y cuajada y la yema tiembla.',
            hc: 'Saca las cazuelas con guantes de horno.',
            h: _huevoAlDia,
          ),
        ],
      ),
    ],
  ),
  G(
    'Tortilla de calabacín',
    30,
    [
      '6 huevos',
      '2 calabacines',
      '1 cebolla',
      '4 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Sartén antiadherente de 24 cm, plato grande.',
    o: 'Calabacín bien pochado y escurrido: si no, la tortilla suelta agua.',
    [
      F(
        'Pochar',
        '15 min',
        'Cebolla y calabacín en dados pochados; escurrir.',
        [
          P(
            'Pocha la cebolla y el calabacín en dados con sal durante 12 minutos.',
            i: ['2 calabacines', '1 cebolla', '3 cdas. de aceite'],
            f: 'Medio',
            m: 12,
            t: 'pochar',
            c: 'el calabacín está blando y ha perdido el agua.',
          ),
          P('Escurre el aceite sobrante de la verdura pochada.'),
        ],
      ),
      F('Cuajar', '6 min', 'Mezclar con huevo; cuajar 2 min; vuelta; 1 min.', [
        P(
          'Mezcla con los huevos batidos y sal.',
          i: ['6 huevos'],
          h: _huevoCrudo,
        ),
        P(
          'Cuaja la tortilla en la sartén caliente con el resto del aceite durante 2 minutos.',
          f: 'Medio-alto',
          m: 2,
          t: 'cuajar',
        ),
        P(
          'Dale la vuelta con el plato y termina durante 1 minuto.',
          m: 1,
          t: 'dar la vuelta',
          hc: 'Hazlo sobre el fregadero y con manga larga.',
          h: _huevoAlDia,
        ),
      ]),
    ],
  ),
  G(
    'Huevos rellenos',
    25,
    [
      '8 huevos',
      '1 lata de atún (120 g)',
      '3 cdas. de tomate frito',
      '1/2 lechuga',
      'Sal al gusto',
    ],
    u: 'Cazo, bol, cuchara pequeña.',
    o: 'Cocer 10 minutos y enfriar enseguida: yema amarilla sin borde verde.',
    [
      F(
        'Cocer',
        '15 min',
        'Huevos 10 min desde que hierve; agua fría; pelar.',
        [
          P(
            'Pon los huevos en agua hirviendo con sal durante 10 minutos.',
            i: ['8 huevos'],
            f: 'Medio',
            m: 10,
            w: 'Más tiempo y la yema se pone verdosa.',
          ),
          P('Pasa los huevos cocidos a agua fría y pélalos.', h: _huevoCrudo),
        ],
      ),
      F(
        'Rellenar',
        '10 min',
        'Yemas con atún y tomate; rellenar; servir en frío.',
        [
          P(
            'Parte los huevos y mezcla las yemas con el atún y el tomate.',
            i: ['1 lata de atún', '3 cdas. de tomate frito'],
          ),
          P(
            'Rellena las claras y sirve sobre la lechuga.',
            i: ['1/2 lechuga'],
            hc: 'Huevo y atún: en la nevera hasta servir y no los dejes al sol.',
            h: _huevoAlDia,
          ),
        ],
      ),
    ],
  ),
  G(
    'Tortilla de espinacas',
    20,
    [
      '6 huevos',
      '300 g de espinacas',
      '1 diente de ajo',
      '3 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Sartén antiadherente, plato grande.',
    o: 'Espinacas rehogadas y bien escurridas.',
    [
      F('Espinacas', '6 min', 'Rehogar con ajo hasta que bajen; escurrir.', [
        P(
          'Rehoga el ajo picado y las espinacas a puñados durante 4 minutos.',
          i: ['300 g de espinacas', '1 ajo', '2 cdas. de aceite'],
          f: 'Medio',
          m: 4,
          t: 'rehogar',
        ),
        P(
          'Escúrrelas apretando con una cuchara.',
          w: 'El agua impide que la tortilla cuaje.',
        ),
      ]),
      F('Cuajar', '5 min', 'Mezclar con huevo; cuajar y dar la vuelta.', [
        P(
          'Mezcla con los huevos batidos y sal.',
          i: ['6 huevos'],
          h: _huevoCrudo,
        ),
        P(
          'Cuaja la tortilla en la sartén caliente durante 2 minutos.',
          f: 'Medio-alto',
          m: 2,
          t: 'cuajar',
        ),
        P(
          'Dale la vuelta con el plato y termina durante 1 minuto.',
          m: 1,
          t: 'dar la vuelta',
          h: _huevoAlDia,
        ),
      ]),
    ],
  ),
  G(
    'Huevos con pisto al horno',
    40,
    [
      '4 huevos',
      '1 calabacín',
      '1 berenjena',
      '1 pimiento rojo',
      '1 cebolla',
      '400 g de tomate triturado',
      '4 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Sartén honda, fuente de horno.',
    o: 'Pisto bien reducido y huevos solo hasta cuajar la clara.',
    [
      F(
        'Pisto',
        '28 min',
        'Verdura en dados pochada por orden; tomate reducido.',
        [
          P(
            'Pocha la cebolla y el pimiento en dados durante 8 minutos.',
            i: ['1 cebolla', '1 pimiento', '4 cdas. de aceite'],
            f: 'Medio',
            m: 8,
            t: 'pochar',
          ),
          P(
            'Añade la berenjena y el calabacín en dados y rehógalos durante 8 minutos.',
            i: ['1 berenjena', '1 calabacín'],
            m: 8,
            t: 'picar en dados',
          ),
          P(
            'Añade el tomate y sal y reduce durante 12 minutos.',
            i: ['400 g de tomate'],
            f: 'Bajo',
            m: 12,
            t: 'reducir',
            c: 'espeso, sin agua.',
          ),
        ],
      ),
      F(
        'Horno',
        '10 min',
        'Pisto en fuente; 4 huecos con huevo; 200 °C 8-10 min.',
        [
          P(
            'Enciende el horno a 200 °C. Pon el pisto en la fuente, haz 4 huecos y casca un huevo en cada uno.',
            i: ['4 huevos'],
            f: 'Horno 200 °C',
            h: _huevoCrudo,
          ),
          P(
            'Hornea la fuente a 200 °C durante 9 minutos, hasta que cuaje la clara.',
            m: 9,
            c: 'la clara cuajada y la yema brillante.',
            h: _huevoAlDia,
          ),
        ],
      ),
    ],
  ),
  G(
    'Revuelto de espárragos',
    15,
    [
      '6 huevos',
      '1 manojo de espárragos trigueros',
      '3 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Sartén antiadherente.',
    o: 'Quitar la parte dura del espárrago y sacar el revuelto jugoso.',
    [
      F(
        'Espárragos',
        '8 min',
        'Partir por donde se quiebran; trocear y saltear.',
        [
          P(
            'Dobla cada espárrago: se parte solo por donde empieza la parte dura. Trocéalos.',
            i: ['1 manojo de espárragos'],
          ),
          P(
            'Saltea los espárragos con sal durante 5 minutos.',
            i: ['3 cdas. de aceite'],
            f: 'Medio-alto',
            m: 5,
            t: 'saltear',
            c: 'tiernos pero verdes.',
          ),
        ],
      ),
      F('Cuajar', '3 min', 'Huevo batido a fuego bajo removiendo.', [
        P(
          'Baja el fuego, añade los huevos batidos y remueve despacio durante 2 minutos.',
          i: ['6 huevos'],
          f: 'Bajo',
          m: 2,
          t: 'cuajar',
          c: 'cremoso.',
          h: _huevoAlDia,
        ),
      ]),
    ],
  ),
  G(
    'Tortilla de atún y tomate',
    15,
    [
      '6 huevos',
      '2 latas de atún (240 g)',
      '3 cdas. de tomate frito',
      '2 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Sartén antiadherente, plato grande.',
    o: 'Atún bien escurrido y tomate en el relleno, no en el huevo.',
    [
      F(
        'Cuajar',
        '10 min',
        'Huevo batido; cuajar la base; atún y tomate; doblar o dar la vuelta.',
        [
          P('Bate los huevos con sal.', i: ['6 huevos'], h: _huevoCrudo),
          P(
            'Cuaja la base en la sartén caliente con el aceite durante 2 minutos.',
            i: ['2 cdas. de aceite'],
            f: 'Medio',
            m: 2,
            t: 'cuajar',
          ),
          P(
            'Reparte el atún escurrido y el tomate en una mitad, dobla la tortilla y cuájala durante 1 minuto más.',
            i: ['2 latas de atún', '3 cdas. de tomate frito'],
            m: 1,
            h: _huevoAlDia,
          ),
        ],
      ),
    ],
  ),
  G(
    'Huevos escalfados con verduras',
    25,
    [
      '4 huevos muy frescos',
      '1 calabacín',
      '200 g de champiñones',
      '1 cebolla',
      '2 cdas. de vinagre',
      '3 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Cazo ancho, sartén, espumadera, taza pequeña.',
    o: 'Agua que apenas tiembla con vinagre y el huevo deslizado desde una taza.',
    [
      F(
        'Verdura',
        '12 min',
        'Cebolla pochada; calabacín y champiñón salteados.',
        [
          P(
            'Pocha la cebolla en juliana durante 5 minutos.',
            i: ['1 cebolla', '3 cdas. de aceite'],
            f: 'Medio',
            m: 5,
            t: 'pochar',
          ),
          P(
            'Añade el calabacín y los champiñones laminados y saltea con sal durante 6 minutos.',
            i: ['1 calabacín', '200 g de champiñones'],
            f: 'Fuerte',
            m: 6,
            t: 'saltear',
          ),
        ],
      ),
      F(
        'Escalfar',
        '8 min',
        'Agua con vinagre sin hervir; huevo desde una taza 3 min.',
        [
          P(
            'Calienta agua con el vinagre hasta que apenas tiemble.',
            i: ['2 cdas. de vinagre'],
            f: 'Medio-bajo',
          ),
          P(
            'Casca cada huevo en una taza, deslízalo en el agua y escalfa durante 3 minutos.',
            i: ['4 huevos'],
            m: 3,
            t: 'escalfar',
            c: 'la clara está blanca y la yema se mueve al tocarla.',
            h: _huevoCrudo,
          ),
          P(
            'Sácalos con la espumadera y sírvelos sobre la verdura.',
            h: _huevoAlDia,
          ),
        ],
      ),
    ],
  ),
];
