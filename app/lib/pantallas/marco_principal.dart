import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Marco con las cinco pestañas: Recetario, Dietas, Ideas de hoy en
/// el centro, Despensa y Casa.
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
          // Icono centrado en su hueco y etiqueta centrada bajo él:
          // cada pestaña ocupa un quinto exacto de la barra. Ideas
          // de hoy va en el centro, como eligió Angel (L1a).
          _pestana(
            Icons.menu_book_outlined,
            Icons.menu_book,
            textos.navRecetario,
          ),
          _pestana(
            Icons.restaurant_menu_outlined,
            Icons.restaurant_menu,
            'Dietas',
          ),
          _pestana(Icons.restaurant_outlined, Icons.restaurant, textos.navHoy),
          _pestana(Icons.kitchen_outlined, Icons.kitchen, textos.navDespensa),
          _pestana(Icons.home_outlined, Icons.home, textos.navCasa),
        ],
      ),
    );
  }
}

/// Una pestaña con el icono centrado sobre su etiqueta.
NavigationDestination _pestana(IconData icono, IconData elegido, String texto) {
  return NavigationDestination(
    icon: SizedBox(width: 64, child: Icon(icono)),
    selectedIcon: SizedBox(width: 64, child: Icon(elegido)),
    label: texto,
  );
}
