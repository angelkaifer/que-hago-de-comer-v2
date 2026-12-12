import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datos/proveedores.dart';

/// Módulos que acompañan a «Hoy» sin formar parte de la promesa.
///
/// Están congelados: no crecen hasta que familias reales los pidan, y
/// apagarlos deja la app completa (comensales, tres ideas con su motivo,
/// recetario y asistente de cocina).
enum ModuloOpcional {
  /// Despensa y lista de la compra.
  despensa('modulo_despensa'),

  /// Restos que sobran y su aprovechamiento.
  restos('modulo_restos'),

  /// Gasto mensual de la compra.
  gasto('modulo_gasto'),

  /// Lectura de tickets de compra.
  tickets('modulo_tickets');

  const ModuloOpcional(this.clave);

  /// Clave del ajuste (`1` encendido, `0` apagado).
  final String clave;
}

/// Estado de los módulos opcionales; encendidos hasta que se apagan.
class ModulosOpcionalesControlador
    extends AsyncNotifier<Map<ModuloOpcional, bool>> {
  @override
  Future<Map<ModuloOpcional, bool>> build() async {
    final ajustes = ref.read(repositorioAjustesProvider);
    return {
      for (final modulo in ModuloOpcional.values)
        modulo: await ajustes.leer(modulo.clave) != '0',
    };
  }

  /// Enciende o apaga un módulo sin borrar sus datos.
  ///
  /// Args:
  ///   modulo: módulo que cambia.
  ///   activo: nuevo estado.
  Future<void> fijar(ModuloOpcional modulo, {required bool activo}) async {
    await ref
        .read(repositorioAjustesProvider)
        .escribir(modulo.clave, activo ? '1' : '0');
    state = AsyncData({...?state.value, modulo: activo});
  }
}

/// Proveedor de los módulos opcionales.
final modulosOpcionalesProvider =
    AsyncNotifierProvider<
      ModulosOpcionalesControlador,
      Map<ModuloOpcional, bool>
    >(ModulosOpcionalesControlador.new);

/// Si un módulo opcional está encendido (sí mientras se lee el ajuste).
///
/// Args:
///   ref: referencia de Riverpod de quien pregunta.
///   modulo: módulo consultado.
///
/// Returns:
///   true si está encendido o aún no se sabe.
bool moduloActivo(WidgetRef ref, ModuloOpcional modulo) =>
    ref.watch(modulosOpcionalesProvider).value?[modulo] ?? true;
