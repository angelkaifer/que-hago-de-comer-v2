/// Órdenes de voz del modo cocina, con gramática cerrada y sin IA.
///
/// El reconocimiento del sistema convierte la voz en texto; aquí se decide
/// qué orden es. Solo se aceptan frases cortas y conocidas: lo que no encaja
/// se ignora en lugar de adivinarse.
library;

import 'package:meta/meta.dart';

import '../dominio/ingrediente.dart';

/// Orden reconocida.
@immutable
sealed class OrdenVoz {
  const OrdenVoz();
}

/// Pasar al paso siguiente.
final class Siguiente extends OrdenVoz {
  /// Crea la orden.
  const Siguiente();
}

/// Volver al paso anterior.
final class Atras extends OrdenVoz {
  /// Crea la orden.
  const Atras();
}

/// Repetir el paso en voz alta.
final class Repite extends OrdenVoz {
  /// Crea la orden.
  const Repite();
}

/// Cuánto queda en los temporizadores.
final class CuantoQueda extends OrdenVoz {
  /// Crea la orden.
  const CuantoQueda();
}

/// Poner un temporizador.
final class PonTemporizador extends OrdenVoz {
  /// Crea la orden.
  ///
  /// Args:
  ///   minutos: duración.
  const PonTemporizador(this.minutos);

  /// Duración en minutos.
  final int minutos;
}

/// Pausar o seguir los temporizadores.
final class Pausa extends OrdenVoz {
  /// Crea la orden.
  const Pausa();
}

/// Cantidad de un ingrediente.
final class Cantidad extends OrdenVoz {
  /// Crea la orden.
  ///
  /// Args:
  ///   ingrediente: lo que se pregunta, normalizado.
  const Cantidad(this.ingrediente);

  /// Ingrediente preguntado.
  final String ingrediente;
}

/// Qué hacer mientras se espera.
final class QueHagoMientras extends OrdenVoz {
  /// Crea la orden.
  const QueHagoMientras();
}

/// Qué se puede decir.
final class Ayuda extends OrdenVoz {
  /// Crea la orden.
  const Ayuda();
}

const _numeros = {
  'un': 1,
  'una': 1,
  'uno': 1,
  'dos': 2,
  'tres': 3,
  'cuatro': 4,
  'cinco': 5,
  'seis': 6,
  'siete': 7,
  'ocho': 8,
  'nueve': 9,
  'diez': 10,
  'once': 11,
  'doce': 12,
  'trece': 13,
  'catorce': 14,
  'quince': 15,
  'dieciseis': 16,
  'diecisiete': 17,
  'dieciocho': 18,
  'diecinueve': 19,
  'veinte': 20,
  'veinticinco': 25,
  'treinta': 30,
  'cuarenta': 40,
  'cuarenta y cinco': 45,
  'cincuenta': 50,
  'sesenta': 60,
  'noventa': 90,
};

final _temporizador = RegExp(
  r'\b(pon|ponme|temporizador|avisame|cuenta|programa)\b.*?'
  r'(\d+|[a-z]+(?: y [a-z]+)?)\s*(minutos?|min|horas?)\b',
);

/// Interpreta una frase dicha en la cocina.
///
/// Args:
///   frase: lo que reconoció el sistema.
///
/// Returns:
///   La orden, o null si no es ninguna conocida.
OrdenVoz? interpretarOrden(String frase) {
  final f = normalizar(frase).replaceAll(RegExp(r'[¿?¡!.,]'), ' ').trim();
  if (f.isEmpty) return null;
  if (RegExp(r'\bmedia hora\b').hasMatch(f) &&
      RegExp(r'\b(pon|ponme|temporizador|avisame|programa)\b').hasMatch(f)) {
    return const PonTemporizador(30);
  }
  final t = _temporizador.firstMatch(f);
  if (t != null) {
    final n = int.tryParse(t.group(2)!) ?? _numeros[t.group(2)!];
    if (n != null && n > 0) {
      final horas = t.group(3)!.startsWith('hora');
      final minutos = horas ? n * 60 : n;
      if (minutos <= 600) return PonTemporizador(minutos);
    }
  }
  if (RegExp(r'\b(cuanto|cuanta|cuantos|cuantas)\b (queda|falta)')
      .hasMatch(f)) {
    return const CuantoQueda();
  }
  final c = RegExp(
    r'\b(cuanto|cuanta|cuantos|cuantas)\b (?:de |hay que (?:echar|poner) (?:de )?|'
    r'(?:echo|pongo|lleva) (?:de )?)?(?:el |la |los |las )?([a-zñ ]{3,})$',
  ).firstMatch(f);
  if (c != null) return Cantidad(c.group(2)!.trim());
  if (RegExp(r'\b(mientras|y ahora que|que hago ahora)\b').hasMatch(f)) {
    return const QueHagoMientras();
  }
  // El reconocimiento suele añadir palabras («vale, siguiente paso», «paso
  // anterior por favor»): se buscan palabras clave, de la más concreta a
  // la más general, en lugar de exigir la frase exacta.
  bool hay(String patron) => RegExp('\\b(?:$patron)\\b').hasMatch(f);
  if (hay('ayuda|que puedo decir|que digo')) return const Ayuda();
  if (hay(
    'repite|repitelo|repitemelo|otra vez|que has dicho|vuelve a leer|'
    'lee otra|no te he oido',
  )) {
    return const Repite();
  }
  if (hay('pausa|espera|detente|sigue el tiempo|continua|reanuda') ||
      RegExp(r'^para\b').hasMatch(f)) {
    return const Pausa();
  }
  if (hay('atras|anterior|vuelve|retrocede')) return const Atras();
  if (hay(
    'siguiente|sigue|adelante|hecho|listo|lista|ya esta|terminado|'
    'avanza|pasa|proximo|next',
  )) {
    return const Siguiente();
  }
  if (RegExp(r'^(como|perdona|perdon|que)$').hasMatch(f)) {
    return const Repite();
  }
  return null;
}

/// Línea de ingrediente que responde a «¿cuánto…?».
///
/// Args:
///   pregunta: ingrediente preguntado, normalizado.
///   lineas: ingredientes de la receta con sus cantidades ya escaladas.
///
/// Returns:
///   La línea, o null si ninguna lo nombra.
String? lineaDeCantidad(String pregunta, List<String> lineas) {
  final palabras = [
    for (final p in pregunta.split(' '))
      if (p.length > 2) p.endsWith('s') ? p.substring(0, p.length - 1) : p,
  ];
  for (final l in lineas) {
    final n = normalizar(l);
    if (palabras.isNotEmpty && palabras.every(n.contains)) return l;
  }
  for (final l in lineas) {
    final n = normalizar(l);
    if (palabras.any(n.contains)) return l;
  }
  return null;
}
