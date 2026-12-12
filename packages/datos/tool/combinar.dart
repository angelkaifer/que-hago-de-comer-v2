// Herramienta de revisión: plan combinado de dos guiones de serie.
// Uso: dart run tool/combinar.dart "lentejas estofadas" "pollo al horno" [desfase]
// ignore_for_file: avoid_print
import 'package:datos/src/semilla/guiones_carne_huevo.dart';
import 'package:datos/src/semilla/guiones_legumbre_pasta.dart';
import 'package:datos/src/semilla/guiones_muestra.dart';
import 'package:datos/src/semilla/guiones_otros.dart';
import 'package:datos/src/semilla/guiones_pescado_arroz.dart';
import 'package:datos/src/semilla/guiones_verdura_sopa.dart';
import 'package:nucleo/nucleo.dart';

void main(List<String> args) {
  final todos = [
    ...guionesMuestra,
    ...guionesLegumbrePasta,
    ...guionesCarneHuevo,
    ...guionesPescadoArroz,
    ...guionesVerduraSopa,
    ...guionesOtros,
  ];
  final elegidos = [
    for (final a in args.take(2))
      todos.firstWhere((g) => g.titulo.toLowerCase().contains(a.toLowerCase())),
  ];
  final platos = [
    for (final g in elegidos) (g.aGuion(), planificar(g.aGuion())),
  ];
  final c = combinar(platos, desfase: args.length > 2 ? int.parse(args[2]) : 0);
  print(
    '${elegidos.map((g) => g.titulo).join(' + ')}: por separado '
    '${c.porSeparado} · combinado ${c.total} · manos ${c.manos} · '
    'fuegos ${c.fuegos} · fines ${c.fines}',
  );
  for (final (i, p) in c.planes.indexed) {
    for (final a in p.avisos) {
      print('  [${a.minuto}] P$i AVISO ${a.texto}');
    }
  }
  for (final t in c.tareas) {
    final x = t.tarea;
    print(
      '  [${x.inicio}-${x.fin}] P${t.plato} ${x.tipo.name.padRight(8)} '
      '${t.recurso.name.padRight(5)} ${x.texto.length > 70 ? x.texto.substring(0, 70) : x.texto}',
    );
  }
}
