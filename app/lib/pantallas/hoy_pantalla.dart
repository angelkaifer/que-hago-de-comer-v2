import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../ajustes/modo_sencillo.dart';
import '../ajustes/modulos_opcionales.dart';
import '../ajustes/perfil.dart';
import '../cocina/apuntar.dart';
import '../comun/cargando.dart';
import '../comun/estado_vacio.dart';
import '../comun/reloj.dart';
import '../comun/textos_dominio.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../despensa/invitacion.dart';
import '../hoy/anadir_plato.dart';
import '../hoy/dietas_guardadas.dart';
import '../hoy/eleccion.dart';
import '../hoy/habeis_comido.dart';
import '../hoy/peticion.dart';
import '../hoy/que_comisteis.dart';
import '../l10n/app_localizations.dart';
import '../menu/menu_vistas.dart';
import '../restos/restos_vistas.dart';

/// Pantalla principal: momento, quién come, tiempo y la semana.
class HoyPantalla extends ConsumerStatefulWidget {
  /// Crea la pantalla «Ideas de hoy».
  ///
  /// Args:
  ///   anadirAlAbrir: abrir la hoja de añadir un plato al llegar, como
  ///     al tocar el aviso de la hora de cocinar.
  const HoyPantalla({super.key, this.anadirAlAbrir = false});

  /// Abrir «Añadir un plato» al llegar.
  final bool anadirAlAbrir;

  @override
  ConsumerState<HoyPantalla> createState() => _HoyState();
}

class _HoyState extends ConsumerState<HoyPantalla> {
  @override
  void initState() {
    super.initState();
    // Primera apertura: sin perfil hecho se abre solo, también con
    // comensales ya creados a mano (se precargan, sin duplicarlos).
    // Saltarlo lo marca hecho y no vuelve a insistir. Se lee del
    // repositorio para no dejar proveedores cacheados en «Ideas de hoy».
    Future.microtask(() async {
      final hecho = await ref
          .read(repositorioAjustesProvider)
          .leer(clavePerfilHecho);
      if (hecho != '1' && mounted) {
        unawaited(context.push('/bienvenida'));
      } else if (widget.anadirAlAbrir && mounted) {
        await _anadirPlato();
      }
    });
  }

