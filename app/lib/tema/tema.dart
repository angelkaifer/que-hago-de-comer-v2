import 'package:material_ui/material_ui.dart';

import 'paleta.dart';

/// Construye el [ThemeData] de la app a partir de un juego de colores.
///
/// Args:
///   colores: colores del tema claro u oscuro.
///   brillo: brillo del tema.
///
/// Returns:
///   Tema de Material 3 con los colores de la marca.
ThemeData construirTema(ColoresTema colores, Brightness brillo) {
  final esquema = ColorScheme(
    brightness: brillo,
    primary: colores.acento,
    onPrimary: colores.sobreAcento,
    secondary: colores.positivo,
    onSecondary: colores.fondo,
    error: colores.acento,
    onError: colores.sobreAcento,
    surface: colores.fondo,
    onSurface: colores.texto,
    onSurfaceVariant: colores.textoSecundario,
    surfaceContainerHighest: colores.superficie,
    surfaceContainer: colores.superficie,
    outline: colores.borde,
    outlineVariant: colores.borde,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: colores.fondo,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colores.fondo,
      indicatorColor: colores.superficie,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
  );
}

/// Tema claro de la app.
final temaClaro = construirTema(Paleta.claro, Brightness.light);

/// Tema oscuro de la app.
final temaOscuro = construirTema(Paleta.oscuro, Brightness.dark);
