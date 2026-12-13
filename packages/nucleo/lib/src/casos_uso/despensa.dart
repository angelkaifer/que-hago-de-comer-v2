import '../aprendizaje/despensa_probable.dart';
import '../dominio/despensa.dart';
import '../dominio/dia.dart';
import '../dominio/ingrediente.dart';
import '../puertos/repositorios.dart';

/// Lo que se sabe hoy de la despensa, listo para mostrar.
class EstadoDespensaHoy {
  /// Crea el estado.
  ///
  /// Args:
  ///   probable: modelo de probabilidad de tener cada ingrediente.
  ///   catalogo: ingredientes base, por id.
  const EstadoDespensaHoy({required this.probable, required this.catalogo});

  /// Modelo de probabilidad.
  final DespensaProbable probable;

  /// Ingredientes base por id.
  final Map<int, IngredienteBase> catalogo;

  /// Indica si todavía no se ha dicho nada de la despensa.
  bool get vacia => probable.conocidos.isEmpty;

  /// Ingredientes conocidos con una certeza dada, por nombre.
  ///
  /// Args:
  ///   certeza: segura, dudosa o falta.
  ///
  /// Returns:
  ///   Los ingredientes base, ordenados por nombre.
  List<IngredienteBase> con(Certeza certeza) => [
    for (final id in probable.conocidos)
      if (probable.certeza(id) == certeza) ?catalogo[id],
  ]..sort((a, b) => a.nombre.compareTo(b.nombre));

  /// Ingredientes marcados a mano como «no tengo» (se acabaron).
  ///
  /// Returns:
  ///   Los ingredientes base, ordenados por nombre.
  List<IngredienteBase> get noTengo => [
    for (final id in probable.conocidos)
      if (probable.articulo(id)?.estado == EstadoDespensa.noTengo)
        ?catalogo[id],
  ]..sort((a, b) => a.nombre.compareTo(b.nombre));

  /// Ingredientes marcados como «siempre hay».
  ///
  /// Returns:
  ///   Los ingredientes base, ordenados por nombre.
  List<IngredienteBase> get siempre => [
    for (final id in probable.conocidos)
      if (probable.articulo(id)?.estado == EstadoDespensa.siempre)
        ?catalogo[id],
  ]..sort((a, b) => a.nombre.compareTo(b.nombre));
}

/// Casos de uso de la despensa: lo que hay en casa sin tener que escanearla.
///
/// La despensa se va sabiendo con gestos de un segundo: qué hay siempre (una
/// vez), lo que se compra (dictado o ticket), una pregunta al día y lo que se
/// cocina. Lo demás lo estima [DespensaProbable].
class GestionarDespensa {
  /// Crea el caso de uso.
  ///
  /// Args:
  ///   despensa: repositorio de la despensa.
  ///   recetas: repositorio de recetas (catálogo de ingredientes base).
  const GestionarDespensa({required this.despensa, required this.recetas});

  /// Despensa.
  final RepositorioDespensa despensa;

  /// Recetas e ingredientes base.
  final RepositorioRecetas recetas;

  /// Calcula lo que probablemente hay hoy.
  ///
  /// Args:
  ///   hoy: día de referencia.
  ///
  /// Returns:
  ///   El estado de la despensa.
  Future<EstadoDespensaHoy> hoy(Dia hoy) async {
    final catalogo = await recetas.ingredientesBase();
    return EstadoDespensaHoy(
      probable: DespensaProbable(
        articulos: await despensa.todo(),
        catalogo: catalogo,
        hoy: hoy,
      ),
      catalogo: {for (final b in catalogo) b.id: b},
    );
  }

  /// Marca ingredientes con un estado.
  ///
  /// Args:
  ///   ids: ingredientes base.
  ///   estado: siempre, tengo o no tengo.
  ///   hoy: día del gesto.
  ///   fuente: de dónde viene el dato.
  Future<void> marcar(
    Iterable<int> ids,
    EstadoDespensa estado,
    Dia hoy, {
    FuenteDespensa fuente = FuenteDespensa.manual,
  }) => despensa.fijar([
    for (final id in ids)
      ArticuloDespensa(baseId: id, estado: estado, fecha: hoy, fuente: fuente),
  ]);

