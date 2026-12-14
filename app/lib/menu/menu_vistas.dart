import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../ajustes/modulos_opcionales.dart';
import '../ajustes/perfil.dart';
import '../comun/reloj.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../despensa/compras.dart';
import '../hoy/anadir_plato.dart';
import '../hoy/dietas_guardadas.dart';
import '../hoy/peticion.dart';
import '../l10n/app_localizations.dart';
import '../restos/restos.dart';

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
                FilledButton(
                  onPressed: control.proponer,
                  child: Text(
                    estado.menu == null
                        ? textos.menuProponer
                        : textos.menuRegenerar,
                  ),
                ),
                const SizedBox(height: 8),
                if (estado.menu != null)
                  OutlinedButton.icon(
                    onPressed: () => control.fijar(!estado.fijado),
                    icon: Icon(
                      estado.fijado ? Icons.push_pin : Icons.push_pin_outlined,
                    ),
                    label: Text(
                      estado.fijado
                          ? 'Menú fijado: desfijar'
                          : 'Fijar este menú',
                    ),
                  ),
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
                      'Menú fijado para el tramo elegido (comida y cena): '
                      'a la hora de cocinar se enseña ese plato, sin '
                      '«Dame 3 ideas».',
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
            _HuecoMenu(hueco: hueco, receta: recetas[hueco.recetaId]),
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
  const _HuecoMenu({required this.hueco, required this.receta});

  final HuecoMenu hueco;
  final Receta? receta;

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
            else
              InkWell(
                onTap: () => context.push('/receta/${receta!.id}'),
                child: Text(
                  '${receta!.titulo} · ${textos.minutos(receta!.minutos)}',
                  style: tema.textTheme.titleSmall,
                ),
              ),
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

/// Tarjeta en «Ideas de hoy» con lo que el menú propone para hoy.
class TarjetaMenuHoy extends ConsumerWidget {
  /// Crea la tarjeta.
  const TarjetaMenuHoy({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final estado = ref.watch(menuProvider).value;
    final menu = estado?.menu;
    if (menu == null) return const SizedBox.shrink();
    final hoy = Dia.de(ref.watch(relojProvider).ahora());
    final recetas = {
      for (final r in ref.watch(recetasProvider).value ?? const <Receta>[])
        r.id: r.titulo,
    };
    final platos = [
      for (final momento in Momento.values)
        if (menu.hueco(hoy, momento) case final hueco?
            when !hueco.saltado && hueco.recetaId != null)
          '${momento == Momento.comida ? textos.momentoComida : textos.momentoCena}: '
              '${recetas[hueco.recetaId] ?? ''}',
    ];
    if (platos.isEmpty) return const SizedBox.shrink();
    // Menú fijado: a la hora de cocinar se enseña ese plato, sin ideas.
    final ahora = ref.watch(relojProvider).ahora();
    final momento = ref.watch(peticionProvider).momentoEn(ahora);
    final huecoAhora = (estado?.fijado ?? false)
        ? menu.hueco(hoy, momento)
        : null;
    final platoAhora =
        huecoAhora != null && !huecoAhora.saltado && huecoAhora.recetaId != null
        ? recetas[huecoAhora.recetaId]
        : null;
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: const Icon(Icons.calendar_month_outlined),
            title: Text(
              (estado?.fijado ?? false) ? 'Menú fijado de hoy' : textos.menuHoy,
            ),
            subtitle: Text(platos.join('\n')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/menu'),
          ),
          if (platoAhora != null && huecoAhora?.recetaId != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: FilledButton.icon(
                onPressed: () =>
                    context.push('/receta/${huecoAhora!.recetaId}'),
                icon: const Icon(Icons.soup_kitchen_outlined),
                label: Text('Hoy toca $platoAhora: a cocinar'),
              ),
            ),
        ],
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
          Text('Cada comensal, su dieta', style: tema.textTheme.headlineSmall),
          const SizedBox(height: 4),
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
            Text(comensal.nombre, style: tema.textTheme.titleMedium),
            const SizedBox(height: 8),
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
