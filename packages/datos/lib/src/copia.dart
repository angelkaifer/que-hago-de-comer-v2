import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:nucleo/nucleo.dart';

import 'base_datos.dart';
import 'repositorios.dart';
import 'semilla/semilla.dart';

/// Identificador del formato de copia.
const formatoCopia = 'que-hago-de-comer';

/// Copia completa de los datos en JSON, para guardar fuera del móvil.
///
/// Las tablas van en orden de dependencias (padres antes que hijas), así
/// restaurar es borrar al revés e insertar en orden.
class CopiaDatos {
  /// Crea el servicio de copia.
  ///
  /// Args:
  ///   db: base de datos abierta.
  CopiaDatos(this._db);

  final BaseDatos _db;

  List<String> get _tablas => [
    for (final t in _db.allTables) t.actualTableName,
  ];

  /// Exporta todas las tablas.
  ///
  /// Args:
  ///   ahora: marca de tiempo UTC de la copia.
  ///   fotos: fotos propias de las recetas (referencia → base64), que viajan
  ///     en la misma copia.
  ///
  /// Returns:
  ///   El JSON de la copia.
  Future<String> exportar(
    DateTime ahora, {
    Map<String, String> fotos = const {},
  }) async {
    final tablas = <String, List<Map<String, Object?>>>{};
    for (final t in _tablas) {
      final filas = await _db.customSelect('SELECT * FROM $t').get();
      tablas[t] = [for (final f in filas) f.data];
    }
    return const JsonEncoder.withIndent(' ').convert({
      'formato': formatoCopia,
      'esquema': _db.schemaVersion,
      'exportadaEn': ahora.toUtc().toIso8601String(),
      'tablas': tablas,
      if (fotos.isNotEmpty) 'fotos': fotos,
    });
  }

  /// Sustituye todos los datos por los de una copia.
  ///
  /// Todo ocurre en una transacción: si algo falla, no cambia nada.
  ///
  /// Args:
  ///   json: copia hecha con [exportar].
  ///
  /// Returns:
  ///   Las fotos que traía la copia (referencia → base64), para que la app
  ///   las vuelva a dejar en su carpeta.
  ///
  /// Throws:
  ///   ErrorDominio: si el fichero no es una copia válida o es de una versión
  ///   más nueva de la app.
  Future<Map<String, String>> restaurar(String json) async {
    final Object? datos;
    try {
      datos = jsonDecode(json);
    } on FormatException {
      throw const ErrorDominio('El fichero no es una copia de la app.');
    }
    if (datos is! Map<String, Object?> ||
        datos['formato'] != formatoCopia ||
        datos['tablas'] is! Map<String, Object?>) {
      throw const ErrorDominio('El fichero no es una copia de la app.');
    }
    final esquema = datos['esquema'];
    if (esquema is! int || esquema > _db.schemaVersion) {
      throw const ErrorDominio(
        'La copia es de una versión más nueva. Actualiza la app.',
      );
    }
    final tablas = datos['tablas']! as Map<String, Object?>;
    try {
      await _db.transaction(() async {
        await _vaciar();
        for (final t in _tablas) {
          for (final fila in (tablas[t] as List<Object?>?) ?? const []) {
            final mapa = fila! as Map<String, Object?>;
            final columnas = mapa.keys.toList();
            await _db.customInsert(
              'INSERT INTO $t (${columnas.join(', ')}) '
              'VALUES (${List.filled(columnas.length, '?').join(', ')})',
              variables: [for (final c in columnas) Variable(mapa[c])],
            );
          }
        }
      });
    } on ErrorDominio {
      rethrow;
    } on Object {
      throw const ErrorDominio('La copia está dañada; no se ha cambiado nada.');
    }
    final fotos = datos['fotos'];
    return {
      if (fotos is Map<String, Object?>)
        for (final MapEntry(:key, :value) in fotos.entries)
          if (value is String) key: value,
    };
  }

  /// Borra todos los datos y vuelve a sembrar el recetario inicial.
  ///
  /// Args:
  ///   marca: marca de tiempo para la semilla; por defecto, la hora actual.
  Future<void> borrarTodo([MarcaTiempo? marca]) async {
    await _db.transaction(_vaciar);
    await sembrar(_db, marca);
  }

  Future<void> _vaciar() async {
    for (final t in _tablas.reversed) {
      await _db.customStatement('DELETE FROM $t');
    }
  }
}
