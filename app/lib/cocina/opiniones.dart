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

/// Opinión de cada comensal sobre una receta.
///
/// Marcar no guarda nada: se guarda solo al pulsar «Aceptar». Cerrar o
/// cancelar sin aceptar no manda ningún resultado, para que un toque
/// fuera no se convierta en una opinión que nadie quiso dar.
///
/// Muestra también los ingredientes de la receta que alguien no come.
class OpinionesComensales extends ConsumerStatefulWidget {
  /// Crea la lista de opiniones.
  ///
  /// Args:
  ///   receta: receta valorada.
  ///   titulo: cabecera; si es null, «¿Para quién?».
  ///   alAceptar: se llama tras guardar las opiniones marcadas.
  ///   alCancelar: se llama al cancelar, sin guardar nada.
  const OpinionesComensales({
    required this.receta,
    this.titulo,
    this.alAceptar,
    this.alCancelar,
    super.key,
  });

  /// Receta valorada.
  final Receta receta;

  /// Cabecera opcional.
  final String? titulo;

  /// Tras guardar con «Aceptar».
  final VoidCallback? alAceptar;

  /// Al cancelar sin guardar.
  final VoidCallback? alCancelar;

  @override
  ConsumerState<OpinionesComensales> createState() =>
      _OpinionesComensalesState();
}

class _OpinionesComensalesState extends ConsumerState<OpinionesComensales> {
  /// Opinión marcada por comensal, aún sin guardar; null = sin marcar.
  final Map<int, GustoReceta?> _marcadas = {};
  bool _precargadas = false;
  bool _guardando = false;

  @override
  Widget build(BuildContext context) {
    final receta = widget.receta;
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final quienes = _quienes(ref);
    if (quienes.isEmpty) return const SizedBox.shrink();
    final gustos = ref.watch(gustosRecetaProvider).value;
    if (gustos != null && !_precargadas) {
      _precargadas = true;
      for (final c in quienes) {
        _marcadas[c.id] = gustos[(c.id, receta.id)];
      }
    }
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

    Future<void> aceptar() async {
      setState(() => _guardando = true);
      final valorar = ref.read(valorarProvider);
      for (final c in quienes) {
        await valorar.receta(c.id, receta.id, _marcadas[c.id]);
      }
      ref.invalidate(gustosRecetaProvider);
      if (mounted) widget.alAceptar?.call();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            widget.titulo ?? textos.paraQuien,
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
                        selected: _marcadas[c.id] == gusto,
                        onSelected: (si) =>
                            setState(() => _marcadas[c.id] = si ? gusto : null),
                      ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Text(
          textos.opinionSinAceptar,
          style: tema.textTheme.bodySmall?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            if (widget.alCancelar != null)
              TextButton(
                onPressed: _guardando ? null : widget.alCancelar,
                child: Text(textos.cancelar),
              ),
            const Spacer(),
            FilledButton(
              onPressed: _guardando ? null : aceptar,
              child: Text(textos.aceptar),
            ),
          ],
        ),
      ],
    );
  }
}
