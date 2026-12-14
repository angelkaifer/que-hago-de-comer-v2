import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../ajustes/perfil.dart';
import '../cocina/apuntar.dart';
import '../cocina/formato.dart';
import '../cocina/pantalla_encendida.dart';
import '../cocina/para_quien.dart';
import '../cocina/quien_come.dart';
import '../comun/cargando.dart';
import '../comun/reloj.dart';
import '../comun/textos_dominio.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../despensa/compras.dart';
import '../hoy/apunte.dart';
import '../hoy/dietas_guardadas.dart';
import '../hoy/eleccion.dart';
import '../hoy/peticion.dart';
import '../l10n/app_localizations.dart';
import '../recetas/fotos.dart';
import '../recetas/nivel.dart';
import '../recetas/paso_guiado_vista.dart';
import '../restos/restos.dart';
import '../tema/paleta.dart';
import 'modo_cocina_pantalla.dart';

/// Ficha de una receta: lo esencial, quién come, ingredientes y pasos.
///
/// Desde aquí se empieza el modo cocina y se apunta la comida de hoy; si se
/// llega desde «Hacemos esta», el apunte se puede deshacer.
class RecetaPantalla extends ConsumerStatefulWidget {
  /// Crea la ficha.
  ///
  /// Args:
  ///   id: receta a mostrar.
  ///   apunte: comida recién apuntada, o null si solo se consulta.
  const RecetaPantalla({required this.id, this.apunte, super.key});

  /// Receta.
  final int id;

  /// Apunte que se puede deshacer.
  final Apunte? apunte;

  @override
  ConsumerState<RecetaPantalla> createState() => _RecetaPantallaEstado();
}

class _RecetaPantallaEstado extends ConsumerState<RecetaPantalla> {
  late Apunte? _apunte = widget.apunte;
  int? _raciones;
  bool _verPasos = false;
  NivelCocina? _nivel;
  final Set<int> _tachados = {};
  final _paraQuien = GlobalKey();
  bool _faltaQuien = false;

  @override
  void initState() {
    super.initState();
    unawaited(PantallaEncendida.pedir());
  }

  @override
  void dispose() {
    unawaited(PantallaEncendida.soltar());
    super.dispose();
  }

