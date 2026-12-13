import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/cargando.dart';
import '../comun/reloj.dart';
import '../comun/textos_dominio.dart';
import '../datos/consultas.dart';
import '../l10n/app_localizations.dart';
import '../recetas/fotos.dart';
import '../tema/paleta.dart';
import 'cocina_casa_pantallas.dart' show BotonAjustes;

/// Recetario: buscar por nombre o ingredientes, filtros rápidos pensados
/// para la familia (aptas, gustan, hace tiempo, rápidas, con lo que hay),
/// orden y tarjetas con lo que importa al elegir.
class RecetarioPantalla extends ConsumerStatefulWidget {
  /// Crea el recetario.
  const RecetarioPantalla({super.key});

  @override
  ConsumerState<RecetarioPantalla> createState() => _RecetarioState();
}

class _RecetarioState extends ConsumerState<RecetarioPantalla> {
  String _texto = '';
  GrupoPlato? _grupo;
  int? _minutos;
  Momento? _momento;
  Estilo? _estilo;
  Tecnica? _tecnica;
  Formato? _formato;
  Cultura? _cultura;
  Coste? _coste;
  bool _desayuno = false;
  final Set<FiltroRecetario> _filtros = {};
  OrdenRecetario _orden = OrdenRecetario.alfabetico;
  bool _ascendente = OrdenRecetario.alfabetico.ascendentePorDefecto;

  /// Filtros que van como chip a la vista; «con lo que hay» va en el
  /// desplegable de ingredientes.
  static const _chips = [
    FiltroRecetario.aptasParaTodos,
    FiltroRecetario.gustanATodos,
    FiltroRecetario.haceTiempo,
  ];

  /// Dietas directas, siempre visibles y combinables entre sí y con el
  /// resto de filtros: nadie tiene que seleccionar ingredientes uno a
  /// uno para ver solo lo sin gluten, vegano, vegetariano o sin cerdo.
  static const _dietas = [
    FiltroRecetario.sinGluten,
    FiltroRecetario.vegana,
    FiltroRecetario.vegetariana,
    FiltroRecetario.sinCerdo,
  ];

  /// Términos de búsqueda por ingredientes: «calabacín, huevo» o
  /// «calabacín y huevo».
  List<String> get _terminos => _texto
      .split(RegExp(r',|\by\b|\bcon\b'))
      .map((t) => t.trim())
      .where((t) => t.isNotEmpty)
      .toList();

  bool _encaja(Receta r, Set<int> porIngredientes) =>
      (_grupo == null || r.grupo == _grupo) &&
      (_minutos == null || r.minutos <= _minutos!) &&
      (_momento == null || r.sirvePara(_momento!)) &&
      (_estilo == null || r.estilo == _estilo) &&
      (_tecnica == null || r.tecnica == _tecnica) &&
      (_formato == null || r.formato == _formato) &&
      (_cultura == null || r.cultura == _cultura) &&
      (_coste == null || r.coste == _coste) &&
      (!_desayuno || r.aptaDesayuno) &&
      (normalizar(r.titulo).contains(normalizar(_texto.trim())) ||
          porIngredientes.contains(r.id));

