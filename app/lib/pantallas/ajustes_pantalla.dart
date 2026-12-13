import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../ajustes/avisos.dart';
import '../ajustes/modo_sencillo.dart';
import '../ajustes/modulos_opcionales.dart';
import '../ajustes/perfil.dart';
import '../ajustes/preferencia_tema.dart';
import '../ajustes/servicios.dart';
import '../ajustes/tu_cocina.dart';
import '../ajustes/variedad.dart';
import '../cocina/asistente.dart' show horaObjetivoProvider;
import '../comun/cargando.dart';
import '../comun/reloj.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../l10n/app_localizations.dart';
import '../recetas/fotos.dart';
import 'avisos_seccion.dart';

/// Clave con el día de la última copia exportada.
const claveUltimaCopia = 'ultima_copia';

/// Ajustes: apariencia, avisos, variedad, copia de datos y licencia.
class AjustesPantalla extends ConsumerWidget {
  /// Crea la pantalla de ajustes.
  const AjustesPantalla({super.key});

  void _avisar(BuildContext context, String texto) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texto)));

  Future<bool> _confirmar(
    BuildContext context,
    String pregunta,
    String accion,
  ) async {
    final textos = Textos.of(context);
    final si = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(pregunta),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(textos.cancelar),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(accion),
          ),
        ],
      ),
    );
    return si ?? false;
  }

  Future<void> _exportar(WidgetRef ref) async {
    final ahora = ref.read(relojProvider).ahora();
    final fotos = await ref.read(almacenFotosProvider).exportar();
    final json = await ref
        .read(copiaDatosProvider)
        .exportar(ahora, fotos: fotos);
    await ref
        .read(archivosProvider)
        .compartir('que-hago-de-comer-${Dia.de(ahora).iso}.json', json);
    await ref
        .read(repositorioAjustesProvider)
        .escribir(claveUltimaCopia, Dia.de(ahora).iso);
  }

  Future<void> _restaurar(BuildContext context, WidgetRef ref) async {
    final textos = Textos.of(context);
    final json = await ref.read(archivosProvider).elegir();
    if (json == null || !context.mounted) return;
    if (!await _confirmar(
      context,
      textos.restaurarConfirmar,
      textos.confirmar,
    )) {
      return;
    }
    try {
      final fotos = await ref.read(copiaDatosProvider).restaurar(json);
      await ref.read(almacenFotosProvider).restaurar(fotos);
    } on ErrorDominio catch (e) {
      if (context.mounted) _avisar(context, e.mensaje);
      return;
    }
    await _trasCambiarTodo(ref);
    if (context.mounted) _avisar(context, textos.copiaRestaurada);
  }

  Future<void> _borrar(BuildContext context, WidgetRef ref) async {
    final textos = Textos.of(context);
    if (!await _confirmar(context, textos.borrarConfirmar, textos.borrar)) {
      return;
    }
    await ref.read(copiaDatosProvider).borrarTodo();
    await _trasCambiarTodo(ref);
    if (context.mounted) _avisar(context, textos.datosBorrados);
  }

  /// Relee datos, tema y avisos tras sustituirlos.
  Future<void> _trasCambiarTodo(WidgetRef ref) async {
    refrescarTodo(ref);
    ref.invalidate(variedadProvider);
    final tema = await ref.read(repositorioAjustesProvider).leer(claveTema);
    await ref
        .read(preferenciaTemaProvider.notifier)
        .elegir(PreferenciaTema.desde(tema));
    await ref.read(planAvisosProvider.notifier).recargar();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final preferencia = ref.watch(preferenciaTemaProvider);
    return Scaffold(
      appBar: AppBar(title: Text(textos.ajustes)),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          const _TuPerfil(),
          const _Presupuesto(),
          TituloBloque(textos.apariencia),
          RadioGroup<PreferenciaTema>(
            groupValue: preferencia,
            onChanged: (valor) {
              if (valor != null) {
                unawaited(
                  ref.read(preferenciaTemaProvider.notifier).elegir(valor),
                );
              }
            },
            child: Column(
              children: [
                RadioListTile(
                  contentPadding: EdgeInsets.zero,
                  value: PreferenciaTema.sistema,
                  title: Text(textos.temaSistema),
                  subtitle: Text(textos.temaSistemaDetalle),
                ),
                RadioListTile(
                  contentPadding: EdgeInsets.zero,
                  value: PreferenciaTema.automatico,
                  title: Text(textos.temaAutomatico),
                  subtitle: const Text(
                    'Claro de día y oscuro de 20:00 a 07:00, según la '
                    'hora de tu móvil',
                  ),
                ),
                RadioListTile(
                  contentPadding: EdgeInsets.zero,
                  value: PreferenciaTema.oscuro,
                  title: const Text('Oscuro'),
                  subtitle: Text(textos.temaOscuroDetalle),
                ),
                RadioListTile(
                  contentPadding: EdgeInsets.zero,
                  value: PreferenciaTema.claro,
                  title: const Text('Claro'),
                  subtitle: Text(textos.temaClaroDetalle),
                ),
              ],
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(textos.modoSencillo),
            subtitle: Text(textos.modoSencilloDetalle),
            value: ref.watch(modoSencilloProvider).value ?? false,
            onChanged: (v) => unawaited(
              ref.read(modoSencilloProvider.notifier).fijar(activo: v),
            ),
          ),
          TituloBloque(textos.avisos),
          const AvisosSeccion(),
          const _Variedad(),
          const _TuCocina(),
          const _ModulosOpcionales(),
          TituloBloque(textos.loAprendido),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.favorite_outline),
            title: Text(textos.loAprendido),
            subtitle: Text(textos.loAprendidoDetalle),
            onTap: () => context.push('/aprendido'),
          ),
          TituloBloque(textos.tusDatos),
          Text(textos.tusDatosDetalle),
          const _RecordatorioCopia(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.ios_share),
            title: Text(textos.exportarCopia),
            subtitle: Text(textos.copiaCompletaDetalle),
            onTap: () => _exportar(ref),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.settings_backup_restore),
            title: Text(textos.restaurarCopia),
            subtitle: Text(textos.restaurarCopiaDetalle),
            onTap: () => _restaurar(context, ref),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.delete_outline,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(textos.borrarDatos),
            subtitle: Text(textos.borrarDatosDetalle),
            onTap: () => _borrar(context, ref),
          ),
          TituloBloque(textos.acercaDe),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.menu_book_outlined),
            title: Text(textos.glosario),
            onTap: () => context.push('/glosario'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(textos.licencias),
            subtitle: Text(textos.licenciaApp),
            onTap: () => showLicensePage(
              context: context,
              applicationName: textos.appTitulo,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

/// Días antes de repetir plato y tipo de plato (HU-17).
class _Variedad extends ConsumerWidget {
  const _Variedad();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final v = ref.watch(variedadProvider).value;
    if (v == null) return const SizedBox.shrink();
    final control = ref.read(variedadProvider.notifier);
    Widget deslizador(String etiqueta, int valor, ValueChanged<int> cambiar) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(etiqueta),
            Slider(
              value: valor.toDouble(),
              max: Pesos.rangoDias.max.toDouble(),
              divisions: Pesos.rangoDias.max,
              label: '$valor',
              semanticFormatterCallback: (_) => etiqueta,
              onChanged: (n) => cambiar(n.round()),
            ),
          ],
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TituloBloque(textos.variedad),
        deslizador(
          textos.diasPlato(v.plato),
          v.plato,
          (n) => control.guardar((plato: n, grupo: v.grupo)),
        ),
        deslizador(
          textos.diasGrupo(v.grupo),
          v.grupo,
          (n) => control.guardar((plato: v.plato, grupo: n)),
        ),
        Text(
          textos.variedadEjemplo(v.plato, v.grupo),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// Fuegos, horno y horas de comida y cena.
class _TuCocina extends ConsumerWidget {
  const _TuCocina();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final cocina = ref.watch(cocinaProvider).value ?? const Cocina();
    final perfil = ref.watch(perfilProvider).value;
    void fijar(Cocina c) =>
        unawaited(ref.read(cocinaProvider.notifier).fijar(c));
    Widget filaHora(
      String etiqueta,
      (int, int) hora,
      PerfilCocinero Function((int, int)) conHora,
    ) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.schedule_outlined),
      title: Text(etiqueta),
      trailing: Text(
        textoHora(hora),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      onTap: () async {
        final elegida = await showTimePicker(
          context: context,
          initialTime: TimeOfDay(hour: hora.$1, minute: hora.$2),
        );
        if (elegida == null) return;
        await ref
            .read(perfilProvider.notifier)
            .guardar(conHora((elegida.hour, elegida.minute)));
        ref.invalidate(horaObjetivoProvider(Momento.comida));
        ref.invalidate(horaObjetivoProvider(Momento.cena));
      },
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TituloBloque(tituloCocinaHorarios),
        const Text(ayudaCocinaHorarios),
        const SizedBox(height: 12),
        Text(textos.fuegos, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            for (var n = 1; n <= 6; n++)
              ButtonSegment(value: n, label: Text('$n')),
          ],
          selected: {cocina.fuegos},
          onSelectionChanged: (s) =>
              fijar(Cocina(fuegos: s.single, horno: cocina.horno)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(textos.hayHorno),
          value: cocina.horno,
          onChanged: (v) => fijar(Cocina(fuegos: cocina.fuegos, horno: v)),
        ),
        if (perfil != null) ...[
          filaHora(
            'Hora de la comida',
            perfil.horaComida,
            (h) => perfil.copiar(horaComida: h),
          ),
          filaHora(
            'Hora de la cena',
            perfil.horaCena,
            (h) => perfil.copiar(horaCena: h),
          ),
        ],
      ],
    );
  }
}