  /// Deja la lista de «siempre hay» exactamente como se indica.
  ///
  /// Lo que deja de ser «siempre» se olvida: a partir de ahí se sabe por
  /// las compras y lo cocinado.
  ///
  /// Args:
  ///   ids: ingredientes que siempre hay en casa.
  ///   hoy: día del gesto.
  Future<void> fijarSiempre(Set<int> ids, Dia hoy) async {
    for (final a in await despensa.todo()) {
      if (a.estado == EstadoDespensa.siempre && !ids.contains(a.baseId)) {
        await despensa.olvidar(a.baseId);
      }
    }
    await marcar(
      ids,
      EstadoDespensa.siempre,
      hoy,
      fuente: FuenteDespensa.arranque,
    );
  }

  /// Apunta una compra escrita, dictada o leída de un ticket.
  ///
  /// Lo que ya era «siempre» se queda como está.
  ///
  /// Args:
  ///   texto: «pollo, tomates y huevos» o las líneas de un ticket.
  ///   hoy: día de la compra.
  ///   ticket: si el texto viene de un ticket leído con OCR.
  ///
  /// Returns:
  ///   Los ingredientes reconocidos, por nombre (vacío si no hubo ninguno).
  Future<List<IngredienteBase>> apuntarCompra(
    String texto,
    Dia hoy, {
    bool ticket = false,
  }) async {
    final catalogo = await recetas.ingredientesBase();
    final ids = ingredientesEnCompra(texto, catalogo);
    final siempre = {
      for (final a in await despensa.todo())
        if (a.estado == EstadoDespensa.siempre) a.baseId,
    };
    await marcar(
      ids.difference(siempre),
      EstadoDespensa.tengo,
      hoy,
      fuente: ticket ? FuenteDespensa.ticket : FuenteDespensa.compra,
    );
    return [
      for (final b in catalogo)
        if (ids.contains(b.id)) b,
    ]..sort((a, b) => a.nombre.compareTo(b.nombre));
  }

  /// Deja la lista de «no tengo» exactamente como se indica.
  ///
  /// Lo marcado se da por acabado: las ideas dejan de darlo por hecho y
  /// puede ir a la lista de la compra. Lo que se desmarca se olvida y
  /// vuelve a saberse por las compras y lo cocinado: es reversible.
  ///
  /// Args:
  ///   ids: ingredientes que no hay en casa.
  ///   hoy: día del gesto.
  Future<void> fijarNoTengo(Set<int> ids, Dia hoy) async {
    for (final a in await despensa.todo()) {
      if (a.estado == EstadoDespensa.noTengo && !ids.contains(a.baseId)) {
        await despensa.olvidar(a.baseId);
      }
    }
    await marcar(ids, EstadoDespensa.noTengo, hoy);
  }

  /// Responde a la pregunta del día («¿Te quedan huevos?»).
  ///
  /// Args:
  ///   id: ingrediente preguntado.
  ///   hay: la respuesta.
  ///   hoy: día de la respuesta.
  Future<void> responder(int id, {required bool hay, required Dia hoy}) =>
      marcar(
        [id],
        hay ? EstadoDespensa.tengo : EstadoDespensa.noTengo,
        hoy,
        fuente: FuenteDespensa.pregunta,
      );

  /// Actualiza la despensa tras cocinar una receta.
  ///
  /// Args:
  ///   recetaId: receta cocinada.
  ///   hoy: día en que se cocinó.
  Future<void> cocinada(int recetaId, Dia hoy) async {
    final receta = await recetas.porId(recetaId);
    final articulos = await despensa.todo();
    // Sin datos de despensa no se aprende nada de lo cocinado: no se
    // inventan existencias de una casa que no ha contado qué tiene.
    if (receta == null || articulos.isEmpty) return;
    final catalogo = await recetas.ingredientesBase();
    final actual = DespensaProbable(
      articulos: articulos,
      catalogo: catalogo,
      hoy: hoy,
    );
    await despensa.fijar(trasCocinar(receta, actual, hoy, catalogo: catalogo));
  }

  /// Olvida lo que se sabe de un ingrediente.
  ///
  /// Args:
  ///   id: ingrediente base.
  Future<void> olvidar(int id) => despensa.olvidar(id);
}
