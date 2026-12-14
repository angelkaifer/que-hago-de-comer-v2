import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:nucleo/nucleo.dart';

import 'base_datos.dart';

/// Marca de tiempo UTC en ISO 8601, para columnas `*_en`.
typedef MarcaTiempo = String Function();

String _marcaAhora() => DateTime.now().toUtc().toIso8601String();

/// Comensales en SQLite.
class RepositorioComensalesSql implements RepositorioComensales {
  /// Crea el repositorio.
  RepositorioComensalesSql(this._db, [this._marca = _marcaAhora]);

  final BaseDatos _db;
  final MarcaTiempo _marca;

  @override
  Future<List<Comensal>> todos({bool soloActivos = true}) async {
    final consulta = _db.select(_db.comensales)
      ..orderBy([(c) => OrderingTerm(expression: c.id)]);
    if (soloActivos) consulta.where((c) => c.activo.equals(true));
    final filas = await consulta.get();
    final alergias = await _db.select(_db.comensalAlergenos).get();
    final dietas = await _db.select(_db.dietas).get();
    return [
      for (final f in filas)
        Comensal(
          id: f.id,
          nombre: f.nombre,
          activo: f.activo,
          nivelCocina: f.nivelCocina,
          alergenos: {
            for (final a in alergias)
              if (a.comensalId == f.id) a.alergeno,
          },
          dietas: [
            for (final d in dietas)
              if (d.comensalId == f.id)
                Dieta(
                  tipo: d.tipo,
                  flexibilidad: d.flexibilidad,
                  libreFinesDeSemana: d.libreFinesSemana,
                  desde: d.desde == null ? null : Dia.parse(d.desde!),
                  hasta: d.hasta == null ? null : Dia.parse(d.hasta!),
                ),
          ],
        ),
    ];
  }

  @override
  Future<Comensal> guardar(Comensal comensal) => _db.transaction(() async {
    final id = comensal.id == 0
        ? await _db
              .into(_db.comensales)
              .insert(
                ComensalesCompanion.insert(
                  nombre: comensal.nombre,
                  activo: Value(comensal.activo),
                  nivelCocina: Value(comensal.nivelCocina),
                  creadoEn: _marca(),
                ),
              )
        : comensal.id;
    if (comensal.id != 0) {
      await (_db.update(_db.comensales)..where((c) => c.id.equals(id))).write(
        ComensalesCompanion(
          nombre: Value(comensal.nombre),
          activo: Value(comensal.activo),
          nivelCocina: Value(comensal.nivelCocina),
        ),
      );
    }
    await (_db.delete(
      _db.comensalAlergenos,
    )..where((a) => a.comensalId.equals(id))).go();
    await (_db.delete(_db.dietas)..where((d) => d.comensalId.equals(id))).go();
    await _db.batch((b) {
      b.insertAll(_db.comensalAlergenos, [
        for (final a in comensal.alergenos)
          ComensalAlergenosCompanion.insert(comensalId: id, alergeno: a),
      ]);
      b.insertAll(_db.dietas, [
        for (final d in comensal.dietas)
          DietasCompanion.insert(
            comensalId: id,
            tipo: d.tipo,
            flexibilidad: d.flexibilidad,
            libreFinesSemana: Value(d.libreFinesDeSemana),
            desde: Value(d.desde?.iso),
            hasta: Value(d.hasta?.iso),
          ),
      ]);
    });
    return comensal.copiar(id: id);
  });
}

/// Recetas e ingredientes base en SQLite.
class RepositorioRecetasSql implements RepositorioRecetas {
  /// Crea el repositorio.
  RepositorioRecetasSql(this._db, [this._marca = _marcaAhora]);

  final BaseDatos _db;
  final MarcaTiempo _marca;

  @override
  Future<List<Receta>> todas({bool conArchivadas = false}) async {
    final consulta = _db.select(_db.recetas)
      ..orderBy([(r) => OrderingTerm(expression: r.titulo)]);
    if (!conArchivadas) consulta.where((r) => r.archivada.equals(false));
    return _completar(await consulta.get());
  }

  @override
  Future<Receta?> porId(int id) async {
    final filas = await (_db.select(
      _db.recetas,
    )..where((r) => r.id.equals(id))).get();
    final recetas = await _completar(filas);
    return recetas.firstOrNull;
  }