/// Interruptores de los módulos que acompañan a «Ideas de hoy» sin ser la promesa.
class _ModulosOpcionales extends ConsumerWidget {
  const _ModulosOpcionales();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final etiquetas = {
      ModuloOpcional.despensa: textos.moduloDespensa,
      ModuloOpcional.restos: textos.moduloRestos,
      ModuloOpcional.gasto: textos.moduloGasto,
      ModuloOpcional.tickets: textos.moduloTickets,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloBloque(textos.modulosOpcionales),
        Text(textos.modulosOpcionalesDetalle),
        for (final modulo in ModuloOpcional.values)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(etiquetas[modulo]!),
            value: moduloActivo(ref, modulo),
            onChanged: (v) => unawaited(
              ref
                  .read(modulosOpcionalesProvider.notifier)
                  .fijar(modulo, activo: v),
            ),
          ),
      ],
    );
  }
}

/// Recordatorio amable de copia cuando pasa un mes sin exportar.
class _RecordatorioCopia extends ConsumerWidget {
  const _RecordatorioCopia();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final hoy = Dia.de(ref.watch(relojProvider).ahora());
    return FutureBuilder<String?>(
      future: ref.read(repositorioAjustesProvider).leer(claveUltimaCopia),
      builder: (context, snap) {
        final ultima = snap.data == null ? null : Dia.parse(snap.data!);
        final toca = ultima == null || hoy.diasDesde(ultima) > 30;
        if (!toca) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            textos.copiaRecordatorio,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
        );
      },
    );
  }
}

