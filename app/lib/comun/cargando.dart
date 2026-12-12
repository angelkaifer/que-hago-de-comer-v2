import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Pinta un valor asíncrono con indicador de carga y mensaje de error.
class Cargando<T> extends StatelessWidget {
  /// Crea el envoltorio.
  ///
  /// Args:
  ///   valor: valor de un proveedor asíncrono.
  ///   datos: qué pintar cuando hay datos.
  const Cargando({required this.valor, required this.datos, super.key});

  /// Valor observado.
  final AsyncValue<T> valor;

  /// Constructor de la vista con datos.
  final Widget Function(T datos) datos;

  @override
  Widget build(BuildContext context) => switch (valor) {
    AsyncData(:final value) => datos(value),
    AsyncError(:final error) => Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text('$error', textAlign: TextAlign.center),
      ),
    ),
    _ => const Center(child: CircularProgressIndicator()),
  };
}

/// Cabecera de bloque dentro de una pantalla.
class TituloBloque extends StatelessWidget {
  /// Crea la cabecera.
  ///
  /// Args:
  ///   texto: título del bloque.
  const TituloBloque(this.texto, {super.key});

  /// Título.
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Semantics(
      header: true,
      child: Text(texto, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}
