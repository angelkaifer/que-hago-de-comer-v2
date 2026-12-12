import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

const _texto = '''
{"u":"Sartén honda","o":"Patata confitada, no frita.","f":[
 {"n":"Confitar","d":"25 min","r":"Aceite a fuego medio, 25 min.","p":[
  {"a":"Echa la patata al aceite.","i":["400 ml de aceite"],"f":"Medio",
   "t":"confitar","hc":"Aceite caliente: échala despacio."},
  {"a":"Remueve de vez en cuando.","m":22,"c":"se rompe al apretarla.",
   "w":"Así se cuece y no se fríe.","e":"Fuego fuerte: dura por dentro.",
   "p":"Bate los huevos.","h":"Lávate las manos tras tocar el huevo."}]},
 {"n":"Cuajar","d":"5 min","r":"Vuelta con plato.","p":[
  {"a":"Cuaja la tortilla.","m":2}]}]}
''';

void main() {
  final guion = GuionReceta.desdeTexto(_texto);

  test('lee el formato compacto y vuelve a escribirlo igual', () {
    expect(guion.fases, hasLength(2));
    expect(guion.utensilios, 'Sartén honda');
    expect(guion.clave, startsWith('Patata'));
    expect(guion.tecnicas, {'confitar'});
    final otra = GuionReceta.desdeTexto(guion.aTexto());
    expect(otra.aTexto(), guion.aTexto());
    expect(otra.pasos.first.ingredientes, ['400 ml de aceite']);
  });

  test('los pasos planos llevan los minutos para el temporizador', () {
    expect(guion.pasosPlanos, [
      'Echa la patata al aceite.',
      'Remueve de vez en cuando. (22 min)',
      'Cuaja la tortilla. (2 min)',
    ]);
  });

  test('recordatorio: una línea por fase con los avisos críticos', () {
    final v = pasosParaNivel(guion, NivelCocina.recordatorio);
    expect(v.map((p) => p.texto), [
      'Aceite a fuego medio, 25 min.',
      'Vuelta con plato.',
    ]);
    expect(v.first.fase, 'Confitar');
    expect(v.first.criticos, ['Aceite caliente: échala despacio.']);
    expect(v.last.criticos, isEmpty);
  });

  test('normal: cada paso con punto y fuego, sin explicaciones', () {
    final v = pasosParaNivel(guion, NivelCocina.normal);
    expect(v, hasLength(3));
    expect(v[0].fase, 'Confitar');
    expect(v[1].fase, isNull);
    expect(v[2].fase, 'Cuajar');
    expect(v[1].duracion, const Duration(minutes: 22));
    expect(v[1].listoCuando, isNotNull);
    expect(v[0].fuego, 'Medio');
    expect(v[0].criticos, hasLength(1));
    expect(v[1].porque, isNull);
    expect(v[1].higiene, isNull);
    expect(v[0].tecnica, isNull);
  });

  test('paso a paso: lo muestra todo', () {
    final v = pasosParaNivel(guion, NivelCocina.pasoAPaso);
    expect(v[0].tecnica, 'confitar');
    expect(v[1].porque, isNotNull);
    expect(v[1].error, isNotNull);
    expect(v[1].mientras, 'Bate los huevos.');
    expect(v[1].higiene, isNotNull);
    expect(v[2].duracion, const Duration(minutes: 2));
  });

  test('el consejo de guardar lo que sobra no sale en los pasos', () {
    final conSobras = GuionReceta.desdeTexto(
      '{"f":[{"n":"Servir","d":"1 min","r":"Sirve.","p":['
      '{"a":"Sirve.","h":"Si sobra, a la nevera.",'
      '"hc":"si sobra arroz, enfríalo ya."}]}]}',
    );
    for (final nivel in NivelCocina.values) {
      final v = pasosParaNivel(conSobras, nivel);
      expect(v.single.criticos, isEmpty);
      expect(v.single.higiene, isNull);
    }
  });

  test('pasos sencillos para recetas sin guion', () {
    final v = pasosSencillos(['Uno', 'Dos']);
    expect(v.map((p) => p.texto), ['Uno', 'Dos']);
    expect(v.first.duracion, isNull);
  });

  group('alergias en la mesa', () {
    test('sin alergias no hay paso previo', () {
      expect(pasoAlergias({}, {Alergeno.huevo}), isNull);
    });

    test('avisa de limpiar y de no reutilizar', () {
      final p = pasoAlergias({Alergeno.gluten, Alergeno.lacteos}, {})!;
      expect(p.texto, contains('gluten y lácteos'));
      expect(p.criticos, hasLength(1));
      expect(p.higiene, isNotNull);
    });

    test('si la receta lleva el alérgeno, ración aparte y primero', () {
      final p = pasoAlergias({Alergeno.huevo}, {Alergeno.huevo})!;
      expect(p.criticos.first, contains('aparte'));
      expect(p.criticos, hasLength(2));
    });
  });

  group('errores de formato', () {
    test('JSON roto', () {
      expect(() => GuionReceta.desdeTexto('{'), throwsA(isA<ErrorDominio>()));
    });

    test('tipos equivocados', () {
      for (final t in [
        '[]',
        '{"f":[]}',
        '{"f":"x"}',
        '{"f":[{"n":"A","r":"B","p":[]}]}',
        '{"f":[{"n":"A","r":"B","p":[{"a":1}]}]}',
        '{"f":[{"n":"A","r":"B","p":[{"a":"x","m":"5"}]}]}',
        '{"f":[{"n":"A","r":"B","p":[{"a":"x","m":0}]}]}',
        '{"f":[{"n":"A","r":"B","p":["x"]}]}',
        '{"f":[{"n":"","r":"B","p":[{"a":"x"}]}]}',
      ]) {
        expect(
          () => GuionReceta.desdeTexto(t),
          throwsA(isA<ErrorDominio>()),
          reason: t,
        );
      }
    });
  });

  test('el glosario explica cada técnica', () {
    expect(glosarioCocina.length, greaterThanOrEqualTo(30));
    for (final MapEntry(:key, :value) in glosarioCocina.entries) {
      expect(key, key.toLowerCase());
      expect(value.definicion, isNotEmpty);
      expect(value.listoCuando, isNotEmpty);
      expect(value.error, isNotEmpty);
    }
  });

  test('el nivel de cocina se guarda en el comensal', () {
    final c = Comensal(id: 1, nombre: 'Ana', nivelCocina: NivelCocina.normal);
    expect(c.copiar(nombre: 'Ana M.').nivelCocina, NivelCocina.normal);
    expect(c.copiar(noCocina: true).nivelCocina, isNull);
    expect(NivelCocina.pasoAPaso.etiqueta, 'Paso a paso');
  });

  test('la receta copia y versiona su guion', () {
    final r = Receta(
      id: 3,
      titulo: 'Tortilla',
      grupo: GrupoPlato.huevo,
      minutos: 40,
      raciones: 4,
      aptaComida: true,
      aptaCena: true,
      origen: OrigenReceta.semilla,
      pasos: guion.pasosPlanos,
      guion: guion,
    );
    expect(r.version('Tortilla 2').guion, same(guion));
    expect(r.copiar(minutos: 50).guion, same(guion));
    expect(r.copiar(minutos: 50).minutos, 50);
    final sin = r.copiar(pasos: ['Otro'], sinGuion: true);
    expect(sin.guion, isNull);
    expect(sin.pasos, ['Otro']);
  });
}
