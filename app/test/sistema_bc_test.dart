import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:que_hago_de_comer/cocina/foto_accion.dart';
import 'package:que_hago_de_comer/recetas/fotos.dart';
import 'package:que_hago_de_comer/tema/paleta.dart';
import 'package:que_hago_de_comer/tema/tema.dart';

import 'ayudantes.dart';

double _luminancia(Color color) {
  double canal(double v) =>
      v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * canal(color.r) +
      0.7152 * canal(color.g) +
      0.0722 * canal(color.b);
}

double _contraste(Color a, Color b) {
  final la = _luminancia(a);
  final lb = _luminancia(b);
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  group('sistema B claro y C oscuro', () {
    test('colores y radios son los de cada sistema', () {
      // Editorial: crema más que blanco y azul noche.
      expect(Paleta.claro.fondo, const Color(0xFFF0E2CC));
      expect(Paleta.claro.superficie, const Color(0xFFF8F0DF));
      expect(Paleta.claro.acento, const Color(0xFF12263A));
      expect(Paleta.claro.radio, 20);
      expect(Paleta.oscuro.fondo, const Color(0xFF1C1917));
      expect(Paleta.oscuro.acento, const Color(0xFF93C5FD));
      expect(Paleta.oscuro.radio, Paleta.claro.radio);
      expect(temaClaro.brightness, Brightness.light);
      expect(temaOscuro.brightness, Brightness.dark);
      expect(temaClaro.scaffoldBackgroundColor, Paleta.claro.fondo);
      expect(temaOscuro.scaffoldBackgroundColor, Paleta.oscuro.fondo);
    });

    test('texto y acento contrastan al menos 4,5:1 en los dos temas', () {
      for (final c in [Paleta.claro, Paleta.oscuro]) {
        expect(_contraste(c.texto, c.fondo), greaterThanOrEqualTo(4.5));
        expect(
          _contraste(c.textoSecundario, c.fondo),
          greaterThanOrEqualTo(4.5),
        );
        expect(_contraste(c.acento, c.fondo), greaterThanOrEqualTo(4.5));
        expect(_contraste(c.sobreAcento, c.acento), greaterThanOrEqualTo(4.5));
        expect(_contraste(c.texto, c.superficie), greaterThanOrEqualTo(4.5));
        expect(_contraste(c.aviso, c.fondo), greaterThanOrEqualTo(4.5));
        expect(_contraste(c.positivo, c.fondo), greaterThanOrEqualTo(4.5));
        expect(
          _contraste(c.textoSecundario, c.superficie),
          greaterThanOrEqualTo(4.5),
        );
      }
    });

    test('el velo sobre foto deja el blanco por encima de 4,5:1', () {
      // Peor caso: foto blanca tras el velo negro.
      final gris = (255 * (1 - opacidadVeloFoto)).round();
      final trasVelo = Color.fromARGB(255, gris, gris, gris);
      expect(_contraste(Colors.white, trasVelo), greaterThanOrEqualTo(4.5));
    });
  });

  group('foto de acción acorde al paso', () {
    test('elige por acción e ingrediente del paso', () {
      expect(
        fotoAccionPara('Pocha la cebolla picada en el aceite.'),
        'pochar-cebolla',
      );
      expect(fotoAccionPara('Cuece la pasta en agua con sal.'), 'cocer-pasta');
      expect(fotoAccionPara('Bate los huevos con sal.'), 'batir-huevos');
      expect(fotoAccionPara('Hornea el pollo 40 minutos.'), 'hornear-pollo');
      expect(
        fotoAccionPara('Sofríe el pollo troceado hasta dorarlo.'),
        'sofreir-pollo',
      );
    });

    test('sin foto acorde, ninguna: ni genérica ni plato terminado', () {
      expect(fotoAccionPara('Añade el vino y deja que evapore.'), isNull);
      expect(fotoAccionPara('Sirve caliente.'), isNull);
      expect(fotoAccionPara('Pocha el puerro.'), isNull);
      expect(fotoAccionPara('Remueve con cuidado.'), isNull);
    });

    test('el banco tiene acciones con foto real, sin claves repetidas', () {
      expect(bancoAcciones.length, inInclusiveRange(30, 40));
      expect(
        bancoAcciones.map((f) => f.clave).toSet().length,
        bancoAcciones.length,
      );
    });
  });

  testWidgets(
    'las cuatro pestañas son Ideas de hoy, Recetario, Despensa y Casa',
    (tester) async {
      await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);
      for (final pestana in ['Ideas de hoy', 'Recetario', 'Despensa', 'Casa']) {
        expect(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(pestana),
          ),
          findsOneWidget,
        );
      }
      await tocar(
        tester,
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Casa'),
        ),
      );
      expect(find.text('Comensales'), findsOneWidget);
      expect(find.text('Historial'), findsOneWidget);
      expect(find.text('Lo que ha aprendido de tu familia'), findsOneWidget);
    },
  );

  testWidgets('tres ideas con foto de fondo, porqué y contexto', (
    tester,
  ) async {
    await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);
    await tocar(tester, find.text('Dame tres ideas'));

    // Contexto arriba: para quién y alergias separadas de los gustos.
    expect(find.textContaining('Carmen'), findsWidgets);
    expect(find.textContaining('Lucía: alergia a gluten'), findsOneWidget);
    // Tarjetas con foto y acciones claras.
    expect(find.byType(FotoFondo), findsWidgets);
    expect(find.text('Hacemos esta'), findsWidgets);
    await buscar(tester, find.text('Otras tres'));
    expect(find.text('Otras tres'), findsOneWidget);
    await buscar(
      tester,
      find.text('Todo queda en tu móvil. Sin cuentas y sin internet.'),
    );
    expect(
      find.text('Todo queda en tu móvil. Sin cuentas y sin internet.'),
      findsOneWidget,
    );
  });

  testWidgets('recetario en rejilla de dos columnas con foto grande', (
    tester,
  ) async {
    await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);
    await tocar(tester, find.text('Recetario'));
    final rejilla = tester.widget<GridView>(find.byType(GridView));
    final delegado =
        rejilla.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    expect(delegado.crossAxisCount, 2);
    expect(find.byType(FotoFondo), findsWidgets);
  });

  testWidgets('modo cocina: paso grande y botón «Hecho, siguiente paso»', (
    tester,
  ) async {
    await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);
    await tocar(tester, find.text('Recetario'));
    await tester.enterText(find.byType(TextField), 'lentejas estofadas');
    await asentar(tester);
    await tocar(tester, find.text('Lentejas estofadas'));
    await tocar(tester, find.text('Empezar a cocinar'));
    await tocar(tester, find.text('Empezar'));
    // Aviso previo de alergia: no es un paso de la receta.
    expect(find.textContaining('AVISO PREVIO'), findsOneWidget);
    expect(find.byType(FotoDelPaso), findsNothing);
    await tocar(tester, find.text('Hecho, siguiente paso'));
    // Preparación fusionada como paso 1.
    expect(find.textContaining('PASO 1 DE'), findsOneWidget);
  });
}
