// Herramienta de revisión: imprime el plan de tiempos de cada guion de serie.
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
  final filtro = args.isEmpty ? null : args.first.toLowerCase();
  var ahorroTotal = 0, conAhorro = 0;
  for (final g in todos) {
    final plan = planificar(g.aGuion());
    ahorroTotal += plan.ahorro;
    if (plan.ahorro > 0) conAhorro++;
    if (filtro == 'resumen') {
      print(
        '${g.titulo}: receta ${g.minutos} · serie ${plan.enSerie} · plan ${plan.total} · activo ${plan.activo} · adel ${plan.adelantadas.length} · prev ${plan.previas.length} · horno ${plan.avisos.length}${plan.hornoMovido == null ? '' : ' (movido)'}',
      );
      continue;
    }
    if (filtro != null && !g.titulo.toLowerCase().contains(filtro)) continue;
    print(
      '\n== ${g.titulo} (receta ${g.minutos} min; serie ${plan.enSerie}; plan ${plan.total}; activo ${plan.activo})',
    );
    for (final p in plan.previas) {
      print('  ANTES: ${p.titulo}: ${p.texto} (${p.horas} h)');
    }
    for (final a in plan.avisos) {
      print('  [${a.minuto}] AVISO ${a.texto}');
    }
    for (final t in plan.tareas) {
      print(
        '  [${t.inicio}-${t.fin}] ${t.tipo.name.padRight(8)} ${t.adelantada ? '↑(durante ${t.durante}) ' : ''}#${t.paso} ${t.texto}',
      );
    }
  }
  print(
    '\nRecetas con ahorro: $conAhorro/${todos.length}; ahorro total $ahorroTotal min',
  );
}
