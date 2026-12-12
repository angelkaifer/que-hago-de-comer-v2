import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Lectura en voz alta con la voz del propio móvil, sin conexión.
abstract interface class Voz {
  /// Lee un texto en español, interrumpiendo lo que estuviera leyendo.
  ///
  /// Args:
  ///   texto: texto a leer.
  Future<void> leer(String texto);

  /// Deja de leer.
  Future<void> callar();
}

/// Implementación con flutter_tts (motor de voz de Android o iOS).
class VozDispositivo implements Voz {
  /// Crea el servicio.
  VozDispositivo();

  final _tts = FlutterTts();
  bool _listo = false;

  Future<void> _preparar() async {
    if (_listo) return;
    await _tts.setLanguage('es-ES');
    await _tts.setSpeechRate(0.5);
    _listo = true;
  }

  @override
  Future<void> leer(String texto) async {
    try {
      await _preparar();
      await _tts.stop();
      await _tts.speak(texto);
    } on Object {
      // Sin motor de voz instalado: la receta sigue siendo legible.
    }
  }

  @override
  Future<void> callar() async {
    try {
      await _tts.stop();
    } on Object {
      // Nada que parar.
    }
  }
}

/// Voz del dispositivo; las pruebas la sustituyen.
final vozProvider = Provider<Voz>((ref) => VozDispositivo());
