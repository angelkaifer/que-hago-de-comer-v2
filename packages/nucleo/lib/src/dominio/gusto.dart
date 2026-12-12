/// Opinión de un comensal sobre una receta. Sin opinión cuenta como indiferente.
enum GustoReceta {
  /// Le encanta: de sus platos favoritos.
  leEncanta,

  /// Le gusta.
  leGusta,

  /// No le gusta.
  noLeGusta;

  /// Si es una opinión a favor («Le encanta» o «Le gusta»).
  bool get gusta => this != noLeGusta;
}

/// Opinión opcional de un comensal sobre un ingrediente.
enum GustoIngrediente {
  /// Le gusta.
  leGusta,

  /// No le gusta: resta puntos.
  noLeGusta,

  /// No lo come: la receta se descarta si come esa persona.
  noLoCome,
}
