import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../datos/proveedores.dart';

/// Clave de los fuegos y el horno (`fuegos,horno`, p. ej. `4,1`).
const claveCocina = 'cocina';

/// Lo que hay en la cocina de quien cocina: fuegos y horno.
class CocinaControlador extends AsyncNotifier<Cocina> {
  @override
  Future<Cocina> build() async =>
      leerCocina(await ref.read(repositorioAjustesProvider).leer(claveCocina));

  /// Guarda los fuegos y el horno.
  ///
  /// Args:
  ///   cocina: nueva cocina.
  Future<void> fijar(Cocina cocina) async {
    await ref
        .read(repositorioAjustesProvider)
        .escribir(claveCocina, '${cocina.fuegos},${cocina.horno ? 1 : 0}');
    state = AsyncData(cocina);
  }
}

/// Interpreta el ajuste guardado; sin ajuste, 4 fuegos y horno.
///
/// Args:
///   texto: valor guardado, o null.
///
/// Returns:
///   La cocina.
Cocina leerCocina(String? texto) {
  final partes = (texto ?? '').split(',');
  final fuegos = int.tryParse(partes.first);
  return Cocina(
    fuegos: fuegos == null ? 4 : fuegos.clamp(1, 6),
    horno: partes.length < 2 || partes[1] != '0',
  );
}

/// Proveedor de la cocina.
final cocinaProvider = AsyncNotifierProvider<CocinaControlador, Cocina>(
  CocinaControlador.new,
);
