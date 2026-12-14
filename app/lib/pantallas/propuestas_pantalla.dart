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
import '../hoy/apunte.dart';
import '../hoy/dietas_guardadas.dart';
import '../hoy/eleccion.dart';
import '../hoy/peticion.dart';
import '../l10n/app_localizations.dart';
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
      ..showSnackBar(SnackBar(content: Text(Textos.of(context).hoyNoHecho)));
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

  /// Elige una idea principal y la añade a la elección.
  ///
  /// Si deja a alguien fuera, avisa por nombre y recuerda añadir su
  /// plato aparte; el apunte en el historial es solo de quienes pueden
  /// comerla. Con apartes ya en la elección no se sale de la pantalla:
  /// se cocina desde la elección, sabiendo cuál es cada plato.
  Future<void> _elegir(Receta receta) async {
    final dia = Dia.de(ref.read(relojProvider).ahora());
    final presentes = [
      for (final c in _comensales)
        if (_presentes.contains(c.id)) c,
    ];
    final dietasPropias = await ref.read(dietasPropiasProvider.future);
    final patrones = await ref.read(dietaPorComensalProvider.future);
    if (!mounted) return;
    final confirmacion = await confirmarApunte(
      context,
      receta: receta,
      presentes: presentes,
      dia: dia,
      dietasPropias: dietasPropias,
      patronesPorComensal: patrones,
    );
    if (confirmacion == null || !mounted) return;
    try {
      Comida? previa;
      if (confirmacion.pueden.isNotEmpty) {
        previa = await ref
            .read(registrarComidaProvider)
            .call(
              dia: dia,
              momento: _momento,
              recetaId: receta.id,
              presentes: confirmacion.pueden,
            );
        ref.invalidate(historialProvider);
      }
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
      if (!mounted) return;
      final eleccion = ref.read(eleccionProvider).value;
      final hayApartes = eleccion?.especiales.isNotEmpty ?? false;
      if (posicion == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Ya hay $limite platos en la elección, el límite de esta '
              'casa.',
            ),
          ),
        );
        return;
      }
      if (confirmacion.anadirOtro || hayApartes) {
        setState(() {});
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                confirmacion.anadirOtro
                    ? 'Apuntado. Añade ahora el plato aparte de quien no '
                          'podía comerlo, aquí abajo.'
                    : 'Guardado en la elección con sus platos apartes.',
              ),
            ),
          );
        return;
      }
      context.pushReplacement(
        '/receta/${receta.id}',
        extra: Apunte(dia: dia, momento: _momento, previa: previa),
      );
    } on ErrorDominio catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.mensaje)));
    }
  }

  /// Añade un plato aparte a la elección como segundo o tercer plato.
  Future<void> _anadirAparte(PlatoAparte aparte, Receta receta) async {
    final dia = Dia.de(ref.read(relojProvider).ahora());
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
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            posicion == null
                ? 'Ya hay $limite platos en la elección, el límite de '
                      'esta casa.'
                : 'Guardado como ${ordinalPlato(posicion)} plato de la '
                      'elección, el aparte de '
                      '${aparte.nombres.join(' y ')}.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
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
                      ? textos.paraLaComidaDeHoy
                      : textos.paraLaCenaDeHoy,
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
              for (final p in resultado.propuestas)
                if (!_apartadas.contains(p.receta.id))
                  _Tarjeta(
                    propuesta: p,
                    destacadaParaTodos:
                        resultado.destacadaParaTodosId == p.receta.id,
                    avisoNoPueden: () {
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
                      return fuera.isEmpty
                          ? null
                          : 'Ojo: ${fuera.map((f) => f.$1.nombre).join(' y ')} '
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
  });

  final Propuesta propuesta;
  final List<int> preguntar;
  final VoidCallback alElegir;
  final VoidCallback alVer;
  final VoidCallback alHoyNo;
  final Future<void> Function(int baseId, {required bool hay}) alResponder;

  /// Gusta y podrían comerlo todos: borde dorado y su motivo.
  final bool destacadaParaTodos;

  /// Texto del botón de elegir, si no es «Hacemos esta».
  final String? textoElegir;

  /// Aviso de quién no podría comerlo, si deja a alguien fuera.
  final String? avisoNoPueden;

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
    // El porqué, en una frase llana: el primer motivo manda; los demás
    // están en la ficha si se quieren mirar.
    final porque = propuesta.motivos.isEmpty
        ? null
        : textoMotivo(textos, propuesta.motivos.first);
    return Card(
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
              FotoFondo(receta.foto, alto: 170),
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      receta.titulo,
                      style: tema.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [textos.minutos(receta.minutos), ?porque].join(' · '),
                      style: tema.textTheme.bodyLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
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
                if (avisoNoPueden case final aviso?) ...[
                  Text(
                    aviso,
                    style: TextStyle(
                      color: tema.colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (destacadaParaTodos) ...[
                  const Text(
                    '⭐ ¡Les gusta y podrían comerlo todos!',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                ],
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: alElegir,
                      child: Text(textoElegir ?? textos.hacemosEsta),
                    ),
                    OutlinedButton(
                      onPressed: alVer,
                      child: Text(textos.verReceta),
                    ),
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
                // Crédito de la foto de serie, visible también aquí.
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
