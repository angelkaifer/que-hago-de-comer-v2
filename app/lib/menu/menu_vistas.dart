import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/reloj.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../hoy/anadir_plato.dart';
import '../l10n/app_localizations.dart';

/// Clave del menú guardado (JSON de [MenuPropuesto]).
const claveMenu = 'menu_propuesto';

/// Clave del patrón elegido para el menú.
const clavePatronMenu = 'patron_menu';

/// Estado del menú: patrón, tramo visible y menú propuesto.
class EstadoMenu {
  /// Crea el estado.
  const EstadoMenu({
    required this.patron,
    required this.dias,
    required this.desde,
    this.menu,
  });

  /// Patrón elegido.
  final PatronAlimentario patron;

  /// Tramo visible: 1 día, 7 semana o 30 mes.
  final int dias;

  /// Primer día del tramo.
  final Dia desde;

  /// Menú propuesto y guardado, o null si aún no se ha propuesto.
  final MenuPropuesto? menu;

  /// Copia con cambios.
  EstadoMenu copiar({
    PatronAlimentario? patron,
    int? dias,
    Dia? desde,
    MenuPropuesto? menu,
  }) => EstadoMenu(
    patron: patron ?? this.patron,
    dias: dias ?? this.dias,
    desde: desde ?? this.desde,
    menu: menu ?? this.menu,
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
    );
  }

  Future<void> _guardar(EstadoMenu estado) async {
    final ajustes = ref.read(repositorioAjustesProvider);
    await ajustes.escribir(clavePatronMenu, estado.patron.name);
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
    final menu = generarMenu(
      recetas: recetas,
      comensales: comensales,
      patron: estado.patron,
      desde: estado.desde,
      dias: estado.dias,
      ultimaVez: ultimaVez,
      conservar: estado.menu,
    );
    await _guardar(estado.copiar(menu: menu));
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
                          textos.menuRestriccionesTitulo,
                          style: tema.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(textos.menuRestriccionesDetalle),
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
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: ListTile(
        leading: const Icon(Icons.calendar_month_outlined),
        title: Text(textos.menuHoy),
        subtitle: Text(platos.join('\n')),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/menu'),
      ),
    );
  }
}
