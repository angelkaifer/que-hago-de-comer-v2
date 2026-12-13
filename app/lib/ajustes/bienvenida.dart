import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datos/proveedores.dart';

/// Clave de la bienvenida ya hecha o saltada (`1` sí).
const claveBienvenidaHecha = 'bienvenida_hecha';

/// Si la bienvenida (nombres, alergias y tarjetas) ya se hizo o se saltó.
///
/// Sin este ajuste, Hoy la abre sola al arrancar: sin comensales empieza
/// por los nombres y con comensales ya creados va directa a las tarjetas.
/// Saltarla también la marca, para no insistir en cada arranque.
class BienvenidaHechaControlador extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async =>
      await ref.read(repositorioAjustesProvider).leer(claveBienvenidaHecha) ==
      '1';

  /// Marca la bienvenida como hecha o saltada.
  Future<void> marcarHecha() async {
    await ref
        .read(repositorioAjustesProvider)
        .escribir(claveBienvenidaHecha, '1');
    state = const AsyncData(true);
  }
}

/// Proveedor de la bienvenida ya hecha o saltada.
final bienvenidaHechaProvider =
    AsyncNotifierProvider<BienvenidaHechaControlador, bool>(
      BienvenidaHechaControlador.new,
    );
