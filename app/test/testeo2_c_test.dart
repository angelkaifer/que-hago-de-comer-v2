import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:que_hago_de_comer/ajustes/plan_avisos.dart';
import 'package:que_hago_de_comer/ajustes/servicios.dart';
import 'package:que_hago_de_comer/cocina/foto_accion.dart';
import 'package:que_hago_de_comer/datos/consultas.dart';
import 'package:que_hago_de_comer/l10n/app_localizations.dart';
import 'package:que_hago_de_comer/pantallas/ticket_pantalla.dart';
import 'package:que_hago_de_comer/restos/restos.dart';

import 'ayudantes.dart';

class _AvisosFalsos implements Avisos {
  final programados = <int, (String, String)>{};
  var permisosPedidos = 0;

  @override
  Future<bool> pedirPermiso() async {
    permisosPedidos++;
    return true;
  }

  @override
  Future<void> programar(AvisoDiario aviso) async {}

  @override
  Future<void> programarUnaVez(
    int id,
    DateTime cuando,
    String titulo,
    String cuerpo,
  ) async => programados[id] = (titulo, cuerpo);

  @override
  Future<void> cancelar(int id) async => programados.remove(id);

  @override
  Future<void> cancelarTodos() async => programados.clear();
}

Widget _conTextos(Widget hijo) => MaterialApp(
  localizationsDelegates: Textos.localizationsDelegates,
  supportedLocales: Textos.supportedLocales,
  home: hijo,
);

