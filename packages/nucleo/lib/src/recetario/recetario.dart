import '../aprendizaje/aprendizaje.dart';
import '../aprendizaje/despensa_probable.dart';
import '../dominio/alergeno.dart';
import '../dominio/comensal.dart';
import '../dominio/dia.dart';
import '../dominio/dieta.dart';
import '../dominio/gusto.dart';
import '../dominio/ingrediente.dart';
import '../dominio/receta.dart';

/// Minutos hasta los que una receta se considera rápida.
const minutosRapida = 30;

/// Días sin hacer una receta para que cuente como «hace tiempo».
const diasHaceTiempo = 30;

/// Cobertura de despensa a partir de la cual «se puede hacer con lo que hay».
const coberturaConLoQueHay = 0.75;

/// Filtros rápidos del recetario.
enum FiltroRecetario {
  /// Sin alérgenos de nadie ni choque con dietas estrictas.
  aptasParaTodos('Aptas para todos'),

  /// Le gusta a alguien y a nadie le disgusta.
  gustanATodos('Gustan a todos'),

  /// No se ha hecho en el último mes (o nunca).
  haceTiempo('Hace tiempo que no coméis'),

  /// La despensa cubre casi todo.
  conLoQueHay('Con lo que hay en casa'),

  /// Sin gluten según los ingredientes apuntados.
  sinGluten('Sin gluten'),

  /// Vegana según los ingredientes apuntados.
  vegana('Vegana'),

  /// Vegetariana según los ingredientes apuntados.
  vegetariana('Vegetariana'),

  /// Sin cerdo según los ingredientes apuntados.
  sinCerdo('Sin cerdo');

  const FiltroRecetario(this.etiqueta);

  /// Texto para mostrar.
  final String etiqueta;
}

/// Orden del recetario.
enum OrdenRecetario {
  /// Por título.
  alfabetico('Alfabéticamente', ascendentePorDefecto: true),

  /// Por lo que se cree que gustará a la familia: gustos marcados de los
  /// comensales activos.
  gustarMas('Creemos que podría gustarle más', ascendentePorDefecto: false),

  /// Por minutos de elaboración.
  tiempo('Tiempo de elaboración', ascendentePorDefecto: false);

  const OrdenRecetario(this.etiqueta, {required this.ascendentePorDefecto});

  /// Texto para mostrar.
  final String etiqueta;

  /// Sentido con el que se elige: de la A a la Z en el alfabético; de más
  /// a menos en los demás.
  final bool ascendentePorDefecto;
}

/// Tope de días sin comerla que cuenta para «hace tiempo que no coméis»;
/// una receta nunca hecha cuenta como este tope.
const diasOlvidoMaximo = 90;

/// Lo que se muestra de una receta en la tarjeta del recetario.
class FichaRecetario {
  /// Crea la ficha.
  ///
  /// Args:
  ///   receta: la receta.
  ///   gustan: quienes la marcaron como «le gusta».
  ///   noGustan: quienes la marcaron como «no le gusta».
  ///   ultimaVez: última vez que se comió, o null si nunca.
  ///   choques: comensal → alérgenos de la receta que no puede tomar.
  ///   dietasRotas: comensales con dieta estricta que la receta no cumple.
  ///   cobertura: parte de los ingredientes que probablemente hay (0..1), o
  ///     null si no se sabe nada de la despensa.
  ///   faltan: ingredientes que probablemente no hay.
  ///   afinidad: afinidad media aprendida de los comensales (−1..1), o null
  ///     si no se aprende.
  const FichaRecetario({
    required this.receta,
    this.gustan = const [],
    this.noGustan = const [],
    this.ultimaVez,
    this.choques = const {},
    this.dietasRotas = const [],
    this.cobertura,
    this.faltan = const [],
    this.afinidad,
  });

  /// Receta.
  final Receta receta;

  /// Nombres de quienes la marcaron como «le gusta».
  final List<String> gustan;

  /// Nombres de quienes la marcaron como «no le gusta».
  final List<String> noGustan;

  /// Última vez que se comió.
  final Dia? ultimaVez;

  /// Alérgenos que impiden a cada comensal comerla.
  final Map<String, Set<Alergeno>> choques;

  /// Comensales cuya dieta estricta no cumple.
  final List<String> dietasRotas;

  /// Cobertura de la despensa.
  final double? cobertura;

  /// Ingredientes que probablemente faltan, por nombre.
  final List<String> faltan;

  /// Afinidad media aprendida de los comensales activos.
  final double? afinidad;

  /// Indica si la puede comer toda la familia.
  bool get aptaParaTodos =>
      choques.isEmpty && dietasRotas.isEmpty && receta.alergenosRevisados;

