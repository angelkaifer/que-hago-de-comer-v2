import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../ajustes/variedad.dart';
import '../comun/reloj.dart';
import '../comun/textos_dominio.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../hoy/apunte.dart';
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
    return ref
        .read(pedirPropuestasProvider)
        .call(
          presentes: _presentes,
          momento: _momento,
          minutosMaximos: _minutos,
          yaMostradas: _mostradas,
          nivelCocinero: ref.read(quienCocinaProvider)?.nivelCocina,
          sorprendeme: _sorprendeme,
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

  Future<void> _elegir(Receta receta, {int? aparteId}) async {
    final dia = Dia.de(ref.read(relojProvider).ahora());
    // Con plato aparte, la común es para el resto: no se apunta como
    // comida de quien tiene su plato propio.
    final presentes = aparteId == null
        ? _presentes
        : _presentes.where((id) => id != aparteId).toSet();
    try {
      final previa = await ref
          .read(registrarComidaProvider)
          .call(
            dia: dia,
            momento: _momento,
            recetaId: receta.id,
            presentes: presentes,
          );
      ref.invalidate(historialProvider);
      if (!mounted) return;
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
                    preguntar: [
                      for (final b in p.preguntar)
                        if (!_respondidas.contains(b)) b,
                    ],
                    alElegir: () => _elegir(
                      p.receta,
                      aparteId: resultado.aparte?.comensalId,
                    ),
                    alVer: () => context.push('/receta/${p.receta.id}'),
                    alHoyNo: () => _hoyNo(p.receta),
                    alResponder: _responder,
                  ),
              if (resultado.aparte case final aparte?)
                _TarjetaAparte(
                  aparte: aparte,
                  alVer: () =>
                      context.push('/receta/${aparte.propuesta.receta.id}'),
                ),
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
  });

  final Propuesta propuesta;
  final List<int> preguntar;
  final VoidCallback alElegir;
  final VoidCallback alVer;
  final VoidCallback alHoyNo;
  final Future<void> Function(int baseId, {required bool hay}) alResponder;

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
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: alElegir,
                      child: Text(textos.hacemosEsta),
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

/// Plato aparte para quien no encaja en la recomendación común.
class _TarjetaAparte extends ConsumerWidget {
  const _TarjetaAparte({required this.aparte, required this.alVer});

  final PlatoAparte aparte;
  final VoidCallback alVer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final receta = aparte.propuesta.receta;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              textos.aparteTitulo(aparte.nombre),
              style: tema.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              textos.aparteDetalle(aparte.nombre),
              style: tema.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              '${receta.titulo} · ${textos.minutos(receta.minutos)}',
              style: tema.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: alVer,
                  child: Text(textos.aparteCocinar),
                ),
                OutlinedButton(onPressed: alVer, child: Text(textos.verReceta)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
