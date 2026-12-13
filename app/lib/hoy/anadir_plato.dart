import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../datos/consultas.dart';
import '../l10n/app_localizations.dart';

/// Hoja para elegir un plato del recetario buscando por su nombre.
///
/// Sirve para añadir un plato en el momento (también al tocar el aviso
/// de la hora de cocinar), para cambiar un plato del menú y para decir
/// qué receta de la app se comió ayer. Devuelve la receta elegida o
/// null si se cierra sin elegir; cerrar no guarda nada.
///
/// Args:
///   context: contexto de la pantalla.
///   titulo: título de la hoja; por defecto, «Añadir un plato».
///
/// Returns:
///   La receta elegida, o null.
Future<Receta?> elegirPlato(BuildContext context, {String? titulo}) =>
    showModalBottomSheet<Receta>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _HojaElegirPlato(titulo: titulo),
    );

class _HojaElegirPlato extends ConsumerStatefulWidget {
  const _HojaElegirPlato({this.titulo});

  final String? titulo;

  @override
  ConsumerState<_HojaElegirPlato> createState() => _HojaElegirPlatoState();
}

class _HojaElegirPlatoState extends ConsumerState<_HojaElegirPlato> {
  String _busqueda = '';

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final recetas = ref.watch(recetasProvider).value ?? const <Receta>[];
    final visibles = [
      for (final r in recetas)
        if (r.coincideConBusqueda(_busqueda)) r,
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.titulo ?? textos.anadirPlato,
              style: tema.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(textos.anadirPlatoDetalle, style: tema.textTheme.bodyMedium),
            const SizedBox(height: 12),
            TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: textos.buscarPlato,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _busqueda = v),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 340),
                child: ListView.builder(
                  itemCount: visibles.length,
                  itemBuilder: (context, i) {
                    final receta = visibles[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(receta.titulo),
                      subtitle: Text(
                        '${receta.grupo.etiqueta} · '
                        '${textos.minutos(receta.minutos)}',
                      ),
                      trailing: const Icon(Icons.add_circle_outline),
                      onTap: () => Navigator.pop(context, receta),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