  /// Añade un plato en este momento, con aviso por nombre si deja a
  /// alguien fuera y su segundo plato si se quiere.
  Future<void> _anadirPlato() => _anadirPlatoDesde(context, ref);

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final ahora = ref.watch(relojProvider).ahora();
    final fecha = toBeginningOfSentenceCase(
      DateFormat("EEEE, d 'de' MMMM", 'es').format(ahora),
    );
    return Scaffold(
      body: SafeArea(
        child: Cargando(
          valor: ref.watch(comensalesProvider),
          datos: (comensales) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fecha,
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          textos.appTitulo,
                          style: tema.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          textos.promesa,
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (ref.watch(perfilProvider).value case final perfil?
                            when perfil.nombre.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(switch (perfil.trato) {
                            Trato.directo => textos.saludoDirecto(
                              perfil.nombre,
                            ),
                            Trato.cercano => textos.saludoCercano(
                              perfil.nombre,
                            ),
                            Trato.conHumor => textos.saludoHumor(perfil.nombre),
                          }, style: tema.textTheme.bodyMedium),
                        ],
                      ],
                    ),
                  ),
                  const CampanaAvisos(),
                  IconButton(
                    tooltip: textos.ajustes,
                    onPressed: () => context.push('/ajustes'),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
              if (comensales.isEmpty) ...[
                const SizedBox(height: 32),
                EstadoVacio(
                  icono: Icons.restaurant_menu,
                  texto: textos.hoyVacio,
                ),
                Center(
                  child: FilledButton(
                    onPressed: () => context.push('/bienvenida'),
                    child: Text(textos.empezar),
                  ),
                ),
              ] else ...[
                const TarjetaHabeisComido(),
                const TarjetaQueTal(),
                const TarjetaQueComisteis(),
                const TarjetaMenuHoy(),
                const TarjetaEleccion(),
                if (moduloActivo(ref, ModuloOpcional.restos))
                  const RestosDeHoy(),
                if (moduloActivo(ref, ModuloOpcional.despensa))
                  const InvitacionDespensa(),
                _Formulario(comensales: comensales, ahora: ahora),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Formulario extends ConsumerWidget {
  const _Formulario({required this.comensales, required this.ahora});

  final List<Comensal> comensales;
  final DateTime ahora;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final peticion = ref.watch(peticionProvider);
    final control = ref.read(peticionProvider.notifier);
    // Sin tocar el tiempo, preselecciona el habitual del perfil
    // (entre semana o fin de semana); al tocarlo manda la elección.
    final perfil = ref.watch(perfilProvider).value;
    final minutosEfectivos = peticion.minutosTocados
        ? peticion.minutos
        : (perfil != null && perfil.nombre.isNotEmpty
              ? perfil.tiempoPara(ahora)
              : peticion.minutos);
    final presentes = ref.watch(presentesProvider);
    final sencillo = ref.watch(modoSencilloProvider).value ?? false;
    final todos = ref.watch(comensalesTodosProvider).value ?? comensales;
    final conAlergias = todos.where(
      (c) => presentes.contains(c.id) && c.tieneAlergias,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        // Sin selector comida/cena: manda el tramo fijo del día
        // (comida antes de las 17:00, cena desde esa hora).
        Center(
          child: Chip(
            avatar: Icon(
              peticion.momentoEn(ahora) == Momento.comida
                  ? Icons.wb_sunny_outlined
                  : Icons.nightlight_outlined,
              size: 18,
            ),
            label: Text(
              peticion.momentoEn(ahora) == Momento.comida
                  ? textos.paraLaComidaDeHoy
                  : textos.paraLaCenaDeHoy,
            ),
          ),
        ),
        // Quién come se elige solo en «¿Para quién?» de cada receta; aquí
        // se recuerda para quién son las ideas.
        if (presentes.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              textos.ideasPara(
                unirLista([
                  for (final c in todos)
                    if (presentes.contains(c.id)) c.nombre,
                ], textos.y),
              ),
              style: tema.textTheme.titleSmall,
            ),
          ),
        for (final c in conAlergias)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              textos.alergicoA(c.nombre, listaAlergenos(textos, c.alergenos)),
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        if (!sencillo &&
            todos.any(
              (c) =>
                  presentes.contains(c.id) &&
                  c.dietas.any((d) => d.flexibilidad == Flexibilidad.flexible),
            ))
          _DiaEspecial(momento: peticion.momentoEn(ahora)),
        if (!sencillo) ...[
          TituloBloque(textos.cuantoTiempo),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in opcionesMinutos)
                ChoiceChip(
                  label: Text(m == null ? textos.sinLimite : textos.minutos(m)),
                  selected: minutosEfectivos == m,
                  onSelected: (_) => control.elegirMinutos(m),
                ),
            ],
          ),
        ],
        const SizedBox(height: 24),
        // Menú fijado: a la hora de cocinar se enseña ese plato y no
        // hace falta «Dame 3 ideas» para este hueco.
        if (ref.watch(platoFijadoAhoraProvider) case final platoFijado?)
          FilledButton.icon(
            onPressed: () => context.push('/receta/${platoFijado.id}'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            icon: const Icon(Icons.push_pin_outlined),
            label: Text('Menú fijado: hoy toca ${platoFijado.titulo}'),
          )
        else
          FilledButton(
            onPressed: presentes.isEmpty
                ? null
                : () {
                    if (!peticion.minutosTocados) {
                      control.elegirMinutos(minutosEfectivos);
                    }
                    context.push('/hoy/propuestas');
                  },
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            child: Text(textos.dameTresIdeas),
          ),
        if (presentes.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(textos.eligeAlguien, textAlign: TextAlign.center),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _anadirPlatoDesde(context, ref),
                icon: const Icon(Icons.add_circle_outline),
                label: Text(textos.anadirPlato),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.push('/menu'),
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(textos.menuTitulo),
              ),
            ),
          ],
        ),
        const _Semana(),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => context.push('/historial'),
            icon: const Icon(Icons.history),
            label: Text(textos.navHistorial),
          ),
        ),
        Text(
          textos.confianzaIdeas,
          style: tema.textTheme.bodySmall?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Interruptor para relajar las dietas flexibles en esta comida.
class _DiaEspecial extends ConsumerWidget {
  const _DiaEspecial({required this.momento});

  final Momento momento;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final hoy = Dia.de(ref.watch(relojProvider).ahora());
    final especiales = ref.watch(diasEspecialesProvider).value ?? const [];
    final marcado = especiales.any((e) => e.cubre(hoy, momento));
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(textos.diaEspecial),
      subtitle: Text(textos.diaEspecialDetalle),
      value: marcado,
      onChanged: (si) async {
        final comidas = ref.read(repositorioComidasProvider);
        if (si) {
          await comidas.guardarDiaEspecial(
            DiaEspecial(dia: hoy, momento: momento),
          );
        } else {
          await comidas.borrarDiaEspecial(hoy, momento);
          await comidas.borrarDiaEspecial(hoy, null);
        }
        ref.invalidate(diasEspecialesProvider);
      },
    );
  }
}

