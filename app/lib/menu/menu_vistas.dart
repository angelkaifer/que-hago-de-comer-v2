import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../ajustes/modulos_opcionales.dart';
import '../ajustes/perfil.dart';
import '../comun/reloj.dart';
import '../comun/textos_dominio.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../despensa/compras.dart';
import '../hoy/anadir_plato.dart';
import '../hoy/aprender.dart';
import '../hoy/aprendizaje_unico.dart';
import '../hoy/dietas_guardadas.dart';
import '../hoy/peticion.dart';
import '../l10n/app_localizations.dart';
import '../restos/restos.dart';
import 'menu_personalizado.dart';

/// Clave del menú guardado (JSON de [MenuPropuesto]).
const claveMenu = 'menu_propuesto';

/// Clave del patrón elegido para el menú.
const clavePatronMenu = 'patron_menu';

/// Clave del menú fijado (`1` sí): a la hora de cocinar se enseña ese
/// plato, sin «Dame 3 ideas».
const claveMenuFijado = 'menu_fijado';

/// Estado del menú: patrón, tramo visible y menú propuesto.
class EstadoMenu {
  /// Crea el estado.
  const EstadoMenu({
    required this.patron,
    required this.dias,
    required this.desde,
    this.menu,
    this.fijado = false,
  });

  /// Patrón elegido.
  final PatronAlimentario patron;

  /// Tramo visible: 1 día, 7 semana o 30 mes.
  final int dias;

  /// Primer día del tramo.
  final Dia desde;

  /// Menú propuesto y guardado, o null si aún no se ha propuesto.
  final MenuPropuesto? menu;

  /// Menú fijado para el tramo: manda a la hora de cocinar.
  final bool fijado;

  /// Copia con cambios.
  EstadoMenu copiar({
    PatronAlimentario? patron,
    int? dias,
    Dia? desde,
    MenuPropuesto? menu,
    bool? fijado,
  }) => EstadoMenu(
    patron: patron ?? this.patron,
    dias: dias ?? this.dias,
    desde: desde ?? this.desde,
    menu: menu ?? this.menu,
    fijado: fijado ?? this.fijado,
  );
}

/// Controlador del menú: propone, salta y cambia sin castigo.
class MenuControlador extends AsyncNotifier<EstadoMenu> {
  @override
  Future<EstadoMenu> build() async {
    final ajustes = ref.read(repositorioAjustesProvider);
    final hoy = Dia.de(ref.read(relojProvider).ahora());
    MenuPropuesto? menu;
    final guardado = await ajustes.leer(claveMenu);
    if (guardado != null && guardado.isNotEmpty) {
      try {
        menu = MenuPropuesto.desde(
          jsonDecode(guardado) as Map<String, Object?>,
        );
      } on Object {
        menu = null;
      }
    }
    return EstadoMenu(
      patron: PatronAlimentario.desde(await ajustes.leer(clavePatronMenu)),
      dias: 7,
      desde: hoy,
      menu: menu,
      fijado: await ajustes.leer(claveMenuFijado) == '1',
    );
  }

  Future<void> _guardar(EstadoMenu estado) async {
    final ajustes = ref.read(repositorioAjustesProvider);
    await ajustes.escribir(clavePatronMenu, estado.patron.name);
    await ajustes.escribir(claveMenuFijado, estado.fijado ? '1' : '0');
    if (estado.menu != null) {
      await ajustes.escribir(claveMenu, jsonEncode(estado.menu!.aDatos()));
    }
    state = AsyncData(estado);
  }

  /// Cambia el patrón; el menú se vuelve a proponer con él.
  ///
  /// Args:
  ///   patron: patrón nuevo.
  Future<void> elegirPatron(PatronAlimentario patron) async {
    final estado = await future;
    await _guardar(estado.copiar(patron: patron));
    await proponer();
  }

  /// Cambia el tramo visible (día, semana o mes) y lo propone.
  ///
  /// Args:
  ///   dias: 1, 7 o 30.
  ///   desde: primer día; por defecto, hoy.
  Future<void> verTramo(int dias, {Dia? desde}) async {
    final estado = await future;
    final hoy = Dia.de(ref.read(relojProvider).ahora());
    await _guardar(estado.copiar(dias: dias, desde: desde ?? hoy));
    await proponer();
  }

