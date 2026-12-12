import 'dart:async';

import 'package:flutter/services.dart';

/// Texto compartido desde otras apps (Android, ACTION_SEND).
///
/// En iOS no hay extensión de compartir: el enlace se pega en Importar.
class CanalCompartir {
  /// Crea el canal y empieza a escuchar textos nuevos.
  CanalCompartir() {
    _canal.setMethodCallHandler((llamada) async {
      if (llamada.method == 'compartido' && llamada.arguments is String) {
        _textos.add(llamada.arguments as String);
      }
    });
  }

  static const _canal = MethodChannel('quehagodecomer/compartir');
  final _textos = StreamController<String>.broadcast();

  /// Textos compartidos mientras la app está abierta.
  Stream<String> get textos => _textos.stream;

  /// Texto con el que se abrió la app, si se abrió compartiendo.
  ///
  /// Returns:
  ///   El texto, o null (también en plataformas sin canal).
  Future<String?> pendiente() async {
    try {
      return await _canal.invokeMethod<String>('pendiente');
    } on MissingPluginException {
      return null;
    }
  }

  /// Deja de escuchar.
  Future<void> cerrar() async {
    _canal.setMethodCallHandler(null);
    await _textos.close();
  }
}
