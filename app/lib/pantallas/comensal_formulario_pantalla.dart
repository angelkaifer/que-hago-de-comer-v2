import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/cargando.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../l10n/app_localizations.dart';

/// Alta o edición de un comensal: alergias, dietas y gustos por ingrediente.
class ComensalFormularioPantalla extends ConsumerWidget {
  /// Crea el formulario.
  ///
  /// Args:
  ///   id: comensal a editar, o null para uno nuevo.
  const ComensalFormularioPantalla({this.id, super.key});

  /// Comensal a editar.
  final int? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (id == null) return const _Formulario();
    return Cargando(
      valor: ref.watch(comensalesTodosProvider),
      datos: (todos) =>
          _Formulario(inicial: todos.where((c) => c.id == id).firstOrNull),
    );
  }
}

class _Formulario extends ConsumerStatefulWidget {
  const _Formulario({this.inicial});

  final Comensal? inicial;

  @override
  ConsumerState<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends ConsumerState<_Formulario> {
  late final _nombre = TextEditingController(text: widget.inicial?.nombre);
  late bool _activo = widget.inicial?.activo ?? true;
  late NivelCocina? _nivel = widget.inicial?.nivelCocina;
  late final Set<Alergeno> _alergenos = {...?widget.inicial?.alergenos};
  late final Map<TipoDieta, Dieta> _dietas = {
    for (final d in widget.inicial?.dietas ?? const <Dieta>[]) d.tipo: d,
  };
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    try {
      final comensal = Comensal(
        id: widget.inicial?.id ?? 0,
        nombre: _nombre.text,
        alergenos: _alergenos,
        dietas: _dietas.values.toList(),
        activo: _activo,
        nivelCocina: _nivel,
      );
      final guardado = await ref.read(guardarComensalProvider).call(comensal);
      ref
        ..invalidate(comensalesProvider)
        ..invalidate(comensalesTodosProvider);
      // Devuelve el id: «¿Para quién?» marca al recién creado.
      if (mounted) context.pop(guardado.id);
    } on ErrorDominio catch (e) {
      setState(() => _error = e.mensaje);
    }
  }

  void _cambiarDieta(TipoDieta tipo, Dieta? dieta) => setState(
    () => dieta == null ? _dietas.remove(tipo) : _dietas[tipo] = dieta,
  );

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final id = widget.inicial?.id;
    return Scaffold(
      appBar: AppBar(
        title: Text(id == null ? textos.nuevoComensal : textos.editarComensal),
        actions: [TextButton(onPressed: _guardar, child: Text(textos.guardar))],
      ),
      body: ListView(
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
          TextField(
            controller: _nombre,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: textos.nombre),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(textos.activo),
            subtitle: Text(textos.activoDetalle),
            value: _activo,
            onChanged: (v) => setState(() => _activo = v),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<NivelCocina?>(
            initialValue: _nivel,
            decoration: InputDecoration(
              labelText: textos.nivelCocina,
              helperText: textos.nivelCocinaAyuda,
            ),
            items: [
              DropdownMenuItem(value: null, child: Text(textos.noCocina)),
              for (final n in NivelCocina.values)
                DropdownMenuItem(value: n, child: Text(n.etiqueta)),
            ],
            onChanged: (v) => setState(() => _nivel = v),
          ),
          TituloBloque(textos.alergias),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in Alergeno.values)
                FilterChip(
                  label: Text(a.etiqueta),
                  selected: _alergenos.contains(a),
                  onSelected: (si) => setState(
                    () => si ? _alergenos.add(a) : _alergenos.remove(a),
                  ),
                ),
            ],
          ),
          TituloBloque(textos.dietas),
          for (final tipo in TipoDieta.values)
            _FilaDieta(
              tipo: tipo,
              dieta: _dietas[tipo],
              alCambiar: (d) => _cambiarDieta(tipo, d),
            ),
          if (id != null) _GustosIngredientes(comensalId: id),
        ],
      ),
    );
  }
}

class _FilaDieta extends StatelessWidget {
  const _FilaDieta({
    required this.tipo,
    required this.dieta,
    required this.alCambiar,
  });

  final TipoDieta tipo;
  final Dieta? dieta;
  final ValueChanged<Dieta?> alCambiar;

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final d = dieta;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(tipo.etiqueta),
          value: d != null,
          onChanged: (si) => alCambiar(si ? Dieta(tipo: tipo) : null),
        ),
        if (d != null) ...[
          SegmentedButton<Flexibilidad>(
            segments: [
              ButtonSegment(
                value: Flexibilidad.estricta,
                label: Text(textos.estricta),
              ),
              ButtonSegment(
                value: Flexibilidad.flexible,
                label: Text(textos.flexible),
              ),
            ],
            selected: {d.flexibilidad},
            onSelectionChanged: (s) => alCambiar(
              Dieta(
                tipo: tipo,
                flexibilidad: s.single,
                libreFinesDeSemana:
                    s.single == Flexibilidad.flexible && d.libreFinesDeSemana,
                desde: d.desde,
                hasta: d.hasta,
              ),
            ),
          ),
          if (d.flexibilidad == Flexibilidad.flexible)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(textos.libreFindes),
              value: d.libreFinesDeSemana,
              onChanged: (v) => alCambiar(
                Dieta(
                  tipo: tipo,
                  flexibilidad: Flexibilidad.flexible,
                  libreFinesDeSemana: v ?? false,
                  desde: d.desde,
                  hasta: d.hasta,
                ),
              ),
            ),
          _Fechas(dieta: d, alCambiar: alCambiar),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