  void _avisar(String texto) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto)));

  Future<void> _deshacer() async {
    final a = _apunte!;
    await ref.read(deshacerComidaProvider).call(a.dia, a.momento, a.previa);
    ref.invalidate(historialProvider);
    if (!mounted) return;
    if (widget.apunte != null) {
      context.pop();
    } else {
      setState(() => _apunte = null);
    }
  }

  /// Ingredientes que la despensa no tiene registrados; vacío si la
  /// despensa no se usa (es opcional: nunca se hace sentir incompleto).
  Set<int> _faltan(Receta receta) {
    final estado = ref.watch(despensaProvider).value;
    if (estado == null || estado.vacia) return const {};
    return estado.probable.faltan(receta).toSet();
  }

  /// Comprueba que hay alguien en «¿Para quién?»; si no, lo señala.
  Future<bool> _hayQuien() async {
    if (await asegurarQuienCome(context, ref)) return true;
    if (!mounted) return false;
    final familia = ref.read(comensalesTodosProvider).value ?? const [];
    if (familia.isEmpty) return false;
    setState(() {
      _faltaQuien = true;
      _verPasos = false;
    });
    _avisar(Textos.of(context).paraQuienError);
    final grupo = _paraQuien.currentContext;
    if (grupo != null && grupo.mounted) {
      await Scrollable.ensureVisible(
        grupo,
        duration: const Duration(milliseconds: 300),
      );
    }
    return false;
  }

  /// Deja este plato en la elección de hoy («A cocinar hoy» en
  /// «Ideas de hoy»), venga del Recetario, de las tres ideas o del
  /// menú programado.
  Future<void> _aEleccion() async {
    final receta = await ref.read(recetaProvider(widget.id).future);
    if (receta == null) return;
    final ahora = ref.read(relojProvider).ahora();
    final dia = Dia.delMomento(ahora);
    final momento = ref.read(peticionProvider).momentoEn(ahora);
    final todos = ref.read(comensalesTodosProvider).value ?? const [];
    final presentesIds = ref.read(presentesProvider);
    final presentes = [
      for (final c in todos)
        if (presentesIds.contains(c.id)) c,
    ];
    if (presentes.isEmpty) return;
    await ref
        .read(eleccionProvider.notifier)
        .anadir(
          dia: dia,
          momento: momento,
          limite: limitePlatos(todos.where((c) => c.activo).toList(), dia),
          plato: PlatoElegido(
            recetaId: receta.id,
            titulo: receta.titulo,
            paraIds: [for (final c in presentes) c.id],
            paraNombres: [for (final c in presentes) c.nombre],
          ),
        );
  }

  Future<void> _apuntar(Receta receta, int raciones) async {
    if (!await _hayQuien() || !mounted) return;
    // Si deja a alguien fuera sin plato aparte, se avisa antes de
    // apuntar y se apunta solo para quienes pueden comerlo.
    final todos0 = ref.read(comensalesTodosProvider).value ?? const [];
    final presentes0 = [
      for (final c in todos0)
        if (ref.read(presentesProvider).contains(c.id)) c,
    ];
    final confirmacion = await confirmarApunte(
      context,
      receta: receta,
      presentes: presentes0,
      dia: Dia.delMomento(ref.read(relojProvider).ahora()),
      dietasPropias: ref.read(dietasPropiasProvider).value ?? const [],
      patronesPorComensal: ref.read(dietaPorComensalProvider).value ?? const {},
      yaConPlato: {
        for (final plato
            in ref.read(eleccionProvider).value?.especiales ??
                const <PlatoElegido>[])
          ...plato.paraIds,
      },
    );
    if (confirmacion == null || !mounted) return;
    try {
      final apunte = await apuntarHoy(
        ref,
        widget.id,
        presentes: confirmacion.pueden,
      );
      await _aEleccion();
      final presentesIds = ref.read(presentesProvider);
      final todos = ref.read(comensalesTodosProvider).value ?? const [];
      final comen = comensalesDelPlato(
        receta,
        presentes: [
          for (final c in todos)
            if (presentesIds.contains(c.id)) c,
        ],
        eleccion: ref.read(eleccionProvider).value,
        dia: Dia.de(ref.read(relojProvider).ahora()),
        dietasPropias: ref.read(dietasPropiasProvider).value ?? const [],
        patronesPorComensal:
            ref.read(dietaPorComensalProvider).value ?? const {},
      );
      await ref
          .read(queTalProvider.notifier)
          .programar(receta, previstas: racionesDeMas(raciones, comen));
      if (mounted) setState(() => _apunte = apunte);
    } on ErrorDominio catch (e) {
      if (mounted) _avisar(e.mensaje);
    }
  }

  Future<void> _empezar(int raciones, NivelCocina nivel) async {
    if (!await _hayQuien() || !mounted) return;
    await _aEleccion();
    if (!mounted) return;
    final apunte = await context.push<Apunte>(
      '/receta/${widget.id}/cocinar',
      extra: DatosCocina(
        raciones: raciones,
        yaApuntada: _apunte != null,
        nivel: nivel,
      ),
    );
    if (apunte != null && mounted) setState(() => _apunte = apunte);
  }

  /// Elige un segundo plato y cocina los dos a la vez.
  Future<void> _conOtro(int raciones, NivelCocina nivel) async {
    if (!await _hayQuien() || !mounted) return;
    final recetas = await ref.read(recetasProvider.future);
    if (!mounted) return;
    final otro = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ElegirOtroPlato(
        recetas: [
          for (final r in recetas)
            if (r.id != widget.id && r.guion != null && !r.archivada) r,
        ],
      ),
    );
    if (otro == null || !mounted) return;
    final recetaOtro = recetas.firstWhere((r) => r.id == otro);
    final presentesIds = ref.read(presentesProvider);
    final todos = ref.read(comensalesTodosProvider).value ?? const [];
    final racionesOtro = comensalesDelPlato(
      recetaOtro,
      presentes: [
        for (final c in todos)
          if (presentesIds.contains(c.id)) c,
      ],
      eleccion: ref.read(eleccionProvider).value,
      dia: Dia.de(ref.read(relojProvider).ahora()),
      dietasPropias: await ref.read(dietasPropiasProvider.future),
      patronesPorComensal: await ref.read(dietaPorComensalProvider.future),
    );
    if (!mounted) return;
    final apunte = await context.push<Apunte>(
      '/receta/${widget.id}/cocinar',
      extra: DatosCocina(
        raciones: raciones,
        yaApuntada: _apunte != null,
        nivel: nivel,
        otro: otro,
        racionesOtro: racionesOtro,
      ),
    );
    if (apunte != null && mounted) setState(() => _apunte = apunte);
  }

  Future<void> _archivar() async {
    final receta = await ref.read(recetaProvider(widget.id).future);
    if (receta == null) return;
    await ref
        .read(repositorioRecetasProvider)
        .guardar(receta.copiar(archivada: true));
    ref
      ..invalidate(recetasProvider)
      ..invalidate(recetaProvider(widget.id));
    if (!mounted) return;
    _avisar(Textos.of(context).recetaArchivada);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final colores = Paleta.de(context);
    final receta = ref.watch(recetaProvider(widget.id)).value;
    // Ingredientes por comensales del plato: el común para quienes lo
    // comen y el aparte solo para quien lo tiene, no por toda la casa.
    final presentesIds = ref.watch(presentesProvider);
    final todos = ref.watch(comensalesTodosProvider).value ?? const [];
    final comen = receta == null
        ? presentesIds.length
        : comensalesDelPlato(
            receta,
            presentes: [
              for (final c in todos)
                if (presentesIds.contains(c.id)) c,
            ],
            eleccion: ref.watch(eleccionProvider).value,
            dia: Dia.de(ref.watch(relojProvider).ahora()),
            dietasPropias: ref.watch(dietasPropiasProvider).value ?? const [],
            patronesPorComensal:
                ref.watch(dietaPorComensalProvider).value ?? const {},
          );
    if (_faltaQuien && comen > 0) _faltaQuien = false;
    final raciones =
        _raciones ??
        (receta == null ? 1 : (comen == 0 ? receta.raciones : comen));
    final momento = ref
        .watch(peticionProvider)
        .momentoEn(ref.watch(relojProvider).ahora());
    final NivelCocina nivel = _nivel ?? ref.watch(nivelCocinaProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colores.superficie,
        actions: [
          IconButton(
            tooltip: textos.editarReceta,
            onPressed: () => context.push('/receta/${widget.id}/editar'),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: textos.archivar,
            onPressed: _archivar,
            icon: const Icon(Icons.archive_outlined),
          ),
          if (receta != null)
            IconButton(
              tooltip: textos.hacerVersion,
              onPressed: () => context.push(
                '/receta/${widget.id}/version',
                extra: receta.version(textos.versionTitulo(receta.titulo)),
              ),
              icon: const Icon(Icons.call_split_rounded),
            ),
        ],
      ),
      body: Cargando(
        valor: ref.watch(recetaProvider(widget.id)),
        datos: (receta) => receta == null
            ? Center(child: Text(textos.recetaNoExiste))
            : ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  _Cabecera(receta: receta),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ParaQuienAhora(
                          key: _paraQuien,
                          receta: receta,
                          error: _faltaQuien,
                        ),
                        const SizedBox(height: 16),
                        SegmentedButton<bool>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: false,
                              label: Text(textos.ingredientes),
                            ),
                            ButtonSegment(
                              value: true,
                              label: Text(textos.pasos),
                            ),
                          ],
                          selected: {_verPasos},
                          onSelectionChanged: (s) =>
                              setState(() => _verPasos = s.single),
                        ),
                        const SizedBox(height: 8),
                        if (_verPasos)
                          _Pasos(
                            receta: receta,
                            factor: raciones / receta.raciones,
                            nivel: nivel,
                            cambiarNivel: (n) => setState(() => _nivel = n),
                          )
                        else ...[
                          _Raciones(
                            raciones: raciones,
                            cambiar: (n) => setState(() => _raciones = n),
                          ),
                          if (racionesDeMas(raciones, comen) case final n
                              when n > 0)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.kitchen_outlined,
                                    size: 18,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      textos.harasDeMas(n),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (_raciones == null)
                            _SueleSobrar(
                              recetaId: receta.id,
                              raciones: raciones,
                              cambiar: (n) => setState(() => _raciones = n),
                            ),
                          _Ingredientes(
                            receta: receta,
                            factor: raciones / receta.raciones,
                            faltan: _faltan(receta),
                            anadirFalta: Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                onPressed: () async {
                                  final textos = Textos.of(context);
                                  final mensajero = ScaffoldMessenger.of(
                                    context,
                                  );
                                  final n = await anadirFaltaReceta(
                                    ref,
                                    receta,
                                  );
                                  mensajero
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(textos.anadidosALista(n)),
                                      ),
                                    );
                                },
                                icon: const Icon(Icons.add_shopping_cart),
                                label: Text(textos.anadirFaltaALista),
                              ),
                            ),
                            tachados: _tachados,
                            alternar: (i) => setState(
                              () => _tachados.contains(i)
                                  ? _tachados.remove(i)
                                  : _tachados.add(i),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
      ),
      bottomNavigationBar: receta == null
          ? null
          : SafeArea(
              child: Container(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: colores.borde)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      onPressed: receta.pasos.isEmpty
                          ? null
                          : () => _empezar(raciones, nivel),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(textos.empezarCocinar),
                    ),
                    if (receta.guion != null) ...[
                      const SizedBox(height: 8),
                      // Dos platos a la vez, con su nombre entero: antes
                      // era un «Otro plato» pequeño que no se encontraba.
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: () => _conOtro(raciones, nivel),
                        icon: const Icon(Icons.restaurant_menu_outlined),
                        label: Text(textos.cocinarDosPlatos),
                      ),
                    ],
                    const SizedBox(height: 4),
                    if (_apunte case final a?)
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              a.momento == Momento.comida
                                  ? textos.apuntadaComida
                                  : textos.apuntadaCena,
                            ),
                          ),
                          TextButton(
                            onPressed: _deshacer,
                            child: Text(textos.deshacer),
                          ),
                        ],
                      )
                    else
                      TextButton(
                        onPressed: () => _apuntar(receta, raciones),
                        child: Text(
                          momento == Momento.comida
                              ? '${textos.apuntarComidaHoy} '
                                    '(${textoHora(ref.watch(perfilProvider).value?.horaComida ?? (14, 0))})'
                              : '${textos.apuntarCenaHoy} '
                                    '(${textoHora(ref.watch(perfilProvider).value?.horaCena ?? (21, 0))})',
                        ),
                      ),
                    TextButton.icon(
                      onPressed: () async {
                        // Volver a inicio sin perder la idea: queda en
                        // «A cocinar hoy», sin apuntarla como comida
                        // hasta que se marque o se empiece a cocinar.
                        await _aEleccion();
                        if (context.mounted) context.go('/hoy');
                      },
                      icon: const Icon(Icons.home_outlined),
                      label: const Text('Volver a inicio sin perder la idea'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Cabecera con título, cifras clave, alérgenos y dietas.
class _Cabecera extends StatelessWidget {
  const _Cabecera({required this.receta});

  final Receta receta;

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final colores = Paleta.de(context);
    final cuando = receta.aptaComida && receta.aptaCena
        ? textos.comidaOCena
        : receta.aptaComida
        ? textos.soloComida
        : textos.soloCena;
    Widget dato(String valor, String etiqueta) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: colores.fondo,
          borderRadius: BorderRadius.circular(12),
        ),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // «200 min» no cabe en un móvil estrecho: se encoge, no se parte.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  valor,
                  maxLines: 1,
                  style: tema.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                etiqueta,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: colores.textoSecundario,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    // La etiqueta nunca se sale por el borde: como mucho ocupa el ancho
    // disponible (pantalla menos márgenes) y el texto envuelve a dos
    // líneas si hace falta, sin recortar ni perder letras. La frase de
    // «Sin alérgenos apuntados…» es larga y en un móvil estrecho no
    // cabe en una línea.
    Widget etiqueta(String texto, {required bool aviso}) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width - 40,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: aviso
              ? colores.aviso.withValues(alpha: 0.18)
              : colores.fondoPositivo,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (aviso) ...[
              Icon(Icons.warning_amber_rounded, size: 16, color: colores.texto),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                texto,
                softWrap: true,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: aviso ? colores.texto : colores.positivo,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final alergenos = receta.alergenos.length;
    return Container(
      color: colores.superficie,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (receta.foto != null) ...[
            FotoReceta(receta.foto, alto: 210, credito: true),
            const SizedBox(height: 14),
          ],
          Text(
            '${receta.grupo.etiqueta} · $cuando'.toUpperCase(),
            style: tema.textTheme.labelMedium?.copyWith(
              color: colores.texto,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 6),
          Semantics(
            header: true,
            child: Text(receta.titulo, style: tema.textTheme.headlineSmall),
          ),
          if (receta.alias.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              textos.aliasTambien(receta.alias.join(' · ')),
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              dato(textos.minutos(receta.minutos), textos.tiempo),
              const SizedBox(width: 8),
              dato(
                '${receta.pasos.length}',
                textos.pasosCuenta(receta.pasos.length),
              ),
              const SizedBox(width: 8),
              dato(
                receta.alergenosRevisados ? '$alergenos' : '?',
                textos.alergenosCuenta(alergenos),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (!receta.alergenosRevisados)
                etiqueta(textos.alergenosSinRevisar, aviso: true)
              else if (alergenos > 0)
                etiqueta(
                  textos.contiene(listaAlergenos(textos, receta.alergenos)),
                  aviso: true,
                )
              else
                etiqueta(textos.sinAlergenos, aviso: false),
              if (receta.estilo case final e?)
                etiqueta(e.etiqueta, aviso: false),
              if (receta.cultura case final c?)
                etiqueta(c.etiqueta, aviso: false),
              if (receta.coste case final c?)
                etiqueta(c.etiqueta, aviso: false),
              if (receta.aptaDesayuno)
                etiqueta(textos.momentoDesayuno, aviso: false),
              for (final d in TipoDieta.values)
                if (receta.dietasQueCumple.contains(d))
                  etiqueta(d.etiqueta, aviso: false),
              if (receta.temporada != Temporada.todoElAno)
                etiqueta(receta.temporada.etiqueta, aviso: false),
              for (final e in receta.etiquetas) etiqueta('#$e', aviso: false),
            ],
          ),
          if (receta.versionDe case final origen?) ...[
            const SizedBox(height: 10),
            _EnlaceOriginal(id: origen),
          ],
          if (receta.nota case final nota?) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colores.fondo,
                borderRadius: BorderRadius.circular(12),
                border: Border(
                  left: BorderSide(color: tema.colorScheme.primary, width: 3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    textos.notaCasa,
                    style: tema.textTheme.labelMedium?.copyWith(
                      color: colores.textoSecundario,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(nota, style: tema.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Enlace a la receta de la que esta es una versión.
class _EnlaceOriginal extends ConsumerWidget {
  const _EnlaceOriginal({required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final original = ref.watch(recetaProvider(id)).value;
    if (original == null) return const SizedBox.shrink();
    return InkWell(
      onTap: () => context.push('/receta/$id'),
      child: Row(
        children: [
          const Icon(Icons.call_split_rounded, size: 16),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              Textos.of(context).versionDe(original.titulo),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(decoration: TextDecoration.underline),
            ),
          ),
        ],
      ),
    );
  }
}

/// Selector de raciones.
class _Raciones extends StatelessWidget {
  const _Raciones({required this.raciones, required this.cambiar});

  final int raciones;
  final ValueChanged<int> cambiar;

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            textos.racionesPara,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        IconButton(
          tooltip: textos.menosRaciones,
          onPressed: raciones > 1 ? () => cambiar(raciones - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text(textos.raciones(raciones)),
        IconButton(
          tooltip: textos.masRaciones,
          onPressed: raciones < 99 ? () => cambiar(raciones + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}

/// Propone cocinar una ración menos si en las últimas veces ha sobrado
/// sin buscarlo.
class _SueleSobrar extends ConsumerWidget {
  const _SueleSobrar({
    required this.recetaId,
    required this.raciones,
    required this.cambiar,
  });

  final int recetaId;
  final int raciones;
  final ValueChanged<int> cambiar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(racionesSugeridasProvider((recetaId, raciones))).value;
    if (n == null) return const SizedBox.shrink();
    final textos = Textos.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            textos.suelesSobrar(n),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        TextButton(
          onPressed: () => cambiar(n),
          child: Text(textos.cocinarPara(n)),
        ),
      ],
    );
  }
}

/// Ingredientes escalados, con la cantidad destacada y tachables.
class _Ingredientes extends StatelessWidget {
  const _Ingredientes({
    required this.receta,
    required this.factor,
    required this.faltan,
    required this.anadirFalta,
    required this.tachados,
    required this.alternar,
  });

  final Receta receta;
  final double factor;

  /// Ingredientes del catálogo que la despensa no tiene registrados.
  final Set<int> faltan;

  /// Botón para añadir lo que falta a la lista de la compra.
  final Widget anadirFalta;
  final Set<int> tachados;
  final ValueChanged<int> alternar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = Paleta.de(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, l) in receta.ingredientes.indexed)
          if (separarCantidad(escalarIngrediente(l.texto, factor)) case (
            :final cantidad,
            :final nombre,
          ))
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colores.borde)),
              ),
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: tachados.contains(i),
                onChanged: (_) => alternar(i),
                title: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 84,
                      child: Text(
                        cantidad,
                        style: tema.textTheme.titleSmall?.copyWith(
                          color: tachados.contains(i)
                              ? colores.textoSecundario
                              : colores.acento,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nombre,
                            style: TextStyle(
                              color: tachados.contains(i)
                                  ? colores.textoSecundario
                                  : null,
                              decoration: tachados.contains(i)
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          if (faltan.contains(l.baseId) &&
                              !tachados.contains(i))
                            Row(
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  size: 14,
                                  color: colores.aviso,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  Textos.of(context).noRegistradoDespensa,
                                  style: tema.textTheme.bodySmall?.copyWith(
                                    color: colores.textoSecundario,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        const SizedBox(height: 8),
        Text(
          Textos.of(context).tacharAyuda,
          style: tema.textTheme.bodySmall?.copyWith(
            color: colores.textoSecundario,
          ),
        ),
        const SizedBox(height: 4),
        Align(alignment: Alignment.centerLeft, child: anadirFalta),
        const SizedBox(height: 12),
        // Descargo de responsabilidad sobre alérgenos: los ingredientes
        // concretos de cada casa (caldo, embutido, salsas) pueden llevar
        // alérgenos que la receta no declara.
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, size: 18, color: colores.textoSecundario),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (receta.cultura == Cultura.marroqui) ...[
                    Text(
                      Textos.of(context).notaHalal,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: colores.textoSecundario,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  if (receta.dietasQueCumple.contains(TipoDieta.sinGluten)) ...[
                    Text(
                      Textos.of(context).notaSinGlutenCruzada,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: colores.textoSecundario,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    Textos.of(context).avisoAlergenos,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: colores.textoSecundario,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    '${Textos.of(context).fuenteOficialAlergenos} '
                    'https://www.aesan.gob.es',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: colores.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Pasos por nivel, con temporizador, cantidades y detalles.
///
/// Quien repite plato puede ver el resumen plegable: una línea por
/// paso que se despliega al tocarla. La ayuda completa no castiga
/// a quien ya sabe hacerlo.
class _Pasos extends ConsumerStatefulWidget {
  const _Pasos({
    required this.receta,
    required this.factor,
    required this.nivel,
    required this.cambiarNivel,
  });

  final Receta receta;
  final double factor;
  final NivelCocina nivel;
  final ValueChanged<NivelCocina> cambiarNivel;

  @override
  ConsumerState<_Pasos> createState() => _PasosEstado();
}

class _PasosEstado extends ConsumerState<_Pasos> {
  bool _resumen = false;

  @override
  Widget build(BuildContext context) {
    final receta = widget.receta;
    final factor = widget.factor;
    final nivel = widget.nivel;
    final cambiarNivel = widget.cambiarNivel;
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final colores = Paleta.de(context);
    final pasos = pasosAMostrar(receta, nivel, ref.watch(alergiasMesaProvider));
    if (pasos.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(textos.sinPasos),
      );
    }
    final lineas = [for (final l in receta.ingredientes) l.texto];
    final guion = receta.guion;
    Widget chip(String texto, {IconData? icono, bool oscuro = false}) =>
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: oscuro ? colores.texto : null,
            border: oscuro ? null : Border.all(color: colores.borde),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icono != null) ...[
                Icon(icono, size: 14, color: colores.fondo),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  texto,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: oscuro ? colores.fondo : colores.textoSecundario,
                  ),
                ),
              ),
            ],
          ),
        );
    var numero = 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (guion != null) ...[
          _QuienCocina(nivel: nivel),
          const SizedBox(height: 8),
          SegmentedButton<NivelCocina>(
            showSelectedIcon: false,
            segments: [
              for (final n in NivelCocina.values)
                ButtonSegment(value: n, label: Text(n.etiqueta)),
            ],
            selected: {nivel},
            onSelectionChanged: (s) => cambiarNivel(s.single),
          ),
          const SizedBox(height: 4),
          Text(
            nivel.descripcion,
            style: tema.textTheme.bodySmall?.copyWith(
              color: colores.textoSecundario,
            ),
          ),
          if (guion.clave case final o?) ...[
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${textos.claveDelPlato} ',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colores.acento,
                    ),
                  ),
                  TextSpan(text: o),
                ],
              ),
            ),
          ],
          if (guion.utensilios case final u?
              when nivel != NivelCocina.recordatorio) ...[
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${textos.utensilios} ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: u),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
        ],
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('Todos los pasos')),
            ButtonSegment(value: true, label: Text('Resumen')),
          ],
          selected: {_resumen},
          onSelectionChanged: (s) => setState(() => _resumen = s.single),
        ),
        const SizedBox(height: 8),
        if (_resumen)
          for (final paso in pasos)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              leading: CircleAvatar(
                radius: 16,
                backgroundColor: colores.superficie,
                child: Text(
                  '${++numero}',
                  style: tema.textTheme.titleSmall?.copyWith(
                    color: colores.acento,
                  ),
                ),
              ),
              title: Text(
                paso.texto.split('. ').first,
                style: tema.textTheme.bodyLarge,
              ),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(44, 0, 0, 12),
                    child: Text(paso.texto),
                  ),
                ),
              ],
            )
        else
          for (final paso in pasos) ...[
            if (paso.fase case final f?)
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 2),
                child: Text(
                  f.toUpperCase(),
                  style: tema.textTheme.labelLarge?.copyWith(
                    color: colores.acento,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: colores.superficie,
                    child: Text(
                      '${++numero}',
                      style: tema.textTheme.titleSmall?.copyWith(
                        color: colores.acento,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(paso.texto, style: tema.textTheme.bodyLarge),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (duracionDe(paso) case final d?)
                              chip(
                                duracionCorta(d),
                                icono: Icons.timer_outlined,
                                oscuro: true,
                              ),
                            for (final c in cantidadesDe(paso, lineas, factor))
                              chip(c),
                          ],
                        ),
                        DetallesPaso(paso),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        const SizedBox(height: 8),
        Text(
          textos.temporizadorAyuda,
          style: tema.textTheme.bodySmall?.copyWith(
            color: colores.textoSecundario,
          ),
        ),
        if (guion != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => context.push('/glosario'),
              icon: const Icon(Icons.menu_book_outlined),
              label: Text(textos.glosario),
            ),
          ),
      ],
    );
  }
}