/// Entrada al perfil de quien cocina: se reabre con lo guardado
/// precargado y permite cambiar cualquier paso sin duplicar comensales.
class _TuPerfil extends ConsumerWidget {
  const _TuPerfil();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final perfil = ref.watch(perfilProvider).value;
    final trato = switch (perfil?.trato) {
      Trato.directo => textos.tratoDirecto,
      Trato.conHumor => textos.tratoHumor,
      _ => textos.tratoCercano,
    };
    final presupuesto = switch (perfil?.presupuesto) {
      Presupuesto.ajustado => textos.presupuestoAjustado,
      Presupuesto.normal => textos.presupuestoNormal,
      Presupuesto.holgado => textos.presupuestoHolgado,
      _ => textos.presupuestoSinFijar,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloBloque(textos.tuPerfil),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.person_outline),
          title: Text(textos.tuPerfil),
          subtitle: Text(
            perfil == null || perfil.nombre.isEmpty
                ? textos.tuPerfilDetalle
                : '${perfil.nombre} · $trato · '
                      '${textos.tuCocinaDetalle(perfil.fuegos, perfil.horno ? 'si' : 'no')} · '
                      'Comida a las ${textoHora(perfil.horaComida)} · '
                      'Cena a las ${textoHora(perfil.horaCena)} · '
                      '$tituloGastoComida: $presupuesto',
          ),
          onTap: () => context.push('/bienvenida'),
        ),
      ],
    );
  }
}

/// Gasto en comida: no se pregunta en la primera apertura, vive aquí
/// con Normal por defecto y explicado en llano.
class _Presupuesto extends ConsumerWidget {
  const _Presupuesto();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final perfil = ref.watch(perfilProvider).value;
    if (perfil == null) return const SizedBox.shrink();
    final etiquetas = {
      Presupuesto.ajustado: textos.presupuestoAjustado,
      Presupuesto.normal: textos.presupuestoNormal,
      Presupuesto.holgado: textos.presupuestoHolgado,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TituloBloque(tituloGastoComida),
        const Text(explicacionGastoComida),
        const SizedBox(height: 8),
        Text(
          'Ajustado: ideas más baratas. Normal: de todo un poco. '
          'Holgado: sin mirar tanto el precio de los ingredientes.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final presupuesto in etiquetas.keys)
              ChoiceChip(
                label: Text(etiquetas[presupuesto]!),
                selected: perfil.presupuesto == presupuesto,
                onSelected: (_) => unawaited(
                  ref
                      .read(perfilProvider.notifier)
                      .guardar(perfil.copiar(presupuesto: presupuesto)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
