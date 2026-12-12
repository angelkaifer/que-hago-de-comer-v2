import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../datos/proveedores.dart';

/// Claves de los ajustes de variedad.
const claveDiasPlato = 'dias_plato';

/// Clave de los días antes de repetir grupo.
const claveDiasGrupo = 'dias_grupo';

/// Días antes de repetir plato y grupo (HU-17).
typedef Variedad = ({int plato, int grupo});

/// Variedad guardada; por defecto, la del PRD (7 y 2 días).
class VariedadControlador extends AsyncNotifier<Variedad> {
  @override
  Future<Variedad> build() async {
    final ajustes = ref.read(repositorioAjustesProvider);
    int leer(String? v, int porDefecto) => int.tryParse(v ?? '') ?? porDefecto;
    return (
      plato: leer(
        await ajustes.leer(claveDiasPlato),
        Pesos.porDefecto.diasPlatoReciente,
      ),
      grupo: leer(
        await ajustes.leer(claveDiasGrupo),
        Pesos.porDefecto.diasGrupoRepetido,
      ),
    );
  }

  /// Guarda la variedad.
  ///
  /// Args:
  ///   variedad: días de plato y de grupo (0 a 30).
  ///
  /// Throws:
  ///   ErrorDominio: si algún valor está fuera de rango.
  Future<void> guardar(Variedad variedad) async {
    Pesos.porDefecto.conDias(plato: variedad.plato, grupo: variedad.grupo);
    state = AsyncData(variedad);
    final ajustes = ref.read(repositorioAjustesProvider);
    await ajustes.escribir(claveDiasPlato, '${variedad.plato}');
    await ajustes.escribir(claveDiasGrupo, '${variedad.grupo}');
  }
}

/// Proveedor de la variedad.
final variedadProvider = AsyncNotifierProvider<VariedadControlador, Variedad>(
  VariedadControlador.new,
);

/// Pesos del motor con la variedad elegida.
final pesosProvider = Provider<Pesos>((ref) {
  final v = ref.watch(variedadProvider).value;
  return v == null
      ? Pesos.porDefecto
      : Pesos.porDefecto.conDias(plato: v.plato, grupo: v.grupo);
});
