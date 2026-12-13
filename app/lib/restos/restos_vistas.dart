import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../cocina/opiniones.dart';
import '../cocina/para_quien.dart';
import '../cocina/quien_come.dart';
import '../comun/cargando.dart';
import '../comun/refuerzo.dart';
import '../comun/reloj.dart';
import '../comun/textos_dominio.dart';
import '../datos/consultas.dart';
import '../hoy/peticion.dart';
import '../l10n/app_localizations.dart';
import '../pantallas/avisos_seccion.dart';
import '../tema/paleta.dart';
import 'restos.dart';
import 'resumen_mes_tarjeta.dart';

/// Plazo de un resto en palabras: «cómelo hoy», «hasta mañana» o
/// «hasta el jueves 12».
///
/// Args:
///   textos: textos de la app.
///   hoy: día de hoy.
///   caduca: último día para comerlo.
///
/// Returns:
///   El texto del plazo.
String textoPlazo(Textos textos, Dia hoy, Dia caduca) =>
    switch (caduca.diasDesde(hoy)) {
      <= 0 => textos.plazoHoy,
      1 => textos.plazoManana,
      <= 6 => textos.plazoHasta(fechaCorta(caduca)),
      // Lejos (congelador): con el mes, para no confundir semanas.
      _ => textos.plazoHasta(
        DateFormat(
          "d 'de' MMMM",
          'es',
        ).format(DateTime(caduca.anio, caduca.mes, caduca.dia)),
      ),
    };

/// Fecha corta en español: «jueves 12».
///
/// Args:
///   dia: día.
///
/// Returns:
///   El texto.
String fechaCorta(Dia dia) =>
    DateFormat('EEEE d', 'es').format(DateTime(dia.anio, dia.mes, dia.dia));

/// Raciones de un resto en palabras.
///
/// Args:
///   textos: textos de la app.
///   raciones: raciones aproximadas.
///
/// Returns:
///   «un poco», «1-2 raciones» o «3 o más raciones».
String textoRaciones(Textos textos, double raciones) => raciones < 1
    ? textos.restoPoco
    : raciones < 2.5
    ? textos.restoUnaODos
    : textos.restoMas;

/// Euros redondeados para mostrar un ahorro aproximado.
///
/// Args:
///   euros: importe.
///
/// Returns:
///   El importe sin decimales (o con uno si es menos de 2 €).
String textoEuros(double euros) => euros < 2
    ? NumberFormat('0.#', 'es').format(euros)
    : euros.round().toString();

/// Ahorro aproximado de comerse un resto.
///
/// Args:
///   resto: resto.
///   receta: receta de la que sale.
///
/// Returns:
///   Euros aproximados.
double ahorroDe(Resto resto, Receta? receta) =>
    resto.raciones * costeRacionAprox[receta?.grupo ?? GrupoPlato.otro]!;

/// Pregunta «¿Ha sobrado de la olla?» al terminar de cocinar.
///
/// No supone nada: si no se responde, no se guarda ningún resto.
class PreguntaSobras extends ConsumerStatefulWidget {
  /// Crea la pregunta.
  ///
  /// Args:
  ///   receta: receta recién cocinada.
  ///   calibrar: la respuesta cuenta para ajustar raciones.
  ///   inicial: cantidad ya marcada (lo que se cocinó de más), si se sabe.
  const PreguntaSobras({
    required this.receta,
    this.calibrar = true,
    this.inicial,
    super.key,
  });

  /// Receta recién cocinada.
  final Receta receta;

  /// La respuesta cuenta para ajustar raciones.
  final bool calibrar;

  /// Cantidad ya marcada: se hizo de más a propósito.
  final CantidadResto? inicial;

  @override
  ConsumerState<PreguntaSobras> createState() => _PreguntaSobrasState();
}

class _PreguntaSobrasState extends ConsumerState<PreguntaSobras> {
  late CantidadResto? _cantidad = widget.inicial;
  LugarResto _lugar = LugarResto.nevera;
  late bool _buscado = widget.inicial != null;
  String? _hecho;

