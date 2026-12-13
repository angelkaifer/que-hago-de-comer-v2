import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Marco con las cuatro pestañas: Ideas de hoy, Recetario, Despensa y Casa.
///
/// Los ajustes van arriba (en Ideas de hoy y en Casa), no en la barra: la barra es
/// para lo de cada día. La tercera pestaña es la despensa, tal cual: elegir
/// plato es del recetario y lo último comido, del historial. Comensales e
/// historial viven dentro de Casa, sin pestaña propia.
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
          const NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: 'Dietas',
          ),
          NavigationDestination(
            icon: const Icon(Icons.kitchen_outlined),
            selectedIcon: const Icon(Icons.kitchen),
            label: textos.navDespensa,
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
