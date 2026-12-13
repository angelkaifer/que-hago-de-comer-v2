import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../ajustes/modulos_opcionales.dart';
import '../comun/cargando.dart';
import '../datos/consultas.dart';
import '../l10n/app_localizations.dart';

/// Entrada grande y clara a una sección, con su explicación en una frase.
class _Entrada extends StatelessWidget {
  const _Entrada({
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.ruta,
  });

  final IconData icono;
  final String titulo;
  final String detalle;
  final String ruta;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(
      minTileHeight: 72,
      leading: Icon(icono, size: 28),
      title: Text(
        titulo,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(detalle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(ruta),
    ),
  );
}

/// Botón de ajustes de arriba, común a las pestañas.
class BotonAjustes extends StatelessWidget {
  /// Crea el botón.
  const BotonAjustes({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: Textos.of(context).ajustes,
    onPressed: () => context.push('/ajustes'),
    icon: const Icon(Icons.settings_outlined),
  );
}

/// Pestaña Cocina: elegir plato para cocinarlo paso a paso y, si el módulo
/// está encendido, la despensa. Apagado el módulo, ni se nombra: la app
/// sigue completa.
class CocinaPantalla extends ConsumerWidget {
  /// Crea la pestaña Cocina.
  const CocinaPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final ultimas = ref.watch(historialProvider(30)).value ?? const [];
    final vistas = <int>{};
    final recientes = [
      for (final e in ultimas)
        if (vistas.add(e.comida.recetaId)) e,
    ].take(5).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(textos.navCocina),
        actions: const [BotonAjustes()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(textos.cocinaDetalle, style: tema.textTheme.bodyLarge),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: () => context.go('/recetario'),
            icon: const Icon(Icons.menu_book_outlined),
            label: Text(textos.cocinaElegir),
          ),
          if (moduloActivo(ref, ModuloOpcional.despensa)) ...[
            const SizedBox(height: 20),
            _Entrada(
              icono: Icons.kitchen_outlined,
              titulo: textos.navDespensa,
              detalle: textos.cocinaDespensaDetalle,
              ruta: '/despensa',
            ),
          ],
          if (recientes.isNotEmpty) ...[
            TituloBloque(textos.cocinaUltimas),
            for (final e in recientes)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.restaurant_outlined),
                title: Text(e.titulo),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/receta/${e.comida.recetaId}'),
              ),
          ],
        ],
      ),
    );
  }
}

/// Pestaña Casa: la familia (comensales), el historial y lo aprendido,
/// que se puede corregir. Los ajustes van arriba.
class CasaPantalla extends ConsumerWidget {
  /// Crea la pestaña Casa.
  const CasaPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(textos.navCasa),
        actions: const [BotonAjustes()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(textos.casaDetalle, style: tema.textTheme.bodyLarge),
          const SizedBox(height: 16),
          _Entrada(
            icono: Icons.people_outline,
            titulo: textos.navComensales,
            detalle: textos.casaComensalesDetalle,
            ruta: '/comensales',
          ),
          _Entrada(
            icono: Icons.history,
            titulo: textos.navHistorial,
            detalle: textos.casaHistorialDetalle,
            ruta: '/historial',
          ),
          _Entrada(
            icono: Icons.favorite_outline,
            titulo: textos.loAprendido,
            detalle: textos.loAprendidoDetalle,
            ruta: '/aprendido',
          ),
          _Entrada(
            icono: Icons.settings_outlined,
            titulo: textos.ajustes,
            detalle: textos.confianzaIdeas,
            ruta: '/ajustes',
          ),
        ],
      ),
    );
  }
}