  /// Va a un día concreto del menú.
  ///
  /// Args:
  ///   dia: día a ver.
  Future<void> irAlDia(Dia dia) => verTramo(1, desde: dia);

  /// Propone el menú del tramo con el patrón elegido.
  ///
  /// Los huecos saltados y los platos cambiados a mano se conservan:
  /// volver a proponer no deshace decisiones ni castiga saltos.
  Future<void> proponer() async {
    final estado = await future;
    final recetas = await ref.read(recetasProvider.future);
    final comensales = await ref.read(comensalesProvider.future);
    final ultimaVez = await ref
        .read(repositorioComidasProvider)
        .ultimaVezPorReceta();
    final perfil = await ref.read(perfilProvider.future);
    // El menú se programa según lo aprendido de la familia (gustos y
    // rotación) y respeta la dieta de cada comensal: su patrón, sus
    // decisiones y su dieta propia si la creó.
    final efectiva = await ref.read(personalizacionMenuProvider.future);
    final respuestas = await ref.read(aprenderProvider.future);
    final ajustesContados = fusionarAjustes(
      calcularAjustesContados(
        respuestas,
        recetas,
        Dia.de(ref.read(relojProvider).ahora()),
      ),
      await ref.read(ajustesDeducidosProvider.future),
    );
    final ajustesPreferencias = ajustesPreferenciasMenu(
      efectiva.preferencias,
      efectiva.evitar,
      recetas,
    );
    final menu = generarMenu(
      recetas: recetas,
      comensales: comensales,
      patron: estado.patron,
      desde: estado.desde,
      dias: estado.dias,
      ultimaVez: ultimaVez,
      conservar: estado.menu,
      dietasPropias: await ref.read(dietasPropiasProvider.future),
      patronesPorComensal: await ref.read(dietaPorComensalProvider.future),
      gustos: await ref.read(gustosRecetaProvider.future),
      presupuesto: perfil.presupuesto.paraPropuestas,
      sinHorno: !perfil.horno,
      conResto: {
        for (final r in await ref.read(restosProvider.future))
          if (r.estado == EstadoResto.pendiente) r.recetaId,
      },
      ajustes: {
        for (final receta in recetas)
          receta.id:
              (ajustesContados[receta.id]?.$1 ?? 0) +
              (ajustesPreferencias[receta.id] ?? 0),
      },
      personalizacion: efectiva.personalizacion,
    );
    await _guardar(estado.copiar(menu: menu));
  }

  /// Fija o desfija el menú del tramo (día, semana o mes).
  ///
  /// Fijado, a la hora de cocinar la app enseña ese plato y ya no hace
  /// falta «Dame 3 ideas» para ese hueco.
  ///
  /// Args:
  ///   fijado: true para fijarlo.
  Future<void> fijar(bool fijado) async {
    final estado = await future;
    if (fijado && estado.menu == null) await proponer();
    await _guardar((await future).copiar(fijado: fijado));
  }

  /// Salta un plato o un día entero, o deshace el salto.
  ///
  /// Args:
  ///   dia: fecha.
  ///   momento: momento, o null para el día entero.
  ///   saltado: true para saltar.
  Future<void> saltar(Dia dia, {Momento? momento, bool saltado = true}) async {
    final estado = await future;
    if (estado.menu == null) return;
    await _guardar(
      estado.copiar(
        menu: estado.menu!.saltar(dia, momento: momento, saltado: saltado),
      ),
    );
  }

  /// Cambia el plato de un hueco.
  ///
  /// Args:
  ///   dia: fecha.
  ///   momento: comida o cena.
  ///   recetaId: plato nuevo.
  Future<void> cambiarPlato(Dia dia, Momento momento, int recetaId) async {
    final estado = await future;
    if (estado.menu == null) return;
    await _guardar(
      estado.copiar(menu: estado.menu!.cambiarPlato(dia, momento, recetaId)),
    );
  }
}

/// Proveedor del menú.
final menuProvider = AsyncNotifierProvider<MenuControlador, EstadoMenu>(
  MenuControlador.new,
);