  @override
  Future<Receta?> porUrl(String url) async {
    final filas = await (_db.select(
      _db.recetas,
    )..where((r) => r.urlOrigen.equals(url))).get();
    return (await _completar(filas)).firstOrNull;
  }

  Future<List<Receta>> _completar(List<FilaReceta> filas) async {
    if (filas.isEmpty) return const [];
    final ids = filas.map((f) => f.id).toList();
    final alergenos = await (_db.select(
      _db.recetaAlergenos,
    )..where((a) => a.recetaId.isIn(ids))).get();
    final dietas = await (_db.select(
      _db.recetaDietas,
    )..where((d) => d.recetaId.isIn(ids))).get();
    final lineas =
        await (_db.select(_db.ingredientes)
              ..where((i) => i.recetaId.isIn(ids))
              ..orderBy([(i) => OrderingTerm(expression: i.orden)]))
            .get();
    final pasos =
        await (_db.select(_db.pasos)
              ..where((p) => p.recetaId.isIn(ids))
              ..orderBy([(p) => OrderingTerm(expression: p.orden)]))
            .get();
    final etiquetas = await (_db.select(_db.recetaEtiquetas).join([
      innerJoin(
        _db.etiquetas,
        _db.etiquetas.id.equalsExp(_db.recetaEtiquetas.etiquetaId),
      ),
    ])..where(_db.recetaEtiquetas.recetaId.isIn(ids))).get();
    return [
      for (final f in filas)
        Receta(
          id: f.id,
          titulo: f.titulo,
          grupo: f.grupo,
          minutos: f.minutos,
          raciones: f.raciones,
          aptaComida: f.aptaComida,
          aptaCena: f.aptaCena,
          origen: f.origen,
          urlOrigen: f.urlOrigen,
          alergenosRevisados: f.alergenosRevisados,
          archivada: f.archivada,
          nota: f.nota,
          foto: f.foto,
          temporada: f.temporada,
          versionDe: f.versionDe,
          estilo: f.estilo,
          tecnica: f.tecnica,
          formato: f.formato,
          cultura: f.cultura,
          coste: f.coste,
          aptaDesayuno: f.aptaDesayuno,
          alias: f.alias == null
              ? const []
              : [
                  for (final a in jsonDecode(f.alias!) as List<Object?>)
                    a as String,
                ],
          guion: f.guion == null ? null : GuionReceta.desdeTexto(f.guion!),
          etiquetas: {
            for (final e in etiquetas)
              if (e.readTable(_db.recetaEtiquetas).recetaId == f.id)
                e.readTable(_db.etiquetas).nombre,
          },
          alergenos: {
            for (final a in alergenos)
              if (a.recetaId == f.id) a.alergeno,
          },
          dietasQueCumple: {
            for (final d in dietas)
              if (d.recetaId == f.id) d.tipo,
          },
          ingredientes: [
            for (final l in lineas)
              if (l.recetaId == f.id)
                LineaIngrediente(texto: l.texto, baseId: l.baseId),
          ],
          pasos: [
            for (final p in pasos)
              if (p.recetaId == f.id) p.texto,
          ],
        ),
    ];
  }

