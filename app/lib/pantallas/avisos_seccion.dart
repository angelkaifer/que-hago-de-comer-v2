import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../ajustes/avisos.dart';
import '../ajustes/plan_avisos.dart';
import '../hoy/que_comisteis.dart';
import '../l10n/app_localizations.dart';

/// Ajustes de avisos: automáticos de comida y cena y avisos con nombre.
class AvisosSeccion extends ConsumerWidget {
  /// Crea la sección.
  const AvisosSeccion({super.key});

  static void _avisar(BuildContext context, String texto) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(texto)));

  /// Aplica un plan y explica si falta permiso.
  static Future<void> _aplicar(
    BuildContext context,
    WidgetRef ref,
    PlanAvisos plan,
  ) async {
    final textos = Textos.of(context);
    final ok = await ref.read(planAvisosProvider.notifier).aplicar(plan);
    if (!ok && context.mounted) _avisar(context, textos.sinPermisoAvisos);
  }

  static Future<HoraDia?> _elegirHora(
    BuildContext context,
    HoraDia actual,
  ) async {
    final elegida = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: actual.hora, minute: actual.minuto),
    );
    return elegida == null ? null : HoraDia(elegida.hour, elegida.minute);
  }

  Future<void> _cambiarHora(
    BuildContext context,
    WidgetRef ref,
    PlanAvisos plan,
    Momento momento,
  ) async {
    final hora = await _elegirHora(context, plan.horaDe(momento));
    if (hora == null || !context.mounted) return;
    await _aplicar(context, ref, plan.conHora(momento, hora));
  }

  Future<void> _editar(
    BuildContext context,
    WidgetRef ref,
    PlanAvisos plan, [
    AvisoConNombre? aviso,
  ]) async {
    final textos = Textos.of(context);
    if (aviso == null && plan.conNombre.length >= PlanAvisos.maxConNombre) {
      _avisar(context, textos.avisosLimite);
      return;
    }
    final datos = await showDialog<(String, HoraDia)>(
      context: context,
      builder: (_) => _DialogoAviso(aviso: aviso),
    );
    if (datos == null || !context.mounted) return;
    final PlanAvisos nuevo;
    try {
      nuevo = plan.guardarConNombre(datos.$1, datos.$2, id: aviso?.id);
    } on ErrorDominio catch (e) {
      _avisar(context, e.mensaje);
      return;
    }
    await _aplicar(context, ref, nuevo);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final plan = ref.watch(planAvisosProvider).value;
    if (plan == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AvisoAlimentarModelo(),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(textos.recordatorioCocinarDetalle),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(textos.avisosAutomaticos),
          subtitle: Text(
            plan.automaticos
                ? textos.avisosAutomaticosDetalle
                : textos.avisosApagados,
          ),
          value: plan.automaticos,
          onChanged: (si) =>
              _aplicar(context, ref, plan.copiar(automaticos: si)),
        ),
        if (plan.automaticos)
          for (final (momento, icono, titulo) in [
            (Momento.comida, Icons.wb_sunny_outlined, textos.avisoHoraComida),
            (Momento.cena, Icons.nightlight_outlined, textos.avisoHoraCena),
          ])
            ListTile(
              contentPadding: const EdgeInsets.only(left: 16),
              leading: Icon(icono),
              title: Text(titulo),
              trailing: Text(
                plan.horaDe(momento).texto,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              onTap: () => _cambiarHora(context, ref, plan, momento),
            ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(textos.avisosConNombre),
          subtitle: Text(
            plan.conNombreActivos
                ? textos.avisosConNombreDetalle
                : textos.avisosApagados,
          ),
          value: plan.conNombreActivos,
          onChanged: (si) =>
              _aplicar(context, ref, plan.copiar(conNombreActivos: si)),
        ),
        if (plan.conNombreActivos) ...[
          for (final aviso in plan.conNombre)
            ListTile(
              contentPadding: const EdgeInsets.only(left: 16),
              leading: const Icon(Icons.alarm),
              title: Text(aviso.nombre),
              subtitle: Text(aviso.hora.texto),
              trailing: IconButton(
                tooltip: textos.avisoQuitar,
                icon: const Icon(Icons.close),
                onPressed: () =>
                    _aplicar(context, ref, plan.quitarConNombre(aviso.id)),
              ),
              onTap: () => _editar(context, ref, plan, aviso),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: TextButton.icon(
              icon: const Icon(Icons.add_alarm),
              label: Text(textos.avisoAnadir),
              onPressed: () => _editar(context, ref, plan),
            ),
          ),
        ],
      ],
    );
  }
}

/// Diálogo para crear o editar un aviso con nombre.
class _DialogoAviso extends StatefulWidget {
  const _DialogoAviso({this.aviso});

  final AvisoConNombre? aviso;

  @override
  State<_DialogoAviso> createState() => _DialogoAvisoEstado();
}

class _DialogoAvisoEstado extends State<_DialogoAviso> {
  late final _nombre = TextEditingController(text: widget.aviso?.nombre);
  late HoraDia _hora = widget.aviso?.hora ?? HoraDia(18, 0);

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    return AlertDialog(
      title: Text(
        widget.aviso == null ? textos.avisoNuevo : textos.avisoEditar,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nombre,
            autofocus: true,
            maxLength: AvisoConNombre.maxNombre,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: textos.avisoNombre,
              hintText: textos.avisoNombreEjemplo,
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule),
            title: Text(textos.avisoHora),
            trailing: Text(
              _hora.texto,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            onTap: () async {
              final hora = await AvisosSeccion._elegirHora(context, _hora);
              if (hora != null) setState(() => _hora = hora);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(textos.cancelar),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop((_nombre.text, _hora)),
          child: Text(textos.guardar),
        ),
      ],
    );
  }
}

/// Aviso permanente hacia alimentar lo que la app aprende.
///
/// Siempre está en Avisos, para quien quiera contar lo que comió sin
/// apuntarlo; no salta al crear el perfil ni insiste.
class AvisoAlimentarModelo extends StatelessWidget {
  /// Crea el aviso permanente.
  const AvisoAlimentarModelo({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: const Icon(Icons.psychology_outlined),
        title: const Text('Alimentar lo que la app aprende'),
        subtitle: const Text(
          'Cuenta qué comisteis cuando no lo apuntasteis, cuando tú '
          'quieras.',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const AlimentarModeloPantalla(),
          ),
        ),
      ),
    );
  }
}
