import 'package:material_ui/material_ui.dart';

import 'paleta.dart';

/// Construye el [ThemeData] de la app a partir de un juego de colores.
///
/// El radio de esquina del sistema (12 px en claro, 24 px en oscuro) se
/// aplica a tarjetas, botones, campos y pastillas, y los objetivos
/// táctiles quedan grandes: en la cocina se toca con prisa y a veces con
/// las manos mojadas.
///
/// Args:
///   colores: colores del tema claro u oscuro.
///   brillo: brillo del tema.
///
/// Returns:
///   Tema de Material 3 con los colores y la forma del sistema.
ThemeData construirTema(ColoresTema colores, Brightness brillo) {
  final esquema = ColorScheme(
    brightness: brillo,
    primary: colores.acento,
    onPrimary: colores.sobreAcento,
    secondary: colores.positivo,
    onSecondary: colores.fondo,
    error: colores.aviso,
    onError: colores.fondo,
    surface: colores.fondo,
    onSurface: colores.texto,
    onSurfaceVariant: colores.textoSecundario,
    surfaceContainerHighest: colores.superficie,
    surfaceContainer: colores.superficie,
    secondaryContainer: colores.fondoPositivo,
    onSecondaryContainer: colores.texto,
    outline: colores.borde,
    outlineVariant: colores.borde,
  );
  final forma = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(colores.radio),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: colores.fondo,
    appBarTheme: AppBarTheme(
      backgroundColor: colores.fondo,
      foregroundColor: colores.texto,
      surfaceTintColor: Colors.transparent,
    ),
    // Iconos de pestaña centrados sobre su etiqueta, siempre visible
    // en claro y oscuro.
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colores.fondo,
      indicatorColor: colores.fondoPositivo,
      // Icono centrado sobre su etiqueta en cada pestaña.
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: const WidgetStatePropertyAll(IconThemeData(size: 24)),
      // 12 px: «Ideas de hoy» cabe entero en su quinto de barra y
      // queda centrado bajo su icono, sin pegarse al borde izquierdo.
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(color: colores.texto, fontSize: 12),
      ),
    ),
    cardTheme: CardThemeData(
      color: colores.superficie,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(colores.radio),
        side: BorderSide(color: colores.borde),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        alignment: Alignment.center,
        minimumSize: const Size(64, 52),
        shape: forma,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        alignment: Alignment.center,
        minimumSize: const Size(64, 52),
        shape: forma,
        side: BorderSide(color: colores.borde),
        foregroundColor: colores.texto,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        alignment: Alignment.center,
        minimumSize: const Size(48, 48),
        shape: forma,
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(colores.radio),
      ),
      side: BorderSide(color: colores.borde),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(colores.radio),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(colores.radio),
        borderSide: BorderSide(color: colores.borde),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(colores.radio),
        borderSide: BorderSide(color: colores.acento, width: 2),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colores.acento,
      foregroundColor: colores.sobreAcento,
      shape: forma,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        alignment: Alignment.center,
        minimumSize: const Size(64, 48),
        shape: forma,
      ),
    ),
    listTileTheme: const ListTileThemeData(
      minTileHeight: 56,
      // Icono delantero centrado en su hueco y en vertical.
      minLeadingWidth: 40,
      horizontalTitleGap: 12,
      contentPadding: EdgeInsets.symmetric(horizontal: 16),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(alignment: Alignment.center),
    ),
  );
}

/// Tema claro «Clara y directa».
final temaClaro = construirTema(Paleta.claro, Brightness.light);

/// Tema oscuro «Noche en la cocina».
final temaOscuro = construirTema(Paleta.oscuro, Brightness.dark);
