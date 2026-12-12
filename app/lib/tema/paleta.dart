import 'package:material_ui/material_ui.dart';

/// Colores de la marca en claro y oscuro, tal como están en el diseño UX/UI.
///
/// Todos los pares texto/fondo cumplen el contraste WCAG AA.
abstract final class Paleta {
  /// Colores del tema claro.
  static const claro = ColoresTema(
    fondo: Color(0xFFFFFFFF),
    texto: Color(0xFF1D1B16),
    textoSecundario: Color(0xFF5D574C),
    acento: Color(0xFFC8381F),
    sobreAcento: Color(0xFFFFFFFF),
    superficie: Color(0xFFFBF1EC),
    positivo: Color(0xFF2D7A4B),
    fondoPositivo: Color(0xFFEEF6F0),
    aviso: Color(0xFFE3A21A),
    borde: Color(0xFFE6DED6),
  );

  /// Colores del tema activo (claro u oscuro) en un contexto.
  ///
  /// Args:
  ///   context: contexto con tema.
  ///
  /// Returns:
  ///   El juego de colores que corresponde al brillo del tema.
  static ColoresTema de(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? oscuro : claro;

  /// Colores del tema oscuro.
  static const oscuro = ColoresTema(
    fondo: Color(0xFF17140F),
    texto: Color(0xFFF2EDE6),
    textoSecundario: Color(0xFFB8AFA2),
    acento: Color(0xFFE8705A),
    sobreAcento: Color(0xFF17140F),
    superficie: Color(0xFF2A231E),
    positivo: Color(0xFF7FD19B),
    fondoPositivo: Color(0xFF1C2C22),
    aviso: Color(0xFFE3A21A),
    borde: Color(0xFF3A332C),
  );
}

/// Juego de colores de un tema.
@immutable
class ColoresTema {
  /// Crea un juego de colores.
  const ColoresTema({
    required this.fondo,
    required this.texto,
    required this.textoSecundario,
    required this.acento,
    required this.sobreAcento,
    required this.superficie,
    required this.positivo,
    required this.fondoPositivo,
    required this.aviso,
    required this.borde,
  });

  /// Fondo de pantalla.
  final Color fondo;

  /// Texto principal.
  final Color texto;

  /// Metadatos y ayudas.
  final Color textoSecundario;

  /// Acción principal y selección.
  final Color acento;

  /// Texto sobre el color de acento.
  final Color sobreAcento;

  /// Tarjetas destacadas.
  final Color superficie;

  /// Confirmaciones y «apto para».
  final Color positivo;

  /// Fondo de los elementos positivos.
  final Color fondoPositivo;

  /// Avisos no bloqueantes.
  final Color aviso;

  /// Bordes y separadores.
  final Color borde;
}
