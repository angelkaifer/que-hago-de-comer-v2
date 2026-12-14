@Tags(['diag'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/ajustes/plan_avisos.dart';

void main() {
  List<(int, String, String)> diarios(PlanAvisos plan) => [
    for (final d in plan.diarios(
      textoComida: ('Comida', 'c'),
      textoCena: ('Cena', 'n'),
      cuerpoConNombre: (n) => 'Es la hora: $n.',
    ))
      (d.id, d.hora.texto, d.titulo),
  ];

  group('HoraDia', () {
    test('lee y escribe HH:MM', () {
      expect(HoraDia.leer('8:05')?.texto, '08:05');
      expect(HoraDia(18, 0), HoraDia.leer('18:00'));
      expect(HoraDia.leer('24:00'), isNull);
      expect(HoraDia.leer('aa:00'), isNull);
      expect(HoraDia.leer(null), isNull);
    });

    test('rechaza horas fuera de rango', () {
      expect(() => HoraDia(12, 60), throwsA(isA<ErrorDominio>()));
    });
  });

  group('PlanAvisos', () {
    test('el inicial no programa nada', () {
      final plan = PlanAvisos.inicial();
      expect(plan.comida.texto, '12:30');
      expect(plan.cena.texto, '20:00');
      expect(diarios(plan), isEmpty);
    });

    test('automáticos y con nombre usan ids distintos', () {
      final plan = PlanAvisos.inicial()
          .copiar(automaticos: true)
          .conHora(Momento.cena, HoraDia(21, 15))
          .guardarConNombre(' Merienda ', HoraDia(18, 0));
      expect(diarios(plan), [
        (1, '12:30', 'Comida'),
        (2, '21:15', 'Cena'),
        (101, '18:00', 'Merienda'),
      ]);
      expect(
        plan
            .diarios(
              textoComida: ('', ''),
              textoCena: ('', ''),
              cuerpoConNombre: (n) => 'Es la hora: $n.',
            )
            .last
            .cuerpo,
        'Es la hora: Merienda.',
      );
    });

    test('editar, quitar y apagar avisos con nombre', () {
      var plan = PlanAvisos.inicial()
          .guardarConNombre('Merienda', HoraDia(18, 0))
          .guardarConNombre('Desayuno', HoraDia(8, 0));
      expect(plan.conNombreActivos, isTrue);
      plan = plan.guardarConNombre('Almuerzo', HoraDia(11, 0), id: 1);
      expect(plan.conNombre.map((a) => a.nombre), ['Almuerzo', 'Desayuno']);
      plan = plan.quitarConNombre(1).guardarConNombre('Té', HoraDia(17, 0));
      expect(plan.conNombre.map((a) => a.id), [2, 3]);
      expect(diarios(plan.copiar(conNombreActivos: false)), isEmpty);
    });

    test('valida nombre y máximo', () {
      final plan = PlanAvisos.inicial();
      expect(
        () => plan.guardarConNombre('  ', HoraDia(8, 0)),
        throwsA(isA<ErrorDominio>()),
      );
      expect(
        () => plan.guardarConNombre('x' * 31, HoraDia(8, 0)),
        throwsA(isA<ErrorDominio>()),
      );
      var lleno = plan;
      for (var i = 0; i < PlanAvisos.maxConNombre; i++) {
        lleno = lleno.guardarConNombre('Aviso $i', HoraDia(8, i));
      }
      expect(
        () => lleno.guardarConNombre('Uno más', HoraDia(9, 0)),
        throwsA(isA<ErrorDominio>()),
      );
    });

    test('ida y vuelta en JSON', () {
      final plan = PlanAvisos.inicial()
          .copiar(automaticos: true, comida: HoraDia(13, 0))
          .guardarConNombre('Merienda', HoraDia(18, 0));
      expect(diarios(PlanAvisos.leer(plan.aJson())), diarios(plan));
    });

    test('JSON dañado da el plan inicial', () {
      expect(diarios(PlanAvisos.leer('{"automaticos": 3}')), isEmpty);
      expect(PlanAvisos.leer('no es json').comida.texto, '12:30');
    });

    test('migra el recordatorio antiguo a la comida', () {
      final plan = PlanAvisos.leer(null, recordatorioAntiguo: '11:00');
      expect(plan.automaticos, isTrue);
      expect(plan.comida.texto, '11:00');
      expect(PlanAvisos.leer('', recordatorioAntiguo: '').automaticos, isFalse);
    });
  });
}