  /// Días desde la última vez, o null si nunca se ha hecho.
  ///
  /// Args:
  ///   hoy: día de referencia.
  ///
  /// Returns:
  ///   Los días transcurridos.
  int? diasDesde(Dia hoy) =>
      ultimaVez == null ? null : hoy.diasDesde(ultimaVez!);

  /// Cuánto gusta a los comensales activos, de -1 (a todos los que opinan
  /// les disgusta) a 1 (a todos les gusta); 0 si nadie ha opinado.
  ///
  /// Con aprendizaje manda la afinidad media, que ya incluye las opiniones
  /// y lo deducido de recetas parecidas.
  double get gusto {
    if (afinidad case final a?) return a.clamp(-1, 1).toDouble();
    final opinan = gustan.length + noGustan.length;
    return opinan == 0 ? 0 : (gustan.length - noGustan.length) / opinan;
  }

  /// Puntuación de «hace tiempo que no coméis»: los días sin comerla (hasta
  /// [diasOlvidoMaximo]) multiplicados por un factor de 0,5 a 1,5 según lo
  /// que gusta. Así sale antes un plato querido olvidado que uno que no
  /// gusta y lleva el mismo tiempo sin hacerse.
  ///
  /// Args:
  ///   hoy: día de referencia.
  ///
  /// Returns:
  ///   La puntuación; mayor, más recomendable recuperarla.
  double olvido(Dia hoy) {
    final dias = diasDesde(hoy) ?? diasOlvidoMaximo;
    return (dias > diasOlvidoMaximo ? diasOlvidoMaximo : dias) *
        (1 + gusto / 2);
  }

  /// Indica si cumple un filtro.
  ///
  /// Args:
  ///   filtro: filtro rápido.
  ///   hoy: día de referencia.
  ///
  /// Returns:
  ///   true si la receta pasa el filtro.
  bool cumple(FiltroRecetario filtro, Dia hoy) => switch (filtro) {
    FiltroRecetario.aptasParaTodos => aptaParaTodos,
    FiltroRecetario.gustanATodos => gustan.isNotEmpty && noGustan.isEmpty,
    FiltroRecetario.haceTiempo =>
      (diasDesde(hoy) ?? diasHaceTiempo) >= diasHaceTiempo,
    FiltroRecetario.conLoQueHay => (cobertura ?? 0) >= coberturaConLoQueHay,
    // Dietas directas: manda lo apuntado en la receta (dietas que
    // cumple) y, de refuerzo, los alérgenos apuntados no pueden
    // contradecirla. Es «según los ingredientes apuntados», nunca una
    // garantía sobre el producto que se compre.
    FiltroRecetario.sinGluten =>
      receta.dietasQueCumple.contains(TipoDieta.sinGluten) &&
          !receta.alergenos.contains(Alergeno.gluten),
    FiltroRecetario.vegana =>
      receta.dietasQueCumple.contains(TipoDieta.vegana) &&
          receta.alergenos.intersection(const {
            Alergeno.huevo,
            Alergeno.lacteos,
            Alergeno.pescado,
            Alergeno.crustaceos,
            Alergeno.moluscos,
          }).isEmpty,
    FiltroRecetario.vegetariana =>
      receta.dietasQueCumple.contains(TipoDieta.vegetariana) &&
          receta.alergenos.intersection(const {
            Alergeno.pescado,
            Alergeno.crustaceos,
            Alergeno.moluscos,
          }).isEmpty,
    FiltroRecetario.sinCerdo => receta.dietasQueCumple.contains(
      TipoDieta.sinCerdo,
    ),
  };
}

