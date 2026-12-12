import 'package:material_ui/material_ui.dart';

/// Mensaje centrado para pantallas que todavía no tienen datos.
class EstadoVacio extends StatelessWidget {
  /// Crea el mensaje con un icono y un texto.
  const EstadoVacio({required this.icono, required this.texto, super.key});

  /// Icono decorativo.
  final IconData icono;

  /// Texto que explica qué aparecerá aquí.
  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(icono, size: 48, color: tema.colorScheme.primary),
            ),
            const SizedBox(height: 16),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: tema.textTheme.bodyLarge?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
