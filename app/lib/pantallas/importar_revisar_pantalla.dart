import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../l10n/app_localizations.dart';
import '../recetas/fotos.dart';

/// Revisión en lote de las recetas encontradas al importar.
///
/// Las seguras van marcadas; las dudosas también, con lo que conviene
/// revisar; las que ya están en el recetario, desmarcadas.
class ImportarRevisarPantalla extends ConsumerStatefulWidget {
  /// Crea la pantalla.
  ///
  /// Args:
  ///   encontradas: recetas leídas, en el orden del documento.
  const ImportarRevisarPantalla({required this.encontradas, super.key});

  /// Recetas leídas.
  final List<RecetaEncontrada> encontradas;

  @override
  ConsumerState<ImportarRevisarPantalla> createState() => _RevisarState();
}

class _RevisarState extends ConsumerState<ImportarRevisarPantalla> {
  late final List<Receta> _recetas = [
    for (final e in widget.encontradas) e.receta,
  ];
  late final Set<int> _marcadas = {
    for (final (i, e) in widget.encontradas.indexed)
      if (e.parecida == null) i,
  };
  final Set<int> _corregidas = {};
  bool _guardando = false;

  Future<void> _corregir(int i) async {
    final corregida = await context.push<Receta>(
      '/importar/editar',
      extra: _recetas[i],
    );
    if (corregida == null || !mounted) return;
    setState(() {
      _recetas[i] = corregida;
      _corregidas.add(i);
      _marcadas.add(i);
    });
  }

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    final guardar = ref.read(guardarRecetaProvider);
    final fotos = ref.read(almacenFotosProvider);
    final guardadas = <Receta>[];
    for (final i in _marcadas.toList()..sort()) {
      var receta = _recetas[i];
      final fuente = widget.encontradas[i].foto;
      // La foto de la fuente solo si al corregir no se eligió otra; si no se
      // puede descargar o leer, la receta se guarda sin foto.
      if (receta.foto == null && fuente != null) {
        receta = receta.copiar(foto: await fotos.importar(fuente));
      }
      guardadas.add(await guardar(receta));
    }
    ref
      ..invalidate(recetasProvider)
      ..invalidate(etiquetasProvider);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(Textos.of(context).revisarGuardadas(guardadas.length)),
      ),
    );
    if (guardadas.length == 1) {
      context.pushReplacement('/receta/${guardadas.single.id}');
    } else {
      context.go('/recetario');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(textos.revisarTitulo(_recetas.length))),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _marcadas.isEmpty || _guardando ? null : _guardar,
            child: Text(textos.revisarGuardar(_marcadas.length)),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        children: [
          Text(
            textos.revisarDetalle,
            style: tema.textTheme.bodyMedium?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          for (final (i, e) in widget.encontradas.indexed)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _corregir(i),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 12, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: _marcadas.contains(i),
                        semanticLabel: _recetas[i].titulo,
                        onChanged: (si) => setState(
                          () => si! ? _marcadas.add(i) : _marcadas.remove(i),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 10),
                            Text(
                              _recetas[i].titulo,
                              style: tema.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${_recetas[i].grupo.etiqueta} · '
                              '${textos.revisarResumen(_recetas[i].ingredientes.length, _recetas[i].pasos.length, _recetas[i].minutos)}',
                              style: tema.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                if (e.foto != null || _recetas[i].foto != null)
                                  _Etiqueta(
                                    textos.revisarConFoto,
                                    color: tema.colorScheme.secondaryContainer,
                                  ),
                                if (_corregidas.contains(i))
                                  _Etiqueta(
                                    textos.revisarCorregida,
                                    color: tema.colorScheme.secondaryContainer,
                                  )
                                else if (e.segura)
                                  _Etiqueta(
                                    textos.revisarLista,
                                    color: tema.colorScheme.secondaryContainer,
                                  )
                                else
                                  for (final d in e.dudas)
                                    _Etiqueta(
                                      d,
                                      color: tema.colorScheme.tertiaryContainer,
                                    ),
                                for (final a in _recetas[i].alergenos)
                                  _Etiqueta(
                                    a.etiqueta,
                                    color: tema
                                        .colorScheme
                                        .surfaceContainerHighest,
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
            ),
        ],
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta(this.texto, {required this.color});

  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Text(texto, style: Theme.of(context).textTheme.labelMedium),
    ),
  );
}
