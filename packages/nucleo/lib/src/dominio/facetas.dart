import 'grupo_plato.dart';
import 'ingrediente.dart';

/// Estilo del plato: cómo lo agrupa una familia al pensar «qué hacemos»
/// (de cuchara, algo italiano, de horno…). Es la faceta visible del
/// recetario y la que más pesa para variar.
enum Estilo {
  /// Legumbres y platos de cuchara.
  cuchara('Cuchara'),

  /// Guisos, estofados y platos en salsa.
  guisos('Guisos y estofados'),

  /// Sopas, cremas y caldos (también fríos).
  sopas('Sopas y cremas'),

  /// Arroces y fideuás.
  arroces('Arroces y fideuás'),

  /// Pasta, pizza y cocina italiana.
  italiana('Italiana y pasta'),

  /// Casera de diario: tortillas, revueltos, fritos y salteados de siempre.
  casera('Casera de diario'),

  /// Horno, asados y gratinados.
  horno('Horno y asados'),

  /// Plancha y platos ligeros.
  plancha('Plancha y ligera'),

  /// Ensaladas y platos fríos.
  ensaladas('Ensaladas y fríos'),

  /// Cocinas de otros países.
  delMundo('Del mundo'),

  /// Para picar y cenas rápidas.
  picar('Para picar y cenas rápidas');

  const Estilo(this.etiqueta);

  /// Texto para mostrar.
  final String etiqueta;
}

/// Técnica principal de cocción. Se usa por dentro para variar (no repetir
/// frito en comida y cena) y como filtro avanzado.
enum Tecnica {
  /// Guisado o estofado.
  guisado('Guisado'),

  /// Cocido o hervido.
  cocido('Cocido'),

  /// Horno.
  horno('Horno'),

  /// Plancha o brasa.
  plancha('Plancha o brasa'),

  /// Frito o rebozado.
  frito('Frito o rebozado'),

  /// Salteado.
  salteado('Salteado'),

  /// Vapor.
  vapor('Vapor'),

  /// En crudo o frío.
  crudo('Crudo o frío');

  const Tecnica(this.etiqueta);

  /// Texto para mostrar.
  final String etiqueta;
}

/// Papel del plato en la comida.
enum Formato {
  /// Plato único: basta con él.
  unico('Plato único'),

  /// Primero.
  primero('Primero'),

  /// Segundo.
  segundo('Segundo'),

  /// Ligero, para una cena o para acompañar.
  ligero('Ligero');

  const Formato(this.etiqueta);

  /// Texto para mostrar.
  final String etiqueta;
}

/// Cultura de la que viene el plato, para filtrar el recetario por la
/// cocina de casa de cada familia.
enum Cultura {
  /// Cocina de España.
  espana('España'),

  /// Cocina de Colombia.
  colombia('Colombia'),

  /// Cocina de Venezuela.
  venezuela('Venezuela'),

  /// Cocina de Ecuador.
  ecuador('Ecuador'),

  /// Cocina de Perú.
  peru('Perú'),

  /// Cocina de Cuba.
  cuba('Cuba'),

  /// Cocina de República Dominicana.
  republicaDominicana('Rep. Dominicana'),

  /// Cocina de México.
  mexico('México'),

  /// Cocina de Argentina.
  argentina('Argentina'),

  /// Cocina de Chile.
  chile('Chile'),

  /// Cocina de Bolivia.
  bolivia('Bolivia'),

  /// Cocina de Marruecos.
  marroqui('Marruecos'),

  /// Cocina de Italia.
  italia('Italia'),

  /// Cocina mediterránea en general.
  mediterranea('Mediterránea'),

  /// Cocinas de otros países.
  internacional('Internacional');

  const Cultura(this.etiqueta);

  /// Texto para mostrar.
  final String etiqueta;

