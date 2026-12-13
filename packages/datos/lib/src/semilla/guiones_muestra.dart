// Muestra aprobada: diez recetas reescritas por fases.

import 'guiones.dart';

/// Guiones de la muestra.
const guionesMuestra = <G>[
  G(
    'Tortilla de patatas',
    50,
    [
      '1 kg de patatas (agria o monalisa)',
      '6 huevos L',
      '1 cebolla (opcional)',
      '400 ml de aceite de oliva para confitar (se recupera)',
      'Sal al gusto',
    ],
    u: 'Sartén honda o cazo para confitar, sartén antiadherente de 24 cm, colador sobre un bol, plato llano más grande que la sartén.',
    o: 'Patata confitada, no frita. Reposo de 5 min con el huevo antes de cuajar.',
    [
      F(
        'Preparar',
        '10 min',
        'Patatas en láminas finas; cebolla en juliana; sal.',
        [
          P(
            'Pela las patatas, lávalas y sécalas con un paño. Córtalas en láminas finas, de 3-4 mm, o cáscalas en trozos pequeños.',
            i: ['1 kg de patatas'],
            w: 'Secas, no salpican al echarlas al aceite.',
            t: 'cascar',
          ),
          P(
            'Corta la cebolla en tiras finas (juliana). Junta patata y cebolla en un bol y sala.',
            i: ['1 cebolla'],
          ),
        ],
      ),
      F(
        'Confitar',
        '25 min',
        'Aceite abundante a fuego medio, 20-25 min, sin dorar. Escurrir y guardar el aceite.',
        [
          P(
            'Calienta el aceite en la sartén honda a fuego medio y echa la patata con la cebolla. Debe quedar casi cubierta.',
            i: ['400 ml de aceite'],
            f: 'Fuego medio',
            w: 'Con un burbujeo suave la patata se cuece en el aceite y queda tierna; a fuego fuerte se fríe y queda dura por dentro.',
            t: 'confitar',
            hc: 'Aceite caliente: echa la patata despacio, desde cerca, para que no salpique.',
          ),
          P(
            'Deja confitar la patata con la cebolla durante 22 minutos, removiendo de vez en cuando con la espumadera para que se haga por igual.',
            m: 22,
            c: 'la patata se rompe al apretarla con la espumadera y apenas tiene color.',
            e: 'Si se dora pronto, baja el fuego: buscas patata blanda, no patata frita.',
            p: 'Mientras tanto, bate los huevos.',
          ),
          P(
            'Vuelca la patata en un colador sobre un bol y deja escurrir 2 minutos. Guarda el aceite colado para otro día.',
            w: 'El aceite sobrante sirve para otros guisos o frituras de casa.',
          ),
        ],
      ),
      F(
        'Mezclar',
        '8 min',
        'Batir los huevos con sal, mezclar con la patata caliente y reposar 5 min.',
        [
          P(
            'Bate los huevos en un bol grande con una pizca de sal, sin hacer espuma.',
            i: ['6 huevos'],
          ),
          P(
            'Añade la patata aún caliente, mezcla y deja reposar durante 5 minutos.',
            m: 5,
            w: 'La patata absorbe huevo y el calor empieza a cuajarlo: la tortilla queda más jugosa y se rompe menos al darle la vuelta.',
          ),
        ],
      ),
      F(
        'Cuajar',
        '5 min',
        'Sartén muy caliente con 1 cda. de aceite; 1-2 min, vuelta con plato, 1 min más.',
        [
          P(
            'Calienta la sartén antiadherente con una cucharada del aceite de confitar a fuego medio-alto.',
            f: 'Medio-alto',
            c: 'el aceite se mueve como agua y hace ondas.',
            e: 'Con la sartén fría la tortilla se pega.',
          ),
          P(
            'Vierte la mezcla, extiéndela y mueve la sartén en círculos para que cuaje por igual durante 2 minutos; redondea los bordes hacia dentro con una espátula.',
            m: 2,
            c: 'los bordes están cuajados y el centro aún tiembla.',
            t: 'cuajar',
          ),
          P(
            'Pon el plato encima, sujétalo con la mano abierta y gira la sartén de un golpe, firme y rápido. Desliza la tortilla de nuevo a la sartén.',
            t: 'dar la vuelta',
            hc: 'Hazlo sobre el fregadero y con manga larga: puede caer huevo o aceite caliente.',
          ),
          P(
            'Cuaja el otro lado durante 1 minuto.',
            m: 1,
            c: 'al presionar el centro con el dedo, rebota un poco (jugosa). Para hecha del todo, 2-3 min.',
            h: 'Si queda poco cuajada, cómela enseguida y no la guardes de un día para otro.',
          ),
        ],
      ),
    ],
  ),
  G(
    'Lentejas con chorizo',
    60,
    [
      '400 g de lentejas pardinas',
      '1 chorizo para guisar (200 g)',
      '1 cebolla',
      '1 pimiento verde',
      '1 zanahoria',
      '2 dientes de ajo',
      '2 patatas (400 g)',
      '1 hoja de laurel',
      '1 cdta. de pimentón dulce',
      '3 cdas. de aceite de oliva',
      '1,5 l de agua fría',
      'Sal al gusto',
    ],
    u: 'Olla mediana con tapa, tabla, cuchillo y cuchara de madera.',
    o: 'Pimentón fuera del fuego; sal a mitad de cocción; hervor suave.',
    [
      F(
        'Preparar',
        '5 min',
        'Lavar lentejas; picar verdura; cascar patata; chorizo en rodajas.',
        [
          P(
            'Lava las lentejas en un colador bajo el grifo y quita cualquier piedrecita.',
            i: ['400 g de lentejas'],
            w: 'Las pardinas no necesitan remojo; otras variedades sí.',
          ),
          P(
            'Pica la cebolla, el pimiento y la zanahoria en dados de medio centímetro. Lamina los ajos.',
            i: ['1 cebolla', '1 pimiento', '1 zanahoria', '2 ajos'],
            t: 'picar en dados',
          ),
          P(
            'Pela las patatas y cáscalas en trozos de unos 3 cm.',
            i: ['2 patatas'],
            w: 'Al cascarla suelta almidón y espesa el caldo.',
            t: 'cascar',
          ),
          P('Corta el chorizo en rodajas de 1 cm.', i: ['1 chorizo']),
        ],
      ),
      F(
        'Sofrito',
        '12 min',
        'Pochar la verdura 10 min; chorizo 2 min; pimentón fuera del fuego.',
        [
          P(
            'Calienta el aceite en la olla y pocha la verdura con una pizca de sal, removiendo de vez en cuando durante 10 minutos.',
            i: ['3 cdas. de aceite'],
            f: 'Fuego medio',
            m: 10,
            c: 'la cebolla está blanda y transparente, sin tostar.',
            e: 'Si el ajo se dora demasiado, amarga: baja el fuego.',
            t: 'pochar',
          ),
          P(
            'Añade el chorizo y rehógalo durante 2 minutos.',
            f: 'Fuego medio',
            m: 2,
            c: 'suelta grasa roja.',
            t: 'rehogar',
          ),
          P(
            'Aparta la olla del fuego, añade el pimentón y remueve unos segundos.',
            i: ['1 cdta. de pimentón'],
            w: 'El pimentón se quema en segundos y amarga el guiso.',
          ),
        ],
      ),
      F(
        'Guiso',
        '40 min',
        'Lentejas, patata, laurel y agua fría; hervir y 35-40 min a fuego suave. Sal a los 20 min.',
        [
          P(
            'Echa las lentejas, las patatas y el laurel, y cubre con el agua fría: dos dedos por encima.',
            i: ['1 hoja de laurel', '1,5 l de agua'],
          ),
          P(
            'Lleva a ebullición a fuego fuerte; luego baja a fuego suave, tapa a medias y cuece durante 35 minutos.',
            f: 'Fuerte y luego suave',
            m: 35,
            c: 'burbujas pequeñas y constantes.',
            e: 'Con hervor fuerte las lentejas se rompen y se pelan.',
            p: 'Mientras tanto, recoge la tabla y los cuchillos.',
          ),
          P(
            'A los 20 minutos prueba y sala. Si falta caldo, añade agua caliente.',
            w: 'Con agua fría el guiso deja de hervir y las lentejas se endurecen.',
          ),
          P(
            'Comprueba el punto; si no están, 5-10 min más.',
            c: 'la lenteja está tierna y entera, y la patata se deshace al apretarla.',
          ),
        ],
      ),
      F('Reposo', '5 min', 'Retirar el laurel y reposar tapado.', [
        P(
          'Apaga el fuego, retira el laurel y deja reposar tapado durante 5 minutos.',
          m: 5,
          w: 'El caldo espesa y los sabores se asientan.',
          h: 'Si sobra, a la nevera antes de 2 horas: aguanta 3 días.',
        ),
      ]),
    ],
  ),
  G(
    'Gazpacho andaluz',
    15,
    [
      '1 kg de tomates pera muy maduros',
      '100 g de pepino (medio)',
      '60 g de pimiento verde italiano',
      '1 diente de ajo pequeño',
      '50 g de pan del día anterior (opcional)',
      '80 ml de aceite de oliva virgen extra',
      '2 cdas. de vinagre de Jerez',
      '200 ml de agua muy fría (opcional)',
      'Sal al gusto',
    ],
    u: 'Batidora de vaso o de brazo, colador fino (opcional), jarra.',
    o: 'Aceite al final, en hilo, para emulsionar. Muy frío.',
    [
      F(
        'Preparar',
        '5 min',
        'Lavar y trocear todo; ajo sin germen; pan en remojo.',
        [
          P(
            'Lava bien los tomates, el pepino y el pimiento, y trocéalos. Pela el pepino si la piel es gruesa.',
            i: ['1 kg de tomates', '100 g de pepino', '60 g de pimiento'],
            h: 'Se comen crudos: lávalos bajo el grifo frotando la piel.',
          ),
          P(
            'Pela el ajo, pártelo y quita el germen verde del centro.',
            i: ['1 diente de ajo'],
            w: 'El germen es lo que hace que el ajo repita.',
          ),
          P(
            'Si usas pan, remójalo en un poco de agua y escúrrelo.',
            i: ['50 g de pan'],
          ),
        ],
      ),
      F(
        'Triturar',
        '5 min',
        'Triturar todo menos el aceite; aceite en hilo; ajustar sal y vinagre.',
        [
          P(
            'Tritura las verduras, el pan, el vinagre y la sal durante 2 minutos, hasta que no queden trozos.',
            i: ['2 cdas. de vinagre'],
            m: 2,
          ),
          P(
            'Con la batidora en marcha, añade el aceite poco a poco, en un hilo fino.',
            i: ['80 ml de aceite'],
            c: 'el color pasa de rojo a anaranjado y la textura es cremosa.',
            w: 'Así el aceite se emulsiona con el tomate en lugar de quedar flotando.',
            t: 'emulsionar',
          ),
          P(
            'Prueba y ajusta sal y vinagre. Si está muy espeso, añade agua fría.',
            i: ['200 ml de agua'],
            e: 'Mejor quedarse corto de vinagre: se puede añadir, no quitar.',
          ),
          P('Si lo quieres fino, pásalo por un colador.'),
        ],
      ),
      F('Enfriar', '2 h', 'Nevera al menos 2 horas.', [
        P(
          'Guárdalo tapado en la nevera durante 2 horas.',
          m: 120,
          w: 'Frío sabe más fresco y menos ácido.',
          h: 'Aguanta 2 días en la nevera.',
        ),
      ]),
    ],
  ),
  G(
    'Pollo al ajillo',
    45,
    [
      '1,2 kg de pollo troceado pequeño (o 1 kg de contramuslos)',
      '12 dientes de ajo',
      '1 hoja de laurel',
      '100 ml de vino blanco seco (o fino)',
      '100 ml de aceite de oliva',
      'Sal y pimienta al gusto',
      '1 cda. de perejil picado',
      '1 guindilla (opcional)',
    ],
    u: 'Cazuela o sartén amplia con tapa, papel de cocina, tabla solo para el pollo.',
    o: 'Dorar el pollo en tandas; ajos sin quemar; desglasar con el vino y reducir.',
    [
      F(
        'Preparar',
        '10 min',
        'Secar y salpimentar el pollo; chafar los ajos con piel.',
        [
          P(
            'Seca el pollo con papel de cocina y salpimiéntalo. No lo laves bajo el grifo.',
            i: ['1,2 kg de pollo'],
            w: 'Seco, se dora; mojado, se cuece.',
            hc: 'Lavar el pollo crudo salpica bacterias por la cocina. Usa una tabla solo para él y lávate las manos después de tocarlo.',
          ),
          P(
            'Aplasta los ajos con la hoja del cuchillo, con su piel.',
            i: ['12 ajos'],
            w: 'Con piel se doran sin quemarse y perfuman el aceite.',
          ),
        ],
      ),
      F(
        'Dorar',
        '15 min',
        'Pollo en tandas, piel abajo, a fuego medio-alto 10-12 min; reservar.',
        [
          P(
            'Calienta el aceite a fuego medio-alto y dora el pollo en tandas, con la piel hacia abajo, sin amontonarlo durante 12 minutos.',
            i: ['100 ml de aceite'],
            f: 'Medio-alto',
            m: 12,
            c: 'la piel está dorada y se despega sola de la cazuela.',
            e: 'Si llenas la cazuela, el pollo suelta agua y se cuece en vez de dorarse.',
            t: 'sellar',
          ),
          P('Saca el pollo a un plato y resérvalo.'),
        ],
      ),
      F(
        'Ajos y vino',
        '5 min',
        'Ajos y laurel a fuego medio; vino y raspar el fondo.',
        [
          P(
            'Baja a fuego medio y dora los ajos con el laurel (y la guindilla) durante 3 minutos.',
            i: ['1 hoja de laurel'],
            f: 'Medio',
            m: 3,
            c: 'los ajos están dorados por fuera y blandos por dentro.',
            e: 'El ajo quemado amarga toda la salsa: retíralo del fuego si se oscurece.',
          ),
          P(
            'Vuelve a poner el pollo, sube el fuego y echa el vino. Raspa el fondo con la cuchara de madera.',
            i: ['100 ml de vino'],
            w: 'Lo pegado al fondo es el sabor de la salsa.',
            t: 'desglasar',
          ),
        ],
      ),
      F(
        'Guisar',
        '20 min',
        'Tapado a fuego suave 15 min; destapar y reducir moviendo la cazuela.',
        [
          P(
            'Tapa y cocina a fuego suave durante 15 minutos.',
            f: 'Suave',
            m: 15,
            p: 'Mientras tanto, pica el perejil y limpia la tabla del pollo con agua caliente y jabón.',
          ),
          P(
            'Destapa y deja que reduzca, moviendo la cazuela en vaivén durante 5 minutos.',
            m: 5,
            c: 'queda una salsa corta y brillante que se pega al pollo.',
            t: 'reducir',
          ),
          P(
            'Comprueba que está hecho pinchando la parte más gruesa de un muslo. Espolvorea el perejil.',
            i: ['perejil'],
            c: 'el jugo sale claro, sin rosa.',
            hc: 'El pollo siempre bien hecho: sin rosa junto al hueso.',
          ),
        ],
      ),
    ],
  ),
  G(
    'Merluza en salsa verde',
    25,
    [
      '800 g de merluza en 4 rodajas o lomos',
      '4 dientes de ajo',
      '1 cda. de harina',
      '100 ml de vino blanco',
      '250 ml de caldo de pescado (fumet) o agua',
      '1 manojo de perejil fresco',
      '6 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Cazuela baja y amplia (mejor de barro), espátula.',
    o: 'No remover con cuchara: mover la cazuela en vaivén. Pescado justo, 6-7 min.',
    [
      F('Preparar', '5 min', 'Salar la merluza; picar ajo y perejil.', [
        P(
          'Sala la merluza por los dos lados y déjala 10 minutos.',
          i: ['800 g de merluza'],
        ),
        P('Pica los ajos muy finos y el perejil.', i: ['4 ajos', 'perejil']),
      ]),
      F(
        'Salsa',
        '8 min',
        'Ajo a fuego suave; harina 1 min; vino; caldo poco a poco; 3 min.',
        [
          P(
            'Calienta el aceite a fuego suave, añade el ajo y dóralo despacio durante 2 minutos, sin que se queme.',
            i: ['6 cdas. de aceite'],
            f: 'Suave',
            m: 2,
            c: 'huele a ajo y empieza a bailar, sin tomar color.',
          ),
          P(
            'Añade la harina y remueve un minuto.',
            i: ['1 cda. de harina'],
            m: 1,
            w: 'Así pierde el sabor a crudo.',
            t: 'rehogar',
          ),
          P(
            'Echa el vino y deja que hierva un minuto; luego el caldo poco a poco, sin dejar de remover.',
            i: ['100 ml de vino', '250 ml de caldo'],
            m: 3,
            c: 'la salsa está lisa y ligeramente espesa.',
            e: 'Todo el caldo de golpe forma grumos.',
          ),
        ],
      ),
      F(
        'Pescado',
        '8 min',
        'Merluza piel arriba 3-4 min; girar y 3 min más moviendo la cazuela; perejil.',
        [
          P(
            'Coloca la merluza con la piel hacia arriba y cocina durante 4 minutos.',
            m: 4,
          ),
          P(
            'Dale la vuelta con la espátula, añade el perejil y mueve la cazuela en vaivén durante 3 minutos.',
            m: 3,
            c: 'la salsa se ve más espesa y brillante.',
            w: 'La gelatina de la piel de la merluza liga la salsa.',
            t: 'ligar',
          ),
          P(
            'Comprueba el punto y sirve enseguida.',
            c: 'la carne se separa en lascas y junto a la espina ya es blanca, no transparente.',
            e: 'Un minuto de más y la merluza queda seca.',
            h: 'Sírvela recién hecha: el pescado no se guarda para otro día.',
          ),
        ],
      ),
    ],
  ),
  G(
    'Espaguetis carbonara',
    25,
    [
      '400 g de espaguetis',
      '150 g de guanciale (o panceta curada)',
      '4 yemas y 1 huevo entero',
      '80 g de queso pecorino romano rallado',
      'Pimienta negra recién molida al gusto',
      '30 g de sal gruesa para el agua',
    ],
    u: 'Olla grande, sartén amplia, bol, rallador, taza para el agua de cocción.',
    o: 'Sin nata. La crema se liga FUERA del fuego con agua de cocción.',
    [
      F(
        'Preparar',
        '5 min',
        'Agua a hervir; guanciale en tiras; crema de yemas, queso y pimienta.',
        [
          P(
            'Pon 4 litros de agua a hervir con la sal.',
            i: ['30 g de sal'],
            w: 'Menos sal de lo normal: el queso y el guanciale ya salan.',
          ),
          P('Corta el guanciale en tiras de 1 cm.', i: ['150 g de guanciale']),
          P(
            'Bate las yemas, el huevo, el queso y mucha pimienta hasta tener una crema espesa.',
            i: ['4 yemas + 1 huevo', '80 g de pecorino', 'pimienta'],
          ),
        ],
      ),
      F(
        'Guanciale',
        '10 min',
        'Guanciale en sartén fría a fuego medio hasta crujiente.',
        [
          P(
            'Pon el guanciale en la sartén en frío, sin aceite, enciende a fuego medio y déjalo dorar durante 8 minutos.',
            f: 'Medio',
            m: 8,
            c: 'la grasa está transparente y las tiras, crujientes.',
            w: 'Empezar en frío funde la grasa sin quemar la carne.',
            p: 'Mientras tanto, cuece la pasta.',
          ),
          P(
            'Cuece la pasta un minuto menos de lo que diga el paquete. Antes de escurrir, guarda una taza del agua.',
            m: 9,
            w: 'El agua con almidón es la que da la cremosidad.',
          ),
        ],
      ),
      F(
        'Ligar',
        '2 min',
        'Pasta a la sartén apagada; esperar 30 s; crema y agua de cocción, mover rápido.',
        [
          P(
            'Apaga el fuego y pasa la pasta a la sartén del guanciale. Mezcla.',
          ),
          P(
            'Espera 30 segundos, echa la crema y 2-3 cucharadas de agua de cocción y mueve rápido con unas pinzas.',
            c: 'la salsa cubre la pasta, cremosa, sin grumos de huevo cuajado.',
            e: 'Con la sartén al fuego el huevo se corta y queda un revuelto.',
            t: 'ligar',
            hc: 'El huevo queda casi crudo: mejor evitarlo en embarazo, niños pequeños y personas mayores o con defensas bajas.',
          ),
          P('Sirve enseguida con más pimienta y queso.'),
        ],
      ),
    ],
  ),
  G(
    'Albóndigas en salsa',
    75,
    [
      '500 g de carne picada (mitad ternera, mitad cerdo)',
      '1 huevo',
      '40 g de miga de pan duro',
      '50 ml de leche',
      '2 dientes de ajo',
      '2 cdas. de perejil picado',
      'Sal y pimienta al gusto',
      '50 g de harina para enharinar',
      '200 ml de aceite para freír',
      '1 cebolla',
      '1 zanahoria',
      '100 ml de vino blanco',
      '400 ml de caldo de carne o agua',
      '1 cda. de tomate frito (opcional)',
    ],
    u: 'Bol grande, sartén para freír, cazuela con tapa, batidora (opcional), papel de cocina.',
    o: 'Probar la sal friendo una mini, no cruda. Freír solo para dorar; se acaban en la salsa.',
    [
      F(
        'Masa',
        '25 min',
        'Miga en leche; mezclar carne, huevo, ajo, perejil, sal; reposar 15 min en frío.',
        [
          P(
            'Remoja la miga en la leche 5 minutos y escúrrela con la mano.',
            i: ['40 g de miga', '50 ml de leche'],
            w: 'La miga mojada hace las albóndigas tiernas.',
          ),
          P(
            'Mezcla la carne con el huevo, un ajo picado, el perejil, la miga, sal y pimienta, sin amasar de más.',
            i: ['500 g de carne', '1 huevo', '1 ajo', 'perejil'],
            e: 'Amasar mucho las endurece.',
          ),
          P(
            'Fríe una bolita pequeña de la masa durante 2 minutos y pruébala para ajustar la sal.',
            hc: 'No pruebes la carne picada cruda.',
          ),
          P(
            'Tapa el bol y déjalo en la nevera durante 15 minutos.',
            m: 15,
            w: 'Fría se forma mejor y no se deshace.',
            p: 'Mientras tanto, pica la cebolla, la zanahoria y el otro ajo para la salsa.',
          ),
        ],
      ),
      F(
        'Formar y freír',
        '15 min',
        'Bolas de 30-35 g; enharinar; freír en tandas solo para dorar.',
        [
          P(
            'Saca el bol de la nevera: esa masa es la que formas ahora. Con las manos húmedas, forma bolas del tamaño de una nuez (30-35 g).',
            t: 'bolear',
            h: 'Lávate las manos al terminar de bolear y antes de tocar nada más.',
          ),
          P(
            'Pásalas por harina y sacude el sobrante.',
            i: ['harina'],
            t: 'enharinar',
          ),
          P(
            'Fríelas en tandas en aceite caliente, dándoles la vuelta durante 4 minutos.',
            i: ['200 ml de aceite'],
            f: 'Medio-alto',
            m: 4,
            c: 'están doradas por fuera; por dentro aún crudas, se acaban en la salsa.',
            e: 'Muchas a la vez enfrían el aceite y se rompen.',
          ),
          P('Saca las albóndigas a un plato con papel de cocina.'),
        ],
      ),
      F(
        'Salsa',
        '20 min',
        'Pochar cebolla, zanahoria y ajo 10 min; vino 2 min; caldo 10 min; triturar.',
        [
          P(
            'En la cazuela, con 3 cucharadas del aceite de freír, pocha la verdura picada.',
            i: ['1 cebolla', '1 zanahoria', '1 ajo'],
            f: 'Medio',
            m: 10,
            c: 'la cebolla está blanda y empieza a dorarse.',
            t: 'pochar',
          ),
          P(
            'Añade el vino y deja que se evapore el alcohol durante 2 minutos.',
            i: ['100 ml de vino'],
            m: 2,
            c: 'ya no huele a alcohol.',
          ),
          P(
            'Añade el caldo (y el tomate) y cuece durante 10 minutos.',
            i: ['400 ml de caldo'],
            m: 10,
          ),
          P('Tritura la salsa si la quieres fina.'),
        ],
      ),
      F(
        'Guisar',
        '20 min',
        'Albóndigas en la salsa, 15-20 min tapado, moviendo la cazuela.',
        [
          P(
            'Mete las albóndigas en la salsa, tapa y cocina a fuego suave, moviendo la cazuela de vez en cuando durante 18 minutos.',
            f: 'Suave',
            m: 18,
            w: 'En la salsa se terminan de hacer y le dan cuerpo.',
          ),
          P(
            'Parte una por la mitad para comprobar.',
            c: 'el centro no tiene nada de rosa y el jugo sale claro.',
            hc: 'La carne picada siempre bien hecha por dentro.',
          ),
        ],
      ),
    ],
  ),
  G(
    'Arroz con pollo',
    50,
    [
      '320 g de arroz redondo',
      '600 g de contramuslos de pollo troceados',
      '1 pimiento rojo',
      '1 cebolla',
      '2 dientes de ajo',
      '2 tomates maduros (200 g)',
      '1 cdta. de pimentón dulce',
      'Unas hebras de azafrán (o colorante)',
      '1 l de caldo de pollo',
      '4 cdas. de aceite de oliva',
      'Sal al gusto',
    ],
    u: 'Cazuela ancha (o paellera), cazo para el caldo, rallador.',
    o: 'Caldo caliente; 18 min (8 fuerte + 10 suave) sin remover; reposo 5 min.',
    [
      F(
        'Preparar',
        '10 min',
        'Salar el pollo; picar verdura; rallar tomate; calentar caldo.',
        [
          P(
            'Sala el pollo troceado por todos lados.',
            i: ['600 g de pollo'],
            h: 'Tabla y cuchillo solo para el pollo crudo.',
          ),
          P(
            'Pica el pimiento y la cebolla en dados; pica los ajos.',
            i: ['1 pimiento', '1 cebolla', '2 ajos'],
            t: 'picar en dados',
          ),
          P(
            'Ralla los tomates por la parte cortada y tira la piel.',
            i: ['2 tomates'],
          ),
          P(
            'Calienta el caldo con el azafrán hasta que hierva y mantenlo caliente.',
            i: ['1 l de caldo', 'azafrán'],
            w: 'El caldo frío corta la cocción del arroz.',
          ),
        ],
      ),
      F(
        'Dorar y sofreír',
        '25 min',
        'Dorar pollo; sofrito de pimiento y cebolla 8 min, ajo, tomate 10 min; pimentón.',
        [
          P(
            'Dora el pollo en el aceite a fuego medio-alto durante 8 minutos y sácalo.',
            i: ['4 cdas. de aceite'],
            f: 'Medio-alto',
            m: 8,
            c: 'dorado por todos lados.',
            t: 'sellar',
          ),
          P(
            'En la misma grasa, sofríe el pimiento y la cebolla durante 8 minutos.',
            f: 'Medio',
            m: 8,
            c: 'blandos y algo dorados.',
            t: 'sofreír',
          ),
          P(
            'Añade el ajo un minuto y luego el tomate.',
            m: 10,
            c: 'el tomate ha perdido el agua, está más oscuro y el aceite se separa por los bordes.',
            w: 'Un sofrito bien hecho es la base del sabor del arroz.',
          ),
          P(
            'Aparta del fuego, añade el pimentón, remueve y vuelve a poner el pollo.',
            i: ['1 cdta. de pimentón'],
            w: 'Fuera del fuego, para que no se queme.',
          ),
        ],
      ),
      F(
        'Arroz',
        '25 min',
        'Nacarar 1-2 min; caldo caliente; 8 min fuerte + 10 suave sin remover; reposar 5.',
        [
          P(
            'Echa el arroz y remueve durante 2 minutos.',
            i: ['320 g de arroz'],
            m: 2,
            c: 'los granos brillan y están algo transparentes por los bordes.',
            t: 'nacarar',
          ),
          P(
            'Añade el caldo caliente, reparte el arroz y prueba de sal: el caldo debe estar un punto salado. Cuece a fuego vivo durante 8 minutos sin remover.',
            f: 'Fuerte',
            m: 8,
            e: 'A partir de aquí, no remuevas: el arroz suelta almidón y se empasta.',
          ),
          P(
            'Baja a fuego suave y deja que el arroz se haga durante 10 minutos.',
            f: 'Suave',
            m: 10,
            c: 'el caldo se ha absorbido y en la superficie aparecen agujeritos.',
            p: 'Mientras tanto, prepara un paño limpio.',
          ),
          P(
            'Apaga, cubre con el paño y deja reposar durante 5 minutos.',
            m: 5,
            c: 'el grano está hecho con un leve punto en el centro.',
            h: 'Si sobra arroz, a la nevera enseguida y cómelo al día siguiente como mucho.',
          ),
        ],
      ),
    ],
  ),
  G(
    'Filetes de pollo empanados',
    35,
    [
      '600 g de pechuga en 8 filetes finos',
      '2 huevos',
      '100 g de pan rallado',
      '50 g de harina (opcional)',
      'Sal, ajo y perejil al gusto',
      '250 ml de aceite de oliva suave o girasol',
    ],
    u: 'Tres platos hondos, sartén, papel de cocina, film o bolsa para aplanar.',
    o: 'Cadena harina, huevo, pan; aceite a 170-180 °C; sin amontonar.',
    [
      F(
        'Preparar',
        '10 min',
        'Aplanar a 1 cm; salar; montar la cadena harina, huevo y pan.',
        [
          P(
            'Si los filetes son gruesos, aplánalos entre film con el fondo de un cazo hasta 1 cm.',
            i: ['600 g de pechuga'],
            w: 'Grosor igual, cocción igual.',
          ),
          P(
            'Sala los filetes. Pon en fila tres platos: harina; huevos batidos con ajo y perejil; pan rallado.',
            i: ['harina', '2 huevos', 'pan rallado'],
          ),
        ],
      ),
      F(
        'Empanar',
        '10 min',
        'Pasar cada filete por harina, huevo y pan; reposar 10 min.',
        [
          P(
            'Pasa cada filete por harina, luego por huevo y al final por pan, apretando con la palma. Usa una mano para lo seco y otra para el huevo.',
            w: 'Con una mano seca no se te hacen «guantes» de pan.',
            t: 'empanar',
          ),
          P(
            'Déjalos 10 minutos en la nevera.',
            m: 10,
            w: 'El empanado se asienta y no se despega al freír.',
            h: 'Tira el huevo y el pan que sobren: han tocado pollo crudo. Lávate las manos.',
          ),
        ],
      ),
      F(
        'Freír',
        '10 min',
        'Aceite de 2 cm a 170-180 °C; 2-3 min por lado; escurrir en papel.',
        [
          P(
            'Calienta 2 cm de aceite en la sartén.',
            i: ['250 ml de aceite'],
            f: 'Medio-alto',
            c: 'un trozo de pan se dora en 30-40 segundos.',
            e: 'Aceite poco caliente: el empanado se empapa. Demasiado: se quema por fuera y queda crudo dentro.',
            hc: 'Si hay un celíaco, fríe primero sus filetes con pan rallado sin gluten, en aceite limpio.',
          ),
          P(
            'Fríe los filetes de dos en dos, sin amontonar, dándoles la vuelta una vez durante 5 minutos.',
            m: 5,
            c: 'están dorados por igual y, al cortar uno, el centro es blanco y el jugo sale claro.',
            hc: 'Pollo siempre hecho por dentro.',
          ),
          P('Saca los filetes a un plato con papel de cocina.'),
        ],
      ),
    ],
  ),
  G(
    'Mejillones al vapor',
    20,
    ['2 kg de mejillones', '100 ml de agua', '1 hoja de laurel', '1 limón'],
    u: 'Cazuela grande con tapa, cuchillo pequeño, escurridor.',
    o: 'Descartar los rotos o abiertos antes; sacar en cuanto se abran.',
    [
      F(
        'Limpiar',
        '10 min',
        'Lavar, quitar barbas y raspar; tirar los rotos o abiertos.',
        [
          P(
            'Lava los mejillones bajo agua fría. Arranca la barba tirando hacia la punta y raspa las incrustaciones con el cuchillo.',
            i: ['2 kg de mejillones'],
          ),
          P(
            'Tira los que estén rotos y los abiertos que no se cierran al darles un golpecito.',
            w: 'Si no se cierran, el mejillón está muerto.',
            hc: 'Un marisco en mal estado puede intoxicar: ante la duda, fuera.',
          ),
        ],
      ),
      F(
        'Vapor',
        '5 min',
        'Agua y laurel a fuego fuerte; mejillones tapados 3-5 min agitando; sacar los abiertos.',
        [
          P(
            'Pon el agua y el laurel en la cazuela a fuego fuerte hasta que hierva.',
            i: ['100 ml de agua', '1 laurel'],
            f: 'Fuerte',
          ),
          P(
            'Echa los mejillones, tapa y agita la cazuela de vez en cuando durante 4 minutos.',
            m: 4,
            c: 'las conchas se abren y la carne está hinchada y anaranjada.',
            e: 'Si se pasan, quedan gomosos: sácalos según se abran.',
          ),
          P(
            'Sírvelos con limón. Tira los que no se hayan abierto.',
            i: ['1 limón'],
          ),
        ],
      ),
    ],
  ),
];
