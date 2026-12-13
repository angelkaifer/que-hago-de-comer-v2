import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Marco con las cuatro pestañas: Ideas de hoy, Recetario, Cocina y Casa.
///
/// Los ajustes van arriba (en Ideas de hoy y en Casa), no en la barra: la barra es
/// para lo de cada día. Despensa, comensales e historial viven dentro de
/// Cocina y Casa, sin pestaña propia.
class MarcoPrincipal extends ConsumerWidget {
  /// Crea el marco alrededor de la rama activa.
  const MarcoPrincipal({required this.navegacion, super.key});

  /// Estado de las ramas de navegación que gestiona go_router.
  final StatefulNavigationShell navegacion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    return Scaffold(
      body: navegacion,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navegacion.currentIndex,
        onDestinationSelected: (rama) => navegacion.goBranch(
          rama,
          initialLocation: rama == navegacion.currentIndex,
        ),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.restaurant_outlined),
            selectedIcon: const Icon(Icons.restaurant),
            label: textos.navHoy,
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book),
            label: textos.navRecetario,
          ),
          NavigationDestination(
            icon: const Icon(Icons.soup_kitchen_outlined),
            selectedIcon: const Icon(Icons.soup_kitchen),
            label: textos.navCocina,
          ),
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: textos.navCasa,
          ),
        ],
      ),
    );
  }
}
