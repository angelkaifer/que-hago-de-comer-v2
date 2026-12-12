import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/cargando.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../l10n/app_localizations.dart';
import '../recetas/editor_pasos.dart';
import '../recetas/fotos.dart';

/// Alta o edición de una receta.
///
/// Guardar marca los alérgenos como revisados: quien guarda ha visto la lista.
class RecetaFormularioPantalla extends ConsumerWidget {
  /// Crea el formulario.
  ///
  /// Args:
  ///   id: receta a editar, o null para una nueva.
  ///   borrador: datos iniciales de una receta nueva (p. ej. importada).
  ///   devolver: en vez de guardar, cierra la pantalla devolviendo la
  ///     receta corregida (revisión de una importación en lote).
  const RecetaFormularioPantalla({
    this.id,
    this.borrador,
    this.devolver = false,
    super.key,
  });

  /// Receta a editar.
  final int? id;

  /// Receta sin guardar con la que rellenar el formulario.
  final Receta? borrador;

  /// Devuelve la receta en lugar de guardarla.
  final bool devolver;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final titulo = id == null ? textos.nuevaReceta : textos.editarReceta;
    if (id == null) {
      return _Formulario(titulo: titulo, inicial: borrador, devolver: devolver);
    }
    return Cargando(
      valor: ref.watch(recetaProvider(id!)),
      datos: (receta) => _Formulario(titulo: titulo, inicial: receta),
    );
  }
}

class _Formulario extends ConsumerStatefulWidget {
  const _Formulario({
    required this.titulo,
    this.inicial,
    this.devolver = false,
  });

  final String titulo;
  final Receta? inicial;
  final bool devolver;

