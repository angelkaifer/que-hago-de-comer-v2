/// Glosario de técnicas de cocina que usan las recetas por nivel.
///
/// Cada técnica explica qué es, cómo saber que está bien hecha y el error
/// típico. Los dibujos viven en la app, con el mismo nombre de técnica.
library;

import 'package:meta/meta.dart';

/// Entrada del glosario.
@immutable
class EntradaGlosario {
  /// Crea la entrada.
  const EntradaGlosario(this.definicion, this.listoCuando, this.error);

  /// Qué es.
  final String definicion;

  /// Cómo saber que está bien hecha.
  final String listoCuando;

  /// Error típico.
  final String error;
}

/// Técnicas del glosario, por nombre en minúsculas.
const glosarioCocina = <String, EntradaGlosario>{
  'a la plancha': EntradaGlosario(
    'Cocinar sobre una superficie muy caliente con muy poca grasa, sin mover la pieza hasta que se despegue sola.',
    'la pieza se despega sola y tiene marcas doradas.',
    'Moverla nada más ponerla: se pega y se rompe.',
  ),
  'asar': EntradaGlosario(
    'Cocinar en el horno con calor seco, sin tapar, hasta que se dore por fuera y se haga por dentro.',
    'está dorado y, al pincharlo en lo más grueso, el jugo sale transparente.',
    'Abrir el horno a cada rato: pierde calor y el asado se alarga.',
  ),
  'bechamel': EntradaGlosario(
    'Cocer la harina en mantequilla y añadir la leche poco a poco, removiendo, hasta que espese.',
    'cubre el dorso de la cuchara y, al pasar el dedo, la marca no se cierra.',
    'Echar la leche fría de golpe: salen grumos.',
  ),
  'bolear': EntradaGlosario(
    'Formar bolas del mismo tamaño haciendo girar la masa entre las palmas.',
    'son redondas, lisas y del tamaño de una nuez.',
    'Apretar mucho: quedan compactas y duras.',
  ),
  'cascar': EntradaGlosario(
    'Cortar la patata a medias y arrancar el trozo haciendo palanca con el cuchillo, para que la superficie quede rugosa.',
    'se oye un chasquido y el trozo tiene un lado irregular.',
    'Cortarla limpia: suelta menos almidón y el caldo queda más ligero.',
  ),
  'cocer a fuego suave': EntradaGlosario(
    'Mantener el guiso con un hervor mínimo, apenas unas burbujas, para que se haga sin romperse.',
    'suben burbujas pequeñas y sueltas, sin borbotones.',
    'Hervor fuerte: la legumbre se pela y la carne queda dura.',
  ),
  'cocer la pasta': EntradaGlosario(
    'Cocer en agua abundante (1 litro por cada 100 g) hirviendo con sal, removiendo al principio.',
    'al morderla está tierna pero ofrece un poco de resistencia (al dente).',
    'Poca agua: se pega y queda pastosa.',
  ),
  'confitar': EntradaGlosario(
    'Cocinar sumergido en grasa abundante a temperatura moderada, sin llegar a freír fuerte.',
    'burbujas pequeñas y lentas alrededor de la patata.',
    'Aceite demasiado caliente: fríe por fuera y queda dura.',
  ),
  'cuajar': EntradaGlosario(
    'Hacer que el huevo pase de líquido a sólido con calor suave.',
    'los bordes están firmes y el centro aún tiembla.',
    'Fuego fuerte todo el rato: se quema por fuera y queda seca.',
  ),
  'dar la vuelta': EntradaGlosario(
    'Girar la tortilla con un plato: plato encima, mano abierta y giro rápido y firme.',
    'la tortilla cae entera en el plato y se desliza de nuevo a la sartén.',
    'Dudar a mitad del giro: se rompe y cae huevo.',
  ),
  'desalar': EntradaGlosario(
    'Tener el bacalao en agua fría dentro de la nevera y cambiar el agua varias veces para quitarle la sal.',
    'un trocito cocido está sabroso, no salado.',
    'Desalarlo fuera de la nevera: se estropea.',
  ),
  'desglasar': EntradaGlosario(
    'Echar un líquido a la cazuela caliente para disolver lo que se ha pegado al fondo.',
    'el fondo queda limpio y el líquido toma color.',
    'Echarlo con la cazuela tibia: lo pegado no se suelta.',
  ),
  'empanar': EntradaGlosario(
    'Pasar por harina, huevo y pan rallado, en ese orden, apretando al final.',
    'el filete está cubierto por igual, sin calvas.',
    'Usar la misma mano para todo: se forman pegotes.',
  ),
  'emulsionar': EntradaGlosario(
    'Unir aceite con un líquido batiendo y añadiendo el aceite en un hilo fino.',
    'el color se aclara y la textura es cremosa.',
    'Echar el aceite de golpe: se separa.',
  ),
  'enharinar': EntradaGlosario(
    'Pasar por harina y sacudir el sobrante.',
    'queda una capa fina, casi transparente.',
    'Dejar mucha harina: se quema en el aceite.',
  ),
  'escaldar': EntradaGlosario(
    'Meter unos segundos en agua hirviendo y pasar enseguida a agua fría, para pelar con facilidad o fijar el color.',
    'la piel se arruga y se suelta sola por el corte en cruz.',
    'Dejarlo mucho tiempo: se cuece y se ablanda.',
  ),
  'escalfar': EntradaGlosario(
    'Cocer un huevo sin cáscara en agua que apenas tiembla, con un chorrito de vinagre.',
    'la clara está blanca y cuajada y la yema se mueve al tocarla.',
    'Agua hirviendo a borbotones: la clara se deshace en hilos.',
  ),
  'freír': EntradaGlosario(
    'Sumergir el alimento en aceite abundante y caliente (170-180 °C) para que se dore por fuera y quede jugoso por dentro.',
    'está dorado por igual y suena un chisporroteo suave y constante.',
    'Echar muchas piezas a la vez: el aceite se enfría y quedan aceitosas.',
  ),
  'gratinar': EntradaGlosario(
    'Dorar la superficie de un plato con el calor de arriba del horno (grill) hasta que forme costra.',
    'la superficie burbujea y tiene manchas doradas.',
    'Irse de la cocina: en un minuto pasa de dorado a quemado.',
  ),
  'juliana': EntradaGlosario(
    'Cortar en tiras finas y largas, del grosor de una cerilla.',
    'las tiras tienen el mismo grosor.',
    'Tiras de distinto grosor: unas se queman y otras quedan crudas.',
  ),
  'ligar': EntradaGlosario(
    'Espesar y unir una salsa moviendo la cazuela en vaivén, o con almidón, gelatina o yema.',
    'la salsa cubre la cuchara y no se separa.',
    'Calentar demasiado una salsa con yema: se corta.',
  ),
  'majar': EntradaGlosario(
    'Machacar en el mortero ajo, perejil, frutos secos o especias hasta hacer una pasta.',
    'queda una pasta sin trozos que se pega a la maza.',
    'Echar el líquido antes de machacar: los trozos se escapan.',
  ),
  'marinar': EntradaGlosario(
    'Dejar el alimento en un adobo (aceite, ácido y especias), tapado y en la nevera, para que tome sabor.',
    'ha pasado el tiempo indicado, siempre en frío.',
    'Marinar fuera de la nevera o reutilizar el adobo crudo como salsa.',
  ),
  'nacarar': EntradaGlosario(
    'Remover el arroz en el sofrito un par de minutos antes del caldo.',
    'el grano brilla y se ve algo transparente por los bordes.',
    'Pasarse: el grano se tuesta y queda duro.',
  ),
  'picar en dados': EntradaGlosario(
    'Cortar en tiras y luego en cubos del mismo tamaño para que se hagan a la vez.',
    'los dados son parecidos entre sí, del tamaño de un garbanzo.',
    'Trozos desiguales: unos se queman antes de que los otros estén hechos.',
  ),
  'pochar': EntradaGlosario(
    'Cocinar a fuego medio-bajo con un poco de grasa hasta que la verdura quede blanda y transparente, sin tomar color.',
    'la cebolla se ve translúcida y se dobla sin romperse.',
    'Fuego alto: se dora por fuera y queda cruda por dentro.',
  ),
  'reducir': EntradaGlosario(
    'Hervir un líquido destapado para que se evapore agua y el sabor se concentre.',
    'la salsa ha bajado y se pega a la cuchara.',
    'Taparla: el vapor vuelve a caer y no reduce.',
  ),
  'rehogar': EntradaGlosario(
    'Remover un ingrediente unos minutos en grasa caliente para que se impregne, sin llegar a freírlo.',
    'brilla y está caliente por todas partes.',
    'Echarlo con el aceite frío: se cuece en vez de rehogarse.',
  ),
  'remojar': EntradaGlosario(
    'Dejar la legumbre en agua fría abundante desde la víspera (8-12 h) para que se hidrate.',
    'ha doblado su tamaño y se parte con la uña.',
    'Poca agua: la legumbre la absorbe y la de arriba queda seca.',
  ),
  'reposar': EntradaGlosario(
    'Dejar el plato fuera del fuego unos minutos antes de servir, para que los jugos o el caldo se asienten.',
    'ha pasado el tiempo indicado y la superficie ya no burbujea.',
    'Servirlo al momento: el arroz queda caldoso o la carne suelta su jugo en el plato.',
  ),
  'saltear': EntradaGlosario(
    'Cocinar trozos pequeños a fuego fuerte y poco tiempo, moviéndolos sin parar para que se doren por fuera y queden tiernos.',
    'tienen puntos dorados y siguen firmes al morderlos.',
    'Llenar demasiado la sartén: se cuecen en su agua en vez de dorarse.',
  ),
  'sellar': EntradaGlosario(
    'Dorar la superficie de la carne a fuego fuerte antes de guisarla.',
    'tiene costra dorada y se despega sola.',
    'Moverla demasiado pronto o llenar la sartén: suelta agua y se cuece.',
  ),
  'sofreír': EntradaGlosario(
    'Freír ligeramente con poco aceite para que el ingrediente tome algo de color y sabor.',
    'los bordes empiezan a dorarse y huele a tostado suave.',
    'Remover sin parar: no llega a dorarse.',
  ),
  'triturar': EntradaGlosario(
    'Pasar por la batidora hasta que no queden trozos.',
    'la crema cae lisa de la cuchara, sin grumos.',
    'Triturar en caliente con el vaso lleno y tapado: el vapor lo hace saltar.',
  ),
  'vapor': EntradaGlosario(
    'Cocinar con el vapor del agua hirviendo, tapado y sin que el alimento toque el agua.',
    'se pincha con facilidad y conserva el color vivo.',
    'Destapar a cada rato: se escapa el vapor y tarda más.',
  ),
};