void main() {
  group('18: foto acorde al paso concreto o sin foto', () {
    test('los ejemplos de Angel ya no salen mal', () {
      // Amasar masa cuando dice mezclar la carne con el huevo.
      expect(
        fotoAccionPara(
          'Mezcla la carne con el huevo, el pan rallado, sal y pimienta, '
          'sin amasar de más.',
          ['500 g de carne', '1 huevo', '2 cdas. de pan rallado'],
        ),
        isNull,
      );
      // Cazuela de gambas cuando dice cocer el pollo, aunque las gambas
      // estén entre los ingredientes del paso.
      expect(
        fotoAccionPara('Cuece el pollo en el caldo 25 minutos.', [
          '1 pollo',
          '200 g de gambas',
        ]),
        isNull,
      );
      expect(
        fotoAccionPara('Cuece el pollo con las gambas 20 minutos.'),
        isNull,
      );
    });

    test('coincidencia fuerte sí lleva foto', () {
      expect(fotoAccionPara('Pocha la cebolla picada.'), 'pochar-cebolla');
      expect(fotoAccionPara('Sofríe la cebolla y el ajo.'), 'pochar-cebolla');
      expect(fotoAccionPara('Cuece la pasta en agua con sal.'), 'cocer-pasta');
      expect(fotoAccionPara('Bate los huevos con sal.'), 'batir-huevos');
      expect(fotoAccionPara('Hornea el pollo 40 minutos.'), 'hornear-pollo');
      expect(fotoAccionPara('Saltea las gambas 2 minutos.'), 'saltear-gambas');
      expect(
        fotoAccionPara('Amasa la harina con agua templada y sal.'),
        'amasar-pan',
      );
      expect(
        fotoAccionPara('Cuece las verduras al vapor 8 minutos.'),
        'vapor-verduras',
      );
      expect(fotoAccionPara('Cubre con queso y gratina.'), 'gratinar-queso');
    });

    test('ante la duda, sin foto', () {
      // Negación: lo que se dice que no se haga no lleva foto de hacerlo.
      expect(fotoAccionPara('No frías el huevo todavía.'), isNull);
      // Participio al servir no es la acción ahora.
      expect(fotoAccionPara('Sirve el pollo asado con patatas.'), isNull);
      // Otra proteína junto al verbo.
      expect(fotoAccionPara('Sofríe la cebolla y la carne.'), isNull);
      expect(fotoAccionPara('Bate los huevos con el atún.'), isNull);
      // Dos acciones distintas con foto en el mismo paso.
      expect(fotoAccionPara('Fríe las patatas y bate los huevos.'), isNull);
      // El ingrediente era de la acción anterior.
      expect(fotoAccionPara('Saca el pollo y saltea la verdura.'), isNull);
      // La foto enseña otra cosa: espárragos, lentejas, pollo entero.
      expect(fotoAccionPara('Asa las verduras a la plancha.'), isNull);
      expect(fotoAccionPara('Cuece los garbanzos 40 minutos.'), isNull);
      expect(fotoAccionPara('Hornea las pechugas de pollo.'), isNull);
      expect(fotoAccionPara('Hornea las patatas 30 minutos.'), isNull);
      expect(fotoAccionPara('Remueve el guiso con cuidado.'), isNull);
      // Sin ingrediente nombrado junto al verbo.
      expect(fotoAccionPara('Sofríelas hasta dorarlas.'), isNull);
      expect(fotoAccionPara('Pocha el puerro.'), isNull);
    });

    test('cada clave del banco tiene fichero y crédito de verdad', () {
      final creditos = (jsonDecode(
        File('assets/acciones/creditos.json').readAsStringSync(),
      ) as Map).keys.cast<String>().toSet();
      for (final foto in bancoAcciones) {
        expect(
          File('assets/acciones/${foto.clave}.webp').existsSync(),
          isTrue,
          reason: '${foto.clave} sin fichero',
        );
        expect(creditos, contains(foto.clave), reason: foto.clave);
      }
      // Las que enseñaban otra cosa están fuera del banco.
      final claves = bancoAcciones.map((f) => f.clave).toSet();
      expect(claves, isNot(contains('hornear-patatas')));
      expect(claves, isNot(contains('remover-guiso')));
      expect(claves, isNot(contains('revolver-huevos')));
    });
  });

  group('24: ticket con carga y no reconocido', () {
    testWidgets('leyendo ticket: círculo y texto', (tester) async {
      await tester.pumpWidget(_conTextos(const PantallaLeyendoTicket()));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Leyendo el ticket…'), findsOneWidget);
    });

    testWidgets('no reconocido: mensaje, recomendación y reintento', (
      tester,
    ) async {
      var reintentos = 0;
      await tester.pumpWidget(
        _conTextos(
          PantallaTicketNoReconocido(alReintentar: () => reintentos++),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('No hemos podido reconocer el ticket'),
        findsOneWidget,
      );
      expect(find.textContaining('ticket plano'), findsOneWidget);
      await tester.tap(find.text('Intentarlo de nuevo'));
      expect(reintentos, 1);
      expect(find.text('Volver a la despensa'), findsOneWidget);
    });

    testWidgets('ticket sin productos va a no reconocido, no a lista vacía', (
      tester,
    ) async {
      await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);
      final contexto = tester.element(find.byType(Scaffold).first);
      Navigator.of(contexto).push(
        MaterialPageRoute<void>(
          builder: (_) => const TicketPantalla(texto: 'gracias por su visita'),
        ),
      );
      await asentar(tester);
      expect(
        find.textContaining('No hemos podido reconocer el ticket'),
        findsOneWidget,
      );
    });
  });

  group('22: qué tal como notificación y restos sin notificación', () {
    testWidgets('notifica aunque no haya avisos diarios, y por dos platos', (
      tester,
    ) async {
      final avisos = _AvisosFalsos();
      await abrir(
        tester,
        DateTime(2026, 12, 11, 13),
        comensales: familia,
        extra: [avisosProvider.overrideWithValue(avisos)],
      );
      final contenedor = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).first),
      );
      final recetas = await tester.runAsync(
        () => contenedor.read(recetasProvider.future),
      );
      final una = recetas!.first;
      final otra = recetas[1];
      await tester.runAsync(() async {
        await contenedor.read(queTalProvider.notifier).programar(una);
        await contenedor.read(queTalProvider.notifier).programar(otra);
      });
      // Dos notificaciones, una por plato, sin pedir permiso al
      // terminar de cocinar (se pide al configurar el perfil).
      expect(avisos.programados.length, 2);
      expect(avisos.permisosPedidos, 0);
      for (final (_, cuerpo) in avisos.programados.values) {
        expect(cuerpo, contains('qué os ha parecido'));
        expect(cuerpo, contains('si ha sobrado'));
      }
      // La cola guarda los dos: ninguno pisa al otro.
      final cola = contenedor.read(queTalProvider).value!;
      expect(cola.map((q) => q.recetaId), containsAll([una.id, otra.id]));
    });

    testWidgets('anotar restos está en Hoy sin esperar notificación', (
      tester,
    ) async {
      await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);
      await buscar(tester, find.text('Añadir a la nevera'));
      expect(find.text('Añadir a la nevera'), findsOneWidget);
      await tocar(tester, find.text('Añadir a la nevera'));
      expect(find.textContaining('¿De qué ha sobrado?'), findsWidgets);
    });
  });

  group('36: la pestaña es Despensa', () {
    testWidgets('la barra dice Despensa y no Cocina', (tester) async {
      await abrir(tester, DateTime(2026, 12, 11, 13), comensales: familia);
      final barra = find.byType(NavigationBar);
      expect(
        find.descendant(of: barra, matching: find.text('Despensa')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: barra, matching: find.text('Cocina')),
        findsNothing,
      );
    });
  });
}
