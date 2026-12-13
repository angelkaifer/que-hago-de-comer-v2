import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../datos/proveedores.dart';

/// Nombre visible del bloque de fuegos, horno, tiempos y horas de
/// comida y cena: «Tu cocina» solo cubría los fuegos y el horno.
const tituloCocinaHorarios = 'Tu cocina y tus horarios';

/// Qué se pregunta en ese bloque y para qué sirve, en llano.
const ayudaCocinaHorarios =
    'Tus fuegos y tu horno sirven para repartir los pasos al cocinar. '
    'El tiempo que sueles tener ayuda a proponerte platos que te dé '
    'tiempo a hacer, y la hora a la que soléis comer y cenar ayuda a '
    'la app a saber qué toca en cada momento del día.';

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
