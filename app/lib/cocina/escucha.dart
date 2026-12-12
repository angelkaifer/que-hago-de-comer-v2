import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Resultado de escuchar una orden.
enum FalloEscucha {
  /// No hay permiso de micrófono.
  sinPermiso,

  /// El móvil no reconoce voz en español sin conexión.
  noDisponible,

  /// No se ha oído nada.
  silencio,
}

/// Escucha una frase corta con el reconocimiento de voz del propio móvil.
abstract interface class Escucha {
  /// Escucha una sola frase.
  ///
  /// Returns:
  ///   El texto oído, o el motivo por el que no se pudo.
  Future<(String?, FalloEscucha?)> escuchar();

  /// Deja de escuchar.
  Future<void> parar();
}

/// Implementación con speech_to_text, solo en el dispositivo.
///
/// Se pide reconocimiento sin conexión: la voz no sale del móvil. Si el
/// móvil no tiene el idioma español descargado, se avisa en lugar de usar
/// un servicio en la nube.
class EscuchaDispositivo implements Escucha {
  final _stt = SpeechToText();
  bool? _listo;
  String? _error;
  String? _parcial;
  String? _locale;
  Completer<String?>? _hecho;

  @override
  Future<(String?, FalloEscucha?)> escuchar() async {
    try {
      _listo ??= await _stt.initialize(
        onError: (e) => _error = e.errorMsg,
        onStatus: (estado) {
          // Algunos motores terminan sin enviar un resultado «final»: al
          // dejar de escuchar se da por buena la última frase parcial.
          if ((estado == SpeechToText.doneStatus ||
                  estado == SpeechToText.notListeningStatus) &&
              !(_hecho?.isCompleted ?? true)) {
            Future<void>.delayed(const Duration(milliseconds: 400), () {
              if (!(_hecho?.isCompleted ?? true)) _hecho!.complete(_parcial);
            });
          }
        },
      );
      _error = null;
      _parcial = null;
      if (_listo != true) return (null, FalloEscucha.sinPermiso);
      final hecho = _hecho = Completer<String?>();
      await _stt.listen(
        onResult: (r) {
          if (r.recognizedWords.trim().isNotEmpty) _parcial = r.recognizedWords;
          if (r.finalResult && !hecho.isCompleted) {
            hecho.complete(r.recognizedWords);
          }
        },
        listenOptions: SpeechListenOptions(
          localeId: await _idioma(),
          onDevice: true,
          partialResults: true,
          listenFor: const Duration(seconds: 8),
          pauseFor: const Duration(seconds: 3),
          cancelOnError: true,
        ),
      );
      final texto = await hecho.future.timeout(
        const Duration(seconds: 12),
        onTimeout: () => _parcial,
      );
      if (texto == null || texto.trim().isEmpty) {
        final e = _error ?? '';
        final noHay =
            e.contains('language') ||
            e.contains('network') ||
            e.contains('server');
        return (
          null,
          noHay ? FalloEscucha.noDisponible : FalloEscucha.silencio,
        );
      }
      return (texto, null);
    } on Object {
      return (null, FalloEscucha.noDisponible);
    }
  }

  /// Idioma de reconocimiento: español de España si el móvil lo tiene;
  /// si no, la primera variante de español disponible.
  Future<String> _idioma() async {
    if (_locale != null) return _locale!;
    var elegido = 'es_ES';
    try {
      final ids = [for (final l in await _stt.locales()) l.localeId];
      String? norma(String id) => id.replaceAll('-', '_');
      if (!ids.map(norma).contains('es_ES')) {
        final es = ids.where((i) => i.toLowerCase().startsWith('es'));
        if (es.isNotEmpty) elegido = es.first;
      } else {
        elegido = ids.firstWhere((i) => norma(i) == 'es_ES');
      }
    } on Object {
      // Sin lista de idiomas: se usa es_ES.
    }
    return _locale = elegido;
  }

  @override
  Future<void> parar() async {
    try {
      await _stt.stop();
    } on Object {
      // Nada que parar.
    }
  }
}

/// Reconocimiento de voz; las pruebas lo sustituyen.
final escuchaProvider = Provider<Escucha>((ref) => EscuchaDispositivo());