/// Pantalla del menú: patrón con su respaldo, semana/día/mes y saltos.
class MenuPantalla extends ConsumerWidget {
  /// Crea la pantalla.
  const MenuPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final estado = ref.watch(menuProvider).value;
    final recetas = {
      for (final r in ref.watch(recetasProvider).value ?? const <Receta>[])
        r.id: r,
    };
    final hoy = Dia.de(ref.watch(relojProvider).ahora());
    final control = ref.read(menuProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(textos.menuTitulo)),
      body: estado == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Text(textos.menuDetalle, style: tema.textTheme.bodyMedium),
                const SizedBox(height: 16),
                SegmentedButton<int>(
                  segments: [
                    ButtonSegment(value: 1, label: Text(textos.menuDia)),
                    ButtonSegment(value: 7, label: Text(textos.menuSemana)),
                    ButtonSegment(value: 30, label: Text(textos.menuMes)),
                  ],
                  selected: {estado.dias},
                  onSelectionChanged: (s) => control.verTramo(s.single),
                ),
                const SizedBox(height: 12),
                // Cero fricción: crear así, con el patrón y lo ya
                // sabido de tu casa; ajustar es opcional.
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                  ),
                  onPressed: () async {
                    await control.proponer();
                    await control.fijar(true);
                  },
                  child: const Text('Crear mi menú así'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AjustarMenuPantalla(),
                    ),
                  ),
                  child: const Text('Quiero ajustarlo un poco'),
                ),
                if (chipsAprendido(
                      ref.watch(aprenderProvider).value ?? const {},
                    )
                    case final chips when chips.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Ya sabemos de tu casa… No te lo volvemos a '
                    'preguntar:',
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final chip in chips) Chip(label: Text(chip.$2)),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                // Interruptor del menú programado, con texto y no
                // solo color: Encendido manda el menú; Apagado lo
                // cancela y vuelven las tres ideas.
                Card(
                  child: SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    title: Text(
                      'Menú programado: '
                      '${estado.fijado ? 'Encendido' : 'Apagado'}',
                      style: tema.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      estado.fijado
                          ? 'En «Ideas de hoy» sale la comida '
                                'programada y no «Dame tres ideas».'
                          : 'Apagado: en «Ideas de hoy» vuelven las '
                                'tres ideas para elegir cada día.',
                    ),
                    value: estado.fijado,
                    onChanged: (encender) async {
                      if (encender) {
                        await control.proponer();
                        await control.fijar(true);
                        return;
                      }
                      final apagar = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('¿Apagar el menú programado?'),
                          content: const Text(
                            'Se cancela el menú: en «Ideas de hoy» '
                            'volverá «Dame tres ideas» para elegir '
                            'cada día. El patrón y tus ajustes se '
                            'quedan guardados por si lo enciendes '
                            'otro día.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Seguir con el menú'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Apagar el menú'),
                            ),
                          ],
                        ),
                      );
                      if (apagar ?? false) await control.fijar(false);
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Text(textos.menuPatron, style: tema.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final patron in PatronAlimentario.values)
                      ChoiceChip(
                        label: Text(patron.nombre),
                        selected: estado.patron == patron,
                        onSelected: (_) => control.elegirPatron(patron),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          estado.patron.nombre,
                          style: tema.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(estado.patron.descripcion),
                        const SizedBox(height: 8),
                        Text(estado.patron.aviso),
                        const SizedBox(height: 8),
                        Text(
                          textos.menuPatronFuente(estado.patron.fuente),
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const _DecisionesMenu(),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Decisiones alimenticias y dietas, por comensal',
                          style: tema.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Vegetariana, vegana o sin cerdo son decisiones '
                          'de una persona, no dietas del menú entero. '
                          'Quien decide hacer una dieta sigue usando la '
                          'app y la app le ayuda: se marca en su ficha de '
                          'dietas y se aplica en las ideas y en el menú. '
                          'Sin gluten y sin lactosa no van aquí: ya están '
                          'en los alérgenos (gluten y lácteos).',
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const DietasPantalla(),
                            ),
                          ),
                          icon: const Icon(Icons.restaurant_menu_outlined),
                          label: const Text('Dietas por comensal'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (estado.menu != null &&
                    moduloActivo(ref, ModuloOpcional.despensa)) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final n = await anadirFaltaMenu(
                        ref,
                        estado.menu!,
                        recetas,
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            n == 0
                                ? 'Ya estaba todo en la lista o en casa.'
                                : 'Añadidos $n artículos a la lista de '
                                      'la compra.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.shopping_basket_outlined),
                    label: const Text(
                      'Añadir a la lista lo que falta para este menú',
                    ),
                  ),
                ],
                if (estado.fijado)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Menú encendido para el tramo elegido (comida y '
                      'cena): a la hora de cocinar se enseña ese plato, '
                      'sin «Dame tres ideas».',
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  textos.menuSeguridad,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (estado.menu case final menu?)
                  for (var i = 0; i < estado.dias; i++) ...[
                    _DiaMenu(
                      dia: estado.desde.sumar(i),
                      hoy: hoy,
                      menu: menu,
                      recetas: recetas,
                    ),
                  ],
              ],
            ),
    );
  }
}

