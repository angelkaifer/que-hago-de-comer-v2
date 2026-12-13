import 'package:material_ui/material_ui.dart';

/// Colores de los dos sistemas de interfaz.
///
/// Claro «Clara y directa»: blanco, tinta casi negra verdosa, acento
/// verde y esquinas de 12 px. Oscuro «Noche en la cocina»: fondo oscuro
/// cálido, acento ámbar y esquinas de 24 px, para que las fotos destaquen
/// y no deslumbre cocinando de noche.
///
/// Todos los pares texto/fondo cumplen el contraste WCAG AA (4,5:1);
/// lo comprueba `test/tema_test.dart`.
abstract final class Paleta {
  /// Colores del tema claro «Clara y directa».
  static const claro = ColoresTema(
    fondo: Color(0xFFFFFFFF),
    texto: Color(0xFF14201A),
    textoSecundario: Color(0xFF44544B),
    acento: Color(0xFF15803D),
    sobreAcento: Color(0xFFFFFFFF),
    superficie: Color(0xFFF2F7F3),
    positivo: Color(0xFF15803D),
    fondoPositivo: Color(0xFFE8F3EC),
    aviso: Color(0xFFB45309),
    borde: Color(0xFFD8E2DA),
    radio: 12,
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

  /// Colores del tema oscuro «Noche en la cocina».
  static const oscuro = ColoresTema(
    fondo: Color(0xFF171310),
    texto: Color(0xFFF5EFE8),
    textoSecundario: Color(0xFFC9BBA9),
    acento: Color(0xFFF59E0B),
    sobreAcento: Color(0xFF171310),
    superficie: Color(0xFF241D18),
    positivo: Color(0xFF86EFAC),
    fondoPositivo: Color(0xFF1E2B21),
    aviso: Color(0xFFFBBF24),
    borde: Color(0xFF3D332A),
    radio: 24,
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
    required this.radio,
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

  /// Radio de esquina de tarjetas y botones, en píxeles lógicos.
  final double radio;
}