  Future<void> _guardar() async {
    final textos = Textos.of(context);
    final cantidad = _cantidad;
    if (cantidad == null) return;
    try {
      final resto = await anotarSobras(
        ref,
        widget.receta,
        cantidad,
        lugar: _lugar,
        buscado: _buscado,
        calibrar: widget.calibrar,
      );
      final hoy = Dia.de(ref.read(relojProvider).ahora());
      setState(
        () => _hecho = resto == null
            ? textos.sobrasAnotadas
            : textos.guardadoEn(
                resto.lugar == LugarResto.nevera
                    ? textos.enLaNevera
                    : textos.enElCongelador,
                textoPlazo(textos, hoy, resto.caducaEl),
              ),
      );
    } on ErrorDominio catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.mensaje)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final tipo = conservacionDe(widget.receta);
    final hecho = _hecho;
    if (hecho != null) {
      return Row(
        children: [
          Icon(Icons.kitchen_outlined, color: tema.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(hecho, style: tema.textTheme.bodyLarge)),
        ],
      );
    }
    final sobra = _cantidad != null && _cantidad != CantidadResto.nada;
    final cantidades = {
      CantidadResto.nada: textos.sobraNada,
      CantidadResto.poco: textos.sobraPoco,
      CantidadResto.unaODos: textos.sobraUnaODos,
      CantidadResto.mas: textos.sobraMas,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(textos.haSobrado, style: tema.textTheme.titleMedium),
        ),
        const SizedBox(height: 4),
        Text(
          textos.haSobradoAyuda,
          style: tema.textTheme.bodySmall?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final MapEntry(:key, :value) in cantidades.entries)
              ChoiceChip(
                label: Text(value),
                selected: _cantidad == key,
                onSelected: (_) => setState(() => _cantidad = key),
              ),
          ],
        ),
        if (sobra && tipo.sensible) ...[
          const SizedBox(height: 12),
          AvisoSensible(texto: textos.avisoSensible),
        ],
        if (sobra) ...[
          const SizedBox(height: 12),
          if (tipo.congelador != null)
            SegmentedButton<LugarResto>(
              segments: [
                ButtonSegment(
                  value: LugarResto.nevera,
                  label: Text(textos.nevera),
                ),
                ButtonSegment(
                  value: LugarResto.congelador,
                  label: Text(textos.congelador),
                ),
              ],
              selected: {_lugar},
              onSelectionChanged: (s) => setState(() => _lugar = s.single),
            )
          else
            Text(textos.noCongelar),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(textos.hechoAProposito),
            value: _buscado,
            onChanged: (v) => setState(() => _buscado = v ?? false),
          ),
          Text(
            switch ((_lugar, tipo)) {
              (LugarResto.congelador, _) when tipo.congelador != null =>
                textos.consejoCongelador,
              (_, TipoConservacion.arroz) => textos.consejoNeveraArroz,
              _ => textos.consejoNevera,
            },
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            textos.fuenteAesan,
            style: tema.textTheme.labelSmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (_cantidad != null) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonal(
              onPressed: _guardar,
              child: Text(textos.guardar),
            ),
          ),
        ],
      ],
    );
  }
}

/// Restos para hoy, encima de las propuestas: se ofrecen, nunca se dan
/// por comidos sin que alguien lo diga.
/// Anotar lo que ha sobrado, cuando sea y sin esperar a ninguna
/// notificación: se elige el plato de lo comido últimamente o, si no
/// está, de todo el recetario, y se abre «¿Ha sobrado?».
///
/// Args:
///   context: contexto de la pantalla.
///   ref: acceso a los proveedores.
Future<void> abrirAnotarRestos(BuildContext context, WidgetRef ref) async {
  final recientes = await ref.read(historialProvider(14).future);
  if (!context.mounted) return;
  final recetaId = await showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _ElegirPlatoSobras(recientes: recientes),
  );
  if (recetaId == null || !context.mounted) return;
  final receta = await ref.read(recetaProvider(recetaId).future);
  if (receta == null || !context.mounted) return;
  await abrirGuardarSobras(context, receta);
}

/// Elegir de qué plato ha sobrado: primero lo comido últimamente y,
/// con el buscador, cualquier plato del recetario.
class _ElegirPlatoSobras extends ConsumerStatefulWidget {
  const _ElegirPlatoSobras({required this.recientes});

  final List<ComidaConTitulo> recientes;

  @override
  ConsumerState<_ElegirPlatoSobras> createState() => _ElegirPlatoSobrasEstado();
}