  /// Culturas de Hispanoamérica.
  static const hispanoamerica = {
    Cultura.colombia,
    Cultura.venezuela,
    Cultura.ecuador,
    Cultura.peru,
    Cultura.cuba,
    Cultura.republicaDominicana,
    Cultura.mexico,
    Cultura.argentina,
    Cultura.chile,
    Cultura.bolivia,
  };
}

/// Coste aproximado de los ingredientes de un plato, en tres niveles y
/// sin cifras: los precios cambian por tienda y por semana.
enum Coste {
  /// Despensa barata: legumbre, patata, huevo, conservas.
  barato('Coste bajo'),

  /// Coste de diario.
  medio('Coste medio'),

  /// Para cuando apetece gastar más: pescado, marisco, asados.
  caro('Coste alto');

  const Coste(this.etiqueta);

  /// Texto para mostrar.
  final String etiqueta;
}

/// Presupuesto orientativo de la compra que declara la familia.
///
/// Es opcional y sin cifras: solo ordena las ideas. Con presupuesto
/// ajustado suben los platos de coste bajo y bajan los de coste alto;
/// nunca se descarta un plato solo por su coste, porque un día puede
/// apetecer y la familia decide.
enum PresupuestoCompra {
  /// Conviene mirar el gasto: ideas más baratas primero.
  ajustado,

  /// De diario: el coste alto baja un poco.
  normal,

  /// Sin mirar el gasto al proponer.
  holgado;

  /// Ajuste de puntuación de un plato según su coste aproximado.
  ///
  /// Args:
  ///   coste: coste del plato, o null si no se sabe.
  ///
  /// Returns:
  ///   Puntos a sumar: positivo si encaja con el presupuesto.
  double ajuste(Coste? coste) => switch ((this, coste)) {
    (PresupuestoCompra.ajustado, Coste.barato) => 3,
    (PresupuestoCompra.ajustado, Coste.caro) => -6,
    (PresupuestoCompra.normal, Coste.caro) => -1.5,
    _ => 0,
  };
}

/// Las tres facetas de un plato.
typedef Facetas = ({Estilo? estilo, Tecnica? tecnica, Formato? formato});

/// Palabras del título que delatan un estilo, en orden de prioridad.
const _estilosPorTitulo = <(Estilo, List<String>)>[
  (Estilo.ensaladas, ['ensalada', 'carpaccio', 'tartar', 'ceviche']),
  (
    Estilo.sopas,
    [
      'sopa',
      'crema de',
      'caldo',
      'gazpacho',
      'salmorejo',
      'pure',
      'vichyssoise',
      'ajoblanco',
    ],
  ),
  (Estilo.arroces, ['arroz', 'paella', 'fideua']),
  (
    Estilo.italiana,
    [
      'pasta',
      'espagueti',
      'macarron',
      'tallarin',
      'lasaña',
      'canelon',
      'pizza',
      'risotto',
      'raviol',
      'gnocchi',
      'nocchi',
      'penne',
    ],
  ),
  (
    Estilo.delMundo,
    [
      'curry',
      'wok',
      'fajita',
      'taco',
      'burrito',
      'cuscus',
      'falafel',
      'hummus',
      'sushi',
      'ramen',
      'tres delicias',
      'teriyaki',
      'kebab',
      'shawarma',
      'pad thai',
      'tofu',
    ],
  ),
  (
    Estilo.cuchara,
    [
      'lenteja',
      'garbanzo',
      'alubia',
      'judias pintas',
      'fabada',
      'potaje',
      'cocido',
      'pochas',
      'fabes',
    ],
  ),
  (
    Estilo.guisos,
    [
      'guiso',
      'guisad',
      'estofad',
      'en salsa',
      'albondiga',
      'carrillada',
      'pepitoria',
      'rabo',
      'callos',
      'marinera',
      'vizcaina',
      'en su tinta',
      'salsa verde',
      'ragu',
    ],
  ),
  (
    Estilo.horno,
    [
      'al horno',
      'asad',
      'gratinad',
      'relleno',
      'rellena',
      'quiche',
      'empanada',
      'lasaña',
    ],
  ),
  (
    Estilo.plancha,
    [
      'a la plancha',
      'plancha',
      'a la brasa',
      'parrilla',
      'escalfad',
      'al vapor',
    ],
  ),
  (
    Estilo.picar,
    [
      'tosta',
      'sandwich',
      'croqueta',
      'empanadilla',
      'montadito',
      'pincho',
      'tapa',
      'nachos',
      'boqueron',
    ],
  ),
  (
    Estilo.casera,
    [
      'tortilla',
      'revuelto',
      'huevos',
      'empanad',
      'filete',
      'al ajillo',
      'rebozad',
      'frito',
    ],
  ),
];

