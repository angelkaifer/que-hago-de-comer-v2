import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/proveedores.dart';

/// Clave del ajuste de tema en la base de datos.
const claveTema = 'tema';

/// Hora a la que el tema automático pasa a oscuro («Noche en la
/// cocina»): a las 20:00 ya se cena y la cocina pide luz suave.
const horaOscuroAutomatico = 20;

/// Hora a la que el tema automático vuelve a claro: a las 07:00 empieza
/// el día en la mayoría de casas.
const horaClaroAutomatico = 7;

/// Indica si a esa hora toca oscuro en automático (20:00–07:00).
///
/// Args:
///   ahora: momento local.
///
/// Returns:
///   true entre las 20:00 y las 07:00.
bool esNocheAutomatica(DateTime ahora) =>
    ahora.hour >= horaOscuroAutomatico || ahora.hour < horaClaroAutomatico;

/// Cuándo cambia el tema automático la próxima vez.
///
/// Args:
///   ahora: momento local.
///
/// Returns:
///   El próximo 20:00 o 07:00, lo que toque antes.
DateTime proximoCambioTemaAutomatico(DateTime ahora) {
  final hoyOscuro = DateTime(
    ahora.year,
    ahora.month,
    ahora.day,
    horaOscuroAutomatico,
  );
  final hoyClaro = DateTime(
    ahora.year,
    ahora.month,
    ahora.day,
    horaClaroAutomatico,
  );
  if (ahora.isBefore(hoyClaro)) return hoyClaro;
  if (ahora.isBefore(hoyOscuro)) return hoyOscuro;
  return hoyClaro.add(const Duration(days: 1));
}

/// Tema elegido por el usuario en Ajustes.
enum PreferenciaTema {
  /// Sigue el tema claro u oscuro del sistema (valor por defecto).
  sistema,

  /// Claro de día y oscuro («Noche en la cocina») de 20:00 a 07:00,
  /// según la hora local del móvil.
  automatico,

  /// Siempre oscuro: «Noche en la cocina».
  oscuro,

  /// Siempre claro: «Clara y directa».
  claro;

  /// Interpreta el valor guardado.
  ///
  /// Args:
  ///   valor: nombre guardado, o null si nunca se eligió.
  ///
  /// Returns:
  ///   La preferencia; [sistema] si el valor falta o no se reconoce.
  static PreferenciaTema desde(String? valor) => PreferenciaTema.values
      .firstWhere((p) => p.name == valor, orElse: () => sistema);

  /// Modo de tema de Flutter que corresponde a la preferencia.
  ThemeMode get modo => switch (this) {
    PreferenciaTema.sistema => ThemeMode.system,
    // Sin hora a mano, automático se resuelve en [modoEn].
    PreferenciaTema.automatico => ThemeMode.system,
    PreferenciaTema.oscuro => ThemeMode.dark,
    PreferenciaTema.claro => ThemeMode.light,
  };

  /// Modo de tema a una hora local concreta.
  ///
  /// Args:
  ///   ahora: momento local.
  ///
  /// Returns:
  ///   En automático, oscuro de 20:00 a 07:00 y claro el resto del día;
  ///   en el resto de preferencias, su modo fijo.
  ThemeMode modoEn(DateTime ahora) => switch (this) {
    PreferenciaTema.automatico =>
      esNocheAutomatica(ahora) ? ThemeMode.dark : ThemeMode.light,
    _ => modo,
  };
}

/// Preferencia leída al arrancar, antes de pintar el primer fotograma.
final preferenciaTemaInicialProvider = Provider<PreferenciaTema>(
  (ref) => PreferenciaTema.sistema,
);

/// Preferencia de tema: arranca con la guardada y guarda cada cambio.
class PreferenciaTemaControlador extends Notifier<PreferenciaTema> {
  @override
  PreferenciaTema build() => ref.read(preferenciaTemaInicialProvider);

  /// Cambia el tema de la app y lo recuerda.
  ///
  /// Args:
  ///   preferencia: nuevo tema elegido.
  Future<void> elegir(PreferenciaTema preferencia) async {
    state = preferencia;
    await ref
        .read(repositorioAjustesProvider)
        .escribir(claveTema, preferencia.name);
  }
}

/// Proveedor de la preferencia de tema.
final preferenciaTemaProvider =
    NotifierProvider<PreferenciaTemaControlador, PreferenciaTema>(
      PreferenciaTemaControlador.new,
    );