  @override
  Future<Receta> guardar(Receta receta) => _db.transaction(() async {
    final marca = _marca();
    final datos = RecetasCompanion(
      titulo: Value(receta.titulo),
      grupo: Value(receta.grupo),
      aptaComida: Value(receta.aptaComida),
      aptaCena: Value(receta.aptaCena),
      minutos: Value(receta.minutos),
      raciones: Value(receta.raciones),
      origen: Value(receta.origen),
      urlOrigen: Value(receta.urlOrigen),
      alergenosRevisados: Value(receta.alergenosRevisados),
      archivada: Value(receta.archivada),
      nota: Value(receta.nota),
      foto: Value(receta.foto),
      temporada: Value(receta.temporada),
      versionDe: Value(receta.versionDe),
      estilo: Value(receta.estilo),
      tecnica: Value(receta.tecnica),
      formato: Value(receta.formato),
      cultura: Value(receta.cultura),
      coste: Value(receta.coste),
      aptaDesayuno: Value(receta.aptaDesayuno),
      alias: Value(receta.alias.isEmpty ? null : jsonEncode(receta.alias)),
      guion: Value(receta.guion?.aTexto()),
      actualizadaEn: Value(marca),
    );
    final int id;
    if (receta.id == 0) {
      id = await _db
          .into(_db.recetas)
          .insert(datos.copyWith(creadaEn: Value(marca)));
    } else {
      id = receta.id;
      await (_db.update(
        _db.recetas,
      )..where((r) => r.id.equals(id))).write(datos);
      for (final tabla in const [
        'receta_alergenos',
        'receta_dietas',
        'ingredientes',
        'pasos',
        'receta_etiquetas',
      ]) {
        await _db.customStatement('DELETE FROM $tabla WHERE receta_id = ?', [
          id,
        ]);
      }
    }
    final idsEtiqueta = <int>[];
    for (final nombre in receta.etiquetas) {
      final existente = await (_db.select(
        _db.etiquetas,
      )..where((e) => e.nombre.equals(nombre))).getSingleOrNull();
      idsEtiqueta.add(
        existente?.id ??
            await _db
                .into(_db.etiquetas)
                .insert(EtiquetasCompanion.insert(nombre: nombre)),
      );
    }
    await _db.batch((b) {
      b.insertAll(_db.recetaEtiquetas, [
        for (final e in idsEtiqueta)
          RecetaEtiquetasCompanion.insert(recetaId: id, etiquetaId: e),
      ]);
      b.insertAll(_db.recetaAlergenos, [
        for (final a in receta.alergenos)
          RecetaAlergenosCompanion.insert(recetaId: id, alergeno: a),
      ]);
      b.insertAll(_db.recetaDietas, [
        for (final d in receta.dietasQueCumple)
          RecetaDietasCompanion.insert(recetaId: id, tipo: d),
      ]);
      b.insertAll(_db.ingredientes, [
        for (final (i, l) in receta.ingredientes.indexed)
          IngredientesCompanion.insert(
            recetaId: id,
            orden: i,
            texto: l.texto,
            baseId: Value(l.baseId),
          ),
      ]);
      b.insertAll(_db.pasos, [
        for (final (i, p) in receta.pasos.indexed)
          PasosCompanion.insert(recetaId: id, orden: i, texto: p),
      ]);
    });
    return (await porId(id))!;
  });

  /// Nombres de las etiquetas en uso, en orden alfabético.
  ///
  /// Returns:
  ///   Las etiquetas que tiene alguna receta; las huérfanas se borran.
  Future<List<String>> etiquetas() async {
    await _db.customStatement(
      'DELETE FROM etiquetas WHERE id NOT IN '
      '(SELECT etiqueta_id FROM receta_etiquetas)',
    );
    final filas = await (_db.select(
      _db.etiquetas,
    )..orderBy([(e) => OrderingTerm(expression: e.nombre)])).get();
    return [for (final f in filas) f.nombre];
  }

  @override
  Future<List<IngredienteBase>> ingredientesBase() async {
    final filas = await _db.select(_db.ingredientesBase).get();
    return [
      for (final f in filas)
        IngredienteBase(
          id: f.id,
          nombre: f.nombre,
          sinonimos: f.sinonimos.isEmpty ? const [] : f.sinonimos.split(','),
          basico: f.basico,
        ),
    ];
  }

  /// Añade un ingrediente base o devuelve el existente con ese nombre.
  ///
  /// Args:
  ///   ingrediente: ingrediente con id 0.
  ///
  /// Returns:
  ///   El id del ingrediente guardado.
  Future<int> guardarIngredienteBase(IngredienteBase ingrediente) async {
    final existente = await (_db.select(
      _db.ingredientesBase,
    )..where((i) => i.nombre.equals(ingrediente.nombre))).getSingleOrNull();
    if (existente != null) return existente.id;
    return _db
        .into(_db.ingredientesBase)
        .insert(
          IngredientesBaseCompanion.insert(
            nombre: ingrediente.nombre,
            sinonimos: Value(ingrediente.sinonimos.join(',')),
            basico: Value(ingrediente.basico),
          ),
        );
  }
}

/// Gustos en SQLite.
class RepositorioGustosSql implements RepositorioGustos {
  /// Crea el repositorio.
  RepositorioGustosSql(this._db);

  final BaseDatos _db;

  @override
  Future<Map<(int, int), GustoReceta>> porReceta() async => {
    for (final g in await _db.select(_db.gustosReceta).get())
      (g.comensalId, g.recetaId): g.valor,
  };

  @override
  Future<Map<(int, int), GustoIngrediente>> porIngrediente() async => {
    for (final g in await _db.select(_db.gustosIngrediente).get())
      (g.comensalId, g.baseId): g.valor,
  };

