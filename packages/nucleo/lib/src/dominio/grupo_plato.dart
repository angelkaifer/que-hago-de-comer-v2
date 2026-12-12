/// Familia de un plato, para no repetirla dos días seguidos.
enum GrupoPlato {
  /// Lentejas, garbanzos, alubias…
  legumbre('Legumbre'),

  /// Pasta.
  pasta('Pasta'),

  /// Arroz.
  arroz('Arroz'),

  /// Carne.
  carne('Carne'),

  /// Pescado y marisco.
  pescado('Pescado'),

  /// Huevos y tortillas.
  huevo('Huevo'),

  /// Verduras y ensaladas.
  verdura('Verdura'),

  /// Sopas, cremas y caldos.
  sopa('Sopa o crema'),

  /// Lo que no encaja en otro grupo.
  otro('Otro');

  const GrupoPlato(this.etiqueta);

  /// Nombre para mostrar.
  final String etiqueta;
}

/// De dónde viene una receta.
enum OrigenReceta {
  /// Recetario inicial de la app.
  semilla,

  /// Escrita por el usuario.
  propia,

  /// Importada desde un enlace.
  importada,
}
