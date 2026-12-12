import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../hoy/peticion.dart';

/// Clave del ajuste con el id del comensal que suele cocinar.
const claveCocinero = 'cocinero';

/// Quién cocina: id del comensal elegido, o null si no se ha elegido.
class CocineroControlador extends AsyncNotifier<int?> {
  @override
  Future<int?> build() async => int.tryParse(
    await ref.read(repositorioAjustesProvider).leer(claveCocinero) ?? '',
  );

  /// Guarda quién cocina.
  ///
  /// Args:
  ///   id: id del comensal.
  Future<void> elegir(int id) async {
    state = AsyncData(id);
    await ref.read(repositorioAjustesProvider).escribir(claveCocinero, '$id');
  }
}

/// Proveedor de quién cocina.
final cocineroProvider = AsyncNotifierProvider<CocineroControlador, int?>(
  CocineroControlador.new,
);

/// Comensal que cocina: el elegido o, si no hay, el único con nivel de
/// cocina; null si no se sabe.
final quienCocinaProvider = Provider<Comensal?>((ref) {
  final comensales = ref.watch(comensalesProvider).value ?? const [];
  final id = ref.watch(cocineroProvider).value;
  for (final c in comensales) {
    if (c.id == id) return c;
  }
  final conNivel = [
    for (final c in comensales)
      if (c.nivelCocina != null) c,
  ];
  return conNivel.length == 1 ? conNivel.single : null;
});

/// Nivel de las recetas: el de quien cocina o, si no se sabe, normal.
final nivelCocinaProvider = Provider<NivelCocina>(
  (ref) => ref.watch(quienCocinaProvider)?.nivelCocina ?? NivelCocina.normal,
);

/// Pasos de una receta tal como se muestran: por nivel si tiene guion y,
/// si en la mesa hay alergias, con el paso previo de higiene.
///
/// Args:
///   receta: receta a cocinar.
///   nivel: nivel de quien cocina.
///   alergias: alergias de quienes comen.
///
/// Returns:
///   Los pasos en orden.
List<PasoVisible> pasosAMostrar(
  Receta receta,
  NivelCocina nivel,
  Set<Alergeno> alergias,
) => [
  ?pasoAlergias(alergias, receta.alergenos),
  ...switch (receta.guion) {
    final g? => pasosParaNivel(g, nivel),
    null => pasosSencillos(receta.pasos),
  },
];

/// Alergias de quienes comen hoy.
final alergiasMesaProvider = Provider<Set<Alergeno>>((ref) {
  final presentes = ref.watch(presentesProvider);
  return {
    for (final c
        in ref.watch(comensalesTodosProvider).value ?? const <Comensal>[])
      if (presentes.contains(c.id)) ...c.alergenos,
  };
});