  @override
  Future<void> fijarPorReceta(
    int comensalId,
    int recetaId,
    GustoReceta? gusto,
  ) async {
    if (gusto == null) {
      await (_db.delete(_db.gustosReceta)..where(
            (g) =>
                g.comensalId.equals(comensalId) & g.recetaId.equals(recetaId),
          ))
          .go();
      return;
    }
    await _db
        .into(_db.gustosReceta)
        .insertOnConflictUpdate(
          GustosRecetaCompanion.insert(
            comensalId: comensalId,
            recetaId: recetaId,
            valor: gusto,
          ),
        );
  }

  @override
  Future<void> fijarPorIngrediente(
    int comensalId,
    int baseId,
    GustoIngrediente? gusto,
  ) async {
    if (gusto == null) {
      await (_db.delete(_db.gustosIngrediente)..where(
            (g) => g.comensalId.equals(comensalId) & g.baseId.equals(baseId),
          ))
          .go();
      return;
    }
    await _db
        .into(_db.gustosIngrediente)
        .insertOnConflictUpdate(
          GustosIngredienteCompanion.insert(
            comensalId: comensalId,
            baseId: baseId,
            valor: gusto,
          ),
        );
  }
}

/// Historial de comidas y días especiales en SQLite.
class RepositorioComidasSql implements RepositorioComidas {
  /// Crea el repositorio.
  RepositorioComidasSql(this._db, [this._marca = _marcaAhora]);

  final BaseDatos _db;
  final MarcaTiempo _marca;

  Future<List<Comida>> _completar(List<FilaComida> filas) async {
    if (filas.isEmpty) return const [];
    final quienes = await (_db.select(
      _db.comidaComensales,
    )..where((q) => q.comidaId.isIn(filas.map((f) => f.id)))).get();
    return [
      for (final f in filas)
        Comida(
          dia: Dia.parse(f.fecha),
          momento: f.momento,
          recetaId: f.recetaId,
          comensales: {
            for (final q in quienes)
              if (q.comidaId == f.id) q.comensalId,
          },
        ),
    ];
  }

  @override
  Future<List<Comida>> entre(Dia desde, Dia hasta) async {
    final filas =
        await (_db.select(_db.comidas)
              ..where((c) => c.fecha.isBetweenValues(desde.iso, hasta.iso))
              ..orderBy([
                (c) => OrderingTerm(expression: c.fecha),
                (c) => OrderingTerm(expression: c.momento),
                (c) => OrderingTerm(expression: c.id),
              ]))
            .get();
    return _completar(filas);
  }

  @override
  Future<Comida?> en(Dia dia, Momento momento) async {
    final filas =
        await (_db.select(_db.comidas)..where(
              (c) => c.fecha.equals(dia.iso) & c.momento.equalsValue(momento),
            ))
            .get();
    return (await _completar(filas)).firstOrNull;
  }

  @override
  Future<Map<int, Dia>> ultimaVezPorReceta() async {
    final ultima = _db.comidas.fecha.max();
    final filas =
        await (_db.selectOnly(_db.comidas)
              ..addColumns([_db.comidas.recetaId, ultima])
              ..groupBy([_db.comidas.recetaId]))
            .get();
    return {
      for (final f in filas)
        f.read(_db.comidas.recetaId)!: Dia.parse(f.read(ultima)!),
    };
  }

  @override
  Future<void> guardar(Comida comida) => _guardar(comida, sustituirHueco: true);

  @override
  Future<void> anadir(Comida comida) => _guardar(comida, sustituirHueco: false);

  Future<void> _guardar(Comida comida, {required bool sustituirHueco}) =>
      _db.transaction(() async {
        await (_db.delete(_db.comidas)..where(
              (c) =>
                  c.fecha.equals(comida.dia.iso) &
                  c.momento.equalsValue(comida.momento) &
                  (sustituirHueco
                      ? const Constant(true)
                      : c.recetaId.equals(comida.recetaId)),
            ))
            .go();
        final id = await _db
            .into(_db.comidas)
            .insert(
              ComidasCompanion.insert(
                fecha: comida.dia.iso,
                momento: comida.momento,
                recetaId: comida.recetaId,
                registradaEn: _marca(),
              ),
            );
        await _db.batch(
          (b) => b.insertAll(_db.comidaComensales, [
            for (final c in comida.comensales)
              ComidaComensalesCompanion.insert(comidaId: id, comensalId: c),
          ]),
        );
      });

