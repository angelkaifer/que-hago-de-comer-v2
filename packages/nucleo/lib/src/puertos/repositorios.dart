import '../aprendizaje/aprendizaje.dart';
import '../aprendizaje/senal.dart';
import '../dominio/comensal.dart';
import '../dominio/comida.dart';
import '../dominio/compras.dart';
import '../dominio/despensa.dart';
import '../dominio/dia.dart';
import '../dominio/dieta.dart';
import '../dominio/gusto.dart';
import '../dominio/ingrediente.dart';
import '../dominio/momento.dart';
import '../dominio/receta.dart';
import '../dominio/restos.dart';

/// Acceso a los comensales.
abstract interface class RepositorioComensales {
  /// Devuelve los comensales, solo los activos si [soloActivos].
  Future<List<Comensal>> todos({bool soloActivos = true});

  /// Guarda un comensal nuevo (id 0) o existente y lo devuelve con su id.
  Future<Comensal> guardar(Comensal comensal);
}

/// Acceso a las recetas y al catálogo de ingredientes.
abstract interface class RepositorioRecetas {
  /// Devuelve las recetas, incluidas las archivadas si [conArchivadas].
  Future<List<Receta>> todas({bool conArchivadas = false});

  /// Devuelve una receta o null si no existe.
  Future<Receta?> porId(int id);

  /// Devuelve la receta importada desde [url], o null.
  Future<Receta?> porUrl(String url);

  /// Guarda una receta nueva (id 0) o existente y la devuelve con su id.
  Future<Receta> guardar(Receta receta);

  /// Devuelve el catálogo de ingredientes base.
  Future<List<IngredienteBase>> ingredientesBase();
}

/// Acceso a los gustos por receta y por ingrediente.
abstract interface class RepositorioGustos {
  /// Gustos por (comensalId, recetaId).
  Future<Map<(int, int), GustoReceta>> porReceta();

  /// Gustos por (comensalId, ingredienteBaseId).
  Future<Map<(int, int), GustoIngrediente>> porIngrediente();

  /// Fija o borra (null) el gusto de un comensal por una receta.
  Future<void> fijarPorReceta(int comensalId, int recetaId, GustoReceta? gusto);

  /// Fija o borra (null) el gusto de un comensal por un ingrediente.
  Future<void> fijarPorIngrediente(
    int comensalId,
    int baseId,
    GustoIngrediente? gusto,
  );
}

/// Acceso al historial de comidas y a los días especiales.
abstract interface class RepositorioComidas {
  /// Comidas entre dos días, ambos incluidos.
  Future<List<Comida>> entre(Dia desde, Dia hasta);

  /// Comida apuntada en un día y momento, o null.
  Future<Comida?> en(Dia dia, Momento momento);

  /// Última fecha en que se cocinó cada receta.
  Future<Map<int, Dia>> ultimaVezPorReceta();

  /// Apunta la comida; sustituye la que hubiera en ese día y momento.
  Future<void> guardar(Comida comida);

  /// Añade otro plato al mismo día y momento sin borrar los demás:
  /// el común y el aparte de quien no podía comerlo conviven en el
  /// historial. Si ese plato ya estaba en el hueco, lo sustituye.
  Future<void> anadir(Comida comida);

  /// Borra un plato concreto de un hueco, sin tocar los demás.
  Future<void> borrarPlato(Dia dia, Momento momento, int recetaId);

  /// Borra la comida apuntada en un hueco, si la hay.
  ///
  /// Args:
  ///   dia: día de la comida.
  ///   momento: comida o cena.
  Future<void> borrar(Dia dia, Momento momento);

  /// Días especiales desde un día en adelante.
  Future<List<DiaEspecial>> diasEspecialesDesde(Dia desde);

  /// Guarda un día especial; sustituye el del mismo día y momento.
  Future<void> guardarDiaEspecial(DiaEspecial dia);

  /// Quita la marca de día especial.
  ///
  /// Args:
  ///   dia: día marcado.
  ///   momento: comida o cena concreta, o null para el día entero.
  Future<void> borrarDiaEspecial(Dia dia, Momento? momento);
}

