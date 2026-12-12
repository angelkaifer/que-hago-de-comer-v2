import 'package:wakelock_plus/wakelock_plus.dart';

/// Mantiene la pantalla encendida mientras alguna pantalla lo pida (HU-08).
///
/// Lleva la cuenta de quién lo pide para que cerrar el modo cocina no apague
/// la pantalla si la ficha de la receta sigue abierta debajo.
abstract final class PantallaEncendida {
  static var _peticiones = 0;

  /// Pide que la pantalla no se apague.
  static Future<void> pedir() => _cambiar(1);

  /// Retira una petición; al no quedar ninguna, la pantalla vuelve a apagarse.
  static Future<void> soltar() => _cambiar(-1);

  static Future<void> _cambiar(int delta) async {
    _peticiones = (_peticiones + delta).clamp(0, 1 << 30);
    try {
      await WakelockPlus.toggle(enable: _peticiones > 0);
    } on Object {
      // Sin soporte en la plataforma (p. ej. pruebas): no es imprescindible.
    }
  }
}
