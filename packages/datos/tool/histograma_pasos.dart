// ignore_for_file: avoid_print
// Histograma de pasos de las recetas de serie, antes y después de la
// ampliación: `dart run tool/histograma_pasos.dart` en packages/datos.
import 'package:datos/src/semilla/guiones.dart';
import 'package:datos/src/semilla/recetas.dart';
import 'package:datos/src/semilla/semilla.dart';

void main() {
  final antes = <int, int>{};
  final despues = <int, int>{};
  var totalAntes = 0;
  var totalDespues = 0;
  final cortas = <String>[];
  for (final s in recetasSemilla) {
    final guion = guionesSemilla[s.titulo];
    final nAntes = guion?.aGuion().pasos.length ?? s.pasos.length;
    final receta = recetaDeSemilla(s, const []);
    final nDespues = receta.pasos.length;
    antes[nAntes] = (antes[nAntes] ?? 0) + 1;
    despues[nDespues] = (despues[nDespues] ?? 0) + 1;
    totalAntes += nAntes;
    totalDespues += nDespues;
    if (nDespues <= 4) cortas.add('${s.titulo}: $nDespues');
    if (!receta.pasos.last.startsWith('Comprueba el punto')) {
      cortas.add('SIN FINALIZACIÓN: ${s.titulo}: ${receta.pasos.last}');
    }
  }
  String histograma(Map<int, int> h) =>
      (h.keys.toList()..sort()).map((k) => '$k pasos: ${h[k]}').join('\n');
  print('Recetas: ${recetasSemilla.length}');
  print('ANTES (total $totalAntes pasos)\n${histograma(antes)}');
  print('DESPUÉS (total $totalDespues pasos)\n${histograma(despues)}');
  print('Con 3-4 pasos o sin finalización: ${cortas.length}');
  for (final c in cortas) {
    print(' - $c');
  }
  // Muestras para revisar a ojo.
  for (final titulo in [
    'Lentejas estofadas',
    'Conejo al ajillo',
    'Batido verde de espinacas y mango',
    'Tortilla de patatas',
  ]) {
    final s = recetasSemilla.where((r) => r.titulo == titulo).firstOrNull;
    if (s == null) continue;
    print('\n== $titulo');
    for (final paso in recetaDeSemilla(s, const []).pasos) {
      print(' - $paso');
    }
  }
}