  /// Chip con desplegable: muestra el encabezado o, si hay algo elegido,
  /// lo elegido.
  Widget _desplegable<T>({
    required String encabezado,
    required List<(T?, String)> opciones,
    required T? elegido,
    required ValueChanged<T?> elegir,
  }) {
    final activo = elegido != null;
    final etiqueta = activo
        ? opciones.firstWhere((o) => o.$1 == elegido).$2
        : encabezado;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: PopupMenuButton<(T?,)>(
        tooltip: encabezado,
        onSelected: (o) => setState(() => elegir(o.$1)),
        itemBuilder: (context) => [
          for (final (valor, texto) in opciones)
            CheckedPopupMenuItem(
              value: (valor,),
              checked: valor == elegido,
              child: Text(texto),
            ),
        ],
        child: Chip(
          avatar: activo ? const Icon(Icons.check, size: 18) : null,
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [Text(etiqueta), const Icon(Icons.arrow_drop_down)],
          ),
          backgroundColor: activo
              ? Theme.of(context).colorScheme.secondaryContainer
              : null,
        ),
      ),
    );
  }

  /// Chip de filtros avanzados (técnica y formato), en una hoja aparte
  /// para no llenar la fila.
  Widget _masFiltros(BuildContext context) {
    final textos = Textos.of(context);
    final activos = [_tecnica, _formato, _coste].whereType<Object>().length;
    return ActionChip(
      avatar: const Icon(Icons.tune, size: 18),
      label: Text(
        activos == 0 ? textos.masFiltros : textos.masFiltrosActivos(activos),
      ),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (context) => StatefulBuilder(
          builder: (context, refrescar) {
            Widget fila<T extends Enum>(
              String titulo,
              List<T> valores,
              T? elegido,
              String Function(T) texto,
              void Function(T?) elegir,
            ) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final v in valores)
                      ChoiceChip(
                        label: Text(texto(v)),
                        selected: elegido == v,
                        onSelected: (si) {
                          setState(() => elegir(si ? v : null));
                          refrescar(() {});
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            );
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    fila<Tecnica>(
                      textos.filtroTecnica,
                      Tecnica.values,
                      _tecnica,
                      (t) => t.etiqueta,
                      (t) => _tecnica = t,
                    ),
                    fila<Formato>(
                      textos.filtroFormato,
                      Formato.values,
                      _formato,
                      (f) => f.etiqueta,
                      (f) => _formato = f,
                    ),
                    fila<Coste>(
                      textos.filtroCoste,
                      Coste.values,
                      _coste,
                      (c) => c.etiqueta,
                      (c) => _coste = c,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(textos.listo),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Menú de «Nueva receta»: escribirla a mano o importarla.
  Future<void> _nuevaReceta(BuildContext context) async {
    final textos = Textos.of(context);
    final ruta = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_note),
              title: Text(textos.escribirReceta),
              subtitle: Text(textos.escribirRecetaDetalle),
              onTap: () => Navigator.pop(context, '/recetario/nueva'),
            ),
            ListTile(
              leading: const Icon(Icons.download),
              title: Text(textos.importarReceta),
              subtitle: Text(textos.importarRecetaDetalle),
              onTap: () => Navigator.pop(context, '/importar'),
            ),
          ],
        ),
      ),
    );
    if (ruta != null && context.mounted) await context.push(ruta);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final hoy = Dia.de(ref.watch(relojProvider).ahora());
    final conDespensa = ref.watch(despensaProvider).value?.vacia == false;
    final catalogo = ref.watch(ingredientesBaseProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(
        title: Text(textos.navRecetario),
        actions: const [BotonAjustes()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        // Las pestañas siguen vivas a la vez: sin héroe para no repetir
        // la etiqueta al abrir otra pantalla.
        heroTag: null,
        onPressed: () => _nuevaReceta(context),
        icon: const Icon(Icons.add),
        label: Text(textos.nuevaReceta),
      ),
      body: Cargando(
        valor: ref.watch(fichasRecetarioProvider),
        datos: (fichas) {
          final porIngredientes = {
            for (final r in conIngredientes(
              [for (final f in fichas) f.receta],
              _terminos,
              catalogo,
            ))
              r.id,
          };
          final buscado = normalizar(_texto.trim());
          final filtradas = filtrarRecetario(
            [
              for (final f in fichas)
                if (_encaja(f.receta, porIngredientes)) f,
            ],
            filtros: _filtros,
            orden: _orden,
            ascendente: _ascendente,
            hoy: hoy,
          );
          // Al buscar, lo que se llama así va antes que lo que solo lo lleva.
          final visibles = buscado.isEmpty
              ? filtradas
              : [
                  ...filtradas.where(
                    (f) => normalizar(f.receta.titulo).contains(buscado),
                  ),
                  ...filtradas.where(
                    (f) => !normalizar(f.receta.titulo).contains(buscado),
                  ),
                ];
          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: textos.buscarRecetaIngredientes,
                  ),
                  onChanged: (t) => setState(() => _texto = t),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    PopupMenuButton<OrdenRecetario>(
                      tooltip: textos.ordenarPor,
                      initialValue: _orden,
                      onSelected: (o) => setState(() {
                        _orden = o;
                        _ascendente = o.ascendentePorDefecto;
                      }),
                      itemBuilder: (context) => [
                        for (final o in OrdenRecetario.values)
                          CheckedPopupMenuItem(
                            value: o,
                            checked: o == _orden,
                            child: Text(o.etiqueta),
                          ),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              textos.ordenarPor,
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        _orden.etiqueta,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    IconButton(
                      tooltip: _ascendente
                          ? textos.ordenAscendente
                          : textos.ordenDescendente,
                      onPressed: () =>
                          setState(() => _ascendente = !_ascendente),
                      icon: Icon(
                        _ascendente ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
              // Una sola fila: los tres filtros rápidos y los desplegables.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (final f in _chips)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(f.etiqueta),
                          selected: _filtros.contains(f),
                          onSelected: (si) => setState(
                            () => si ? _filtros.add(f) : _filtros.remove(f),
                          ),
                        ),
                      ),
                    _desplegable<Estilo>(
                      encabezado: textos.filtroEstilo,
                      opciones: [
                        (null, textos.todos),
                        for (final e in Estilo.values) (e, e.etiqueta),
                      ],
                      elegido: _estilo,
                      elegir: (e) => _estilo = e,
                    ),
                    _desplegable<Object>(
                      encabezado: textos.filtroIngredientes,
                      opciones: [
                        (null, textos.todos),
                        if (conDespensa)
                          (
                            FiltroRecetario.conLoQueHay,
                            FiltroRecetario.conLoQueHay.etiqueta,
                          ),
                        for (final g in GrupoPlato.values) (g, g.etiqueta),
                      ],
                      elegido: _filtros.contains(FiltroRecetario.conLoQueHay)
                          ? FiltroRecetario.conLoQueHay
                          : _grupo,
                      elegir: (v) {
                        _filtros.remove(FiltroRecetario.conLoQueHay);
                        _grupo = v is GrupoPlato ? v : null;
                        if (v == FiltroRecetario.conLoQueHay) {
                          _filtros.add(FiltroRecetario.conLoQueHay);
                        }
                      },
                    ),
                    _desplegable<int>(
                      encabezado: textos.filtroTiempo,
                      opciones: [
                        (null, textos.cualquierTiempo),
                        for (final m in [20, 30, 45, 60])
                          (m, textos.hastaMinutos(m)),
                      ],
                      elegido: _minutos,
                      elegir: (m) => _minutos = m,
                    ),
                    _desplegable<Object>(
                      encabezado: textos.filtroMomento,
                      opciones: [
                        (null, textos.cualquierMomento),
                        (Momento.comida, textos.momentoComida),
                        (Momento.cena, textos.momentoCena),
                        ('desayuno', textos.momentoDesayuno),
                      ],
                      elegido: _desayuno ? 'desayuno' : _momento,
                      elegir: (m) {
                        _desayuno = m == 'desayuno';
                        _momento = m is Momento ? m : null;
                      },
                    ),
                    _desplegable<Cultura>(
                      encabezado: textos.filtroCultura,
                      opciones: [
                        (null, textos.todos),
                        for (final c in Cultura.values) (c, c.etiqueta),
                      ],
                      elegido: _cultura,
                      elegir: (c) => _cultura = c,
                    ),
                    _masFiltros(context),
                  ],
                ),
              ),
              // Dietas directas en su propia fila, a la vista sin
              // desplazar: se combinan con «y» (p. ej. vegana y sin
              // gluten a la vez).
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final f in _dietas)
                      FilterChip(
                        label: Text(f.etiqueta),
                        selected: _filtros.contains(f),
                        onSelected: (si) => setState(
                          () => si ? _filtros.add(f) : _filtros.remove(f),
                        ),
                      ),
                  ],
                ),
              ),
              if (_dietas.any(_filtros.contains))
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(
                    textos.filtrosDietaNota,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              if (visibles.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(child: Text(textos.sinResultados)),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 278,
                  ),
                  itemCount: visibles.length,
                  itemBuilder: (context, i) =>
                      _Tarjeta(ficha: visibles[i], hoy: hoy),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Tarjeta de una receta en la rejilla: foto grande y, bajo la foto,
/// nombre, tiempo y nota de casa. Los avisos de alergia se quedan: la
/// seguridad no se esconde por hacer la rejilla bonita.
class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.ficha, required this.hoy});

  final FichaRecetario ficha;
  final Dia hoy;

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final colores = Paleta.de(context);
    final r = ficha.receta;
    final dias = ficha.diasDesde(hoy);
    final cuando = switch (dias) {
      null => textos.nuncaHecha,
      0 => textos.hoyHecha,
      final n => textos.haceDias(n),
    };
    final secundario = tema.textTheme.bodySmall?.copyWith(
      color: colores.textoSecundario,
    );
    final nota = r.nota?.split('\n').first.trim();
    return InkWell(
      borderRadius: BorderRadius.circular(colores.radio),
      onTap: () => context.push('/receta/${r.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(colores.radio),
            child: FotoFondo(r.foto, alto: 150, velo: false),
          ),
          const SizedBox(height: 8),
          Text(
            r.titulo,
            style: tema.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            '${textos.minutos(r.minutos)} · $cuando',
            style: secundario,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (nota != null && nota.isNotEmpty)
            Text(
              textos.notaDeCasa(nota),
              style: secundario?.copyWith(color: colores.positivo),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            )
          else if (ficha.gustan.isNotEmpty)
            Text(
              textos.enCasaGusta,
              style: secundario?.copyWith(color: colores.positivo),
            ),
          if (ficha.gustan.isNotEmpty)
            Text(
              '♥ ${textos.gustaA(ficha.gustan.join(', '))}',
              style: secundario,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          if (ficha.noGustan.isNotEmpty)
            Text(
              textos.noGustaA(ficha.noGustan.join(', ')),
              style: secundario,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          for (final MapEntry(key: nombre, value: alergenos)
              in ficha.choques.entries)
            _Aviso(textos.noApta(nombre, listaAlergenos(textos, alergenos))),
          for (final nombre in ficha.dietasRotas)
            _Aviso(textos.noApta(nombre, textos.dietaNoCumple)),
          if (ficha.cobertura != null)
            Text(
              ficha.faltan.isEmpty
                  ? textos.tienesTodo
                  : textos.teFalta(ficha.faltan.join(', ')),
              style: secundario,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    final colores = Paleta.de(context);
    return Row(
      children: [
        Icon(Icons.warning_amber_rounded, size: 14, color: colores.aviso),
        const SizedBox(width: 4),
        Flexible(
          child: Text(texto, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}
