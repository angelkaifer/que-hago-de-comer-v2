@Tags(['diag'])
library;

import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:que_hago_de_comer/ajustes/plan_avisos.dart';
import 'package:que_hago_de_comer/ajustes/servicios.dart';

import 'ayudantes.dart';

class _ArchivosFalsos implements Archivos {
  String? nombre;
  String? compartido;
  String? paraElegir;

  @override
  Future<void> compartir(String nombre, String contenido) async {
    this.nombre = nombre;
    compartido = contenido;
  }

  @override
  Future<String?> elegir() async => paraElegir;
}

class _AvisosFalsos implements Avisos {
  _AvisosFalsos({this.permiso = true});

  final bool permiso;
  final programados = <int, String>{};

  @override
  Future<bool> pedirPermiso() async => permiso;

  @override
  Future<void> programar(AvisoDiario aviso) async =>
      programados[aviso.id] = '${aviso.hora.texto} ${aviso.titulo}';

  @override
  Future<void> programarUnaVez(
    int id,
    DateTime cuando,
    String titulo,
    String cuerpo,
  ) async => programados[id] = '$cuando $titulo';

  @override
  Future<void> cancelar(int id) async => programados.remove(id);

  @override
  Future<void> cancelarTodos() async => programados.clear();
}

void main() {
  final hoy = DateTime(2026, 12, 11, 13);

  Future<void> abrirAjustes(WidgetTester tester) async {
    await tocar(tester, find.byTooltip('Ajustes'));
  }

  testWidgets('exporta, borra y restaura una copia', (tester) async {
    final archivos = _ArchivosFalsos();
    final db = await abrir(
      tester,
      hoy,
      comensales: familia,
      extra: [
        archivosProvider.overrideWithValue(archivos),
        avisosProvider.overrideWithValue(_AvisosFalsos()),
      ],
    );
    await abrirAjustes(tester);

    await tocar(tester, find.text('Exportar copia'));
    expect(archivos.nombre, 'que-hago-de-comer-2026-12-11.json');
    expect(archivos.compartido, contains('Lucía'));

    await tocar(tester, find.text('Borrar todos los datos'));
    await tocar(tester, find.text('Borrar'));
    await esperarA(tester, find.text('Datos borrados.'));
    expect(find.text('Datos borrados.'), findsOneWidget);
    expect(
      await tester.runAsync(() => RepositorioComensalesSql(db).todos()),
      isEmpty,
    );

    archivos.paraElegir = archivos.compartido;
    await tocar(tester, find.text('Restaurar copia'));
    await tocar(tester, find.text('Confirmar'));
    await esperarA(tester, find.text('Copia restaurada.'));
    expect(find.text('Copia restaurada.'), findsOneWidget);
    expect(
      (await tester.runAsync(() => RepositorioComensalesSql(db).todos()))!
          .map((c) => c.nombre),
      ['Carmen', 'Lucía'],
    );

    archivos.paraElegir = '{"formato": "otra"}';
    await tocar(tester, find.text('Restaurar copia'));
    await tocar(tester, find.text('Confirmar'));
    await esperarA(tester, find.text('El fichero no es una copia de la app.'));
    expect(find.text('El fichero no es una copia de la app.'), findsOneWidget);
  });

  testWidgets('avisos de comida y cena con hora propia', (tester) async {
    final avisos = _AvisosFalsos();
    final db = await abrir(
      tester,
      hoy,
      extra: [avisosProvider.overrideWithValue(avisos)],
    );
    await abrirAjustes(tester);

    await tocar(tester, find.text('Avisos de comida y cena'));
    await esperarA(tester, find.text('Aviso de la cena'));
    expect(avisos.programados, {
      1: '12:30 ¿Qué hago de comer?',
      2: '20:00 ¿Qué hago de cenar?',
    });

    await tocar(tester, find.text('Aviso de la cena'));
    await tocar(tester, find.text('ACEPTAR'));
    await esperarA(tester, find.text('Aviso de la cena'));
    expect(avisos.programados[2], '20:00 ¿Qué hago de cenar?');
    expect(
      await tester.runAsync(() => RepositorioAjustesSql(db).leer('avisos')),
      contains('"automaticos":true'),
    );

    await tocar(tester, find.text('Avisos de comida y cena'));
    await asentar(tester);
    expect(avisos.programados, isEmpty);
    expect(find.text('Aviso de la cena'), findsNothing);
  });

  testWidgets('avisos con nombre: añadir, editar y quitar', (tester) async {
    final avisos = _AvisosFalsos();
    await abrir(tester, hoy, extra: [avisosProvider.overrideWithValue(avisos)]);
    await abrirAjustes(tester);

    await tocar(tester, find.text('Avisos con nombre'));
    await buscar(tester, find.text('Añadir aviso'));
    await tocar(tester, find.text('Añadir aviso'));
    await escribir(tester, find.byType(TextField), 'Merienda');
    await tocar(tester, find.text('Guardar'));
    await esperarA(tester, find.text('Merienda'));
    expect(avisos.programados, {101: '18:00 Merienda'});

    await tocar(tester, find.text('Merienda'));
    await escribir(tester, find.byType(TextField), 'Desayuno');
    await tocar(tester, find.text('Guardar'));
    await esperarA(tester, find.text('Desayuno'));
    expect(avisos.programados, {101: '18:00 Desayuno'});

    await tocar(tester, find.byTooltip('Quitar aviso'));
    await asentar(tester);
    expect(find.text('Desayuno'), findsNothing);
    expect(avisos.programados, isEmpty);

    await tocar(tester, find.text('Añadir aviso'));
    await escribir(tester, find.byType(TextField), '   ');
    await tocar(tester, find.text('Guardar'));
    await esperarA(tester, find.text('Ponle un nombre al aviso.'));
    expect(find.text('Ponle un nombre al aviso.'), findsOneWidget);
  });

  testWidgets('sin permiso de notificaciones lo explica', (tester) async {
    await abrir(
      tester,
      hoy,
      extra: [avisosProvider.overrideWithValue(_AvisosFalsos(permiso: false))],
    );
    await abrirAjustes(tester);
    await tocar(tester, find.text('Avisos de comida y cena'));
    await esperarA(tester, find.textContaining('Sin permiso'));
    expect(find.textContaining('Sin permiso'), findsOneWidget);
    expect(find.text('Aviso de la comida'), findsNothing);
  });

  testWidgets('migra el recordatorio de versiones anteriores', (tester) async {
    final avisos = _AvisosFalsos();
    final db = BaseDatos(NativeDatabase.memory());
    await tester.runAsync(
      () => RepositorioAjustesSql(db).escribir('aviso', '11:00'),
    );
    await abrir(
      tester,
      hoy,
      base: db,
      extra: [avisosProvider.overrideWithValue(avisos)],
    );
    await abrirAjustes(tester);
    // «Tu perfil» y el presupuesto van arriba: el aviso queda más abajo.
    await buscar(tester, find.text('11:00'));
    expect(find.text('11:00'), findsOneWidget);
  });

  testWidgets('muestra las licencias', (tester) async {
    await abrir(tester, hoy);
    await abrirAjustes(tester);
    await tocar(tester, find.text('Licencias'));
    expect(find.byType(LicensePage), findsOneWidget);
  });
}
