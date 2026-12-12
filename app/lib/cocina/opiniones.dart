import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/textos_dominio.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../hoy/peticion.dart';
import '../l10n/app_localizations.dart';

/// Comensales a los que se les pregunta por la receta: quienes comieron
/// o, si no se sabe, los habituales.
List<Comensal> _quienes(WidgetRef ref) {
  final todos = ref.watch(comensalesTodosProvider).value ?? const <Comensal>[];
  final presentes = ref.watch(presentesProvider);
  final hoy = [...todos.where((c) => presentes.contains(c.id))];
  return hoy.isEmpty ? [...todos.where((c) => c.activo)] : hoy;
}

/// Opinión de cada comensal sobre una receta, editable con un toque.
///
/// Muestra también los ingredientes de la receta que alguien no come.
class OpinionesComensales extends ConsumerWidget {
  /// Crea la lista de opiniones.
  ///
  /// Args:
  ///   receta: receta valorada.
  ///   titulo: cabecera; si es null, «¿Para quién?».
  const OpinionesComensales({required this.receta, this.titulo, super.key});

  /// Receta valorada.
  final Receta receta;

  /// Cabecera opcional.
  final String? titulo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final quienes = _quienes(ref);
    if (quienes.isEmpty) return const SizedBox.shrink();
    final gustos = ref.watch(gustosRecetaProvider).value ?? const {};
    final porIngrediente =
        ref.watch(gustosIngredienteProvider).value ?? const {};
    final catalogo = <int, String>{
      for (final b
          in ref.watch(ingredientesBaseProvider).value ??
              const <IngredienteBase>[])
        b.id: b.nombre,
    };
    final bases = {
      for (final l in receta.ingredientes)
        if (l.baseId != null) l.baseId!,
    };

    Future<void> fijar(int comensalId, GustoReceta? gusto) async {
      await ref.read(valorarProvider).receta(comensalId, receta.id, gusto);
      ref.invalidate(gustosRecetaProvider);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            titulo ?? textos.paraQuien,
            style: tema.textTheme.titleSmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 4),
        for (final c in quienes)
          // Nombre encima y opciones debajo: en un móvil estrecho no caben
          // en una sola fila sin aplastar el nombre.
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.nombre, style: tema.textTheme.titleSmall),
                if (unirLista([
                      for (final b in bases)
                        if (porIngrediente[(c.id, b)] ==
                            GustoIngrediente.noLoCome)
                          ?catalogo[b],
                    ], textos.y)
                    case final lista when lista.isNotEmpty)
                  Text(
                    textos.noCome(lista),
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final (gusto, etiqueta) in [
                      (GustoReceta.leEncanta, textos.leEncanta),
                      (GustoReceta.leGusta, textos.leGusta),
                      (GustoReceta.noLeGusta, textos.noLeGusta),
                    ])
                      ChoiceChip(
                        label: Text(etiqueta),
                        selected: gustos[(c.id, receta.id)] == gusto,
                        onSelected: (si) => fijar(c.id, si ? gusto : null),
                      ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}
