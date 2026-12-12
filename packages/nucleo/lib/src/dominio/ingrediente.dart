import 'package:meta/meta.dart';

import 'error_dominio.dart';

/// Ingrediente del catálogo, con un nombre único.
@immutable
class IngredienteBase {
  /// Crea un ingrediente base.
  ///
  /// Args:
  ///   id: identificador.
  ///   nombre: nombre único («cebolla»); se normaliza.
  ///   sinonimos: otras formas de escribirlo («cebolleta»).
  ///   basico: sal, aceite, agua… no cuentan como ingrediente repetido.
  ///
  /// Throws:
  ///   ErrorDominio: si el nombre está vacío.
  IngredienteBase({
    required this.id,
    required String nombre,
    List<String> sinonimos = const [],
    this.basico = false,
  }) : nombre = normalizar(textoObligatorio(nombre, 'El ingrediente')),
       sinonimos = List.unmodifiable(sinonimos.map(normalizar));

  /// Identificador.
  final int id;

  /// Nombre normalizado.
  final String nombre;

  /// Sinónimos normalizados.
  final List<String> sinonimos;

  /// No cuenta para «ingrediente repetido».
  final bool basico;

  /// Indica si el ingrediente aparece en una línea de receta.
  ///
  /// Args:
  ///   lineaNormalizada: línea ya pasada por [normalizar].
  ///
  /// Returns:
  ///   true si el nombre o un sinónimo aparece como palabra completa.
  bool apareceEn(String lineaNormalizada) => [nombre, ...sinonimos].any(
    (termino) =>
        RegExp('(^|[^a-zñ])${RegExp.escape(termino)}s?(\$|[^a-zñ])')
            .hasMatch(lineaNormalizada),
  );
}

/// Pasa un texto a minúsculas y sin tildes (conserva la ñ).
///
/// Args:
///   texto: texto libre.
///
/// Returns:
///   Texto normalizado para comparar.
String normalizar(String texto) {
  const tildes = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
    'à': 'a',
    'è': 'e',
    'ì': 'i',
    'ò': 'o',
    'ù': 'u',
  };
  return texto
      .trim()
      .toLowerCase()
      .split('')
      .map((c) => tildes[c] ?? c)
      .join()
      .replaceAll(RegExp(r'\s+'), ' ');
}

/// Línea de la lista de ingredientes de una receta.
@immutable
class LineaIngrediente {
  /// Crea una línea.
  ///
  /// Args:
  ///   texto: texto tal cual se muestra («400 g de merluza»).
  ///   baseId: ingrediente base reconocido, o null.
  ///
  /// Throws:
  ///   ErrorDominio: si el texto está vacío.
  LineaIngrediente({required String texto, this.baseId})
    : texto = textoObligatorio(texto, 'El ingrediente');

  /// Texto visible.
  final String texto;

  /// Ingrediente base, si se reconoció.
  final int? baseId;
}

/// Enlaza un texto de ingrediente con su ingrediente base.
///
/// Args:
///   texto: línea de la receta.
///   catalogo: ingredientes base conocidos.
///
/// Returns:
///   El id del primer ingrediente base que aparece, prefiriendo el nombre más
///   largo («pimiento rojo» antes que «pimiento»), o null si no hay ninguno.
int? reconocerIngrediente(String texto, Iterable<IngredienteBase> catalogo) {
  final linea = normalizar(texto);
  final candidatos = catalogo.where((b) => b.apareceEn(linea)).toList()
    ..sort((a, b) => b.nombre.length.compareTo(a.nombre.length));
  return candidatos.isEmpty ? null : candidatos.first.id;
}
