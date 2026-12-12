import 'package:datos/datos.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'ajustes/preferencia_tema.dart';
import 'datos/proveedores.dart';
import 'recetas/fotos.dart';

/// Prepara la base de datos y devuelve las dependencias inyectadas.
///
/// Siembra el recetario inicial la primera vez, recoge las fotos que ya no
/// usa ninguna receta y lee la preferencia de tema para que el primer
/// fotograma ya salga con el tema correcto.
///
/// Args:
///   db: base de datos abierta (fichero en el móvil, memoria en pruebas).
///   fotos: almacén de fotos; por defecto, la carpeta de documentos.
///
/// Returns:
///   Las sustituciones de proveedores para el `ProviderScope`.
Future<List<Override>> prepararArranque(
  BaseDatos db, {
  AlmacenFotos? fotos,
}) async {
  await sembrar(db);
  final almacen = fotos ?? await AlmacenFotosLocal().preparar();
  final recetas = await RepositorioRecetasSql(db).todas(conArchivadas: true);
  await almacen.limpiar({for (final r in recetas) ?r.foto});
  final tema = PreferenciaTema.desde(
    await RepositorioAjustesSql(db).leer(claveTema),
  );
  return [
    baseDatosProvider.overrideWithValue(db),
    preferenciaTemaInicialProvider.overrideWithValue(tema),
    almacenFotosProvider.overrideWithValue(almacen),
  ];
}
