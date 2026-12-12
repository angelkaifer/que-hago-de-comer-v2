/// Los 14 alérgenos de declaración obligatoria en la UE (Reglamento 1169/2011).
enum Alergeno {
  /// Cereales con gluten.
  gluten('Gluten'),

  /// Crustáceos.
  crustaceos('Crustáceos'),

  /// Huevos.
  huevo('Huevo'),

  /// Pescado.
  pescado('Pescado'),

  /// Cacahuetes.
  cacahuete('Cacahuete'),

  /// Soja.
  soja('Soja'),

  /// Leche y lácteos (incluida la lactosa).
  lacteos('Lácteos'),

  /// Frutos de cáscara.
  frutosCascara('Frutos de cáscara'),

  /// Apio.
  apio('Apio'),

  /// Mostaza.
  mostaza('Mostaza'),

  /// Sésamo.
  sesamo('Sésamo'),

  /// Dióxido de azufre y sulfitos.
  sulfitos('Sulfitos'),

  /// Altramuces.
  altramuces('Altramuces'),

  /// Moluscos.
  moluscos('Moluscos');

  const Alergeno(this.etiqueta);

  /// Nombre para mostrar.
  final String etiqueta;
}