/// Despensa de la casa.
abstract interface class RepositorioDespensa {
  /// Todo lo guardado, un artículo por ingrediente base.
  Future<List<ArticuloDespensa>> todo();

  /// Guarda o reemplaza artículos.
  ///
  /// Args:
  ///   articulos: artículos a guardar.
  Future<void> fijar(Iterable<ArticuloDespensa> articulos);

  /// Olvida lo que se sabe de un ingrediente.
  ///
  /// Args:
  ///   baseId: ingrediente base.
  Future<void> olvidar(int baseId);
}

/// Restos de comida y respuestas a «¿ha sobrado?».
abstract interface class RepositorioRestos {
  /// Todos los restos, del más antiguo al más reciente.
  Future<List<Resto>> todos();

  /// Guarda un resto nuevo o actualiza uno existente.
  ///
  /// Args:
  ///   resto: resto a guardar.
  ///
  /// Returns:
  ///   El resto con su id.
  Future<Resto> guardar(Resto resto);

  /// Anota la respuesta a «¿ha sobrado?» de una receta cocinada.
  ///
  /// Args:
  ///   recetaId: receta cocinada.
  ///   dia: día en que se cocinó.
  ///   cantidad: cuánto sobró.
  ///   buscado: se hizo de más a propósito.
  Future<void> anotarSobra(
    int recetaId,
    Dia dia,
    CantidadResto cantidad, {
    bool buscado = false,
  });

  /// Si sobró sin buscarlo, por cada vez que se respondió para una receta.
  ///
  /// Args:
  ///   recetaId: receta.
  ///
  /// Returns:
  ///   De la respuesta más antigua a la más reciente.
  Future<List<bool>> sobrasDe(int recetaId);
}

/// Gasto, correcciones de tickets y lista de la compra.
abstract interface class RepositorioCompras {
  /// Todos los gastos apuntados.
  Future<List<Gasto>> gastos();

  /// Apunta gastos nuevos.
  ///
  /// Args:
  ///   gastos: compras o mermas.
  Future<void> anotarGastos(Iterable<Gasto> gastos);

  /// Correcciones de tickets anteriores, por [claveTicket].
  Future<Map<String, Aprendido>> aprendido();

  /// Recuerda cómo clasificó la casa una línea de ticket.
  ///
  /// Args:
  ///   clave: [claveTicket] de la línea.
  ///   destino: si cuenta como gasto.
  ///   categoria: partida.
  Future<void> aprender(
    String clave,
    DestinoLinea destino,
    CategoriaGasto categoria,
  );

  /// La lista de la compra.
  Future<List<ArticuloLista>> lista();

  /// Guarda un artículo nuevo o cambiado.
  ///
  /// Args:
  ///   articulo: artículo.
  Future<void> guardarArticulo(ArticuloLista articulo);

  /// Borra un artículo.
  ///
  /// Args:
  ///   id: artículo.
  Future<void> borrarArticulo(int id);
}

/// Señales de gusto implícitas y propuestas enseñadas.
abstract interface class RepositorioSenales {
  /// Señales guardadas desde un día.
  ///
  /// Args:
  ///   desde: primer día.
  Future<List<Senal>> senales({required Dia desde});

  /// Borra el «hoy no» de una receta ese día (deshacer el gesto).
  Future<void> borrarHoyNo(int recetaId, Dia dia);

  /// Guarda señales nuevas.
  ///
  /// Args:
  ///   senales: señales.
  Future<void> anotar(Iterable<Senal> senales);

  /// Propuestas enseñadas desde un día.
  ///
  /// Args:
  ///   desde: primer día.
  Future<List<PropuestaMostrada>> mostradas({required Dia desde});

  /// Guarda propuestas enseñadas.
  ///
  /// Args:
  ///   mostradas: propuestas de una ronda.
  Future<void> anotarMostradas(Iterable<PropuestaMostrada> mostradas);

  /// Marca como elegida la última vez que se enseñó una receta ese día.
  ///
  /// Args:
  ///   dia: día.
  ///   momento: comida o cena.
  ///   recetaId: receta elegida.
  ///
  /// Returns:
  ///   true si estaba entre las enseñadas.
  Future<bool> marcarElegida(Dia dia, Momento momento, int recetaId);
}