  @override
  Future<void> borrarPlato(Dia dia, Momento momento, int recetaId) =>
      (_db.delete(_db.comidas)..where(
            (c) =>
                c.fecha.equals(dia.iso) &
                c.momento.equalsValue(momento) &
                c.recetaId.equals(recetaId),
          ))
          .go();

  @override
  Future<void> borrar(Dia dia, Momento momento) =>
      (_db.delete(_db.comidas)..where(
            (c) => c.fecha.equals(dia.iso) & c.momento.equalsValue(momento),
          ))
          .go();

  @override
  Future<List<DiaEspecial>> diasEspecialesDesde(Dia desde) async {
    final filas = await (_db.select(
      _db.diasEspeciales,
    )..where((d) => d.fecha.isBiggerOrEqualValue(desde.iso))).get();
    return [
      for (final f in filas)
        DiaEspecial(
          dia: Dia.parse(f.fecha),
          momento: f.momento,
          motivo: f.motivo,
        ),
    ];
  }

  @override
  Future<void> borrarDiaEspecial(Dia dia, Momento? momento) {
    final mismo = _db.delete(_db.diasEspeciales)
      ..where((d) => d.fecha.equals(dia.iso));
    if (momento == null) {
      mismo.where((d) => d.momento.isNull());
    } else {
      mismo.where((d) => d.momento.equalsValue(momento));
    }
    return mismo.go();
  }

  @override
  Future<void> guardarDiaEspecial(DiaEspecial dia) => _db.transaction(() async {
    await borrarDiaEspecial(dia.dia, dia.momento);
    await _db
        .into(_db.diasEspeciales)
        .insert(
          DiasEspecialesCompanion.insert(
            fecha: dia.dia.iso,
            momento: Value(dia.momento),
            motivo: Value(dia.motivo),
          ),
        );
  });
}

/// Ajustes de la app como pares clave-valor.
class RepositorioAjustesSql {
  /// Crea el repositorio.
  RepositorioAjustesSql(this._db);

  final BaseDatos _db;

  /// Lee un ajuste.
  ///
  /// Args:
  ///   clave: nombre del ajuste.
  ///
  /// Returns:
  ///   El valor guardado, o null si no existe.
  Future<String?> leer(String clave) async => (await (_db.select(
    _db.ajustes,
  )..where((a) => a.clave.equals(clave))).getSingleOrNull())?.valor;

  /// Guarda un ajuste, reemplazando el anterior.
  ///
  /// Args:
  ///   clave: nombre del ajuste.
  ///   valor: valor en texto.
  Future<void> escribir(String clave, String valor) => _db
      .into(_db.ajustes)
      .insertOnConflictUpdate(
        AjustesCompanion.insert(clave: clave, valor: valor),
      );
}

/// Despensa en SQLite.
class RepositorioDespensaSql implements RepositorioDespensa {
  /// Crea el repositorio.
  RepositorioDespensaSql(this._db);

  final BaseDatos _db;

  @override
  Future<List<ArticuloDespensa>> todo() async => [
    for (final f in await _db.select(_db.despensa).get())
      ArticuloDespensa(
        baseId: f.baseId,
        estado: f.estado,
        fecha: Dia.parse(f.fecha),
        fuente: f.fuente,
        confianza: f.confianza,
      ),
  ];

  @override
  Future<void> fijar(Iterable<ArticuloDespensa> articulos) => _db.batch((b) {
    b.insertAllOnConflictUpdate(_db.despensa, [
      for (final a in articulos)
        DespensaCompanion.insert(
          baseId: Value(a.baseId),
          estado: a.estado,
          fecha: a.fecha.toString(),
          fuente: a.fuente,
          confianza: a.confianza,
        ),
    ]);
  });

  @override
  Future<void> olvidar(int baseId) =>
      (_db.delete(_db.despensa)..where((d) => d.baseId.equals(baseId))).go();
}

/// Restos en SQLite.
class RepositorioRestosSql implements RepositorioRestos {
  /// Crea el repositorio.
  RepositorioRestosSql(this._db);

  final BaseDatos _db;

