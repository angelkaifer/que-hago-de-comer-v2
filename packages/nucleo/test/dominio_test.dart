import 'package:nucleo/nucleo.dart';
import 'package:test/test.dart';

void main() {
  group('Dia', () {
    test('se lee y se escribe en ISO', () {
      expect(Dia.parse('2026-12-11').iso, '2026-12-11');
      expect(Dia(2026, 1, 5).toString(), '2026-01-05');
    });

    test('rechaza fechas imposibles', () {
      expect(() => Dia.parse('2026-02-30'), throwsFormatException);
      expect(() => Dia.parse('11/12/2026'), throwsFormatException);
    });

    test('distingue fines de semana', () {
      expect(Dia(2026, 12, 12).esFinDeSemana, isTrue);
      expect(Dia(2026, 12, 13).esFinDeSemana, isTrue);
      expect(Dia(2026, 12, 11).esFinDeSemana, isFalse);
    });

    test('cuenta días y cruza meses sin errores de horario', () {
      expect(Dia(2026, 3, 30).diasDesde(Dia(2026, 3, 28)), 2);
      expect(Dia(2026, 12, 31).sumar(1), Dia(2027, 1, 1));
      expect(Dia.de(DateTime(2026, 12, 11, 23, 59)), Dia(2026, 12, 11));
      expect(Dia(2026, 1, 1).compareTo(Dia(2026, 1, 2)), lessThan(0));
      expect({Dia(2026, 1, 1), Dia(2026, 1, 1)}.length, 1);
    });
  });

  group('Dieta', () {
    final viernes = Dia(2026, 12, 11);
    final sabado = Dia(2026, 12, 12);

    test('estricta filtra siempre, también en fin de semana', () {
      final d = Dieta(tipo: TipoDieta.vegetariana, libreFinesDeSemana: true);
      expect(d.filtraEn(sabado, Momento.comida, const []), isTrue);
    });

    test('flexible con findes libres se relaja el sábado', () {
      final d = Dieta(
        tipo: TipoDieta.sinCerdo,
        flexibilidad: Flexibilidad.flexible,
        libreFinesDeSemana: true,
      );
      expect(d.filtraEn(viernes, Momento.comida, const []), isTrue);
      expect(d.filtraEn(sabado, Momento.cena, const []), isFalse);
    });

    test('un día especial relaja solo su momento', () {
      final d = Dieta(
        tipo: TipoDieta.sinCerdo,
        flexibilidad: Flexibilidad.flexible,
      );
      final especial = [DiaEspecial(dia: viernes, momento: Momento.cena)];
      expect(d.filtraEn(viernes, Momento.cena, especial), isFalse);
      expect(d.filtraEn(viernes, Momento.comida, especial), isTrue);
      final todoElDia = [DiaEspecial(dia: viernes, motivo: 'Cumpleaños')];
      expect(d.filtraEn(viernes, Momento.comida, todoElDia), isFalse);
    });

    test('se compara por valor', () {
      expect(Dieta(tipo: TipoDieta.vegana), Dieta(tipo: TipoDieta.vegana));
      expect(
        Dieta(tipo: TipoDieta.vegana).hashCode,
        Dieta(tipo: TipoDieta.vegana).hashCode,
      );
    });
  });

  group('Comensal y receta validan sus datos', () {
    test('nombre obligatorio y recortado', () {
      expect(Comensal(id: 1, nombre: '  Lucía ').nombre, 'Lucía');
      expect(() => Comensal(id: 1, nombre: '  '), throwsA(isA<ErrorDominio>()));
    });

    test('no admite la misma dieta dos veces', () {
      expect(
        () => Comensal(
          id: 1,
          nombre: 'Carmen',
          dietas: [
            Dieta(tipo: TipoDieta.vegana),
            Dieta(tipo: TipoDieta.vegana, flexibilidad: Flexibilidad.flexible),
          ],
        ),
        throwsA(isA<ErrorDominio>()),
      );
    });

    test('la receta sirve al menos para un momento y tiene tiempo', () {
      expect(
        () => Receta(
          id: 1,
          titulo: 'X',
          grupo: GrupoPlato.otro,
          minutos: 10,
          raciones: 2,
          aptaComida: false,
          aptaCena: false,
        ),
        throwsA(isA<ErrorDominio>()),
      );
      expect(
        () => Receta(
          id: 1,
          titulo: 'X',
          grupo: GrupoPlato.otro,
          minutos: 0,
          raciones: 2,
        ),
        throwsA(isA<ErrorDominio>()),
      );
      expect(
        () => Receta(
          id: 1,
          titulo: 'X',
          grupo: GrupoPlato.otro,
          minutos: 5,
          raciones: 0,
        ),
        throwsA(isA<ErrorDominio>()),
      );
    });

    test('los pasos vacíos se descartan y la copia conserva el resto', () {
      final r = Receta(
        id: 1,
        titulo: 'Lentejas',
        grupo: GrupoPlato.legumbre,
        minutos: 40,
        raciones: 4,
        pasos: const ['Remojar', '  ', ' Cocer '],
        aptaCena: false,
      );
      expect(r.pasos, ['Remojar', 'Cocer']);
      expect(r.sirvePara(Momento.cena), isFalse);
      final archivada = r.copiar(archivada: true, id: 2);
      expect(archivada.archivada, isTrue);
      expect(archivada.titulo, 'Lentejas');
      expect(archivada.id, 2);
      expect(
        Comida(
          dia: Dia(2026, 1, 1),
          momento: Momento.cena,
          recetaId: 1,
          comensales: const {1},
        ).comensales,
        {1},
      );
      expect(
        () => Comida(
          dia: Dia(2026, 1, 1),
          momento: Momento.cena,
          recetaId: 1,
          comensales: const {},
        ),
        throwsA(isA<ErrorDominio>()),
      );
      expect(const ErrorDominio('x').toString(), contains('x'));
    });
  });

  group('Ingredientes', () {
    final catalogo = [
      IngredienteBase(id: 1, nombre: 'Cebolla', sinonimos: ['cebolleta']),
      IngredienteBase(id: 2, nombre: 'pimiento'),
      IngredienteBase(id: 3, nombre: 'pimiento rojo'),
      IngredienteBase(id: 4, nombre: 'sal', basico: true),
      IngredienteBase(id: 5, nombre: 'Merluza'),
    ];

    test('normaliza tildes y mayúsculas pero conserva la ñ', () {
      expect(normalizar('  Piña  ÁCIDA '), 'piña acida');
    });

    test('reconoce nombre, sinónimo y plural', () {
      expect(reconocerIngrediente('2 cebolletas', catalogo), 1);
      expect(reconocerIngrediente('1 Cebolla grande', catalogo), 1);
      expect(reconocerIngrediente('400 g de merluza', catalogo), 5);
    });

    test('prefiere el nombre más largo', () {
      expect(reconocerIngrediente('1 pimiento rojo', catalogo), 3);
    });

    test('no confunde palabras que contienen otra', () {
      expect(reconocerIngrediente('salsa de tomate', catalogo), isNull);
      expect(reconocerIngrediente('sal al gusto', catalogo), 4);
    });

    test('la línea exige texto', () {
      expect(() => LineaIngrediente(texto: ' '), throwsA(isA<ErrorDominio>()));
    });
  });
}