class _Semana extends ConsumerWidget {
  const _Semana();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final hoy = Dia.de(ref.watch(relojProvider).ahora());
    final semana = ref.watch(historialProvider(7)).value ?? const [];
    if (semana.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloBloque(textos.estaSemana),
        for (final (:comida, :titulo) in semana)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(titulo),
            subtitle: Text(
              comida.momento == Momento.comida
                  ? textos.huecoComida(nombreDia(textos, hoy, comida.dia))
                  : textos.huecoCena(nombreDia(textos, hoy, comida.dia)),
            ),
            onTap: () => context.push('/receta/${comida.recetaId}'),
          ),
      ],
    );
  }
}

/// Añadir un plato desde el formulario de Hoy, con el aviso por nombre
/// de quién no podría comerlo y su segundo plato si se quiere.
Future<void> _anadirPlatoDesde(BuildContext context, WidgetRef ref) async {
  final receta = await elegirPlato(context);
  if (receta == null || !context.mounted) return;
  final ahora = ref.read(relojProvider).ahora();
  final dia = Dia.de(ahora);
  final momento = ref.read(peticionProvider).momentoEn(ahora);
  final todos = await ref.read(comensalesTodosProvider.future);
  final presentesIds = ref.read(presentesProvider);
  final presentes = [
    for (final c in todos)
      if (presentesIds.contains(c.id)) c,
  ];
  final dietasPropias = await ref.read(dietasPropiasProvider.future);
  final patrones = await ref.read(dietaPorComensalProvider.future);
  if (!context.mounted) return;
  final confirmacion = await confirmarApunte(
    context,
    receta: receta,
    presentes: presentes,
    dia: dia,
    dietasPropias: dietasPropias,
    patronesPorComensal: patrones,
  );
  if (confirmacion == null || !context.mounted) return;
  final limite = limitePlatos(todos.where((c) => c.activo).toList(), dia);
  final eleccion = ref.read(eleccionProvider.notifier);
  try {
    if (confirmacion.pueden.isNotEmpty) {
      await apuntarHoy(ref, receta.id, presentes: confirmacion.pueden);
    }
    await eleccion.anadir(
      dia: dia,
      momento: momento,
      limite: limite,
      plato: PlatoElegido(
        recetaId: receta.id,
        titulo: receta.titulo,
        paraIds: confirmacion.pueden.isEmpty
            ? [for (final c in presentes) c.id]
            : confirmacion.pueden.toList(),
        paraNombres: [
          for (final c in presentes)
            if (confirmacion.pueden.isEmpty ||
                confirmacion.pueden.contains(c.id))
              c.nombre,
        ],
        especial: confirmacion.pueden.isEmpty,
      ),
    );
    if (!context.mounted) return;
    if (!confirmacion.anadirOtro) {
      await context.push('/receta/${receta.id}');
      return;
    }
    final fuera = [
      for (final c in presentes)
        if (!confirmacion.pueden.contains(c.id)) c,
    ];
    final nombresFuera = fuera.map((c) => c.nombre).join(' y ');
    final otro = await elegirPlato(
      context,
      titulo: 'Un plato para $nombresFuera',
    );
    if (otro == null || !context.mounted) return;
    final posicion = await eleccion.anadir(
      dia: dia,
      momento: momento,
      limite: limite,
      plato: PlatoElegido(
        recetaId: otro.id,
        titulo: otro.titulo,
        paraIds: [for (final c in fuera) c.id],
        paraNombres: [for (final c in fuera) c.nombre],
        especial: true,
      ),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          posicion == null
              ? 'Ya hay $limite platos en la elección, el límite de esta '
                    'casa.'
              : 'Guardado como ${ordinalPlato(posicion)} plato de la '
                    'elección, el aparte de $nombresFuera.',
        ),
      ),
    );
  } on ErrorDominio catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.mensaje)));
    }
  }
}
