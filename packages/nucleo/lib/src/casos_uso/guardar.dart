import '../dominio/comensal.dart';
import '../dominio/gusto.dart';
import '../dominio/ingrediente.dart';
import '../dominio/receta.dart';
import '../puertos/repositorios.dart';

/// Guarda una receta enlazando cada ingrediente con el catálogo.
class GuardarReceta {
  /// Crea el caso de uso.
  const GuardarReceta(this.recetas);

  /// Recetas e ingredientes.
  final RepositorioRecetas recetas;

  /// Guarda la receta.
  ///
  /// Las líneas sin ingrediente base se intentan reconocer por nombre o
  /// sinónimo; si no hay coincidencia se quedan sin base.
  ///
  /// Args:
  ///   receta: receta nueva (id 0) o editada.
  ///
  /// Returns:
  ///   La receta guardada con su id.
  Future<Receta> call(Receta receta) async {
    final catalogo = await recetas.ingredientesBase();
    final lineas = [
      for (final l in receta.ingredientes)
        LineaIngrediente(
          texto: l.texto,
          baseId: l.baseId ?? reconocerIngrediente(l.texto, catalogo),
        ),
    ];
    return recetas.guardar(receta.copiar(ingredientes: lineas));
  }
}

/// Guarda un comensal.
class GuardarComensal {
  /// Crea el caso de uso.
  const GuardarComensal(this.comensales);

  /// Comensales.
  final RepositorioComensales comensales;

  /// Guarda el comensal y lo devuelve con su id.
  Future<Comensal> call(Comensal comensal) => comensales.guardar(comensal);
}

/// Valora una receta o un ingrediente para un comensal.
class Valorar {
  /// Crea el caso de uso.
  const Valorar(this.gustos);

  /// Gustos.
  final RepositorioGustos gustos;

  /// Fija o borra (null) el gusto por una receta.
  Future<void> receta(int comensalId, int recetaId, GustoReceta? gusto) =>
      gustos.fijarPorReceta(comensalId, recetaId, gusto);

  /// Fija o borra (null) el gusto por un ingrediente.
  Future<void> ingrediente(
    int comensalId,
    int baseId,
    GustoIngrediente? gusto,
  ) => gustos.fijarPorIngrediente(comensalId, baseId, gusto);
}
