import 'dart:io';

import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:nucleo/nucleo.dart';

/// Traductor del móvil con ML Kit: identifica el idioma y traduce en el
/// propio teléfono. El texto nunca sale del móvil; la primera vez que hace
/// falta un idioma se descarga su modelo (unos 30 MB) y luego funciona sin
/// conexión.
class TraductorMlKit implements Traductor {
  /// Crea el traductor.
  TraductorMlKit();

  final _modelos = OnDeviceTranslatorModelManager();

  @override
  Future<String?> identificar(String texto) async {
    final identificador = LanguageIdentifier(confidenceThreshold: 0.5);
    try {
      final codigo = await identificador.identifyLanguage(texto);
      return codigo == 'und' ? null : codigo;
    } on Object {
      return null;
    } finally {
      await identificador.close();
    }
  }

  @override
  Future<List<String>?> traducir(
    List<String> frases, {
    required String de,
    required String a,
  }) async {
    TranslateLanguage? idioma(String codigo) =>
        TranslateLanguage.values.where((l) => l.bcpCode == codigo).firstOrNull;
    final origen = idioma(de);
    final destino = idioma(a);
    if (origen == null || destino == null) return null;
    try {
      for (final idioma in [origen, destino]) {
        if (!await _modelos.isModelDownloaded(idioma.bcpCode) &&
            !await _modelos.downloadModel(
              idioma.bcpCode,
              isWifiRequired: false,
            )) {
          return null;
        }
      }
    } on Object {
      // Sin conexión para bajar el modelo: queda el vocabulario.
      return null;
    }
    final traductor = OnDeviceTranslator(
      sourceLanguage: origen,
      targetLanguage: destino,
    );
    try {
      return [for (final f in frases) await traductor.translateText(f)];
    } on Object {
      return null;
    } finally {
      await traductor.close();
    }
  }
}

/// Traductor de la plataforma: ML Kit en Android e iOS; en el resto
/// (escritorio, pruebas) no hay y se usa solo el vocabulario.
///
/// Returns:
///   El traductor, o null.
Traductor? traductorDePlataforma() =>
    Platform.isAndroid || Platform.isIOS ? TraductorMlKit() : null;