class _ElegirPlatoSobrasEstado extends ConsumerState<_ElegirPlatoSobras> {
  String _filtro = '';

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final todas = ref.watch(recetasProvider).value ?? const <Receta>[];
    final filtro = _filtro.trim().toLowerCase();
    final vistos = <int>{};
    final recientes = [
      for (final c in widget.recientes)
        if (vistos.add(c.comida.recetaId)) c,
    ];
    final delRecetario = filtro.isEmpty
        ? const <Receta>[]
        : [
            for (final r in todas)
              if (r.titulo.toLowerCase().contains(filtro)) r,
          ];
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              ListTile(
                title: Text(
                  textos.deQueSobro,
                  style: tema.textTheme.titleMedium,
                ),
                subtitle: const Text(
                  'Elige el plato y anota lo que queda en la nevera '
                  'o en el congelador.',
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Buscar otro plato del recetario',
                  ),
                  onChanged: (v) => setState(() => _filtro = v),
                ),
              ),
              if (filtro.isEmpty && recientes.isEmpty)
                const ListTile(
                  title: Text(
                    'Aún no hay comidas apuntadas: busca el plato '
                    'en el recetario.',
                  ),
                ),
              if (filtro.isEmpty)
                for (final (:comida, :titulo) in recientes)
                  ListTile(
                    leading: const Icon(Icons.restaurant_outlined),
                    title: Text(titulo),
                    subtitle: Text(
                      comida.momento == Momento.comida
                          ? textos.momentoComida
                          : textos.momentoCena,
                    ),
                    onTap: () => Navigator.of(context).pop(comida.recetaId),
                  ),
              for (final r in delRecetario)
                ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: Text(r.titulo),
                  onTap: () => Navigator.of(context).pop(r.id),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Restos para hoy, encima de las propuestas: se ofrecen, nunca se dan
/// por comidos sin que alguien lo diga. El botón de anotar lo que ha
/// sobrado está siempre, haya o no restos y llegue o no la
/// notificación del «¿qué tal?».
class RestosDeHoy extends ConsumerWidget {
  /// Crea la lista.
  const RestosDeHoy({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final restos = ref.watch(restosHoyProvider).value ?? const <Resto>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in restos) _TarjetaResto(resto: r),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => abrirAnotarRestos(context, ref),
            icon: const Icon(Icons.add),
            label: Text(Textos.of(context).anadirALaNevera),
          ),
        ),
      ],
    );
  }
}

class _TarjetaResto extends ConsumerWidget {
  const _TarjetaResto({required this.resto});

  final Resto resto;

