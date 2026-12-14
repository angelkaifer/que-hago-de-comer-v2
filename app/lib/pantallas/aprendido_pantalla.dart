import 'package:material_ui/material_ui.dart';

import '../hoy/aprendizaje_unico.dart';
import '../l10n/app_localizations.dart';

/// «Lo que ha aprendido de tu familia», apartado único de aprendizaje.
///
/// Dentro vive «Alimentar lo que la app aprende» y todo lo aprendido
/// se ve de un vistazo: lo deducido («creo que») arriba para aprobar,
/// corregir o borrar en un toque, y lo aprobado agrupado en pastillas.
/// Nada escondido y nada obligatorio.
class AprendidoPantalla extends StatelessWidget {
  /// Crea la pantalla.
  const AprendidoPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(textos.loAprendido)),
      body: const VistaAprendizajeUnico(),
    );
  }
}
