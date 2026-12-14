import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../ajustes/perfil.dart';
import '../ajustes/variedad.dart';
import '../comun/reloj.dart';
import '../comun/textos_dominio.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../hoy/aprender.dart';
import '../hoy/aprendizaje_unico.dart';
import '../hoy/dietas_guardadas.dart';
import '../hoy/eleccion.dart';
import '../hoy/peticion.dart';
import '../l10n/app_localizations.dart';
import '../pantallas/modo_cocina_pantalla.dart' show DatosCocina;
import '../recetas/fotos.dart';
import '../recetas/nivel.dart';
import '../tema/paleta.dart';

/// Tres propuestas explicadas para el momento elegido en Hoy.
class PropuestasPantalla extends ConsumerStatefulWidget {
  /// Crea la pantalla.
  const PropuestasPantalla({super.key});

  @override
  ConsumerState<PropuestasPantalla> createState() => _PropuestasState();
}

class _PropuestasState extends ConsumerState<PropuestasPantalla> {
  final Set<int> _mostradas = {};
  late Future<ResultadoPropuestas> _resultado;
  late Momento _momento;
  late Set<int> _presentes;
  late List<Comensal> _comensales;
  int? _minutos;
  bool _preparado = false;
  bool _sorprendeme = false;
  bool _primerasIdeas = false;
  final Set<int> _apartadas = {};
  final Set<int> _respondidas = {};
  List<DietaPropia> _dietasPropias = const [];
  Map<int, PatronAlimentario> _patrones = const {};

  @override
  void initState() {
    super.initState();
    _resultado = _pedir();
  }

  Future<ResultadoPropuestas> _pedir() async {
    if (!_preparado) {
      final peticion = ref.read(peticionProvider);
      _comensales = await ref.read(comensalesTodosProvider.future);
      await ref.read(variedadProvider.future);
      _momento = peticion.momentoEn(ref.read(relojProvider).ahora());
      _presentes = ref.read(presentesProvider);
      _minutos = peticion.minutos;
      await ref.read(cocineroProvider.future);
      final hoy = Dia.de(ref.read(relojProvider).ahora());
      final historial = await ref
          .read(repositorioComidasProvider)
          .entre(hoy.sumar(-3650), hoy);
      _primerasIdeas = historial.isEmpty;
      _preparado = true;
    }
    final perfil = await ref.read(perfilProvider.future);
    return ref
        .read(pedirPropuestasProvider)
        .call(
          presentes: _presentes,
          momento: _momento,
          minutosMaximos: _minutos,
          yaMostradas: _mostradas,
          nivelCocinero: ref.read(quienCocinaProvider)?.nivelCocina,
          sorprendeme: _sorprendeme,
          dietasPropias: _dietasPropias = await ref.read(
            dietasPropiasProvider.future,
          ),
          patronesPorComensal: _patrones = await ref.read(
            dietaPorComensalProvider.future,
          ),
          presupuesto: perfil.presupuesto.paraPropuestas,
          sinHorno: !perfil.horno,
          // Lo contado manda entero; lo deducido («creo que») suma
          // poco hasta que la familia lo aprueba en lo aprendido.
          ajustesContados: fusionarAjustes(
            calcularAjustesContados(
              await ref.read(aprenderProvider.future),
              await ref.read(recetasProvider.future),
              Dia.de(ref.read(relojProvider).ahora()),
            ),
            await ref.read(ajustesDeducidosProvider.future),
          ),
        );
  }

  void _otrasTres(List<Propuesta> actuales, {bool sorprendeme = false}) =>
      setState(() {
        _mostradas.addAll(actuales.map((p) => p.receta.id));
        _sorprendeme = sorprendeme;
        _resultado = _pedir();
      });