  Future<void> _comer(BuildContext context, WidgetRef ref) async {
    final textos = Textos.of(context);
    final mensajero = ScaffoldMessenger.of(context);
    final receta = await ref.read(recetaProvider(resto.recetaId).future);
    if (!context.mounted || receta == null) return;
    if (!await asegurarHayComensales(context, ref) || !context.mounted) return;
    // Un aviso anterior taparía el botón de la hoja.
    mensajero.hideCurrentSnackBar();
    final eleccion = await showModalBottomSheet<(Set<int>, bool)>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _QuienSeLoCome(resto: resto, receta: receta),
    );
    if (eleccion == null) return;
    final (quienes, acabado) = eleccion;
    try {
      await comerResto(ref, resto, presentes: quienes, acabado: acabado);
      mensajero
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(textos.restoApuntado)));
    } on ErrorDominio catch (e) {
      mensajero
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.mensaje)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final hoy = Dia.de(ref.watch(relojProvider).ahora());
    final receta = ref.watch(recetaProvider(resto.recetaId)).value;
    if (receta == null) return const SizedBox.shrink();
    final alergicos = [
      for (final c
          in ref.watch(comensalesTodosProvider).value ?? const <Comensal>[])
        if (c.alergenos.isNotEmpty) c,
    ];
    final detalle = [
      textoRaciones(textos, resto.raciones),
      textoPlazo(textos, hoy, resto.caducaEl),
      textos.ahorrasUnos(textoEuros(ahorroDe(resto, receta))),
    ].join(' · ');
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Cada cosa en su línea: qué hay, cuánto y hasta cuándo, la
            // seguridad condicionada y, aparte, los botones. Nada se lee
            // como una sola frase rota.
            InkWell(
              onTap: () => context.push('/receta/${receta.id}'),
              // Zona táctil mínima de 48 dp (pautas de accesibilidad).
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    resto.lugar == LugarResto.nevera
                        ? textos.restoNevera(receta.titulo)
                        : textos.restoCongelador(receta.titulo),
                    style: tema.textTheme.titleMedium,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(detalle, style: tema.textTheme.bodySmall),
            const SizedBox(height: 6),
            AlergiasDelResto(receta: receta, alergicos: alergicos),
            if (conservacionDe(receta).sensible)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: AvisoSensible(texto: textos.avisoSensibleCorto),
              ),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _yaNoEstan(context, ref, resto),
                  child: Text(textos.yaNoEstan),
                ),
                FilledButton.tonal(
                  onPressed: () => _comer(context, ref),
                  child: Text(textos.lasComemos),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// «Las comemos»: quién se lo come (los alérgicos, bloqueados) y si se
/// acabó. Devuelve los elegidos y si no queda nada.
class _QuienSeLoCome extends ConsumerStatefulWidget {
  const _QuienSeLoCome({required this.resto, required this.receta});

  final Resto resto;
  final Receta receta;

  @override
  ConsumerState<_QuienSeLoCome> createState() => _QuienSeLoComeEstado();
}

class _QuienSeLoComeEstado extends ConsumerState<_QuienSeLoCome> {
  Set<int>? _marcados;
  bool _acabado = true;

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final todos =
        ref.watch(comensalesTodosProvider).value ?? const <Comensal>[];
    final pueden = {
      for (final c in todos)
        if (alergenosPara(c, widget.receta).isEmpty) c.id,
    };
    final marcados = _marcados ??= ref
        .read(presentesProvider)
        .intersection(pueden);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.receta.titulo, style: tema.textTheme.titleLarge),
            Text(
              textoRaciones(textos, widget.resto.raciones),
              style: tema.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            ParaQuien(
              receta: widget.receta,
              titulo: textos.quienSeLoCome,
              marcados: marcados,
              conGustos: false,
              bloquearAlergicos: true,
              alternar: (id) => setState(
                () => marcados.contains(id)
                    ? marcados.remove(id)
                    : marcados.add(id),
              ),
            ),
            const SizedBox(height: 16),
            Text(textos.seAcaboPregunta, style: tema.textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: true, label: Text(textos.siTodo)),
                ButtonSegment(value: false, label: Text(textos.quedaAlgo)),
              ],
              selected: {_acabado},
              onSelectionChanged: (s) => setState(() => _acabado = s.single),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: marcados.isEmpty
                  ? null
                  : () => Navigator.pop(context, ({...marcados}, _acabado)),
              child: Text(textos.apuntar),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pregunta qué fue de un resto: comido o tirado.
Future<void> _yaNoEstan(
  BuildContext context,
  WidgetRef ref,
  Resto resto,
) async {
  final textos = Textos.of(context);
  final mensajero = ScaffoldMessenger.of(context);
  final estado = await showModalBottomSheet<EstadoResto>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(title: Text(textos.queFueDelResto)),
          ListTile(
            leading: const Icon(Icons.restaurant),
            title: Text(textos.nosLasComimos),
            onTap: () => Navigator.pop(context, EstadoResto.comido),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(textos.lasTiramos),
            onTap: () => Navigator.pop(context, EstadoResto.tirado),
          ),
        ],
      ),
    ),
  );
  if (estado == null) return;
  await cerrarResto(ref, resto, estado);
  agradecer(
    mensajero,
    estado == EstadoResto.comido ? textos.anotadoComido : textos.anotadoTirado,
  );
}

/// Abre «¿Ha sobrado?» en una hoja, sin contar para ajustar raciones.
///
/// Args:
///   context: contexto de la pantalla.
///   receta: receta de la que sobró.
///   inicial: cantidad ya marcada, si se sabe.
Future<void> abrirGuardarSobras(
  BuildContext context,
  Receta receta, {
  CantidadResto? inicial,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: PreguntaSobras(receta: receta, calibrar: false, inicial: inicial),
    ),
  ),
);