class _DiaMenu extends ConsumerWidget {
  const _DiaMenu({
    required this.dia,
    required this.hoy,
    required this.menu,
    required this.recetas,
  });

  final Dia dia;
  final Dia hoy;
  final MenuPropuesto menu;
  final Map<int, Receta> recetas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final control = ref.read(menuProvider.notifier);
    final fecha = toBeginningOfSentenceCase(
      DateFormat(
        "EEEE, d 'de' MMMM",
        'es',
      ).format(DateTime(dia.anio, dia.mes, dia.dia)),
    );
    final huecos = [for (final m in Momento.values) menu.hueco(dia, m)];
    final diaSaltado = huecos.every((h) => h?.saltado ?? false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                dia == hoy ? '${textos.menuHoy} · $fecha' : fecha,
                style: tema.textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: () => control.irAlDia(dia),
              child: Text(textos.menuIrAlDia),
            ),
          ],
        ),
        if (diaSaltado)
          Text(textos.menuSaltado, style: tema.textTheme.bodyMedium),
        for (final momento in Momento.values)
          if (menu.hueco(dia, momento) case final hueco?)
            _HuecoMenu(
              hueco: hueco,
              receta: recetas[hueco.recetaId],
              recetas: recetas,
            ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => control.saltar(dia, saltado: !diaSaltado),
            icon: const Icon(Icons.skip_next_outlined),
            label: Text(
              diaSaltado ? textos.menuDeshacerSalto : textos.menuSaltarDia,
            ),
          ),
        ),
      ],
    );
  }
}

class _HuecoMenu extends ConsumerWidget {
  const _HuecoMenu({
    required this.hueco,
    required this.receta,
    this.recetas = const {},
  });