  /// «Hoy no»: la aparta unos días sin tocar el gusto de fondo.
  Future<void> _hoyNo(Receta receta) async {
    final dia = Dia.de(ref.read(relojProvider).ahora());
    await ref.read(anotarGestoProvider).hoyNo(receta.id, _presentes, dia);
    if (!mounted) return;
    setState(() => _apartadas.add(receta.id));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(Textos.of(context).hoyNoHecho),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () async {
              await ref.read(anotarGestoProvider).deshacerHoyNo(receta.id, dia);
              if (mounted) setState(() => _apartadas.remove(receta.id));
            },
          ),
        ),
      );
  }

  /// Responde «¿Te queda…?» y la despensa aprende.
  Future<void> _responder(int baseId, {required bool hay}) async {
    final dia = Dia.de(ref.read(relojProvider).ahora());
    await ref
        .read(gestionarDespensaProvider)
        .responder(baseId, hay: hay, hoy: dia);
    ref.invalidate(despensaProvider);
    if (mounted) setState(() => _respondidas.add(baseId));
  }

  /// Elige una idea: directo a la receta, sin suponer la elección.
  ///
  /// Deslizar o tocar una idea no la apunta como comida ni la mete
  /// en la elección: eso pasa al marcarla como comida/cena o al
  /// empezar a cocinar desde la receta. Si ya había un plato aparte
  /// elegido para quien no podía comer el común, con los dos platos
  /// se va directo al antes de empezar (punto 14).
  Future<void> _elegir(Receta receta) async {
    final eleccion = ref.read(eleccionProvider).value;
    final aparte = eleccion?.especiales.firstOrNull;
    if (aparte == null) {
      await context.push('/receta/${receta.id}');
      return;
    }
    final dia = Dia.delMomento(ref.read(relojProvider).ahora());
    final presentes = [
      for (final c in _comensales)
        if (_presentes.contains(c.id) && !aparte.paraIds.contains(c.id)) c,
    ];
    final limite = limitePlatos(
      _comensales.where((c) => c.activo).toList(),
      dia,
    );
    await ref
        .read(eleccionProvider.notifier)
        .anadir(
          dia: dia,
          momento: _momento,
          limite: limite,
          plato: PlatoElegido(
            recetaId: receta.id,
            titulo: receta.titulo,
            paraIds: [for (final c in presentes) c.id],
            paraNombres: [for (final c in presentes) c.nombre],
          ),
        );
    if (!mounted) return;
    context.pushReplacement(
      '/receta/${receta.id}/cocinar',
      extra: DatosCocina(
        raciones: presentes.isEmpty ? _presentes.length : presentes.length,
        yaApuntada: false,
        otro: aparte.recetaId,
        racionesOtro: aparte.paraIds.length,
      ),
    );
  }

  /// Añade un plato aparte a la elección como segundo o tercer plato.
  Future<void> _anadirAparte(PlatoAparte aparte, Receta receta) async {
    final dia = Dia.delMomento(ref.read(relojProvider).ahora());
    final limite = limitePlatos(
      _comensales.where((c) => c.activo).toList(),
      dia,
    );
    final posicion = await ref
        .read(eleccionProvider.notifier)
        .anadir(
          dia: dia,
          momento: _momento,
          limite: limite,
          plato: PlatoElegido(
            recetaId: receta.id,
            titulo: receta.titulo,
            paraIds: aparte.comensalesIds,
            paraNombres: aparte.nombres,
            especial: true,
          ),
        );
    if (!mounted) return;
    if (posicion != null) {
      // El segundo plato también queda en el historial, sin borrar
      // el principal del mismo hueco.
      await ref
          .read(repositorioComidasProvider)
          .anadir(
            Comida(
              dia: dia,
              momento: _momento,
              recetaId: receta.id,
              comensales: aparte.comensalesIds.toSet(),
            ),
          );
      ref.invalidate(historialProvider);
    }
    if (!mounted) return;
    final eleccion = ref.read(eleccionProvider).value;
    final comun = eleccion?.platos.where((p) => !p.especial).firstOrNull;
    if (posicion != null && comun != null) {
      // Ya están los dos platos: directo al antes de empezar.
      context.pushReplacement(
        '/receta/${comun.recetaId}/cocinar',
        extra: DatosCocina(
          raciones: comun.paraIds.length,
          yaApuntada: true,
          otro: receta.id,
          racionesOtro: aparte.comensalesIds.length,
        ),
      );
      return;
    }
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            posicion == null
                ? 'Ya hay $limite platos en la elección, el límite de '
                      'esta casa.'
                : 'Segundo plato escogido para '
                      '${aparte.nombres.join(' y ')}: ${receta.titulo}. '
                      'Elige ahora el plato principal de arriba.',
          ),
        ),
      );
  }

  /// Chips de comensal de una idea: símbolo, nombre y estado.
  ///
  /// «Le gusta» solo si el motivo lo dice; «aparte» si no puede
  /// comerla; si no, «le da igual». Familia completa de un vistazo,
  /// nunca solo color: símbolo y palabra siempre.
  List<(String, String)> _chipsDe(Propuesta p) {
    final gustan = <String>{
      for (final m in p.motivos)
        if (m is LeGusta) ...m.nombres else if (m is LeToca) m.nombre,
    };
    final fuera = {
      for (final f in quienesNoPuedenComer(
        p.receta,
        [
          for (final c in _comensales)
            if (_presentes.contains(c.id)) c,
        ],
        Dia.de(ref.read(relojProvider).ahora()),
        dietasPropias: _dietasPropias,
        patronesPorComensal: _patrones,
      ))
        f.$1.nombre,
    };
    return [
      for (final c in _comensales)
        if (_presentes.contains(c.id))
          (
            c.nombre,
            fuera.contains(c.nombre)
                ? 'aparte'
                : gustan.contains(c.nombre)
                ? 'le gusta'
                : 'le da igual',
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    // Sistema Editorial elegido por Angel: crema y azul noche.
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: FutureBuilder(
        future: _resultado,
        builder: (context, snap) {
          if (snap.hasError) {
            final error = snap.error;
            return Center(
              child: Text(error is ErrorDominio ? error.mensaje : '$error'),
            );
          }
          final resultado = snap.data;
          if (resultado == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final nombres = [
            for (final c in _comensales)
              if (_presentes.contains(c.id)) c.nombre,
          ];
          final subtitulo = [
            unirLista(nombres, textos.y),
            if (_minutos != null) textos.minutos(_minutos!),
          ].join(' · ');
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              Semantics(
                header: true,
                child: Text(
                  _momento == Momento.comida
                      ? 'Hoy en la mesa'
                      : 'Cena en la mesa',
                  style: tema.textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitulo,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
              for (final c in _comensales)
                if (_presentes.contains(c.id) && c.tieneAlergias)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          size: 18,
                          color: Paleta.de(context).aviso,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            textos.alergicoA(
                              c.nombre,
                              listaAlergenos(textos, c.alergenos),
                            ),
                            style: tema.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
              if (_primerasIdeas) ...[
                const SizedBox(height: 12),
                Text(
                  textos.primerasIdeas,
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (resultado.propuestas.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    textos.sinPropuestas,
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final (indice, p) in resultado.propuestas.indexed)
                if (!_apartadas.contains(p.receta.id))
                  _Tarjeta(
                    posicion: indice + 1,
                    total: resultado.propuestas.length,
                    chips: _chipsDe(p),
                    aparteMini: resultado.apartes.isEmpty
                        ? null
                        : resultado.apartes.first,
                    propuesta: p,
                    destacadaParaTodos:
                        resultado.destacadaParaTodosId == p.receta.id,
                    avisoNoPueden: () {
                      final conAparte = {
                        for (final plato
                            in ref.watch(eleccionProvider).value?.especiales ??
                                const <PlatoElegido>[])
                          ...plato.paraIds,
                      };
                      final fuera = quienesNoPuedenComer(
                        p.receta,
                        [
                          for (final c in _comensales)
                            if (_presentes.contains(c.id)) c,
                        ],
                        Dia.de(ref.read(relojProvider).ahora()),
                        dietasPropias: _dietasPropias,
                        patronesPorComensal: _patrones,
                      );
                      final sinPlato = [
                        for (final f in fuera)
                          if (!conAparte.contains(f.$1.id)) f,
                      ];
                      return sinPlato.isEmpty
                          ? null
                          : 'Ojo: ${sinPlato.map((f) => f.$1.nombre).join(' y ')} '
                                'no podría comerlo; haría falta su plato '
                                'aparte.';
                    }(),
                    preguntar: [
                      for (final b in p.preguntar)
                        if (!_respondidas.contains(b)) b,
                    ],
                    alElegir: () => _elegir(p.receta),
                    alVer: () => context.push('/receta/${p.receta.id}'),
                    alHoyNo: () => _hoyNo(p.receta),
                    alResponder: _responder,
                    alElegirAparte: resultado.apartes.isEmpty
                        ? null
                        : () => _anadirAparte(
                            resultado.apartes.first,
                            resultado.apartes.first.propuestas.first.receta,
                          ),
                  ),
              // Quien encaja en la común se nombra junto a ella, sin
              // apartado duplicado: «Para Celiaca: puede comer …».
              for (final encaje in resultado.encajanEnComun)
                Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    leading: const Icon(Icons.check_circle_outline),
                    title: Text('Para ${encaje.nombre}'),
                    subtitle: Text(
                      'Puede comer ${encaje.titulos.join(' o ')} de las '
                      'ideas de arriba; no necesita plato aparte.',
                    ),
                  ),
                ),
              // Apartado grande por cada grupo que no encaja en ninguna
              // de las tres ideas: sus tres opciones, con fotos igual
              // que las principales, para que nadie quede olvidado.
              for (final aparte in resultado.apartes) ...[
                const SizedBox(height: 8),
                Semantics(
                  header: true,
                  child: Text(
                    'Para ${unirLista(aparte.nombres, textos.y)}, '
                    'un plato aparte',
                    style: tema.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ninguna de las tres ideas de arriba vale para '
                  '${unirLista(aparte.nombres, textos.y)} por su alergia '
                  'o su decisión. Estas sí:',
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                for (final p in aparte.propuestas)
                  if (!_apartadas.contains(p.receta.id))
                    _Tarjeta(
                      propuesta: p,
                      textoElegir: 'Añadir a la elección',
                      preguntar: const [],
                      alElegir: () => _anadirAparte(aparte, p.receta),
                      alVer: () => context.push('/receta/${p.receta.id}'),
                      alHoyNo: () => _hoyNo(p.receta),
                      alResponder: _responder,
                    ),
              ],
              const TarjetaEleccion(),
              const SizedBox(height: 16),
              const SizedBox(height: 8),
              if (resultado.propuestas.isNotEmpty)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _otrasTres(resultado.propuestas),
                        child: Text(textos.otrasTres),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            _otrasTres(resultado.propuestas, sorprendeme: true),
                        icon: const Icon(Icons.auto_awesome_outlined),
                        label: Text(textos.sorprendeme),
                      ),
                    ),
                  ],
                ),
              TextButton(
                onPressed: () => context.go('/recetario'),
                child: Text(textos.prefieroRecetario),
              ),
              if (resultado.descartes.isNotEmpty)
                _Descartes(descartes: resultado.descartes),
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  textos.confianzaIdeas,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Tarjeta Editorial: foto grande, título con minutos y posición,: foto grande, título con minutos y posición,
/// chips de comensal, aparte visible, porqué y gesto con botones.
///
/// Deslizar a la derecha va a la receta sin suponer elección; a la
/// izquierda, «hoy no» sin veto y con deshacer. Los botones hacen lo
/// mismo para quien no descubre el gesto.
class _Tarjeta extends ConsumerWidget {
  const _Tarjeta({
    required this.propuesta,
    required this.preguntar,
    required this.alElegir,
    required this.alVer,
    required this.alHoyNo,
    required this.alResponder,
    this.destacadaParaTodos = false,
    this.textoElegir,
    this.avisoNoPueden,
    this.posicion,
    this.total,
    this.chips = const [],
    this.aparteMini,
    this.alElegirAparte,
  });

  final Propuesta propuesta;
  final List<int> preguntar;
  final VoidCallback alElegir;
  final VoidCallback alVer;
  final VoidCallback alHoyNo;
  final Future<void> Function(int baseId, {required bool hay}) alResponder;
  final bool destacadaParaTodos;
  final String? textoElegir;
  final String? avisoNoPueden;
  final int? posicion;
  final int? total;

  /// (nombre, estado) por comensal presente.
  final List<(String, String)> chips;

  /// Plato aparte ya propuesto, visible en la misma tarjeta.
  final PlatoAparte? aparteMini;
  final VoidCallback? alElegirAparte;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final colores = Paleta.de(context);
    final receta = propuesta.receta;
    final catalogo = ref.watch(despensaProvider).value?.catalogo ?? const {};
    final pregunta = preguntar
        .map((b) => (b, catalogo[b]?.nombre))
        .where((p) => p.$2 != null)
        .firstOrNull;
    final porque = propuesta.motivos.isEmpty
        ? null
        : textoMotivo(textos, propuesta.motivos.first);
    final tarjeta = Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      shape: destacadaParaTodos
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFD4A017), width: 3),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              FotoFondo(receta.foto, alto: 220),
              if (propuesta.paraProbar)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Tooltip(
                    message: textos.paraProbarAyuda,
                    child: Chip(
                      avatar: const Icon(Icons.auto_awesome_outlined, size: 18),
                      label: Text(textos.paraProbar),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${receta.titulo} · ${textos.minutos(receta.minutos)}'
                  '${posicion == null ? '' : ' · $posicion de $total'}',
                  style: tema.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (chips.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (nombre, estado) in chips)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: estado == 'aparte'
                                  ? colores.aviso
                                  : estado == 'le gusta'
                                  ? colores.positivo
                                  : colores.borde,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${estado == 'le gusta'
                                ? '✓'
                                : estado == 'aparte'
                                ? 'L'
                                : '–'} $nombre\n$estado',
                            style: tema.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                if (aparteMini case final aparte?
                    when aparte.propuestas.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    button: true,
                    label:
                        '${aparte.propuestas.first.receta.titulo} aparte '
                        'para ${aparte.nombres.join(' y ')}',
                    child: InkWell(
                      onTap: alElegirAparte,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          border: Border.all(color: colores.aviso, width: 1.5),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            ClipOval(
                              child: SizedBox(
                                width: 56,
                                height: 56,
                                child: FotoFondo(
                                  aparte.propuestas.first.receta.foto,
                                  alto: 56,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Para ${aparte.nombres.join(' y ')}: '
                                    '${aparte.propuestas.first.receta.titulo}',
                                    style: tema.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Su plato aparte, siempre en la propuesta',
                                    style: tema.textTheme.bodySmall?.copyWith(
                                      color: colores.textoSecundario,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                if (avisoNoPueden case final aviso?) ...[
                  const SizedBox(height: 10),
                  Text(
                    aviso,
                    style: TextStyle(
                      color: tema.colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (destacadaParaTodos) ...[
                  const SizedBox(height: 10),
                  const Text(
                    '⭐ ¡Les gusta y podrían comerlo todos!',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
                if (porque != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colores.superficie,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      porque,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                const Text('← hoy no · elegir →', textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF12263A),
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(56),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: alHoyNo,
                        icon: const Icon(Icons.close, size: 18),
                        label: const Text('Descartar'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF12263A),
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(56),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: alElegir,
                        icon: const Icon(Icons.check, size: 18),
                        label: Text(textoElegir ?? 'Elegir'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: alElegir,
                      child: Text(textos.hacemosEsta),
                    ),
                    TextButton(onPressed: alVer, child: Text(textos.verReceta)),
                    TextButton(onPressed: alHoyNo, child: Text(textos.hoyNo)),
                  ],
                ),
                if (pregunta case (final baseId, final nombre?)) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: Text(textos.teQueda(nombre))),
                      TextButton(
                        onPressed: () => alResponder(baseId, hay: true),
                        child: Text(textos.si),
                      ),
                      TextButton(
                        onPressed: () => alResponder(baseId, hay: false),
                        child: Text(textos.no),
                      ),
                    ],
                  ),
                ],
                if (receta.foto case final foto?)
                  if (ref.watch(creditosFotosProvider).value?[foto]
                      case final credito?)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        textos.fotoCredito(credito.autor, credito.licencia),
                        style: tema.textTheme.labelSmall?.copyWith(
                          color: colores.textoSecundario,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
    return Dismissible(
      key: ValueKey('idea-${receta.id}'),
      confirmDismiss: (direccion) async {
        if (direccion == DismissDirection.startToEnd) {
          // Derecha: a la receta, sin suponer elección.
          alElegir();
        } else {
          // Izquierda: hoy no, sin veto y con deshacer.
          alHoyNo();
        }
        return false;
      },
      background: const ColoredBox(
        color: Color(0xFFE8F3EC),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: EdgeInsets.only(left: 20),
            child: Icon(Icons.check_circle_outline, size: 36),
          ),
        ),
      ),
      secondaryBackground: const ColoredBox(
        color: Color(0xFFFDECEA),
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: EdgeInsets.only(right: 20),
            child: Icon(Icons.close, size: 36),
          ),
        ),
      ),
      child: tarjeta,
    );
  }
}

/// Qué se ha descartado y por qué (HU-12).
class _Descartes extends StatelessWidget {
  const _Descartes({required this.descartes});

  final Map<Filtro, int> descartes;

  static String etiqueta(Textos textos, Filtro filtro) => switch (filtro) {
    Filtro.alergeno => textos.filtroAlergeno,
    Filtro.dieta => textos.filtroDieta,
    Filtro.ingredienteRechazado => textos.filtroIngrediente,
    Filtro.alergenosSinRevisar => textos.filtroSinRevisar,
    Filtro.tiempo => textos.filtroTiempo,
    Filtro.yaComidaHoy => textos.filtroYaHoy,
    Filtro.yaMostrada => textos.filtroMostrada,
    Filtro.conResto => textos.filtroConResto,
  };

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final total = descartes.values.fold(0, (a, b) => a + b);
    final orden = descartes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(textos.descartes(total)),
      children: [
        for (final MapEntry(key: filtro, value: n) in orden)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(etiqueta(textos, filtro)),
            trailing: Text('$n'),
          ),
      ],
    );
  }
}
