import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datos/proveedores.dart';

/// Clave del modo sencillo (`1` activado).
const claveModoSencillo = 'modo_sencillo';

/// Escala de letra mínima en modo sencillo.
const escalaModoSencillo = 1.3;

/// Modo sencillo: letra grande y menos opciones en Hoy.
class ModoSencilloControlador extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async =>
      await ref.read(repositorioAjustesProvider).leer(claveModoSencillo) == '1';

  /// Activa o desactiva el modo sencillo.
  ///
  /// Args:
  ///   activo: nuevo estado.
  Future<void> fijar({required bool activo}) async {
    await ref
        .read(repositorioAjustesProvider)
        .escribir(claveModoSencillo, activo ? '1' : '');
    state = AsyncData(activo);
  }
}

/// Proveedor del modo sencillo.
final modoSencilloProvider =
    AsyncNotifierProvider<ModoSencilloControlador, bool>(
      ModoSencilloControlador.new,
    );