  final HuecoMenu hueco;
  final Receta? receta;
  final Map<int, Receta> recetas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final control = ref.read(menuProvider.notifier);
    final momento = hueco.momento == Momento.comida
        ? textos.momentoComida
        : textos.momentoCena;
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(momento, style: tema.textTheme.labelLarge),
            const SizedBox(height: 4),
            if (hueco.saltado)
              Text(textos.menuSaltado)
            else if (receta == null)
              Text(textos.menuSinPlato)
            else ...[
              InkWell(
                onTap: () => context.push('/receta/${receta!.id}'),
                child: Text(
                  '${receta!.titulo} · ${textos.minutos(receta!.minutos)}',
                  style: tema.textTheme.titleSmall,
                ),
              ),
              Text(
                _porqueDelDia(context, ref, receta!),
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
              if (recetas[hueco.primeroId] case final primero?)
                Text('Primero: ${primero.titulo}'),
              if (recetas[hueco.postreId] case final postre?)
                Text('Postre: ${postre.titulo}'),
              if (recetas[hueco.aparteId] case final aparte?)
                Text(
                  'Para ${hueco.apartePara.join(' y ')}, plato aparte: '
                  '${aparte.titulo}',
                  style: tema.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  onPressed: () async {
                    final elegida = await elegirPlato(
                      context,
                      titulo: textos.menuCambiarPlato,
                    );
                    if (elegida != null) {
                      await control.cambiarPlato(
                        hueco.dia,
                        hueco.momento,
                        elegida.id,
                      );
                    }
                  },
                  child: Text(textos.menuCambiarPlato),
                ),
                TextButton(
                  onPressed: () => control.saltar(
                    hueco.dia,
                    momento: hueco.momento,
                    saltado: !hueco.saltado,
                  ),
                  child: Text(
                    hueco.saltado
                        ? textos.menuDeshacerSalto
                        : textos.menuSaltarPlato,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Decisiones tomadas al programar el menú y dieta o forma de comer
/// de cada comensal tenida en cuenta, en llano y editable donde toca.
class _DecisionesMenu extends ConsumerWidget {
  const _DecisionesMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final estado = ref.watch(menuProvider).value;
    if (estado == null) return const SizedBox.shrink();
    final comensales = ref.watch(comensalesProvider).value ?? const [];
    final patrones =
        ref.watch(dietaPorComensalProvider).value ??
        const <int, PatronAlimentario>{};
    final propias = ref.watch(dietasPropiasProvider).value ?? const [];
    final perfil = ref.watch(perfilProvider).value;
    final menu = estado.menu;
    final saltados = menu?.huecos.where((h) => h.saltado).length ?? 0;
    String formaDeComer(Comensal c) {
      final partes = <String>[
        for (final d in c.dietas) d.tipo.etiqueta,
        if (patrones[c.id] case final patron?) 'Dieta: ${patron.nombre}',
        for (final propia in propias)
          if (propia.comensalId == c.id)
            'Su dieta «${propia.nombre}»'
                '${propia.evitar.isEmpty ? '' : ' (evita ${propia.evitar.join(', ')})'}',
        if (c.tieneAlergias) 'Alergia a ${listaAlergenos(textos, c.alergenos)}',
      ];
      return partes.isEmpty
          ? 'Sin decisiones ni dieta marcada: come de todo lo del menú.'
          : partes.join(' · ');
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cómo se ha hecho este menú',
              style: tema.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Patrón elegido: ${estado.patron.nombre}. '
              '${estado.patron.descripcion}',
            ),
            const SizedBox(height: 8),
            const Text(
              'Decisiones tomadas al programarlo: se respeta la '
              'dieta y las decisiones de cada comensal, se tiene en '
              'cuenta lo que os ha gustado y lo que ya habéis comido '
              'para no repetir, se aprovechan los restos de la '
              'nevera y los días que saltas o los platos que cambias '
              'a mano se conservan al volver a proponer.',
            ),
            if (perfil != null) ...[
              const SizedBox(height: 8),
              Text(
                'Gasto en comida: ${switch (perfil.presupuesto) {
                  Presupuesto.ajustado => 'ajustado, se prefieren platos baratos',
                  Presupuesto.holgado => 'holgado, caben ingredientes más caros',
                  _ => 'normal',
                }}. '
                '${perfil.horno ? 'Con horno en casa.' : 'Sin horno: no se programan platos de horno.'}',
              ),
            ],
            if (saltados > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Días o platos saltados por ti: $saltados. Saltar no '
                'deshace el resto del menú.',
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text('Patrón: ${estado.patron.nombre}')),
                if (ref.watch(personalizacionMenuProvider).value
                    case final efectiva?) ...[
                  Chip(label: Text('Ajustes: ${efectiva.origen}')),
                  if (efectiva.personalizacion.platosPorComida >= 2)
                    const Chip(label: Text('Primero y segundo')),
                  if (efectiva.personalizacion.conPostre)
                    const Chip(label: Text('Con postre')),
                  for (final preferencia in efectiva.preferencias)
                    Chip(label: Text('Más: $preferencia')),
                  for (final evitar in efectiva.evitar)
                    Chip(label: Text('Evitar: $evitar')),
                  if (efectiva.personalizacion.diasFuera.isNotEmpty)
                    Chip(
                      label: Text(
                        'Días fuera: '
                        '${efectiva.personalizacion.diasFuera.length}',
                      ),
                    ),
                  if (efectiva.personalizacion.diasInvitados.isNotEmpty)
                    Chip(
                      label: Text(
                        'Días con invitados: '
                        '${efectiva.personalizacion.diasInvitados.length}',
                      ),
                    ),
                ],
                for (final c in comensales)
                  if (formaDeComer(c).isNotEmpty &&
                      !formaDeComer(c).startsWith('Sin decisiones'))
                    Chip(label: Text('${c.nombre}: ${formaDeComer(c)}')),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Dieta y forma de comer de cada comensal',
              style: tema.textTheme.titleSmall,
            ),
            for (final c in comensales)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('${c.nombre}: ${formaDeComer(c)}'),
              ),
          ],
        ),
      ),
    );
  }
}

