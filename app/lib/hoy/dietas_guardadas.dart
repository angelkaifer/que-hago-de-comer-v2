import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../datos/proveedores.dart';

/// Clave de las dietas creadas por la familia (JSON de [DietaPropia]).
const claveDietasPropias = 'dietas_propias';

/// Clave de la dieta (patrón) que sigue cada comensal (JSON id→patrón).
const claveDietaPorComensal = 'dieta_por_comensal';

/// Lee las dietas propias guardadas; una lista dañada da lista vacía.
List<DietaPropia> leerDietasPropias(String? guardado) {
  if (guardado == null || guardado.isEmpty) return const [];
  try {
    return [
      for (final d in jsonDecode(guardado) as List<Object?>)
        ?DietaPropia.desde(d! as Map<String, Object?>),
    ];
  } on Object {
    return const [];
  }
}

/// Lee la dieta (patrón) de cada comensal.
Map<int, PatronAlimentario> leerDietaPorComensal(String? guardado) {
  if (guardado == null || guardado.isEmpty) return const {};
  try {
    final mapa = jsonDecode(guardado) as Map<String, Object?>;
    return {
      for (final e in mapa.entries)
        ?int.tryParse(e.key): PatronAlimentario.desde(e.value as String?),
    };
  } on Object {
    return const {};
  }
}

/// Dietas propias de la familia, para ideas, menú y avisos.
final dietasPropiasProvider = FutureProvider<List<DietaPropia>>(
  (ref) async => leerDietasPropias(
    await ref.watch(repositorioAjustesProvider).leer(claveDietasPropias),
  ),
);

/// Dieta (patrón) que sigue cada comensal, por id.
final dietaPorComensalProvider = FutureProvider<Map<int, PatronAlimentario>>(
  (ref) async => leerDietaPorComensal(
    await ref.watch(repositorioAjustesProvider).leer(claveDietaPorComensal),
  ),
);

/// Guarda las dietas propias y refresca quien las lee.
Future<void> guardarDietasPropias(
  WidgetRef ref,
  List<DietaPropia> dietas,
) async {
  await ref
      .read(repositorioAjustesProvider)
      .escribir(
        claveDietasPropias,
        jsonEncode([for (final d in dietas) d.aDatos()]),
      );
  ref.invalidate(dietasPropiasProvider);
}

/// Guarda la dieta (patrón) de cada comensal y refresca quien la lee.
Future<void> guardarDietaPorComensal(
  WidgetRef ref,
  Map<int, PatronAlimentario> dietas,
) async {
  await ref
      .read(repositorioAjustesProvider)
      .escribir(
        claveDietaPorComensal,
        jsonEncode({for (final e in dietas.entries) '${e.key}': e.value.name}),
      );
  ref.invalidate(dietaPorComensalProvider);
}
