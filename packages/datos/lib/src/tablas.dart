import 'package:drift/drift.dart';
import 'package:nucleo/nucleo.dart';

/// Personas para las que se cocina.
@DataClassName('FilaComensal')
class Comensales extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text().withLength(min: 1, max: 60)();
  BoolColumn get activo => boolean().withDefault(const Constant(true))();

  /// Detalle de las recetas cuando cocina; null si no cocina (esquema 4).
  TextColumn get nivelCocina => textEnum<NivelCocina>().nullable()();
  TextColumn get creadoEn => text()();
}

/// Alergias de cada comensal.
class ComensalAlergenos extends Table {
  IntColumn get comensalId =>
      integer().references(Comensales, #id, onDelete: KeyAction.cascade)();
  TextColumn get alergeno => textEnum<Alergeno>()();

  @override
  Set<Column<Object>> get primaryKey => {comensalId, alergeno};
}

/// Dietas que sigue cada comensal.
@DataClassName('FilaDieta')
class Dietas extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get comensalId =>
      integer().references(Comensales, #id, onDelete: KeyAction.cascade)();
  TextColumn get tipo => textEnum<TipoDieta>()();
  TextColumn get flexibilidad => textEnum<Flexibilidad>()();
  BoolColumn get libreFinesSemana =>
      boolean().withDefault(const Constant(false))();

  /// Para programar la dieta con fechas (versión 1.1).
  TextColumn get desde => text().nullable()();
  TextColumn get hasta => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {comensalId, tipo},
  ];
}

/// Días en que las dietas flexibles se relajan.
@DataClassName('FilaDiaEspecial')
class DiasEspeciales extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get fecha => text()();

  /// Comida, cena o null para todo el día.
  TextColumn get momento => textEnum<Momento>().nullable()();
  TextColumn get motivo => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {fecha, momento},
  ];
}

/// Platos que se pueden proponer.
@DataClassName('FilaReceta')
class Recetas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get titulo => text().withLength(min: 1, max: 120)();
  TextColumn get grupo => textEnum<GrupoPlato>()();
  BoolColumn get aptaComida => boolean()();
  BoolColumn get aptaCena => boolean()();
  IntColumn get minutos => integer()();
  IntColumn get raciones => integer()();
  TextColumn get origen => textEnum<OrigenReceta>()();
  TextColumn get urlOrigen => text().nullable().unique()();
  BoolColumn get alergenosRevisados => boolean()();
  BoolColumn get archivada => boolean().withDefault(const Constant(false))();

  /// Nota de la casa (esquema 2).
  TextColumn get nota => text().nullable()();

  /// Fichero de la foto en la carpeta de fotos de la app (esquema 2).
  TextColumn get foto => text().nullable()();

  /// Temporada en la que apetece (esquema 2).
  TextColumn get temporada =>
      textEnum<Temporada>().withDefault(Constant(Temporada.todoElAno.name))();

  /// Receta de la que esta es una versión (esquema 2).
  IntColumn get versionDe => integer().nullable().references(
    Recetas,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Estilo del plato (esquema 3).
  TextColumn get estilo => textEnum<Estilo>().nullable()();

  /// Técnica principal de cocción (esquema 3).
  TextColumn get tecnica => textEnum<Tecnica>().nullable()();

  /// Papel en la comida (esquema 3).
  TextColumn get formato => textEnum<Formato>().nullable()();

  /// Guion por fases en JSON compacto (esquema 4).
  TextColumn get guion => text().nullable()();

  /// Cultura del plato (esquema 9).
  TextColumn get cultura => textEnum<Cultura>().nullable()();

  /// Coste aproximado (esquema 9).
  TextColumn get coste => textEnum<Coste>().nullable()();

  /// Sirve también para desayuno o merienda (esquema 9).
  BoolColumn get aptaDesayuno => boolean().withDefault(const Constant(false))();

  /// Alias locales en JSON (esquema 10): otros nombres del plato.
  TextColumn get alias => text().nullable()();
  TextColumn get creadaEn => text()();
  TextColumn get actualizadaEn => text()();

  @override
  List<String> get customConstraints => [
    'CHECK (apta_comida OR apta_cena)',
    'CHECK (minutos > 0)',
    'CHECK (raciones > 0)',
  ];
}