/// Por qué este plato este día, en llano: patrón, temporada, tiempo
/// y lo contado en casa.
String _porqueDelDia(BuildContext context, WidgetRef ref, Receta receta) {
  final estado = ref.watch(menuProvider).value;
  final respuestas = ref.watch(aprenderProvider).value ?? const {};
  final hoy = Dia.de(ref.watch(relojProvider).ahora());
  final motivos = <String>[
    if (estado != null && estado.patron.frecuentes.contains(receta.grupo))
      'del patrón ${estado.patron.nombre}',
    if (receta.temporada == Temporada.delMes(hoy.mes)) 'de temporada',
    if (receta.minutos <= 25) 'rápido, ${receta.minutos} minutos',
    if (calcularAjustesContados(respuestas, [receta], hoy)[receta.id]
        case (final puntos, final porque) when puntos > 0)
      porque.replaceAll('.', '').toLowerCase(),
  ];
  return motivos.isEmpty
      ? 'Así lo hemos pensado: encaja con el patrón y no repite.'
      : 'Así lo hemos pensado: ${motivos.join(' · ')}.';
}

/// Tarjeta en «Ideas de hoy» con lo que el menú programa para hoy.
///
/// Con menú programado activo (fijado y con plato hoy) manda el menú:
/// se enseña la comida programada del día y «Dame tres ideas»
/// desaparece. «Saltar este día» deja elegir otra cosa hoy con tres
/// ideas o desde el Recetario, sin deshacer el resto del menú: mañana
/// sigue programado. Al terminar el menú, vuelven las tres ideas.
class TarjetaMenuHoy extends ConsumerWidget {
  /// Crea la tarjeta.
  const TarjetaMenuHoy({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final estado = ref.watch(menuProvider).value;
    final menu = estado?.menu;
    if (estado == null || menu == null) return const SizedBox.shrink();
    final ahora = ref.watch(relojProvider).ahora();
    final hoy = Dia.de(ahora);
    final momento = ref.watch(peticionProvider).momentoEn(ahora);
    final recetas = {
      for (final r in ref.watch(recetasProvider).value ?? const <Receta>[])
        r.id: r.titulo,
    };
    final huecoAhora = menu.hueco(hoy, momento);
    final platoAhora =
        huecoAhora != null && !huecoAhora.saltado && huecoAhora.recetaId != null
        ? recetas[huecoAhora.recetaId]
        : null;
    final saltadoHoy =
        estado.fijado &&
        Momento.values.every((m) => menu.hueco(hoy, m)?.saltado ?? false) &&
        Momento.values.any((m) => menu.hueco(hoy, m) != null);
    final terminado =
        estado.fijado &&
        menu.huecos.isNotEmpty &&
        menu.huecos.every((h) => h.dia.compareTo(hoy) < 0);
    final platos = [
      for (final m in Momento.values)
        if (menu.hueco(hoy, m) case final hueco?
            when !hueco.saltado && hueco.recetaId != null)
          '${m == Momento.comida ? textos.momentoComida : textos.momentoCena}: '
              '${recetas[hueco.recetaId] ?? ''}',
    ];
    if (platos.isEmpty && !saltadoHoy && !terminado) {
      return const SizedBox.shrink();
    }
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Icon(Icons.calendar_month_outlined),
                Text(
                  terminado
                      ? 'Tu menú programado ha terminado'
                      : saltadoHoy
                      ? 'Hoy saltas el menú'
                      : estado.fijado
                      ? 'Menú programado de hoy'
                      : textos.menuHoy,
                  style: tema.textTheme.titleMedium,
                ),
                Chip(
                  avatar: Icon(
                    estado.fijado
                        ? Icons.toggle_on_outlined
                        : Icons.toggle_off_outlined,
                  ),
                  label: Text(
                    'Menú: ${estado.fijado ? 'Encendido' : 'Apagado'}',
                  ),
                ),
              ],
            ),
            if (terminado)
              const Text(
                'Ya no hay días programados: vuelven las tres ideas '
                'para elegir cada día. Puedes programar otro menú '
                'cuando quieras.',
              )
            else if (saltadoHoy)
              const Text(
                'Hoy eliges otra cosa con «Dame tres ideas» o desde '
                'el Recetario. El resto del menú no se deshace: '
                'mañana sigue tu menú programado.',
              )
            else ...[
              Text(platos.join('\n')),
              const SizedBox(height: 4),
              Text(
                'Patrón: ${estado.patron.nombre}. '
                '${estado.patron.descripcion}',
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (!estado.fijado) ...[
              const SizedBox(height: 8),
              const Text(
                'El menú está apagado: eliges cada día con las tres '
                'ideas. Enciéndelo y se programa con tu patrón y tus '
                'ajustes.',
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: () async {
                  await ref.read(menuProvider.notifier).proponer();
                  await ref.read(menuProvider.notifier).fijar(true);
                },
                icon: const Icon(Icons.toggle_on_outlined),
                label: const Text('Encender el menú programado'),
              ),
            ],
            if (platoAhora != null && huecoAhora?.recetaId != null) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: () =>
                    context.push('/receta/${huecoAhora!.recetaId}'),
                icon: const Icon(Icons.soup_kitchen_outlined),
                label: Text('A cocinar: $platoAhora'),
              ),
            ],
            if (estado.fijado &&
                !terminado &&
                !saltadoHoy &&
                (ref
                        .watch(personalizacionMenuProvider)
                        .value
                        ?.personalizacion
                        .puedeSaltar(hoy) ??
                    true))
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => ref.read(menuProvider.notifier).saltar(hoy),
                  icon: const Icon(Icons.skip_next_outlined),
                  label: const Text('Saltar este día'),
                ),
              ),
            if (saltadoHoy)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => ref
                      .read(menuProvider.notifier)
                      .saltar(hoy, saltado: false),
                  icon: const Icon(Icons.undo_outlined),
                  label: const Text('Deshacer el salto de hoy'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Plato del menú fijado para el momento elegido en Hoy, o null si el
/// menú no está fijado o ese hueco está saltado o sin plato.
///
/// Con plato fijado, Hoy enseña ese plato y no «Dame 3 ideas».
final platoFijadoAhoraProvider = Provider<Receta?>((ref) {
  final estado = ref.watch(menuProvider).value;
  if (estado == null || !estado.fijado || estado.menu == null) return null;
  final ahora = ref.watch(relojProvider).ahora();
  final momento = ref.watch(peticionProvider).momentoEn(ahora);
  final hueco = estado.menu!.hueco(Dia.de(ahora), momento);
  if (hueco == null || hueco.saltado || hueco.recetaId == null) return null;
  final recetas = ref.watch(recetasProvider).value ?? const <Receta>[];
  return recetas.where((r) => r.id == hueco.recetaId).firstOrNull;
});

/// Pestaña de dietas: la dieta es de cada comensal, no del menú entero.
///
/// Quien decide hacer una dieta sigue usando la app y la app le ayuda:
/// sus decisiones alimenticias (vegetariana, vegana, sin cerdo), la
/// dieta (patrón) que sigue y su dieta propia si la crea se aplican en
/// las ideas, en el plato aparte y en el menú programado.
class DietasPantalla extends ConsumerWidget {
  /// Crea la pantalla de dietas por comensal.
  const DietasPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final comensales =
        ref.watch(comensalesProvider).value ?? const <Comensal>[];
    return Scaffold(
      appBar: AppBar(title: const Text('Dietas')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            children: [
              Icon(
                Icons.restaurant_menu_outlined,
                size: 36,
                color: tema.colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Cada comensal, su dieta',
                  style: tema.textTheme.headlineSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (icono, texto) in [
                (Icons.eco_outlined, 'Vegetariana y vegana'),
                (Icons.no_food_outlined, 'Sin cerdo'),
                (Icons.health_and_safety_outlined, 'Alergias aparte'),
                (Icons.edit_note_outlined, 'Dieta propia'),
              ])
                Chip(avatar: Icon(icono, size: 18), label: Text(texto)),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Si una persona decide hacer una dieta, sigue usando la app '
            'y la app le ayuda a llevarla. Las decisiones alimenticias '
            '(vegetariana, vegana, sin cerdo) dependen de la persona; '
            'sin gluten y sin lactosa ya están en los alérgenos. '
            'También puedes crear la dieta que lleva cada comensal.',
          ),
          if (comensales.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Text('Todavía no hay comensales.'),
            ),
          for (final comensal in comensales)
            _DietasComensal(comensal: comensal),
        ],
      ),
    );
  }
}