/// Programa una dieta entre dos fechas; sin fechas, se sigue siempre.
class _Fechas extends StatelessWidget {
  const _Fechas({required this.dieta, required this.alCambiar});

  final Dieta dieta;
  final ValueChanged<Dieta?> alCambiar;

  Dieta _con({required Dia? desde, required Dia? hasta}) => Dieta(
    tipo: dieta.tipo,
    flexibilidad: dieta.flexibilidad,
    libreFinesDeSemana: dieta.libreFinesDeSemana,
    desde: desde,
    hasta: hasta,
  );

  Future<Dia?> _elegir(BuildContext context, Dia? actual) async {
    final hoy = DateTime.now();
    final fecha = await showDatePicker(
      context: context,
      initialDate: actual == null
          ? hoy
          : DateTime(actual.anio, actual.mes, actual.dia),
      firstDate: DateTime(hoy.year - 1),
      lastDate: DateTime(hoy.year + 5),
    );
    return fecha == null ? null : Dia.de(fecha);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final formato = DateFormat('d MMM y', 'es');
    String texto(Dia? d) => d == null
        ? textos.sinFecha
        : formato.format(DateTime(d.anio, d.mes, d.dia));
    Widget fila(String titulo, Dia? valor, void Function(Dia?) fijar) =>
        ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          leading: const Icon(Icons.event_outlined),
          title: Text(titulo),
          subtitle: Text(texto(valor)),
          trailing: valor == null
              ? null
              : IconButton(
                  tooltip: textos.quitarFecha,
                  icon: const Icon(Icons.close),
                  onPressed: () => fijar(null),
                ),
          onTap: () async {
            final elegido = await _elegir(context, valor);
            if (elegido != null) fijar(elegido);
          },
        );

    void aplicar(Dia? desde, Dia? hasta) {
      try {
        alCambiar(_con(desde: desde, hasta: hasta));
      } on ErrorDominio catch (e) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.mensaje)));
      }
    }

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      initiallyExpanded: dieta.desde != null || dieta.hasta != null,
      title: Text(textos.programar),
      children: [
        fila(textos.desde, dieta.desde, (d) => aplicar(d, dieta.hasta)),
        fila(textos.hasta, dieta.hasta, (d) => aplicar(dieta.desde, d)),
      ],
    );
  }
}

/// Gustos opcionales por ingrediente; se guardan al momento.
class _GustosIngredientes extends ConsumerWidget {
  const _GustosIngredientes({required this.comensalId});

  final int comensalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final catalogo = ref.watch(ingredientesBaseProvider).value ?? const [];
    final gustos = ref.watch(gustosIngredienteProvider).value ?? const {};
    final nombres = {for (final b in catalogo) b.id: b.nombre};
    final propios = [
      for (final MapEntry(key: (c, base), :value) in gustos.entries)
        if (c == comensalId) (base: base, gusto: value),
    ]..sort((a, b) => (nombres[a.base] ?? '').compareTo(nombres[b.base] ?? ''));
    final etiquetas = {
      GustoIngrediente.leGusta: textos.leGusta,
      GustoIngrediente.noLeGusta: textos.noLeGusta,
      GustoIngrediente.noLoCome: textos.noLoCome,
    };

    Future<void> fijar(int base, GustoIngrediente? gusto) async {
      await ref.read(valorarProvider).ingrediente(comensalId, base, gusto);
      ref.invalidate(gustosIngredienteProvider);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloBloque(textos.gustosIngredientes),
        Text(textos.gustosIngredientesDetalle),
        for (final (:base, :gusto) in propios)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(nombres[base] ?? '—'),
            subtitle: Text(etiquetas[gusto]!),
            trailing: IconButton(
              tooltip: textos.quitar,
              icon: const Icon(Icons.close),
              onPressed: () => fijar(base, null),
            ),
          ),
        const SizedBox(height: 8),
        Autocomplete<IngredienteBase>(
          displayStringForOption: (b) => b.nombre,
          optionsBuilder: (valor) {
            final texto = normalizar(valor.text);
            if (texto.isEmpty) return const [];
            return catalogo.where(
              (b) => b.apareceEn(texto) || b.nombre.contains(texto),
            );
          },
          fieldViewBuilder: (context, controlador, foco, alEnviar) => TextField(
            controller: controlador,
            focusNode: foco,
            decoration: InputDecoration(
              labelText: textos.anadirIngrediente,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
          onSelected: (base) async {
            final gusto = await showModalBottomSheet<GustoIngrediente>(
              context: context,
              builder: (context) => SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final MapEntry(:key, :value) in etiquetas.entries)
                      ListTile(
                        title: Text(value),
                        onTap: () => Navigator.of(context).pop(key),
                      ),
                  ],
                ),
              ),
            );
            if (gusto != null) await fijar(base.id, gusto);
          },
        ),
      ],
    );
  }
}
