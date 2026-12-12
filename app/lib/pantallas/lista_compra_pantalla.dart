import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/cargando.dart';
import '../comun/refuerzo.dart';
import '../despensa/compras.dart';
import '../despensa/textos_compras.dart';
import '../l10n/app_localizations.dart';

/// Lista de la compra por secciones del súper.
///
/// Se marca en la tienda: tocar o deslizar a la derecha mete el artículo en
/// el carro; deslizar a la izquierda lo descarta (con «Deshacer»). Una
/// pulsación larga abre la selección para terminar la compra o borrar
/// varios a la vez. Al terminar, lo comprado entra en la despensa.
class ListaCompraPantalla extends ConsumerStatefulWidget {
  /// Crea la pantalla.
  const ListaCompraPantalla({super.key});

  @override
  ConsumerState<ListaCompraPantalla> createState() =>
      _ListaCompraPantallaState();
}

class _ListaCompraPantallaState extends ConsumerState<ListaCompraPantalla> {
  final _texto = TextEditingController();

  /// Ids elegidos en el modo selección (vacío = sin selección).
  final _elegidos = <int>{};

  /// Ids descartados que deben salir del árbol ya, antes de que la base
  /// de datos responda (lo exige Dismissible).
  final _ocultos = <int>{};

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  void _avisar(String texto) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto)));

  Future<void> _anadir() async {
    final texto = _texto.text;
    if (texto.trim().isEmpty) return;
    _texto.clear();
    await anadirALista(ref, [texto]);
  }

  void _alternarEleccion(ArticuloLista a) => setState(
    () =>
        _elegidos.contains(a.id) ? _elegidos.remove(a.id) : _elegidos.add(a.id),
  );

  Future<void> _descartar(List<ArticuloLista> articulos) async {
    final textos = Textos.of(context);
    final mensajero = ScaffoldMessenger.of(context);
    await borrarVariosDeLista(ref, articulos);
    mensajero
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(textos.borradosDeLista(articulos.length)),
          persist: false,
          action: SnackBarAction(
            label: textos.deshacer,
            onPressed: () => recuperarEnLista(ref, articulos),
          ),
        ),
      );
  }

  Future<void> _guardar(List<ArticuloLista> articulos) async {
    final textos = Textos.of(context);
    final mensajero = ScaffoldMessenger.of(context);
    final n = await terminarCompraDe(ref, articulos);
    agradecer(mensajero, textos.compraTerminada(n));
  }

  Future<void> _borrarElegidos(List<ArticuloLista> elegidos) async {
    final textos = Textos.of(context);
    if (elegidos.length > 1) {
      final si = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(textos.confirmarBorrarLista(elegidos.length)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(textos.cancelar),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(textos.borrar),
            ),
          ],
        ),
      );
      if (si != true) return;
    }
    setState(_elegidos.clear);
    await _descartar(elegidos);
  }

  Future<void> _terminarElegidos(List<ArticuloLista> elegidos) async {
    final textos = Textos.of(context);
    if (elegidos.length > 1) {
      final si = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(textos.confirmarTerminarLista(elegidos.length)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(textos.cancelar),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(textos.terminarCompra),
            ),
          ],
        ),
      );
      if (si != true) return;
    }
    setState(_elegidos.clear);
    await _guardar(elegidos);
  }

  /// Elige la sección de un artículo que no se reconoció; la app la
  /// recuerda para la próxima vez.
  Future<void> _elegirSeccion(ArticuloLista a) async {
    final textos = Textos.of(context);
    final seccion = await showModalBottomSheet<CategoriaGasto>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(title: Text(textos.dondeVaArticulo(a.texto))),
              for (final c in CategoriaGasto.values)
                if (c != CategoriaGasto.otros)
                  ListTile(
                    title: Text(nombreCategoria(textos, c)),
                    onTap: () => Navigator.pop(context, c),
                  ),
            ],
          ),
        ),
      ),
    );
    if (seccion != null) await cambiarSeccion(ref, a, seccion);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final lista = ref.watch(listaCompraProvider).value ?? const [];
    final elegidos = [
      for (final a in lista)
        if (_elegidos.contains(a.id)) a,
    ];
    final eligiendo = elegidos.isNotEmpty;
    return Scaffold(
      appBar: eligiendo
          ? AppBar(
              leading: IconButton(
                tooltip: textos.cancelar,
                onPressed: () => setState(_elegidos.clear),
                icon: const Icon(Icons.close),
              ),
              title: Text(textos.elegidosN(elegidos.length)),
            )
          : AppBar(title: Text(textos.listaCompra)),
      // Al elegir, las dos acciones abajo, al alcance del pulgar.
      bottomNavigationBar: eligiendo
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _terminarElegidos(elegidos),
                        icon: const Icon(Icons.shopping_cart_checkout),
                        label: Text(textos.terminarCompra),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _borrarElegidos(elegidos),
                        icon: const Icon(Icons.delete_outline),
                        label: Text(textos.borrarElegidos(elegidos.length)),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      body: Cargando(
        valor: ref.watch(listaCompraProvider),
        datos: (todos) {
          final lista = [
            for (final a in todos)
              if (!_ocultos.contains(a.id)) a,
          ];
          CategoriaGasto? seccion;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              TextField(
                controller: _texto,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: textos.listaAnadirAyuda,
                  suffixIcon: IconButton(
                    tooltip: textos.anadir,
                    onPressed: _anadir,
                    icon: const Icon(Icons.add),
                  ),
                ),
                onSubmitted: (_) => _anadir(),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () async {
                    final n = await anadirLoQueFalta(ref);
                    _avisar(textos.anadidosALista(n));
                  },
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: Text(textos.anadirLoQueSeAcabo),
                ),
              ),
              if (lista.isNotEmpty)
                Text(
                  textos.listaAyudaGestos,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              if (lista.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Text(textos.listaVacia, textAlign: TextAlign.center),
                ),
              for (final a in lista) ...[
                if (!a.comprado && a.seccion != seccion)
                  Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 4),
                    child: Text(
                      (seccion = a.seccion) == CategoriaGasto.otros
                          ? textos.sinSeccion
                          : nombreCategoria(textos, a.seccion),
                      style: tema.textTheme.titleSmall?.copyWith(
                        color: tema.colorScheme.primary,
                      ),
                    ),
                  ),
                Dismissible(
                  key: ValueKey(a.id),
                  background: _Fondo(
                    color: tema.colorScheme.primaryContainer,
                    icono: Icons.kitchen_outlined,
                    texto: textos.guardarEnDespensa,
                    alineacion: Alignment.centerLeft,
                  ),
                  secondaryBackground: _Fondo(
                    color: tema.colorScheme.errorContainer,
                    icono: Icons.delete_outline,
                    texto: textos.descartar,
                    alineacion: Alignment.centerRight,
                  ),
                  onDismissed: (direccion) {
                    setState(() {
                      _ocultos.add(a.id);
                      _elegidos.remove(a.id);
                    });
                    unawaited(
                      direccion == DismissDirection.startToEnd
                          ? _guardar([a])
                          : _descartar([a]),
                    );
                  },
                  child: CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _elegidos.contains(a.id),
                    title: Text(a.texto),
                    subtitle: !a.comprado && a.seccion == CategoriaGasto.otros
                        ? Text(textos.dondeVa)
                        : null,
                    secondary: !a.comprado && a.seccion == CategoriaGasto.otros
                        ? IconButton(
                            tooltip: textos.elegirSeccion,
                            onPressed: () => _elegirSeccion(a),
                            icon: const Icon(Icons.drive_file_move_outline),
                          )
                        : null,
                    onChanged: (_) => _alternarEleccion(a),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Fondo que se ve al deslizar un artículo.
class _Fondo extends StatelessWidget {
  const _Fondo({
    required this.color,
    required this.icono,
    required this.texto,
    required this.alineacion,
  });

  final Color color;
  final IconData icono;
  final String texto;
  final Alignment alineacion;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: color,
    child: Align(
      alignment: alineacion,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [Icon(icono), const SizedBox(width: 8), Text(texto)],
        ),
      ),
    ),
  );
}