class _DietasComensal extends ConsumerWidget {
  const _DietasComensal({required this.comensal});

  final Comensal comensal;

  Future<void> _alternarDecision(
    BuildContext context,
    WidgetRef ref,
    TipoDieta tipo,
    bool si,
  ) async {
    final dietas = [
      for (final d in comensal.dietas)
        if (d.tipo != tipo) d,
      if (si) Dieta(tipo: tipo),
    ];
    try {
      await ref
          .read(guardarComensalProvider)
          .call(comensal.copiar(dietas: dietas));
      ref
        ..invalidate(comensalesProvider)
        ..invalidate(comensalesTodosProvider);
    } on ErrorDominio catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.mensaje)));
      }
    }
  }

  Future<void> _crearPropia(BuildContext context, WidgetRef ref) async {
    final nombre = TextEditingController();
    final evitar = TextEditingController();
    final exige = <TipoDieta>{};
    final crear = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Dieta propia de ${comensal.nombre}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nombre,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Nombre de la dieta',
                    hintText: 'Sin cebolla, de la nutricionista…',
                  ),
                ),
                TextField(
                  controller: evitar,
                  decoration: const InputDecoration(
                    labelText: 'Ingredientes que evita (separados por comas)',
                    hintText: 'cebolla, cerdo',
                  ),
                ),
                const SizedBox(height: 12),
                const Text('El plato debe cumplir además:'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final tipo in TipoDieta.decisiones)
                      FilterChip(
                        label: Text(tipo.etiqueta),
                        selected: exige.contains(tipo),
                        onSelected: (si) => setState(
                          () => si ? exige.add(tipo) : exige.remove(tipo),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Crear dieta'),
            ),
          ],
        ),
      ),
    );
    if (crear != true || nombre.text.trim().isEmpty) return;
    final actuales = await ref.read(dietasPropiasProvider.future);
    await guardarDietasPropias(ref, [
      ...actuales,
      DietaPropia(
        comensalId: comensal.id,
        nombre: nombre.text,
        evitar: evitar.text.split(','),
        exige: exige,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final patrones =
        ref.watch(dietaPorComensalProvider).value ??
        const <int, PatronAlimentario>{};
    final propias = [
      for (final d
          in ref.watch(dietasPropiasProvider).value ?? const <DietaPropia>[])
        if (d.comensalId == comensal.id) d,
    ];
    final decisiones = {
      for (final d in comensal.dietas)
        if (d.tipo.esDecision) d.tipo,
    };
    final sinGlutenLactosa = comensal.dietas.any((d) => !d.tipo.esDecision);
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  child: Text(
                    comensal.nombre.isEmpty
                        ? '?'
                        : comensal.nombre[0].toUpperCase(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    comensal.nombre,
                    style: tema.textTheme.titleLarge,
                  ),
                ),
                if (decisiones.isNotEmpty ||
                    patrones.containsKey(comensal.id) ||
                    propias.isNotEmpty)
                  const Icon(Icons.check_circle_outline),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Decisiones alimenticias'),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tipo in TipoDieta.decisiones)
                  FilterChip(
                    label: Text(tipo.etiqueta),
                    selected: decisiones.contains(tipo),
                    onSelected: (si) =>
                        _alternarDecision(context, ref, tipo, si),
                  ),
              ],
            ),
            if (sinGlutenLactosa)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Sin gluten o sin lactosa se marcan como alergia '
                  '(gluten y lácteos), no como decisión.',
                ),
              ),
            const SizedBox(height: 12),
            const Text('Dieta que sigue'),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Sin dieta fijada'),
                  selected: !patrones.containsKey(comensal.id),
                  onSelected: (_) => guardarDietaPorComensal(ref, {
                    for (final e in patrones.entries)
                      if (e.key != comensal.id) e.key: e.value,
                  }),
                ),
                for (final patron in PatronAlimentario.values)
                  ChoiceChip(
                    label: Text(patron.nombre),
                    selected: patrones[comensal.id] == patron,
                    onSelected: (_) => guardarDietaPorComensal(ref, {
                      ...patrones,
                      comensal.id: patron,
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Dietas propias'),
            for (final propia in propias)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(propia.nombre),
                subtitle: Text(
                  [
                    if (propia.evitar.isNotEmpty)
                      'Evita: ${propia.evitar.join(', ')}',
                    if (propia.exige.isNotEmpty)
                      'Exige: ${propia.exige.map((t) => t.etiqueta).join(', ')}',
                  ].join(' · '),
                ),
                trailing: IconButton(
                  tooltip: 'Borrar dieta propia',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final actuales = await ref.read(
                      dietasPropiasProvider.future,
                    );
                    await guardarDietasPropias(ref, [
                      for (final d in actuales)
                        if (d != propia) d,
                    ]);
                  },
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => _crearPropia(context, ref),
                icon: const Icon(Icons.add),
                label: const Text('Crear dieta propia'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