/// Tarjeta única una hora después de cocinar: «¿Qué tal la X?» y, si se
/// cocinó de más, «¿Sobró?» con lo previsto ya marcado. Sin respuesta en
/// 24 horas desaparece y no deja dato.
class TarjetaQueTal extends ConsumerWidget {
  /// Crea la tarjeta.
  const TarjetaQueTal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final q = ref.watch(queTalVisibleProvider);
    if (q == null) return const SizedBox.shrink();
    final receta = ref.watch(recetaProvider(q.recetaId)).value;
    if (receta == null) return const SizedBox.shrink();
    final control = ref.read(queTalProvider.notifier);
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              textos.queTalTitulo(receta.titulo),
              style: tema.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(textos.queTalCuerpo, style: tema.textTheme.bodySmall),
            if (q.previstas > 0) ...[
              const SizedBox(height: 8),
              Text(
                textos.puedeQueQueden(q.previstas, receta.titulo),
                style: tema.textTheme.bodyMedium,
              ),
              Wrap(
                alignment: WrapAlignment.end,
                children: [
                  TextButton(
                    onPressed: () async {
                      final mensajero = ScaffoldMessenger.of(context);
                      await control.sinPrevision(receta.id);
                      agradecer(mensajero, textos.sobrasAnotadas);
                    },
                    child: Text(textos.noSobro),
                  ),
                  TextButton(
                    onPressed: () => abrirGuardarSobras(
                      context,
                      receta,
                      inicial: cantidadPrevista(q.previstas),
                    ),
                    child: Text(textos.siSobro),
                  ),
                ],
              ),
              const Divider(),
            ],
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  onPressed: () => control.olvidar(receta.id),
                  child: Text(textos.ahoraNo),
                ),
                if (q.previstas == 0)
                  TextButton(
                    onPressed: () => abrirGuardarSobras(context, receta),
                    child: Text(textos.guardeSobras),
                  ),
                FilledButton.tonal(
                  onPressed: () async {
                    final mensajero = ScaffoldMessenger.of(context);
                    // Tocar fuera no cierra ni manda nada: se acepta con
                    // su botón o se cancela, sin resultados a medias.
                    final aceptado = await showModalBottomSheet<bool>(
                      context: context,
                      isScrollControlled: true,
                      isDismissible: false,
                      enableDrag: false,
                      builder: (context) => SafeArea(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: OpinionesComensales(
                            receta: receta,
                            titulo: textos.queOsHaParecido,
                            alAceptar: () => Navigator.pop(context, true),
                            alCancelar: () => Navigator.pop(context, false),
                          ),
                        ),
                      ),
                    );
                    if (aceptado != true) return;
                    await control.olvidar(receta.id);
                    agradecer(mensajero, textos.graciasOpinion);
                  },
                  child: Text(textos.opinar),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Campana de avisos de Hoy, con marca si hay restos pasados de plazo.
class CampanaAvisos extends ConsumerWidget {
  /// Crea la campana.
  const CampanaAvisos({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final vencidos = ref.watch(restosVencidosProvider).value?.length ?? 0;
    return IconButton(
      tooltip: textos.avisos,
      onPressed: () => context.push('/avisos'),
      icon: Badge(
        isLabelVisible: vencidos > 0,
        label: Text('$vencidos'),
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}

/// Avisos: restos pasados de plazo, dados por tirados, congelador y el
/// resumen del mes.
class AvisosPantalla extends ConsumerWidget {
  /// Crea la pantalla.
  const AvisosPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final hoy = Dia.de(ref.watch(relojProvider).ahora());
    final restos = ref.watch(restosProvider).value ?? const <Resto>[];
    final recetas = {
      for (final r in ref.watch(recetasProvider).value ?? const <Receta>[])
        r.id: r,
    };
    final vencidos = [
      for (final r in restos)
        if (r.vencidoEn(hoy)) r,
    ];
    final supuestos = [
      for (final r in restos)
        if (r.estado == EstadoResto.tiradoSinConfirmar &&
            hoy.diasDesde(r.cerradoEl ?? hoy) <= 7)
          r,
    ];
    final congelados = [
      for (final r in restosParaProponer(restos, hoy))
        if (r.lugar == LugarResto.congelador) r,
    ];
    final enNevera = [
      for (final r in restosParaProponer(restos, hoy))
        if (r.lugar == LugarResto.nevera) r,
    ];
    String titulo(Resto r) => recetas[r.recetaId]?.titulo ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(textos.avisos)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          // El «¿qué tal?» también vive aquí, no solo en la
          // notificación ni en Hoy: gustos y restos se pueden
          // contestar cuando se quiera dentro de su plazo.
          const AvisoAlimentarModelo(),
          const TarjetaQueTal(),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => abrirAnotarRestos(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Anotar lo que ha sobrado'),
            ),
          ),
          const ResumenMesTarjeta(),
          if (vencidos.isEmpty &&
              supuestos.isEmpty &&
              enNevera.isEmpty &&
              congelados.isEmpty &&
              ref.watch(queTalVisibleProvider) == null)
            Padding(
              padding: const EdgeInsets.only(top: 32),
              child: Text(textos.sinAvisos, textAlign: TextAlign.center),
            ),
          if (vencidos.isNotEmpty) TituloBloque(textos.restosPasados),
          for (final r in vencidos)
            _FilaCierre(
              titulo: titulo(r),
              detalle: textos.plazoAcabo(fechaCorta(r.caducaEl)),
              acciones: [
                (textos.nosLasComimos, EstadoResto.comido),
                (textos.lasTiramos, EstadoResto.tirado),
              ],
              resto: r,
            ),
          if (supuestos.isNotEmpty) TituloBloque(textos.dadosPorTirados),
          for (final r in supuestos)
            _FilaCierre(
              titulo: titulo(r),
              detalle: textos.dadoPorTiradoAyuda,
              acciones: [(textos.nosLasComimos, EstadoResto.comido)],
              resto: r,
            ),
          for (final (bloque, lista) in [
            (textos.nevera, enNevera),
            (textos.congelador, congelados),
          ])
            if (lista.isNotEmpty) ...[
              TituloBloque(bloque),
              for (final r in lista)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(titulo(r)),
                  subtitle: Text(
                    '${textoRaciones(textos, r.raciones)} · '
                    '${textoPlazo(textos, hoy, r.caducaEl)}',
                  ),
                  onTap: () => context.push('/receta/${r.recetaId}'),
                ),
            ],
        ],
      ),
    );
  }
}

