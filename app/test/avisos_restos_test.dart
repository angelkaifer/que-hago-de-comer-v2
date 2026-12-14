@Tags(['diag'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/ajustes/avisos.dart';
import 'package:que_hago_de_comer/ajustes/plan_avisos.dart';
import 'package:que_hago_de_comer/l10n/app_localizations.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));
  final textos = lookupTextos(const Locale('es'));
  final hoy = Dia.parse('2026-12-11');
  final restos = <RestoAviso>[(titulo: 'Lentejas', caduca: hoy)];

  test('el último día va dentro del aviso del día en que suena', () {
    final cuerpo = cuerpoConRestos(
      textos,
      'Tienes tres ideas para la comida.',
      HoraDia(13, 30),
      DateTime(2026, 12, 11, 10),
      restos,
    );
    expect(
      cuerpo,
      'Tienes tres ideas para la comida. Último día para Lentejas '
      '(viernes 11).',
    );
  });

  test('si el aviso ya sonó hoy, mira el día siguiente', () {
    final cuerpo = cuerpoConRestos(
      textos,
      'Tienes tres ideas para la cena.',
      HoraDia(20, 0),
      DateTime(2026, 12, 11, 21),
      restos,
    );
    expect(cuerpo, 'Tienes tres ideas para la cena.');
  });
}
