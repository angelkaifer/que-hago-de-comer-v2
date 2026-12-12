import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../ajustes/modulos_opcionales.dart';
import '../l10n/app_localizations.dart';

/// Rama de go_router que abre cada botón de la barra, de izquierda a
/// derecha: «Hoy», la función principal, va en el centro.
const _ramaDeBoton = [1, 2, 0, 3, 4];

/// Marco con la barra inferior de navegación entre las cinco secciones.
class MarcoPrincipal extends ConsumerWidget {
  /// Crea el marco alrededor de la rama activa.
  const MarcoPrincipal({required this.navegacion, super.key});

  /// Estado de las ramas de navegación que gestiona go_router.
  final StatefulNavigationShell navegacion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    // Sin despensa, la barra se queda en cuatro: Hoy sigue en el centro
    // de la promesa y nada parece incompleto.
    final conDespensa = moduloActivo(ref, ModuloOpcional.despensa);
    final botones = conDespensa ? _ramaDeBoton : const [1, 0, 3, 4];
    return Scaffold(
      body: navegacion,
      bottomNavigationBar: NavigationBar(
        selectedIndex: botones.indexOf(navegacion.currentIndex),
        onDestinationSelected: (boton) {
          final rama = botones[boton];
          navegacion.goBranch(
            rama,
            initialLocation: rama == navegacion.currentIndex,
          );
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book),
            label: textos.navRecetario,
          ),
          if (conDespensa)
            NavigationDestination(
              icon: const Icon(Icons.kitchen_outlined),
              selectedIcon: const Icon(Icons.kitchen),
              label: textos.navDespensa,
            ),
          NavigationDestination(
            icon: const Icon(Icons.restaurant_outlined),
            selectedIcon: const Icon(Icons.restaurant),
            label: textos.navHoy,
          ),
          NavigationDestination(
            icon: const Icon(Icons.people_outline),
            selectedIcon: const Icon(Icons.people),
            label: textos.navComensales,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history),
            label: textos.navHistorial,
          ),
        ],
      ),
    );
  }
}
