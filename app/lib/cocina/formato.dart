/// Formatos de tiempo para la receta y el modo cocina.
library;

/// Duración legible y corta: «20 min», «1 h 30 min», «45 s».
///
/// Args:
///   d: duración positiva.
///
/// Returns:
///   El texto.
String duracionCorta(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  final s = d.inSeconds % 60;
  if (h > 0) return m == 0 ? '$h\u00a0h' : '$h\u00a0h $m\u00a0min';
  if (m > 0) return s == 0 ? '$m\u00a0min' : '$m\u00a0min $s\u00a0s';
  return '$s\u00a0s';
}

/// Reloj de un temporizador: «19:59» o «1:05:00».
///
/// Args:
///   d: tiempo restante (no negativo).
///
/// Returns:
///   El texto con minutos y segundos a dos cifras.
String reloj(Duration d) {
  String dos(int n) => n.toString().padLeft(2, '0');
  final h = d.inHours;
  final ms = '${dos(d.inMinutes % 60)}:${dos(d.inSeconds % 60)}';
  return h > 0 ? '$h:$ms' : ms;
}

/// Duración para decir en voz alta: «12 minutos», «menos de un minuto».
///
/// Args:
///   d: tiempo restante.
///
/// Returns:
///   El texto hablado.
String hablado(Duration d) {
  final m = (d.inSeconds / 60).ceil();
  if (d.inSeconds < 60) return 'menos de un minuto';
  return m == 1 ? '1 minuto' : '$m minutos';
}
