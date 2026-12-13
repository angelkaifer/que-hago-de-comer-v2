import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Estado de la lectura en voz alta, para enseñarlo en pantalla.
enum EstadoVoz {
  /// No está leyendo nada.
  parada,

  /// Está leyendo.
  leyendo,

  /// Pausada: se puede seguir donde iba.
  pausada,
}

/// Lectura en voz alta con la voz del propio móvil, sin conexión.
abstract interface class Voz {
  /// Lee un texto en español, interrumpiendo lo que estuviera leyendo.
  ///
  /// El futuro se completa cuando la lectura termina o se interrumpe,
  /// para que la pantalla sepa cuándo deja de leer.
  ///
  /// Args:
  ///   texto: texto a leer.
  Future<void> leer(String texto);

  /// Pausa la lectura donde va, sin perder el sitio.
  Future<void> pausar();

  /// Sigue leyendo donde se pausó.
  Future<void> reanudar();

  /// Deja de leer.
  Future<void> callar();
}

/// Implementación con flutter_tts (motor de voz de Android o iOS).
class VozDispositivo implements Voz {
  /// Crea el servicio.
  VozDispositivo();

  final _tts = FlutterTts();
  bool _listo = false;

  /// Texto que se está leyendo (o pausado): al reanudar se pide el mismo
  /// texto y el motor sigue donde iba; si el motor no sabe pausar, lo
  /// lee otra vez desde el principio del paso, que es lo honesto.
  String? _texto;

  Future<void> _preparar() async {
    if (_listo) return;
    await _tts.setLanguage('es-ES');
    await _tts.setSpeechRate(0.5);
    // El futuro de speak se completa al terminar de leer.
    await _tts.awaitSpeakCompletion(true);
    _listo = true;
  }

  @override
  Future<void> leer(String texto) async {
    _texto = texto;
    try {
      await _preparar();
      await _tts.stop();
      await _tts.speak(texto);
    } on Object {
      // Sin motor de voz instalado: la receta sigue siendo legible.
    }
  }

  @override
  Future<void> pausar() async {
    try {
      await _preparar();
      await _tts.pause();
    } on Object {
      // Si el motor no pausa, al menos calla.
      await callar();
    }
  }

  @override
  Future<void> reanudar() async {
    final texto = _texto;
    if (texto == null) return;
    try {
      await _preparar();
      // Mismo texto: el motor continúa donde se pausó.
      await _tts.speak(texto);
    } on Object {
      // Sin motor de voz: nada que reanudar.
    }
  }

  @override
  Future<void> callar() async {
    _texto = null;
    try {
      await _tts.stop();
    } on Object {
      // Nada que parar.
    }
  }
}

/// Voz del dispositivo; las pruebas la sustituyen.
final vozProvider = Provider<Voz>((ref) => VozDispositivo());