/// Quién cocina hoy; al cambiarlo, cambia el nivel por defecto.
class _QuienCocina extends ConsumerWidget {
  const _QuienCocina({required this.nivel});

  final NivelCocina nivel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final comensales = ref.watch(comensalesProvider).value ?? const [];
    final quien = ref.watch(quienCocinaProvider);
    if (comensales.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        const Icon(Icons.soup_kitchen_outlined, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            quien == null ? textos.quienCocina : textos.cocina(quien.nombre),
          ),
        ),
        PopupMenuButton<int>(
          tooltip: textos.quienCocina,
          onSelected: (id) => ref.read(cocineroProvider.notifier).elegir(id),
          itemBuilder: (context) => [
            for (final c in comensales)
              PopupMenuItem(
                value: c.id,
                child: Text(
                  c.nivelCocina == null
                      ? c.nombre
                      : '${c.nombre} · ${c.nivelCocina!.etiqueta}',
                ),
              ),
          ],
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Text(textos.cambiar),
          ),
        ),
      ],
    );
  }
}

/// Lista con buscador para elegir el segundo plato.
class _ElegirOtroPlato extends StatefulWidget {
  const _ElegirOtroPlato({required this.recetas});

  final List<Receta> recetas;

  @override
  State<_ElegirOtroPlato> createState() => _ElegirOtroPlatoEstado();
}

class _ElegirOtroPlatoEstado extends State<_ElegirOtroPlato> {
  String _filtro = '';

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final lista = [
      for (final r in widget.recetas)
        if (r.coincideConBusqueda(_filtro)) r,
    ]..sort((a, b) => normalizar(a.titulo).compareTo(normalizar(b.titulo)));
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                textos.cocinarConOtro,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                autofocus: false,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: textos.buscarPlato,
                ),
                onChanged: (v) => setState(() => _filtro = v),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: lista.length,
                itemBuilder: (context, i) => ListTile(
                  title: Text(lista[i].titulo),
                  subtitle: Text(textos.minutos(lista[i].minutos)),
                  onTap: () => Navigator.of(context).pop(lista[i].id),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