class _FilaCierre extends ConsumerWidget {
  const _FilaCierre({
    required this.titulo,
    required this.detalle,
    required this.acciones,
    required this.resto,
  });

  final String titulo;
  final String detalle;
  final List<(String, EstadoResto)> acciones;
  final Resto resto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(titulo, style: tema.textTheme.titleMedium),
          Text(detalle, style: tema.textTheme.bodySmall),
          Wrap(
            alignment: WrapAlignment.end,
            children: [
              for (final (texto, estado) in acciones)
                TextButton(
                  onPressed: () async {
                    final textos = Textos.of(context);
                    final mensajero = ScaffoldMessenger.of(context);
                    await cerrarResto(ref, resto, estado);
                    agradecer(
                      mensajero,
                      estado == EstadoResto.comido
                          ? textos.anotadoComido
                          : textos.anotadoTirado,
                    );
                  },
                  child: Text(texto),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Qué dice un resto a cada comensal con alergias: no es para él (y qué
/// lleva), es apto, o los alérgenos están sin revisar. Se muestra a toda
/// la familia, no solo a quienes comen hoy: un resto se come otro día.
class AlergiasDelResto extends StatelessWidget {
  /// Crea el aviso.
  ///
  /// Args:
  ///   receta: receta del resto, cuyos alérgenos hereda.
  ///   alergicos: comensales con alguna alergia.
  const AlergiasDelResto({
    super.key,
    required this.receta,
    required this.alergicos,
  });

  /// Receta del resto.
  final Receta receta;

  /// Comensales con alergias.
  final List<Comensal> alergicos;

  @override
  Widget build(BuildContext context) {
    if (alergicos.isEmpty) return const SizedBox.shrink();
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final colores = Paleta.de(context);
    // (icono, color del icono, color del texto, texto)
    final lineas = <(IconData, Color, Color?, String)>[];
    if (!receta.alergenosRevisados) {
      lineas.add((
        Icons.warning_amber_rounded,
        colores.aviso,
        null,
        textos.alergenosSinRevisarResto(
          unirLista([for (final c in alergicos) c.nombre], textos.y),
        ),
      ));
    }
    for (final c in alergicos) {
      final lleva = c.alergenos.intersection(receta.alergenos);
      if (lleva.isNotEmpty) {
        lineas.add((
          Icons.block,
          tema.colorScheme.error,
          tema.colorScheme.error,
          textos.noEsParaLleva(c.nombre, listaAlergenos(textos, lleva)),
        ));
      } else if (receta.alergenosRevisados) {
        lineas.add((
          Icons.check_circle_outline,
          colores.positivo,
          colores.positivo,
          textos.aptoPara(c.nombre, listaAlergenos(textos, c.alergenos)),
        ));
      }
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (icono, color, colorTexto, texto) in lineas)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icono, size: 18, color: color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      texto,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: colorTexto,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Aviso con triángulo amarillo para alimentos sensibles (pescado, marisco
/// y huevo): se pueden guardar, pero se recomienda no hacerlo.
class AvisoSensible extends StatelessWidget {
  /// Crea el aviso.
  ///
  /// Args:
  ///   texto: mensaje que se muestra.
  const AvisoSensible({super.key, required this.texto});

  /// Mensaje que se muestra.
  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final ambar = Paleta.de(context).aviso;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ambar.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ambar.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.warning_amber_rounded, color: ambar),
            const SizedBox(width: 10),
            Expanded(child: Text(texto, style: tema.textTheme.bodyMedium)),
          ],
        ),
      ),
    );
  }
}
