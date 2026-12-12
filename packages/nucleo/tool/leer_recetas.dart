// Herramienta de desarrollo: muestra lo que el importador lee de ficheros de
// texto, para afinar el lector con casos reales.
//
// Uso (desde packages/nucleo):
//   dart run tool/leer_recetas.dart ruta/a/receta.txt [otra.txt …]
// ignore_for_file: avoid_print

import 'dart:io';

import 'package:nucleo/nucleo.dart';

void main(List<String> rutas) {
  if (rutas.isEmpty) {
    stderr.writeln('Uso: dart run tool/leer_recetas.dart fichero.txt […]');
    exitCode = 64;
    return;
  }
  for (final ruta in rutas) {
    final resultado = leerRecetas(
      Documento.deTexto(File(ruta).readAsStringSync(), origen: ruta),
    );
    print(
      '=== $ruta: ${resultado.recetas.length} recetas, '
      '${resultado.descartado} líneas descartadas',
    );
    for (final r in resultado.recetas) {
      print(
        '# ${r.titulo} · confianza ${r.confianza.toStringAsFixed(2)} · '
        'raciones ${r.raciones ?? '?'} · ${r.minutos ?? '?'} min · '
        'dudas: ${r.dudas.isEmpty ? 'ninguna' : r.dudas.join(', ')}',
      );
      for (final i in r.ingredientes) {
        print('  - $i');
      }
      for (final (n, p) in r.pasos.indexed) {
        print('  ${n + 1}. $p');
      }
      for (final n in r.notas) {
        print('  * $n');
      }
    }
  }
}
