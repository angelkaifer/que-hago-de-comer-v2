import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/cargando.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../l10n/app_localizations.dart';

/// «Lo que ha aprendido de tu familia»: gustos visibles y editables.
///
/// El aprendizaje no es magia invisible: cada plato e ingrediente que la
/// app cree que gusta o no gusta aparece aquí, por comensal, y se puede
/// corregir o quitar. Manda lo que diga la familia.
class AprendidoPantalla extends ConsumerWidget {
  /// Crea la pantalla.
  const AprendidoPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final comensales = ref.watch(comensalesTodosProvider).value ?? const [];
    final recetas = ref.watch(recetasProvider).value ?? const [];
    final bases = ref.watch(ingredientesBaseProvider).value ?? const [];
    final titulos = {for (final r in recetas) r.id: r.titulo};
    final nombresBase = {for (final b in bases) b.id: b.nombre};
    return Scaffold(
      appBar: AppBar(title: Text(textos.loAprendido)),
      body: Cargando(
        valor: ref.watch(gustosRecetaProvider),
        datos: (gustosReceta) {
          final gustosIngrediente =
              ref.watch(gustosIngredienteProvider).value ?? const {};
          final hayAlgo =
              gustosReceta.isNotEmpty || gustosIngrediente.isNotEmpty;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text(textos.loAprendidoDetalle),
              if (!hayAlgo) ...[
                const SizedBox(height: 24),
                Text(textos.loAprendidoVacio),
              ],
              for (final comensal in comensales) ...[
                if (gustosReceta.keys.any((k) => k.$1 == comensal.id) ||
                    gustosIngrediente.keys.any((k) => k.$1 == comensal.id)) ...[
                  const SizedBox(height: 24),
                  Text(comensal.nombre, style: tema.textTheme.titleLarge),
                  for (final entrada in gustosReceta.entries)
                    if (entrada.key.$1 == comensal.id)
                      _FilaAprendida(
                        titulo: titulos[entrada.key.$2] ?? '—',
                        seccion: textos.aprendidoRecetas,
                        etiqueta: switch (entrada.value) {
                          GustoReceta.leEncanta => textos.leEncanta,
                          GustoReceta.leGusta => textos.leGusta,
                          GustoReceta.noLeGusta => textos.noLeGusta,
                        },
                        alQuitar: () async {
                          await ref
                              .read(valorarProvider)
                              .receta(comensal.id, entrada.key.$2, null);
                          ref.invalidate(gustosRecetaProvider);
                        },
                      ),
                  for (final entrada in gustosIngrediente.entries)
                    if (entrada.key.$1 == comensal.id)
                      _FilaAprendida(
                        titulo: nombresBase[entrada.key.$2] ?? '—',
                        seccion: textos.aprendidoIngredientes,
                        etiqueta: switch (entrada.value) {
                          GustoIngrediente.leGusta => textos.tarjetaSi,
                          GustoIngrediente.noLeGusta => textos.tarjetaNo,
                          GustoIngrediente.noLoCome => textos.tarjetaNiProbarlo,
                        },
                        alQuitar: () async {
                          await ref
                              .read(valorarProvider)
                              .ingrediente(comensal.id, entrada.key.$2, null);
                          ref.invalidate(gustosIngredienteProvider);
                        },
                      ),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

class _FilaAprendida extends StatelessWidget {
  const _FilaAprendida({
    required this.titulo,
    required this.seccion,
    required this.etiqueta,
    required this.alQuitar,
  });

  final String titulo;
  final String seccion;
  final String etiqueta;
  final Future<void> Function() alQuitar;

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(titulo),
      subtitle: Text('$seccion · $etiqueta'),
      trailing: TextButton(
        onPressed: alQuitar,
        child: Text(textos.quitarAprendido),
      ),
    );
  }
}
