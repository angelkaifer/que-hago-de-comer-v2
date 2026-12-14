import 'dart:convert';

import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';
import 'package:que_hago_de_comer/hoy/aprender.dart';
import 'package:que_hago_de_comer/hoy/aprendizaje_unico.dart';
import 'package:que_hago_de_comer/hoy/eleccion.dart';
import 'package:que_hago_de_comer/hoy/habeis_comido.dart';
import 'package:que_hago_de_comer/menu/menu_personalizado.dart';
import 'package:que_hago_de_comer/menu/menu_vistas.dart';

import 'ayudantes.dart';

final _ahora = DateTime(2026, 12, 14, 13); // lunes, hora de comer
final _hoy = Dia(2026, 12, 14);

final _comensales = <Comensal>[
  Comensal(id: 0, nombre: 'Carmen'),
  Comensal(id: 0, nombre: 'Lucía'),
];

Future<BaseDatos> _baseSembrada(
  WidgetTester tester, {
  Map<String, String> ajustes = const {},
}) async {
  final db = BaseDatos(NativeDatabase.memory());
  await tester.runAsync(() async {
    await sembrar(db);
    final repo = RepositorioAjustesSql(db);
    for (final entrada in ajustes.entries) {
      await repo.escribir(entrada.key, entrada.value);
    }
  });
  return db;
}

Future<Receta> _recetaPorTitulo(BaseDatos db, String titulo) async {
  final recetas = await RepositorioRecetasSql(db).todas();
  return recetas.firstWhere((r) => r.titulo == titulo);
}