  @override
  ConsumerState<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends ConsumerState<_Formulario> {
  final _clave = GlobalKey<FormState>();
  late final _titulo = TextEditingController(text: widget.inicial?.titulo);
  late final _minutos = TextEditingController(
    text: '${widget.inicial?.minutos ?? 30}',
  );
  late final _raciones = TextEditingController(
    text: '${widget.inicial?.raciones ?? 4}',
  );
  late final _ingredientes = TextEditingController(
    text: widget.inicial?.ingredientes.map((l) => l.texto).join('\n'),
  );
  late List<String> _pasos = [...?widget.inicial?.pasos];
  late GrupoPlato _grupo = widget.inicial?.grupo ?? GrupoPlato.otro;
  late bool _comida = widget.inicial?.aptaComida ?? true;
  late bool _cena = widget.inicial?.aptaCena ?? true;
  late final Set<Alergeno> _alergenos = {...?widget.inicial?.alergenos};
  late final Set<TipoDieta> _dietas = {...?widget.inicial?.dietasQueCumple};
  late final _nota = TextEditingController(text: widget.inicial?.nota);
  late final _etiquetas = TextEditingController(
    text: widget.inicial?.etiquetas.join(', '),
  );
  late Temporada _temporada = widget.inicial?.temporada ?? Temporada.todoElAno;
  late Estilo? _estilo = widget.inicial?.estilo;
  late Tecnica? _tecnica = widget.inicial?.tecnica;
  late Formato? _formato = widget.inicial?.formato;
  late String? _foto = widget.inicial?.foto;
  String? _error;

  @override
  void dispose() {
    for (final c in [
      _titulo,
      _minutos,
      _raciones,
      _ingredientes,
      _nota,
      _etiquetas,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> _lineas(TextEditingController c) => c.text
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();

  String? _obligatorio(String? valor, Textos textos) =>
      (valor ?? '').trim().isEmpty ? textos.campoObligatorio : null;

  Set<String> get _etiquetasEscritas => {
    for (final e in _etiquetas.text.split(','))
      if (e.trim().isNotEmpty) e.trim(),
  };

  void _anadirEtiqueta(String etiqueta) {
    final todas = {..._etiquetasEscritas, etiqueta};
    setState(() => _etiquetas.text = todas.join(', '));
  }

  Future<void> _elegirFoto(ImageSource fuente) async {
    final elegida = await ImagePicker().pickImage(
      source: fuente,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (elegida == null) return;
    final foto = await ref.read(almacenFotosProvider).importar(elegida.path);
    if (foto != null && mounted) setState(() => _foto = foto);
  }

  String? _positivo(String? valor, Textos textos) =>
      (int.tryParse(valor ?? '') ?? 0) > 0 ? null : textos.numeroPositivo;

  /// Desplegable de una faceta con la opción «Sin indicar» (la app la
  /// deduce al guardar).
  Widget _faceta<T extends Enum>(
    String etiqueta,
    List<T> valores,
    T? elegido,
    String Function(T) texto,
    void Function(T?) elegir,
  ) => DropdownButtonFormField<T?>(
    initialValue: elegido,
    isExpanded: true,
    decoration: InputDecoration(labelText: etiqueta),
    items: [
      DropdownMenuItem(value: null, child: Text(Textos.of(context).sinIndicar)),
      for (final v in valores)
        DropdownMenuItem(value: v, child: Text(texto(v))),
    ],
    onChanged: (v) => setState(() => elegir(v)),
  );

  Future<void> _guardar() async {
    if (!_clave.currentState!.validate()) return;
    final base = widget.inicial;
    final lineas = _lineas(_ingredientes);
    // El guion por fases solo sigue valiendo si no se tocaron ni los pasos ni
    // los ingredientes; si no, la receta pasa a ser la del usuario.
    final mismoGuion =
        base?.guion != null &&
        _pasos.join('\n') == base!.pasos.join('\n') &&
        lineas.join('\n') ==
            [for (final l in base.ingredientes) l.texto].join('\n');
    try {
      final receta = Receta(
        id: base?.id ?? 0,
        titulo: _titulo.text,
        grupo: _grupo,
        minutos: int.parse(_minutos.text),
        raciones: int.parse(_raciones.text),
        aptaComida: _comida,
        aptaCena: _cena,
        origen: base?.origen ?? OrigenReceta.propia,
        urlOrigen: base?.urlOrigen,
        alergenos: _alergenos,
        dietasQueCumple: _dietas,
        ingredientes: [for (final l in lineas) LineaIngrediente(texto: l)],
        pasos: _pasos,
        guion: mismoGuion ? base.guion : null,
        nota: _nota.text,
        foto: _foto,
        temporada: _temporada,
        etiquetas: _etiquetasEscritas,
        versionDe: base?.versionDe,
        archivada: base?.archivada ?? false,
        estilo: _estilo,
        tecnica: _tecnica,
        formato: _formato,
      ).conFacetasDeducidas();
      if (widget.devolver) {
        context.pop(receta);
        return;
      }
      final guardada = await ref.read(guardarRecetaProvider).call(receta);
      ref
        ..invalidate(recetasProvider)
        ..invalidate(etiquetasProvider)
        ..invalidate(recetaProvider(guardada.id));
      if (!mounted) return;
      if (base == null || base.id == 0) {
        context.pushReplacement('/receta/${guardada.id}');
      } else {
        context.pop();
      }
    } on ErrorDominio catch (e) {
      setState(() => _error = e.mensaje);
    }
  }

  Widget _chips<T>(
    Iterable<T> valores,
    Set<T> marcados,
    String Function(T) etiqueta,
  ) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final v in valores)
        FilterChip(
          label: Text(etiqueta(v)),
          selected: marcados.contains(v),
          onSelected: (si) =>
              setState(() => si ? marcados.add(v) : marcados.remove(v)),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.titulo),
        actions: [TextButton(onPressed: _guardar, child: Text(textos.guardar))],
      ),
      body: Form(
        key: _clave,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _error!,
                  style: TextStyle(color: tema.colorScheme.error),
                ),
              ),
            if (widget.inicial?.alergenosRevisados == false)
              Card(
                color: tema.colorScheme.tertiaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(textos.revisaAlergenos),
                ),
              ),
            _Foto(
              foto: _foto,
              elegir: _elegirFoto,
              quitar: () => setState(() => _foto = null),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titulo,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: textos.titulo),
              validator: (v) => _obligatorio(v, textos),
            ),
            const SizedBox(height: 16),
            _faceta<Estilo>(
              textos.filtroEstilo,
              Estilo.values,
              _estilo,
              (e) => e.etiqueta,
              (e) => _estilo = e,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<GrupoPlato>(
              initialValue: _grupo,
              decoration: InputDecoration(labelText: textos.grupo),
              items: [
                for (final g in GrupoPlato.values)
                  DropdownMenuItem(value: g, child: Text(g.etiqueta)),
              ],
              onChanged: (g) => setState(() => _grupo = g ?? _grupo),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _faceta<Tecnica>(
                    textos.filtroTecnica,
                    Tecnica.values,
                    _tecnica,
                    (t) => t.etiqueta,
                    (t) => _tecnica = t,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _faceta<Formato>(
                    textos.filtroFormato,
                    Formato.values,
                    _formato,
                    (f) => f.etiqueta,
                    (f) => _formato = f,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _minutos,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: textos.minutosCampo),
                    validator: (v) => _positivo(v, textos),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _raciones,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: textos.racionesCampo,
                    ),
                    validator: (v) => _positivo(v, textos),
                  ),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(textos.sirveParaComida),
              value: _comida,
              onChanged: (v) => setState(() => _comida = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(textos.sirveParaCena),
              value: _cena,
              onChanged: (v) => setState(() => _cena = v),
            ),
            TituloBloque(textos.alergenosCampo),
            _chips(Alergeno.values, _alergenos, (a) => a.etiqueta),
            TituloBloque(textos.dietasQueCumple),
            _chips(TipoDieta.values, _dietas, (d) => d.etiqueta),
            const SizedBox(height: 16),
            TextFormField(
              controller: _ingredientes,
              minLines: 4,
              maxLines: null,
              decoration: InputDecoration(labelText: textos.ingredientesCampo),
            ),
            const SizedBox(height: 16),
            EditorPasos(inicial: _pasos, alCambiar: (pasos) => _pasos = pasos),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nota,
              minLines: 2,
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: textos.notaCampo,
                helperText: textos.notaAyuda,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Temporada>(
              initialValue: _temporada,
              decoration: InputDecoration(labelText: textos.temporadaCampo),
              items: [
                for (final t in Temporada.values)
                  DropdownMenuItem(value: t, child: Text(t.etiqueta)),
              ],
              onChanged: (t) => setState(() => _temporada = t ?? _temporada),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _etiquetas,
              decoration: InputDecoration(
                labelText: textos.etiquetasCampo,
                helperText: textos.etiquetasAyuda,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e
                    in ref.watch(etiquetasProvider).value ?? const <String>[])
                  if (!_etiquetasEscritas.contains(e))
                    ActionChip(
                      avatar: const Icon(Icons.add, size: 16),
                      label: Text(e),
                      onPressed: () => _anadirEtiqueta(e),
                    ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Foto de la receta con los botones para cambiarla o quitarla.
class _Foto extends StatelessWidget {
  const _Foto({required this.foto, required this.elegir, required this.quitar});

  final String? foto;
  final Future<void> Function(ImageSource) elegir;
  final VoidCallback quitar;

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FotoReceta(foto, alto: 180),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: () => elegir(ImageSource.camera),
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(textos.fotoHacer),
            ),
            TextButton.icon(
              onPressed: () => elegir(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(
                foto == null ? textos.fotoElegir : textos.fotoCambiar,
              ),
            ),
            if (foto != null)
              TextButton.icon(
                onPressed: quitar,
                icon: const Icon(Icons.hide_image_outlined),
                label: Text(textos.fotoQuitar),
              ),
          ],
        ),
      ],
    );
  }
}