/// Prepara las fichas del recetario cruzando recetas, familia, gustos,
/// historial y despensa.
///
/// Args:
///   recetas: recetas visibles.
///   comensales: comensales activos.
///   gustos: gusto por (comensalId, recetaId).
///   ultimaVez: última comida por receta.
///   despensa: despensa probable, o null si no se usa.
///   catalogo: ingredientes base (para nombrar lo que falta).
///   hoy: día de referencia (dietas vigentes).
///   aprendizaje: afinidades aprendidas; quien no opinó pero tiene afinidad
///     alta (≥ 0,5) cuenta como «le gusta».
///
/// Returns:
///   Una ficha por receta, en el mismo orden.
List<FichaRecetario> fichasRecetario({
  required List<Receta> recetas,
  required List<Comensal> comensales,
  Map<(int, int), GustoReceta> gustos = const {},
  Map<int, Dia> ultimaVez = const {},
  DespensaProbable? despensa,
  Iterable<IngredienteBase> catalogo = const [],
  required Dia hoy,
  Aprendizaje? aprendizaje,
}) {
  final nombres = {for (final b in catalogo) b.id: b.nombre};
  final conDespensa = despensa != null && despensa.conocidos.isNotEmpty;
  return [
    for (final r in recetas)
      FichaRecetario(
        receta: r,
        gustan: [
          for (final c in comensales)
            if (gustos[(c.id, r.id)]?.gusta ??
                (aprendizaje != null &&
                    aprendizaje.modelo.afinidad(c.id, r.id) >= 0.5))
              c.nombre,
        ],
        noGustan: [
          for (final c in comensales)
            if (gustos[(c.id, r.id)] == GustoReceta.noLeGusta) c.nombre,
        ],
        ultimaVez: ultimaVez[r.id],
        choques: {
          for (final c in comensales)
            if (c.alergenos.intersection(r.alergenos) case final comunes
                when comunes.isNotEmpty)
              c.nombre: comunes,
        },
        dietasRotas: [
          for (final c in comensales)
            if (c.dietas.any(
              (d) =>
                  d.vigenteEn(hoy) &&
                  d.flexibilidad == Flexibilidad.estricta &&
                  !r.dietasQueCumple.contains(d.tipo),
            ))
              c.nombre,
        ],
        cobertura: conDespensa ? despensa.cobertura(r) : null,
        faltan: conDespensa
            ? [for (final b in despensa.faltan(r)) ?nombres[b]]
            : const [],
        afinidad: aprendizaje == null || comensales.isEmpty
            ? null
            : comensales
                      .map((c) => aprendizaje.modelo.afinidad(c.id, r.id))
                      .fold(0.0, (a, b) => a + b) /
                  comensales.length,
      ),
  ];
}

/// Filtra y ordena las fichas del recetario.
///
/// Con el filtro «hace tiempo que no coméis» activo manda su puntuación
/// ([FichaRecetario.olvido]) y el orden elegido solo desempata.
///
/// Args:
///   fichas: fichas preparadas con [fichasRecetario].
///   filtros: filtros rápidos activos (se combinan con «y»).
///   orden: criterio de orden.
///   ascendente: sentido del orden; por defecto, el del criterio.
///   hoy: día de referencia.
///
/// Returns:
///   Las fichas que pasan todos los filtros, ordenadas; a igualdad, por
///   título.
List<FichaRecetario> filtrarRecetario(
  List<FichaRecetario> fichas, {
  Set<FiltroRecetario> filtros = const {},
  OrdenRecetario orden = OrdenRecetario.alfabetico,
  bool? ascendente,
  required Dia hoy,
}) {
  final lista = [
    for (final f in fichas)
      if (filtros.every((filtro) => f.cumple(filtro, hoy))) f,
  ];
  final sentido = (ascendente ?? orden.ascendentePorDefecto) ? 1 : -1;
  int titulo(FichaRecetario a, FichaRecetario b) =>
      normalizar(a.receta.titulo).compareTo(normalizar(b.receta.titulo));
  int criterio(FichaRecetario a, FichaRecetario b) => switch (orden) {
    OrdenRecetario.alfabetico => titulo(a, b),
    OrdenRecetario.gustarMas => a.gusto.compareTo(b.gusto),
    OrdenRecetario.tiempo => a.receta.minutos.compareTo(b.receta.minutos),
  };
  final porOlvido = filtros.contains(FiltroRecetario.haceTiempo);
  return lista..sort((a, b) {
    if (porOlvido) {
      final o = b.olvido(hoy).compareTo(a.olvido(hoy));
      if (o != 0) return o;
    }
    final c = sentido * criterio(a, b);
    return c != 0 ? c : titulo(a, b);
  });
}

/// Recetas que contienen todos los ingredientes buscados.
///
/// Sirve para «¿qué hago con calabacín y huevos?»: cada término se busca en
/// el catálogo (con sinónimos) y, si no está, en el texto de las líneas.
///
/// Args:
///   recetas: recetas donde buscar.
///   terminos: ingredientes escritos por el usuario.
///   catalogo: ingredientes base.
///
/// Returns:
///   Las recetas que los tienen todos.
List<Receta> conIngredientes(
  List<Receta> recetas,
  List<String> terminos,
  Iterable<IngredienteBase> catalogo,
) {
  final buscados = [
    for (final t in terminos.map(normalizar).where((t) => t.trim().isNotEmpty))
      (texto: t.trim(), base: reconocerIngrediente(t, catalogo)),
  ];
  return [
    for (final r in recetas)
      if (buscados.every(
        (b) =>
            (b.base != null && r.bases.contains(b.base)) ||
            r.ingredientes.any((l) => normalizar(l.texto).contains(b.texto)),
      ))
        r,
  ];
}