  @override
  Future<List<Resto>> todos() async => [
    for (final f in await (_db.select(
      _db.restos,
    )..orderBy([(r) => OrderingTerm(expression: r.id)])).get())
      Resto(
        id: f.id,
        recetaId: f.recetaId,
        raciones: f.raciones,
        lugar: f.lugar,
        guardadoEl: Dia.parse(f.guardadoEl),
        caducaEl: Dia.parse(f.caducaEl),
        buscado: f.buscado,
        estado: f.estado,
        cerradoEl: f.cerradoEl == null ? null : Dia.parse(f.cerradoEl!),
        comidoEn: f.comidoEn,
      ),
  ];

  @override
  Future<Resto> guardar(Resto resto) async {
    final datos = RestosCompanion(
      recetaId: Value(resto.recetaId),
      raciones: Value(resto.raciones),
      lugar: Value(resto.lugar),
      guardadoEl: Value(resto.guardadoEl.iso),
      caducaEl: Value(resto.caducaEl.iso),
      buscado: Value(resto.buscado),
      estado: Value(resto.estado),
      cerradoEl: Value(resto.cerradoEl?.iso),
      comidoEn: Value(resto.comidoEn),
    );
    if (resto.id != 0) {
      await (_db.update(
        _db.restos,
      )..where((r) => r.id.equals(resto.id))).write(datos);
      return resto;
    }
    final id = await _db.into(_db.restos).insert(datos);
    return Resto(
      id: id,
      recetaId: resto.recetaId,
      raciones: resto.raciones,
      lugar: resto.lugar,
      guardadoEl: resto.guardadoEl,
      caducaEl: resto.caducaEl,
      buscado: resto.buscado,
      estado: resto.estado,
      cerradoEl: resto.cerradoEl,
      comidoEn: resto.comidoEn,
    );
  }

  @override
  Future<void> anotarSobra(
    int recetaId,
    Dia dia,
    CantidadResto cantidad, {
    bool buscado = false,
  }) => _db
      .into(_db.sobras)
      .insert(
        SobrasCompanion.insert(
          recetaId: recetaId,
          dia: dia.iso,
          cantidad: cantidad,
          buscado: Value(buscado),
        ),
      );

  @override
  Future<List<bool>> sobrasDe(int recetaId) async => [
    for (final f
        in await (_db.select(_db.sobras)
              ..where((s) => s.recetaId.equals(recetaId))
              ..orderBy([(s) => OrderingTerm(expression: s.id)]))
            .get())
      f.cantidad != CantidadResto.nada && !f.buscado,
  ];
}

/// Gasto, correcciones de tickets y lista de la compra en SQLite.
class RepositorioComprasSql implements RepositorioCompras {
  /// Crea el repositorio.
  RepositorioComprasSql(this._db);

  final BaseDatos _db;

  @override
  Future<List<Gasto>> gastos() async => [
    for (final f in await (_db.select(
      _db.gastos,
    )..orderBy([(g) => OrderingTerm(expression: g.id)])).get())
      Gasto(
        id: f.id,
        dia: Dia.parse(f.dia),
        texto: f.texto,
        categoria: f.categoria,
        importe: f.importe,
        tipo: f.tipo,
        baseId: f.baseId,
      ),
  ];

  @override
  Future<void> anotarGastos(Iterable<Gasto> gastos) => _db.batch(
    (b) => b.insertAll(_db.gastos, [
      for (final g in gastos)
        GastosCompanion.insert(
          dia: g.dia.iso,
          texto: g.texto,
          categoria: g.categoria,
          importe: g.importe,
          tipo: g.tipo,
          baseId: Value(g.baseId),
        ),
    ]),
  );

  @override
  Future<Map<String, Aprendido>> aprendido() async => {
    for (final f in await _db.select(_db.ticketAprendido).get())
      f.clave: (destino: f.destino, categoria: f.categoria),
  };

  @override
  Future<void> aprender(
    String clave,
    DestinoLinea destino,
    CategoriaGasto categoria,
  ) => _db
      .into(_db.ticketAprendido)
      .insertOnConflictUpdate(
        TicketAprendidoCompanion.insert(
          clave: clave,
          destino: destino,
          categoria: categoria,
        ),
      );

  @override
  Future<List<ArticuloLista>> lista() async => [
    for (final f in await (_db.select(
      _db.listaCompra,
    )..orderBy([(a) => OrderingTerm(expression: a.id)])).get())
      ArticuloLista(
        id: f.id,
        texto: f.texto,
        seccion: f.seccion,
        origen: f.origen,
        comprado: f.comprado,
        baseId: f.baseId,
      ),
  ];