/// Alérgenos de cada receta.
class RecetaAlergenos extends Table {
  IntColumn get recetaId =>
      integer().references(Recetas, #id, onDelete: KeyAction.cascade)();
  TextColumn get alergeno => textEnum<Alergeno>()();

  @override
  Set<Column<Object>> get primaryKey => {recetaId, alergeno};
}

/// Dietas que cumple cada receta.
class RecetaDietas extends Table {
  IntColumn get recetaId =>
      integer().references(Recetas, #id, onDelete: KeyAction.cascade)();
  TextColumn get tipo => textEnum<TipoDieta>()();

  @override
  Set<Column<Object>> get primaryKey => {recetaId, tipo};
}

/// Catálogo de ingredientes con nombre único.
@DataClassName('FilaIngredienteBase')
class IngredientesBase extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text().unique()();

  /// Sinónimos separados por comas.
  TextColumn get sinonimos => text().withDefault(const Constant(''))();
  BoolColumn get basico => boolean().withDefault(const Constant(false))();
}

/// Líneas de ingredientes de cada receta.
@DataClassName('FilaIngrediente')
class Ingredientes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get recetaId =>
      integer().references(Recetas, #id, onDelete: KeyAction.cascade)();
  IntColumn get orden => integer()();
  TextColumn get texto => text()();
  IntColumn get baseId => integer().nullable().references(
    IngredientesBase,
    #id,
    onDelete: KeyAction.setNull,
  )();
}

/// Pasos de cada receta.
@DataClassName('FilaPaso')
class Pasos extends Table {
  IntColumn get recetaId =>
      integer().references(Recetas, #id, onDelete: KeyAction.cascade)();
  IntColumn get orden => integer()();
  TextColumn get texto => text()();

  @override
  Set<Column<Object>> get primaryKey => {recetaId, orden};
}

/// Gusto de cada comensal por cada receta.
class GustosReceta extends Table {
  IntColumn get comensalId =>
      integer().references(Comensales, #id, onDelete: KeyAction.cascade)();
  IntColumn get recetaId =>
      integer().references(Recetas, #id, onDelete: KeyAction.cascade)();
  TextColumn get valor => textEnum<GustoReceta>()();

  @override
  Set<Column<Object>> get primaryKey => {comensalId, recetaId};
}

/// Gusto opcional de cada comensal por cada ingrediente.
class GustosIngrediente extends Table {
  IntColumn get comensalId =>
      integer().references(Comensales, #id, onDelete: KeyAction.cascade)();
  IntColumn get baseId => integer().references(
    IngredientesBase,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get valor => textEnum<GustoIngrediente>()();

  @override
  Set<Column<Object>> get primaryKey => {comensalId, baseId};
}

/// Historial: qué se comió cada día y momento.
@DataClassName('FilaComida')
class Comidas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get fecha => text()();
  TextColumn get momento => textEnum<Momento>()();
  IntColumn get recetaId =>
      integer().references(Recetas, #id, onDelete: KeyAction.restrict)();
  TextColumn get registradaEn => text()();

  @override
  // Un hueco puede tener dos platos: el común y el aparte de quien
  // no podía comerlo. Único por plato, no por hueco.
  List<Set<Column<Object>>> get uniqueKeys => [
    {fecha, momento, recetaId},
  ];
}

/// Quién comió cada comida.
class ComidaComensales extends Table {
  IntColumn get comidaId =>
      integer().references(Comidas, #id, onDelete: KeyAction.cascade)();
  IntColumn get comensalId =>
      integer().references(Comensales, #id, onDelete: KeyAction.restrict)();

  @override
  Set<Column<Object>> get primaryKey => {comidaId, comensalId};
}

/// Preferencias de la app, clave-valor.
class Ajustes extends Table {
  TextColumn get clave => text()();
  TextColumn get valor => text()();

  @override
  Set<Column<Object>> get primaryKey => {clave};
}

/// Etiquetas propias de las recetas (esquema 2).
@DataClassName('FilaEtiqueta')
class Etiquetas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text().withLength(min: 1, max: 24).unique()();
}

/// Etiquetas de cada receta (esquema 2).
class RecetaEtiquetas extends Table {
  IntColumn get recetaId =>
      integer().references(Recetas, #id, onDelete: KeyAction.cascade)();
  IntColumn get etiquetaId =>
      integer().references(Etiquetas, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {recetaId, etiquetaId};
}

/// Despensa probable de la casa: un dato por ingrediente base (esquema 2).
@DataClassName('FilaDespensa')
class Despensa extends Table {
  IntColumn get baseId => integer().references(
    IngredientesBase,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get estado => textEnum<EstadoDespensa>()();

  /// Día del dato, AAAA-MM-DD.
  TextColumn get fecha => text()();
  TextColumn get fuente => textEnum<FuenteDespensa>()();
  RealColumn get confianza => real()();

  @override
  Set<Column<Object>> get primaryKey => {baseId};

  @override
  List<String> get customConstraints => [
    'CHECK (confianza >= 0 AND confianza <= 1)',
  ];
}

/// Lo que sobró de una comida (esquema 5).
@DataClassName('FilaResto')
class Restos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get recetaId =>
      integer().references(Recetas, #id, onDelete: KeyAction.cascade)();
  RealColumn get raciones => real()();
  TextColumn get lugar => textEnum<LugarResto>()();

  /// AAAA-MM-DD.
  TextColumn get guardadoEl => text()();

  /// AAAA-MM-DD.
  TextColumn get caducaEl => text()();
  BoolColumn get buscado => boolean().withDefault(const Constant(false))();
  TextColumn get estado => textEnum<EstadoResto>()();

  /// AAAA-MM-DD.
  TextColumn get cerradoEl => text().nullable()();

  /// Comida o cena en que se comió (esquema 8).
  TextColumn get comidoEn => textEnum<Momento>().nullable()();
}

/// Respuestas a «¿ha sobrado?», también las de «nada» (esquema 5).
@DataClassName('FilaSobra')
class Sobras extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get recetaId =>
      integer().references(Recetas, #id, onDelete: KeyAction.cascade)();

  /// AAAA-MM-DD.
  TextColumn get dia => text()();
  TextColumn get cantidad => textEnum<CantidadResto>()();
  BoolColumn get buscado => boolean().withDefault(const Constant(false))();
}

/// Gasto de la casa: compras de tickets y mermas (esquema 6).
@DataClassName('FilaGasto')
class Gastos extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// AAAA-MM-DD.
  TextColumn get dia => text()();
  TextColumn get texto => text()();
  TextColumn get categoria => textEnum<CategoriaGasto>()();
  RealColumn get importe => real()();
  TextColumn get tipo => textEnum<TipoGasto>()();
  IntColumn get baseId => integer().nullable().references(
    IngredientesBase,
    #id,
    onDelete: KeyAction.setNull,
  )();
}

/// Cómo clasificó la casa cada línea de ticket (esquema 6).
@DataClassName('FilaTicketAprendido')
class TicketAprendido extends Table {
  TextColumn get clave => text()();
  TextColumn get destino => textEnum<DestinoLinea>()();
  TextColumn get categoria => textEnum<CategoriaGasto>()();

  @override
  Set<Column<Object>> get primaryKey => {clave};
}

/// Lista de la compra (esquema 6).
@DataClassName('FilaListaCompra')
class ListaCompra extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get texto => text()();
  TextColumn get seccion => textEnum<CategoriaGasto>()();
  TextColumn get origen => textEnum<OrigenLista>()();
  BoolColumn get comprado => boolean().withDefault(const Constant(false))();
  IntColumn get baseId => integer().nullable().references(
    IngredientesBase,
    #id,
    onDelete: KeyAction.setNull,
  )();
}

/// Señales de gusto que deja cada gesto (esquema 7).
@DataClassName('FilaSenal')
class Senales extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get comensalId =>
      integer().references(Comensales, #id, onDelete: KeyAction.cascade)();
  IntColumn get recetaId =>
      integer().references(Recetas, #id, onDelete: KeyAction.cascade)();
  TextColumn get tipo => textEnum<TipoSenal>()();

  /// AAAA-MM-DD.
  TextColumn get fecha => text()();
}

/// Propuestas enseñadas en cada ronda (esquema 7).
@DataClassName('FilaMostrada')
class PropuestasMostradas extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// AAAA-MM-DD.
  TextColumn get dia => text()();
  TextColumn get momento => textEnum<Momento>()();
  IntColumn get recetaId =>
      integer().references(Recetas, #id, onDelete: KeyAction.cascade)();
  IntColumn get posicion => integer()();
  IntColumn get ronda => integer().withDefault(const Constant(1))();
  BoolColumn get paraProbar => boolean().withDefault(const Constant(false))();
  RealColumn get cansancio => real().withDefault(const Constant(0))();
  BoolColumn get elegida => boolean().withDefault(const Constant(false))();
}