void main() {
  testWidgets('1. icono de Ideas de hoy centrado sobre su etiqueta', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await abrir(tester, _ahora, comensales: _comensales);
    final etiqueta = find.text('Ideas de hoy');
    expect(etiqueta, findsOneWidget);
    final centroEtiqueta = tester.getCenter(etiqueta);
    // Primer quinto de la barra: su centro es 412/10.
    expect(centroEtiqueta.dx, closeTo(412 / 10, 2));
    final icono = find.byIcon(Icons.restaurant);
    expect(tester.getCenter(icono).dx, closeTo(centroEtiqueta.dx, 2));
  });

  testWidgets(
    '2. ciclo elección → cocinar → Listo, buen provecho → Habéis comido',
    (tester) async {
      tester.view
        ..physicalSize = const Size(412, 915)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = await _baseSembrada(tester);
      final batido = await tester.runAsync(
        () => _recetaPorTitulo(db, 'Batido verde de espinacas y mango'),
      );
      await tester.runAsync(() async {
        await RepositorioAjustesSql(db).escribir(
          claveEleccionPlatos,
          jsonEncode(
            EleccionPlatos(
              dia: _hoy,
              momento: Momento.comida,
              platos: [
                PlatoElegido(
                  recetaId: batido!.id,
                  titulo: batido.titulo,
                  paraIds: const [1, 2],
                  paraNombres: const ['Carmen', 'Lucía'],
                ),
              ],
            ).aDatos(),
          ),
        );
      });
      final reloj = RelojMovil(_ahora);
      await abrir(
        tester,
        _ahora,
        base: db,
        comensales: _comensales,
        relojMovil: reloj,
      );
      expect(find.text('A cocinar hoy'), findsOneWidget);
      await tocar(tester, find.text('Cocinar'));
      await tocar(tester, find.text('Empezar'));
      for (var i = 0; i < 12; i++) {
        if (find.text('Terminar').evaluate().isNotEmpty) break;
        await tocar(tester, find.text('Hecho, siguiente paso'));
      }
      await tocar(tester, find.text('Terminar'));
      if (find.text('Entendido').evaluate().isNotEmpty) {
        await tocar(tester, find.text('Entendido'));
      }
      expect(find.textContaining('Buen provecho'), findsOneWidget);
      await tocar(tester, find.text('Volver al inicio'));
      // Antes de comer no se pide opinión: queda pendiente.
      expect(find.text('¿Os ha gustado?'), findsNothing);
      // Después de comer, al volver a abrir, aparece.
      reloj.adelantar(const Duration(hours: 1));
      await irYVolver(tester);
      expect(
        find.text('Habéis comido: Batido verde de espinacas y mango'),
        findsOneWidget,
      );
      expect(find.text('¿Os ha gustado?'), findsOneWidget);
      // Ya no está en «A cocinar hoy»: se cocinó.
      expect(find.text('A cocinar hoy'), findsNothing);
    },
  );

  for (final caso in ['si', 'algunos', 'no']) {
    testWidgets('2. Habéis comido responde «$caso» y guarda gustos', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(412, 915)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = await _baseSembrada(tester);
      final lentejas = await tester.runAsync(
        () => _recetaPorTitulo(db, 'Lentejas estofadas'),
      );
      await tester.runAsync(() async {
        await RepositorioAjustesSql(db).escribir(
          claveHabeisComido,
          jsonEncode([
            ComidaPorValorar(
              recetaId: lentejas!.id,
              titulo: lentejas.titulo,
              dia: _hoy,
              momento: Momento.comida,
              paraIds: const [1, 2],
              paraNombres: const ['Carmen', 'Lucía'],
            ).aDatos(),
          ]),
        );
      });
      await abrir(tester, _ahora, base: db, comensales: _comensales);
      expect(find.text('Habéis comido: Lentejas estofadas'), findsOneWidget);
      switch (caso) {
        case 'si':
          await tocar(tester, find.text('Sí'));
        case 'no':
          await tocar(tester, find.text('No'));
        default:
          await tocar(tester, find.text('A algunos no'));
          await tocar(tester, find.text('A Lucía no le gustó'));
          await tocar(tester, find.text('Guardar'));
      }
      expect(find.text('Habéis comido: Lentejas estofadas'), findsNothing);
      final gustos = await tester.runAsync(
        () => RepositorioGustosSql(db).porReceta(),
      );
      expect(gustos![(1, lentejas!.id)], switch (caso) {
        'no' => GustoReceta.noLeGusta,
        // «A algunos no»: el resto sí es inferido, no gusto firme.
        'algunos' => null,
        _ => GustoReceta.leGusta,
      });
      if (caso == 'algunos') {
        final inferidos = await tester.runAsync(
          () => RepositorioAjustesSql(db).leer(claveGustosInferidos),
        );
        expect(inferidos, contains('Carmen'));
        expect(inferidos, contains('${lentejas.id}'));
      }
      expect(
        gustos[(2, lentejas.id)],
        caso == 'si' ? GustoReceta.leGusta : GustoReceta.noLeGusta,
      );
    });
  }

  testWidgets('3. modo cocina: paso protagonista, resto en el scroll', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = await _baseSembrada(tester);
    final lentejas = await tester.runAsync(
      () => _recetaPorTitulo(db, 'Lentejas estofadas'),
    );
    await tester.runAsync(() async {
      await RepositorioAjustesSql(db).escribir(
        claveEleccionPlatos,
        jsonEncode(
          EleccionPlatos(
            dia: _hoy,
            momento: Momento.comida,
            platos: [
              PlatoElegido(
                recetaId: lentejas!.id,
                titulo: lentejas.titulo,
                paraIds: const [1, 2],
                paraNombres: const ['Carmen', 'Lucía'],
              ),
            ],
          ).aDatos(),
        ),
      );
    });
    await abrir(tester, _ahora, base: db, comensales: _comensales);
    await tocar(tester, find.text('Cocinar'));
    await tocar(tester, find.text('Empezar'));
    // Avanza hasta un paso con temporizador («Pocha la verdura…»).
    for (var i = 0; i < 14; i++) {
      if (find.textContaining('Pocha la verdura').evaluate().isNotEmpty &&
          find.text('08:00').evaluate().isNotEmpty) {
        break;
      }
      await tocar(tester, find.text('Hecho, siguiente paso'));
    }
    expect(find.textContaining('Pocha la verdura'), findsWidgets);
    // «En este paso», cronómetro y «Después» viven en el scroll.
    final scroll = find.byType(SingleChildScrollView);
    expect(scroll, findsWidgets);
    expect(
      find.descendant(of: scroll.last, matching: find.text('08:00')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: scroll.last,
        matching: find.textContaining('Después:'),
      ),
      findsOneWidget,
    );
    // El botón de seguir sigue visible sin desplazar: ningún pie tapa.
    expect(find.text('Hecho, siguiente paso'), findsOneWidget);
    // Temporizador conservado: se pone, se ve en grande y queda
    // puesto. Sin asentar: el tic del temporizador no deja asentar.
    for (var i = 0; i < 10 && find.text('08:00').evaluate().isEmpty; i++) {
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -300),
      );
      await tester.pump();
    }
    expect(find.text('08:00'), findsOneWidget);
    await tester.ensureVisible(find.text('08:00'));
    await tester.pump();
    await tester.tap(find.text('08:00'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Toca la pantalla para seguir'), findsOneWidget);
    await tester.tap(find.textContaining('Toca la pantalla para seguir'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('07:5'), findsWidgets);
  });

  testWidgets('7. menú activo sin tres ideas; saltar día y resto sigue', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = await _baseSembrada(tester);
    final lentejas = await tester.runAsync(
      () => _recetaPorTitulo(db, 'Lentejas estofadas'),
    );
    final tortilla = await tester.runAsync(
      () => _recetaPorTitulo(db, 'Tortilla de patatas'),
    );
    final menu = MenuPropuesto(
      patron: PatronAlimentario.mediterraneo,
      huecos: [
        HuecoMenu(dia: _hoy, momento: Momento.comida, recetaId: lentejas!.id),
        HuecoMenu(dia: _hoy, momento: Momento.cena, recetaId: tortilla!.id),
        HuecoMenu(
          dia: _hoy.sumar(1),
          momento: Momento.comida,
          recetaId: tortilla.id,
        ),
        HuecoMenu(
          dia: _hoy.sumar(1),
          momento: Momento.cena,
          recetaId: lentejas.id,
        ),
      ],
    );
    await tester.runAsync(() async {
      final ajustes = RepositorioAjustesSql(db);
      await ajustes.escribir(claveMenu, jsonEncode(menu.aDatos()));
      await ajustes.escribir(claveMenuFijado, '1');
    });
    await abrir(tester, _ahora, base: db, comensales: _comensales);
    expect(find.text('Menú programado de hoy'), findsOneWidget);
    expect(find.text('A cocinar: Lentejas estofadas'), findsOneWidget);
    expect(find.text('Dame tres ideas'), findsNothing);
    await tocar(tester, find.text('Saltar este día'));
    expect(find.text('Hoy saltas el menú'), findsOneWidget);
    expect(find.text('Dame tres ideas'), findsOneWidget);
    // El resto del menú sigue programado mañana.
    final guardado = await tester.runAsync(
      () => RepositorioAjustesSql(db).leer(claveMenu),
    );
    final menuGuardado = MenuPropuesto.desde(
      jsonDecode(guardado!) as Map<String, Object?>,
    )!;
    expect(menuGuardado.hueco(_hoy, Momento.comida)!.saltado, isTrue);
    expect(menuGuardado.hueco(_hoy.sumar(1), Momento.comida)!.saltado, isFalse);
    expect(
      menuGuardado.hueco(_hoy.sumar(1), Momento.comida)!.recetaId,
      tortilla.id,
    );
  });

  testWidgets('7. fin del menú: vuelven las tres ideas', (tester) async {
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = await _baseSembrada(tester);
    final lentejas = await tester.runAsync(
      () => _recetaPorTitulo(db, 'Lentejas estofadas'),
    );
    final menu = MenuPropuesto(
      patron: PatronAlimentario.mediterraneo,
      huecos: [
        HuecoMenu(
          dia: _hoy.sumar(-1),
          momento: Momento.comida,
          recetaId: lentejas!.id,
        ),
        HuecoMenu(
          dia: _hoy.sumar(-1),
          momento: Momento.cena,
          recetaId: lentejas.id,
        ),
      ],
    );
    await tester.runAsync(() async {
      final ajustes = RepositorioAjustesSql(db);
      await ajustes.escribir(claveMenu, jsonEncode(menu.aDatos()));
      await ajustes.escribir(claveMenuFijado, '1');
    });
    await abrir(tester, _ahora, base: db, comensales: _comensales);
    expect(find.text('Tu menú programado ha terminado'), findsOneWidget);
    await buscar(tester, find.text('Dame tres ideas'));
    expect(find.text('Dame tres ideas'), findsOneWidget);
  });

  testWidgets('6. alimentar: bloques, guardado por respuesta y saltar', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = await _baseSembrada(tester);
    await abrir(tester, _ahora, base: db, comensales: _comensales);
    // Avisos → Alimentar lo que la app aprende.
    await tocar(tester, find.byIcon(Icons.notifications_outlined));
    await tocar(
      tester,
      find.textContaining('Alimentar lo que la app aprende').first,
    );
    expect(find.text('Cuéntanos de tu casa, a tu ritmo'), findsOneWidget);
    expect(find.textContaining('Bloque 1 de 6'), findsOneWidget);
    await tocar(tester, find.textContaining('Empezar: Gustos'));
    expect(find.text('¿Qué ingredientes gustan en casa?'), findsOneWidget);
    expect(find.text('Saltar y lo hacemos otro día'), findsOneWidget);
    // Objetivo grande y etiqueta para lector de pantalla.
    await buscar(tester, find.text('Pollo'));
    final tarjeta = find.bySemanticsLabel('Pollo');
    expect(tarjeta, findsOneWidget);
    expect(tester.getSize(tarjeta).height, greaterThanOrEqualTo(48));
    await tocar(tester, find.text('Pollo'));
    await buscar(
      tester,
      find.text('Guardado: te propondremos más platos con eso.'),
    );
    expect(
      find.text('Guardado: te propondremos más platos con eso.'),
      findsOneWidget,
    );
    final guardado = await tester.runAsync(
      () => RepositorioAjustesSql(db).leer(claveAprenderRespuestas),
    );
    expect(guardado, contains('pollo'));
    // Saltar no reaparece en la sesión: la siguiente es otra pregunta.
    await tocar(tester, find.text('Siguiente'));
    expect(find.text('¿Qué entra más en casa?'), findsOneWidget);
    await tocar(tester, find.text('Saltar y lo hacemos otro día'));
    expect(find.text('¿Qué texturas os gustan?'), findsOneWidget);
  });

  test('6. lo contado mueve la recomendación con porqué', () {
    final recetas = [
      Receta(
        id: 1,
        titulo: 'Pollo picante',
        grupo: GrupoPlato.carne,
        minutos: 30,
        raciones: 4,
        ingredientes: [LineaIngrediente(texto: 'pollo y guindilla')],
      ),
      Receta(
        id: 2,
        titulo: 'Ensalada suave',
        grupo: GrupoPlato.verdura,
        minutos: 15,
        raciones: 4,
        ingredientes: [LineaIngrediente(texto: 'lechuga')],
      ),
    ];
    final sinPicante = calcularAjustesContados(
      {
        'favoritos_ing': ['pollo'],
        'picante': 0,
      },
      recetas,
      _hoy,
    );
    expect(sinPicante[1]!.$1, lessThan(0));
    final conPicante = calcularAjustesContados(
      {
        'favoritos_ing': ['pollo'],
        'picante': 4,
      },
      recetas,
      _hoy,
    );
    expect(conPicante[1]!.$1, greaterThan(3));
    expect(conPicante[1]!.$2, contains('gusta'));
    expect(chipsAprendido({'picante': 0}).single.$2, contains('nada'));
  });

  test('8. menú sin personalizar: solo patrón; personalizado respeta', () {
    Receta receta(
      int id,
      GrupoPlato grupo, {
      Formato? formato,
      int minutos = 30,
      String titulo = 'Plato',
    }) => Receta(
      id: id,
      titulo: '$titulo $id',
      grupo: grupo,
      minutos: minutos,
      raciones: 4,
      formato: formato,
      alergenosRevisados: true,
    );
    final recetas = [
      for (var i = 1; i <= 20; i++)
        receta(i, GrupoPlato.values[i % GrupoPlato.values.length]),
      receta(21, GrupoPlato.sopa, formato: Formato.primero, titulo: 'Sopa'),
      receta(22, GrupoPlato.otro, titulo: 'Flan'),
      receta(
        23,
        GrupoPlato.verdura,
        formato: Formato.ligero,
        titulo: 'Ensalada',
      ),
    ];
    final sinTocar = generarMenu(
      recetas: recetas,
      comensales: const [],
      patron: PatronAlimentario.mediterraneo,
      desde: _hoy,
      dias: 7,
    );
    expect(sinTocar.huecos.length, 14);
    expect(sinTocar.huecos.every((h) => h.primeroId == null), isTrue);
    expect(sinTocar.huecos.every((h) => !h.saltado), isTrue);

    final personalizado = generarMenu(
      recetas: recetas,
      comensales: const [],
      patron: PatronAlimentario.mediterraneo,
      desde: _hoy,
      dias: 7,
      ajustes: ajustesPreferenciasMenu({'cuchara'}, {'fritos'}, recetas),
      personalizacion: const PersonalizacionMenu(
        momentos: {Momento.comida},
        platosPorComida: 2,
        conPostre: true,
        diasFuera: {3},
      ),
    );
    // Solo comida programada; cenas y miércoles fuera, saltados.
    expect(
      personalizado.huecos
          .where((h) => h.momento == Momento.cena)
          .every((h) => h.saltado),
      isTrue,
    );
    expect(personalizado.hueco(_hoy.sumar(2), Momento.comida)!.saltado, isTrue);
    final conPlato = personalizado.huecos.where(
      (h) => !h.saltado && h.recetaId != null,
    );
    expect(conPlato.every((h) => h.primeroId != null), isTrue);
    expect(conPlato.every((h) => h.postreId != null), isTrue);
  });

  testWidgets('7+8. menú semana: patrón, decisiones y ajustar', (tester) async {
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = await _baseSembrada(
      tester,
      ajustes: {
        claveAprenderRespuestas: jsonEncode({'picante': 0, 'tiempo_semana': 2}),
      },
    );
    await abrir(
      tester,
      _ahora,
      base: db,
      comensales: [
        Comensal(id: 0, nombre: 'Carmen'),
        Comensal(
          id: 0,
          nombre: 'Lucía',
          dietas: [Dieta(tipo: TipoDieta.vegetariana)],
        ),
      ],
    );
    await tocar(tester, find.text('Menú de la semana'));
    expect(find.text('Crear mi menú así'), findsOneWidget);
    expect(find.text('Quiero ajustarlo un poco'), findsOneWidget);
    expect(find.textContaining('Ya sabemos de tu casa'), findsOneWidget);
    await tocar(tester, find.text('Quiero ajustarlo un poco'));
    expect(find.text('Ajustar mi menú'), findsOneWidget);
    expect(find.text('Platos por comida'), findsOneWidget);
    expect(
      find.text('Saltar todo: crear con el patrón y mi perfil'),
      findsOneWidget,
    );
    await tocar(tester, find.byType(BackButton));
    await buscar(tester, find.text('Cómo se ha hecho este menú'));
    expect(find.text('Cómo se ha hecho este menú'), findsOneWidget);
    expect(find.textContaining('Patrón elegido:'), findsOneWidget);
    expect(find.textContaining('Lucía: Vegetariana'), findsWidgets);
  });

  testWidgets('9. interruptor menú: apagar cancela y encender programa', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = await _baseSembrada(tester);
    final lentejas = await tester.runAsync(
      () => _recetaPorTitulo(db, 'Lentejas estofadas'),
    );
    final menu = MenuPropuesto(
      patron: PatronAlimentario.mediterraneo,
      huecos: [
        HuecoMenu(dia: _hoy, momento: Momento.comida, recetaId: lentejas!.id),
        HuecoMenu(dia: _hoy, momento: Momento.cena, recetaId: lentejas.id),
      ],
    );
    await tester.runAsync(() async {
      final ajustes = RepositorioAjustesSql(db);
      await ajustes.escribir(claveMenu, jsonEncode(menu.aDatos()));
      await ajustes.escribir(claveMenuFijado, '1');
    });
    await abrir(tester, _ahora, base: db, comensales: _comensales);
    // Estado en Ideas de hoy, con texto y no solo color.
    expect(find.text('Menú: Encendido'), findsOneWidget);
    expect(find.text('Dame tres ideas'), findsNothing);
    await tocar(tester, find.text('Menú de la semana'));
    expect(find.text('Menú programado: Encendido'), findsOneWidget);
    await tocar(tester, find.byType(Switch));
    expect(find.text('¿Apagar el menú programado?'), findsOneWidget);
    await tocar(tester, find.text('Apagar el menú'));
    expect(find.text('Menú programado: Apagado'), findsOneWidget);
    await tocar(tester, find.byType(BackButton));
    // Apagado: vuelven las tres ideas.
    expect(find.text('Menú: Apagado'), findsOneWidget);
    expect(find.text('Dame tres ideas'), findsOneWidget);
    // Encender programa con patrón y personalización.
    await tocar(tester, find.text('Encender el menú programado'));
    expect(find.text('Menú: Encendido'), findsOneWidget);
    expect(find.text('Dame tres ideas'), findsNothing);
    expect(find.textContaining('A cocinar:'), findsOneWidget);
  });

  test('10. creo pesa poco; aprobar, corregir y borrar cambian el efecto', () {
    final conteos = {7: 3};
    final titulos = {7: 'Lentejas estofadas'};
    // Deducido: +1, marcado «creo que».
    final ajustes = ajustesDeducidos(
      conteos: conteos,
      gustosReceta: const {},
      borrados: const {},
      inferidos: const [],
      titulosReceta: titulos,
    );
    expect(ajustes[7]!.$1, 1);
    expect(ajustes[7]!.$2, contains('Creo que'));
    final lista = aprendizajesDe(
      respuestas: {
        'favoritos_ing': ['pollo'],
      },
      gustosReceta: const {},
      gustosIngrediente: const {},
      comensales: _comensales,
      titulosReceta: titulos,
      nombresIngrediente: const {},
      conteos: conteos,
      borrados: const {},
      inferidos: const [
        GustoInferido(
          comensalId: 1,
          recetaId: 9,
          titulo: 'Tortilla de patatas',
          nombre: 'Carmen',
        ),
      ],
    );
    // La respuesta del formulario aparece como aprobada con origen.
    final formulario = lista.firstWhere(
      (a) => a.tipo == TipoAprendizaje.formulario,
    );
    expect(formulario.porAprobar, isFalse);
    expect(formulario.origen, contains('Alimentar'));
    expect(formulario.frase, contains('Pollo'));
    expect(lista.where((a) => a.porAprobar).length, 2);
    // Aprobar = gusto firme: el deducido desaparece y ya no suma
    // como «creo que»; manda el gusto.
    final trasAprobar = ajustesDeducidos(
      conteos: conteos,
      gustosReceta: const {(1, 7): GustoReceta.leGusta},
      borrados: const {},
      inferidos: const [],
      titulosReceta: titulos,
    );
    expect(trasAprobar.containsKey(7), isFalse);
    // Borrar: deja de pesar.
    final trasBorrar = ajustesDeducidos(
      conteos: conteos,
      gustosReceta: const {},
      borrados: const {'deducido:7'},
      inferidos: const [],
      titulosReceta: titulos,
    );
    expect(trasBorrar, isEmpty);
    // Inferido pesa 0,5: menos que un sí dicho y que un deducido.
    final inferido = ajustesDeducidos(
      conteos: const {},
      gustosReceta: const {},
      borrados: const {},
      inferidos: const [
        GustoInferido(
          comensalId: 1,
          recetaId: 9,
          titulo: 'Tortilla de patatas',
          nombre: 'Carmen',
        ),
      ],
      titulosReceta: titulos,
    );
    expect(inferido[9]!.$1, 0.5);
  });

  testWidgets('10. tu casa de un vistazo: pendiente, grupos y aprobar', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = await _baseSembrada(tester);
    final lentejas = await tester.runAsync(
      () => _recetaPorTitulo(db, 'Lentejas estofadas'),
    );
    final tortilla = await tester.runAsync(
      () => _recetaPorTitulo(db, 'Tortilla de patatas'),
    );
    await tester.runAsync(() async {
      // Comensales primero: el historial los referencia.
      for (final comensal in _comensales) {
        await RepositorioComensalesSql(db).guardar(comensal);
      }
      final ajustes = RepositorioAjustesSql(db);
      await ajustes.escribir(
        claveAprenderRespuestas,
        jsonEncode({
          'favoritos_ing': ['pollo', 'legumbre'],
          'odiados_ing': ['setas'],
          'picante': 1,
          'tiempo_semana': 2,
          'presupuesto': 'ajustado',
        }),
      );
      await ajustes.escribir(
        claveGustosInferidos,
        jsonEncode([
          GustoInferido(
            comensalId: 1,
            recetaId: tortilla!.id,
            titulo: tortilla.titulo,
            nombre: 'Carmen',
          ).aDatos(),
        ]),
      );
      // Lentejas comidas 3 veces: deducido «creo que gusta».
      for (var i = 1; i <= 3; i++) {
        await RepositorioComidasSql(db).guardar(
          Comida(
            dia: _hoy.sumar(-i * 7),
            momento: Momento.comida,
            recetaId: lentejas!.id,
            comensales: const {1, 2},
          ),
        );
      }
    });
    await abrir(tester, _ahora, base: db);
    await tocar(tester, find.text('Casa'));
    await tocar(tester, find.text('Lo que ha aprendido de tu familia'));
    expect(find.text('Tu casa de un vistazo'), findsOneWidget);
    expect(find.textContaining('2 cosas que creo'), findsOneWidget);
    expect(find.textContaining('Gustos ·'), findsOneWidget);
    expect(find.textContaining('Lo que nunca entra ·'), findsOneWidget);
    expect(find.textContaining('Cocina y tiempo ·'), findsOneWidget);
    await buscar(tester, find.textContaining('Compra y gasto ·'));
    expect(find.textContaining('Compra y gasto ·'), findsOneWidget);
    // Volver arriba para revisar lo pendiente.
    await tester.drag(find.byType(ListView).first, const Offset(0, 800));
    await asentar(tester);
    expect(find.text('Alimentar lo que la app aprende'), findsOneWidget);
    // Revisión una a una: aprobar el primero crea gusto firme.
    await tocar(tester, find.text('Revisar lo que creo'));
    expect(find.textContaining('1 de 2'), findsOneWidget);
    expect(find.text('Saltar, sin culpa'), findsOneWidget);
    await tocar(tester, find.text('Es verdad'));
    expect(find.textContaining('2 de 2'), findsOneWidget);
    final gustos = await tester.runAsync(
      () => RepositorioGustosSql(db).porReceta(),
    );
    expect(gustos!.values, contains(GustoReceta.leGusta));
    // Saltar el segundo sin culpa y terminar la tanda.
    await tocar(tester, find.text('Saltar, sin culpa'));
    expect(find.text('Ya está por hoy'), findsOneWidget);
  });

  testWidgets('4. resumen plegable para quien repite plato', (tester) async {
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = await _baseSembrada(tester);
    final lentejas = await tester.runAsync(
      () => _recetaPorTitulo(db, 'Lentejas estofadas'),
    );
    await abrir(tester, _ahora, base: db, comensales: _comensales);
    await tocar(tester, find.text('Recetario'));
    await buscar(tester, find.text('Lentejas estofadas'));
    await tocar(tester, find.text('Lentejas estofadas').first);
    await verPasos(tester);
    expect(find.text('Todos los pasos'), findsOneWidget);
    await tocar(tester, find.text('Resumen'));
    expect(find.byType(ExpansionTile), findsWidgets);
    expect(lentejas!.pasos.length, greaterThanOrEqualTo(6));
  });
}