  @override
  Future<void> guardarArticulo(ArticuloLista articulo) async {
    final datos = ListaCompraCompanion(
      texto: Value(articulo.texto),
      seccion: Value(articulo.seccion),
      origen: Value(articulo.origen),
      comprado: Value(articulo.comprado),
      baseId: Value(articulo.baseId),
    );
    if (articulo.id == 0) {
      await _db.into(_db.listaCompra).insert(datos);
    } else {
      await (_db.update(
        _db.listaCompra,
      )..where((a) => a.id.equals(articulo.id))).write(datos);
    }
  }

  @override
  Future<void> borrarArticulo(int id) =>
      (_db.delete(_db.listaCompra)..where((a) => a.id.equals(id))).go();
}

/// Señales de gusto y propuestas enseñadas en SQLite.
class RepositorioSenalesSql implements RepositorioSenales {
  /// Crea el repositorio.
  RepositorioSenalesSql(this._db);

  final BaseDatos _db;

  @override
  Future<void> borrarHoyNo(int recetaId, Dia dia) =>
      (_db.delete(_db.senales)..where(
            (s) =>
                s.recetaId.equals(recetaId) &
                s.fecha.equals(dia.toString()) &
                s.tipo.equalsValue(TipoSenal.hoyNo),
          ))
          .go();

  @override
  Future<List<Senal>> senales({required Dia desde}) async => [
    for (final f
        in await (_db.select(_db.senales)
              ..where((s) => s.fecha.isBiggerOrEqualValue(desde.iso))
              ..orderBy([(s) => OrderingTerm(expression: s.id)]))
            .get())
      Senal(
        comensalId: f.comensalId,
        recetaId: f.recetaId,
        tipo: f.tipo,
        fecha: Dia.parse(f.fecha),
      ),
  ];

  @override
  Future<void> anotar(Iterable<Senal> senales) async {
    final lista = senales.toList();
    if (lista.isEmpty) return;
    await _db.batch(
      (b) => b.insertAll(_db.senales, [
        for (final s in lista)
          SenalesCompanion.insert(
            comensalId: s.comensalId,
            recetaId: s.recetaId,
            tipo: s.tipo,
            fecha: s.fecha.iso,
          ),
      ]),
    );
  }

  @override
  Future<List<PropuestaMostrada>> mostradas({required Dia desde}) async => [
    for (final f
        in await (_db.select(_db.propuestasMostradas)
              ..where((m) => m.dia.isBiggerOrEqualValue(desde.iso))
              ..orderBy([(m) => OrderingTerm(expression: m.id)]))
            .get())
      PropuestaMostrada(
        id: f.id,
        dia: Dia.parse(f.dia),
        momento: f.momento,
        recetaId: f.recetaId,
        posicion: f.posicion,
        ronda: f.ronda,
        paraProbar: f.paraProbar,
        cansancio: f.cansancio,
        elegida: f.elegida,
      ),
  ];

  @override
  Future<void> anotarMostradas(Iterable<PropuestaMostrada> mostradas) async {
    final lista = mostradas.toList();
    if (lista.isEmpty) return;
    await _db.batch(
      (b) => b.insertAll(_db.propuestasMostradas, [
        for (final m in lista)
          PropuestasMostradasCompanion.insert(
            dia: m.dia.iso,
            momento: m.momento,
            recetaId: m.recetaId,
            posicion: m.posicion,
            ronda: Value(m.ronda),
            paraProbar: Value(m.paraProbar),
            cansancio: Value(m.cansancio),
            elegida: Value(m.elegida),
          ),
      ]),
    );
  }

  @override
  Future<bool> marcarElegida(Dia dia, Momento momento, int recetaId) async {
    final ultima =
        await (_db.select(_db.propuestasMostradas)
              ..where(
                (m) =>
                    m.dia.equals(dia.iso) &
                    m.momento.equalsValue(momento) &
                    m.recetaId.equals(recetaId),
              )
              ..orderBy([
                (m) => OrderingTerm(expression: m.id, mode: OrderingMode.desc),
              ])
              ..limit(1))
            .getSingleOrNull();
    if (ultima == null) return false;
    await (_db.update(_db.propuestasMostradas)
          ..where((m) => m.id.equals(ultima.id)))
        .write(const PropuestasMostradasCompanion(elegida: Value(true)));
    return true;
  }
}
