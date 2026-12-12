import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/consultas.dart';
import '../hoy/peticion.dart';
import '../l10n/app_localizations.dart';

/// Comprueba que se sabe para quién es antes de cocinar o apuntar.
///
/// Quién come se elige solo en «¿Para quién?» de la ficha. Si no hay
/// comensales registrados, lo dice y ofrece añadir uno; si los hay pero no
/// se ha marcado a nadie, devuelve false para que la pantalla lo señale.
///
/// Args:
///   context: contexto de la pantalla.
///   ref: acceso a los proveedores.
///
/// Returns:
///   true si ya hay alguien marcado.
Future<bool> asegurarQuienCome(BuildContext context, WidgetRef ref) async =>
    await asegurarHayComensales(context, ref) &&
    ref.read(presentesProvider).isNotEmpty;

/// Comprueba que hay comensales registrados; si no, ofrece añadir uno.
///
/// Args:
///   context: contexto de la pantalla.
///   ref: acceso a los proveedores.
///
/// Returns:
///   true si hay al menos un comensal registrado.
Future<bool> asegurarHayComensales(BuildContext context, WidgetRef ref) async {
  final familia = await ref.read(comensalesTodosProvider.future);
  if (familia.isNotEmpty) return true;
  if (!context.mounted) return false;
  final textos = Textos.of(context);
  final anadir = await showModalBottomSheet<bool>(
    context: context,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              textos.sinComensalesRegistrados,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.person_add_alt),
              label: Text(textos.anadirComensal),
            ),
          ],
        ),
      ),
    ),
  );
  if ((anadir ?? false) && context.mounted) {
    final id = await context.push<int>('/comensales/nuevo');
    if (id != null) {
      ref.read(peticionProvider.notifier).fijarPresentes({
        id,
      }, ref.read(ahoraParaProvider));
    }
  }
  return false;
}
