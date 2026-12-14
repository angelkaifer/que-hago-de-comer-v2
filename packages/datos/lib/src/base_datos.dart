import 'package:drift/drift.dart';
import 'package:nucleo/nucleo.dart';

import 'tablas.dart';

part 'base_datos.g.dart';

/// Base de datos SQLite de la app.
///
/// Recibe el ejecutor desde fuera (fichero en el móvil o memoria en pruebas),
/// así este paquete no depende de Flutter.
@DriftDatabase(
  tables: [
    Comensales,
    ComensalAlergenos,
    Dietas,
    DiasEspeciales,
    Recetas,
    RecetaAlergenos,
    RecetaDietas,
    IngredientesBase,
    Ingredientes,
    Pasos,
    GustosReceta,
    GustosIngrediente,
    Restos,
    Sobras,
    Gastos,
    TicketAprendido,
    ListaCompra,
    Comidas,
    ComidaComensales,
    Ajustes,
    Etiquetas,
    RecetaEtiquetas,
    Despensa,
    Senales,
    PropuestasMostradas,
  ],
)
class BaseDatos extends _$BaseDatos {
  /// Abre la base sobre un ejecutor de drift.
  BaseDatos(super.e);

  @override
  int get schemaVersion => 11;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX idx_comidas_fecha ON comidas (fecha)',
      );
      await customStatement(
        'CREATE INDEX idx_ingredientes_base ON ingredientes (base_id)',
      );
      await customStatement(
        'CREATE INDEX idx_senales_fecha ON senales (fecha)',
      );
      await customStatement(
        'CREATE INDEX idx_mostradas_dia ON propuestas_mostradas (dia)',
      );
    },
    onUpgrade: (m, desde, hasta) async {
      if (desde < 2) {
        // Ficha de receta (nota, foto, temporada, versiones), etiquetas y
        // despensa.
        await m.addColumn(recetas, recetas.nota);
        await m.addColumn(recetas, recetas.foto);
        await m.addColumn(recetas, recetas.temporada);
        await m.addColumn(recetas, recetas.versionDe);
        await m.createTable(etiquetas);
        await m.createTable(recetaEtiquetas);
        await m.createTable(despensa);
      }
      if (desde < 3) {
        // Facetas del plato: estilo, técnica y formato.
        await m.addColumn(recetas, recetas.estilo);
        await m.addColumn(recetas, recetas.tecnica);
        await m.addColumn(recetas, recetas.formato);
      }
      if (desde < 4) {
        // Recetas por nivel: guion por fases y nivel de quien cocina.
        await m.addColumn(recetas, recetas.guion);
        await m.addColumn(comensales, comensales.nivelCocina);
      }
      if (desde < 5) {
        // Restos: lo que sobra, con su plazo, y respuestas a «¿ha sobrado?».
        await m.createTable(restos);
        await m.createTable(sobras);
      }
      if (desde < 6) {
        // Compras: gasto por partida, correcciones de tickets y lista.
        await m.createTable(gastos);
        await m.createTable(ticketAprendido);
        await m.createTable(listaCompra);
      }
      if (desde < 7) {
        // Aprendizaje: señales de gusto y propuestas enseñadas.
        await m.createTable(senales);
        await m.createTable(propuestasMostradas);
        await customStatement(
          'CREATE INDEX idx_senales_fecha ON senales (fecha)',
        );
        await customStatement(
          'CREATE INDEX idx_mostradas_dia ON propuestas_mostradas (dia)',
        );
      }
      // Restos: en qué comida o cena se comió (las bases anteriores a la 5
      // ya crean la tabla con la columna).
      if (desde >= 5 && desde < 8) {
        await m.addColumn(restos, restos.comidoEn);
      }
      if (desde < 9) {
        // Cultura, coste aproximado y desayuno/merienda del recetario.
        await m.addColumn(recetas, recetas.cultura);
        await m.addColumn(recetas, recetas.coste);
        await m.addColumn(recetas, recetas.aptaDesayuno);
      }
      if (desde < 10) {
        // Alias locales: otros nombres del plato para el buscador.
        await m.addColumn(recetas, recetas.alias);
      }
      if (desde < 11) {
        // Historial con dos platos por hueco (común + aparte): la
        // unicidad pasa de (fecha, momento) a (fecha, momento, plato).
        await m.alterTable(TableMigration(comidas));
      }
    },
    beforeOpen: (detalles) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
