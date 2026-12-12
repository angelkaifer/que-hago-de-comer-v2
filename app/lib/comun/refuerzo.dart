import 'package:material_ui/material_ui.dart';

/// Agradece en un aviso breve, con una marca de hecho, una respuesta que
/// alimenta a la app: el usuario ve que lo que cuenta sirve.
///
/// Args:
///   mensajero: el de la pantalla, capturado antes de esperas.
///   texto: agradecimiento.
void agradecer(ScaffoldMessengerState mensajero, String texto) => mensajero
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(child: Text(texto)),
        ],
      ),
    ),
  );
