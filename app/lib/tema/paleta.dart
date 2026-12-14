import 'package:material_ui/material_ui.dart';

/// Colores de los dos sistemas de interfaz.
///
/// Claro «Editorial» (elección final de Angel): crema, tinta casi
/// negra, botones azul noche y esquinas redondeadas. Oscuro «Noche
/// en la cocina»: fondo oscuro
/// cálido, acento ámbar y esquinas de 24 px, para que las fotos destaquen
/// y no deslumbre cocinando de noche.
///
/// Todos los pares texto/fondo cumplen el contraste WCAG AA (4,5:1);
/// lo comprueba `test/tema_test.dart`.
abstract final class Paleta {
  /// Colores del tema claro «Editorial»: crema y azul noche.
  static const claro = ColoresTema(
    fondo: Color(0xFFF0E2CC),
    texto: Color(0xFF1A1A1A),
    textoSecundario: Color(0xFF5A5248),
    acento: Color(0xFF12263A),
    sobreAcento: Color(0xFFFFFFFF),
    superficie: Color(0xFFF8F0DF),
    positivo: Color(0xFF166534),
    fondoPositivo: Color(0xFFE8F3EC),
    aviso: Color(0xFF92400E),
    borde: Color(0xFFE3D9C8),
    radio: 20,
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
  // Carbón cálido: misma tipografía y radio que el claro Editorial
  // (construirTema compartido), acento azulillo sobre carbón.
  static const oscuro = ColoresTema(
    fondo: Color(0xFF1C1917),
    texto: Color(0xFFF5F0E8),
    textoSecundario: Color(0xFFD6CDBF),
    acento: Color(0xFF93C5FD),
    sobreAcento: Color(0xFF12263A),
    superficie: Color(0xFF292524),
    positivo: Color(0xFF86EFAC),
    fondoPositivo: Color(0xFF1E2B21),
    aviso: Color(0xFFFBBF24),
    borde: Color(0xFF44403C),
    radio: 20,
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
