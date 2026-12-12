import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/proveedores.dart';

/// Clave del ajuste de tema en la base de datos.
const claveTema = 'tema';

/// Tema elegido por el usuario en Ajustes.
enum PreferenciaTema {
  /// Sigue el tema claro u oscuro del sistema (valor por defecto).
  sistema,

  /// Siempre oscuro.
  oscuro,

  /// Siempre claro.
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
    PreferenciaTema.oscuro => ThemeMode.dark,
    PreferenciaTema.claro => ThemeMode.light,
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
