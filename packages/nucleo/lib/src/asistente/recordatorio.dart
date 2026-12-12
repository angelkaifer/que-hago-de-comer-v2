/// Cuándo vuelve a mostrarse un consejo que no se ha ocultado para siempre.
///
/// Se muestra cada vez más espaciado: las veces 1, 2, 4, 8, 16 y 32, y a
/// partir de ahí cada 32. Así, quien lo salta sin leer lo vuelve a ver,
/// pero el hueco entre la octava y la novena vez es mucho mayor que entre
/// la primera y la segunda.
library;

/// Última vez con hueco creciente; después, el hueco se queda fijo.
const techoRecordatorio = 32;

/// Si toca mostrar un consejo la vez [vez] (contando desde 1).
///
/// Args:
///   vez: número de la ocasión, empezando en 1.
///
/// Returns:
///   true en las veces 1, 2, 4, 8, 16, 32, 64, 96…
///
/// Throws:
///   ArgumentError: si [vez] es menor que 1.
bool tocaRecordar(int vez) {
  if (vez < 1) throw ArgumentError.value(vez, 'vez', 'empieza en 1');
  if (vez > techoRecordatorio) return vez % techoRecordatorio == 0;
  return vez & (vez - 1) == 0;
}

/// Última línea de una nota de la casa, sin la fecha delante.
///
/// Las notas se apuntan como «d/m: texto», una por línea.
///
/// Args:
///   nota: nota de la casa, o null.
///
/// Returns:
///   El texto de la última línea, o null si no hay nota.
String? ultimaAnotacion(String? nota) {
  if (nota == null) return null;
  final lineas = [
    for (final l in nota.split('\n'))
      if (l.trim().isNotEmpty) l.trim(),
  ];
  if (lineas.isEmpty) return null;
  final ultima = lineas.last;
  final fecha = RegExp(r'^\d{1,2}/\d{1,2}:\s*').firstMatch(ultima);
  return fecha == null ? ultima : ultima.substring(fecha.end);
}