/// Palabras (del título y de los pasos) que delatan una técnica.
const _tecnicas = <(Tecnica, List<String>)>[
  (
    Tecnica.crudo,
    [
      'ensalada',
      'gazpacho',
      'salmorejo',
      'ajoblanco',
      'en vinagre',
      'tartar',
      'carpaccio',
      'ceviche',
    ],
  ),
  (Tecnica.vapor, ['al vapor', 'vaporera']),
  (Tecnica.horno, ['horno', 'hornea', 'gratina', 'asado', 'asada']),
  (Tecnica.plancha, ['plancha', 'brasa', 'parrilla', 'grill']),
  (
    Tecnica.frito,
    ['fríe', 'frie', 'freír', 'freir', 'reboza', 'empana', 'tortilla'],
  ),
  (Tecnica.salteado, ['saltea', 'wok', 'revuelto']),
  (
    Tecnica.guisado,
    [
      'guisa',
      'estofa',
      'en salsa',
      'a fuego suave',
      'fuego lento',
      'sofrito',
      'sofríe',
    ],
  ),
  (Tecnica.cocido, ['cuece', 'cocer', 'hierve', 'hervir', 'cocido', 'caldo']),
];

/// Deduce las facetas de un plato que no las trae (importado o escrito a
/// mano) a partir de su título, sus pasos y su grupo. Es una estimación por
/// palabras: el usuario puede corregirla en la receta.
///
/// Args:
///   titulo: título del plato.
///   pasos: pasos de la elaboración.
///   grupo: grupo (base) del plato.
///   minutos: tiempo total.
///
/// Returns:
///   Las facetas deducidas; las que no se pueden deducir quedan a null.
Facetas inferirFacetas({
  required String titulo,
  List<String> pasos = const [],
  GrupoPlato grupo = GrupoPlato.otro,
  int minutos = 30,
}) {
  final t = normalizar(titulo);
  final todo = normalizar('$titulo ${pasos.join(' ')}');
  Estilo? estilo;
  for (final (e, palabras) in _estilosPorTitulo) {
    if (palabras.map(normalizar).any(t.contains)) {
      estilo = e;
      break;
    }
  }
  estilo ??= switch (grupo) {
    GrupoPlato.legumbre => Estilo.cuchara,
    GrupoPlato.arroz => Estilo.arroces,
    GrupoPlato.pasta => Estilo.italiana,
    GrupoPlato.sopa => Estilo.sopas,
    GrupoPlato.huevo => Estilo.casera,
    _ => null,
  };
  Tecnica? tecnica;
  for (final (tec, palabras) in _tecnicas) {
    if (palabras.map(normalizar).any(todo.contains)) {
      tecnica = tec;
      break;
    }
  }
  final formato = switch ((estilo, grupo)) {
    (Estilo.sopas || Estilo.ensaladas, _) => Formato.primero,
    (Estilo.picar, _) => Formato.ligero,
    (Estilo.cuchara || Estilo.arroces || Estilo.italiana, _) => Formato.unico,
    (_, GrupoPlato.carne || GrupoPlato.pescado) => Formato.segundo,
    (_, GrupoPlato.verdura) => Formato.primero,
    _ => minutos <= 20 ? Formato.ligero : null,
  };
  return (estilo: estilo, tecnica: tecnica, formato: formato);
}
