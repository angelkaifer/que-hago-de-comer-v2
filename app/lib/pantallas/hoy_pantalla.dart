import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../ajustes/modo_sencillo.dart';
import '../ajustes/modulos_opcionales.dart';
import '../comun/cargando.dart';
import '../comun/estado_vacio.dart';
import '../comun/reloj.dart';
import '../comun/textos_dominio.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../despensa/invitacion.dart';
import '../hoy/peticion.dart';
import '../l10n/app_localizations.dart';
import '../restos/restos_vistas.dart';

/// Pantalla principal: momento, quién come, tiempo y la semana.
class HoyPantalla extends ConsumerWidget {
  /// Crea la pantalla Hoy.
  const HoyPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                crossAxisAlignment: CrossAxisAlignment.start,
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
                const TarjetaQueTal(),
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
        SegmentedButton<Momento>(
          segments: [
            ButtonSegment(
              value: Momento.comida,
              label: Text(textos.momentoComida),
            ),
            ButtonSegment(value: Momento.cena, label: Text(textos.momentoCena)),
          ],
          selected: {peticion.momentoEn(ahora)},
          onSelectionChanged: (s) => control.elegirMomento(s.single),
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
                  selected: peticion.minutos == m,
                  onSelected: (_) => control.elegirMinutos(m),
                ),
            ],
          ),
        ],
        const SizedBox(height: 24),
        FilledButton(
          onPressed: presentes.isEmpty
              ? null
              : () => context.push('/hoy/propuestas'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          child: Text(textos.dameTresIdeas),
        ),
        if (presentes.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(textos.eligeAlguien, textAlign: TextAlign.center),
          ),
        const _Semana(),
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
