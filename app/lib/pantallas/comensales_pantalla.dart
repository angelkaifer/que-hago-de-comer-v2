import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/cargando.dart';
import '../comun/estado_vacio.dart';
import '../comun/textos_dominio.dart';
import '../datos/consultas.dart';
import '../l10n/app_localizations.dart';

/// Lista de comensales con su resumen de alergias y dietas.
class ComensalesPantalla extends ConsumerWidget {
  /// Crea la pantalla.
  const ComensalesPantalla({super.key});

  /// Resumen de una línea: alergias y dietas, o que no tiene.
  ///
  /// Args:
  ///   textos: textos de la app.
  ///   c: comensal.
  ///
  /// Returns:
  ///   El resumen.
  static String resumen(Textos textos, Comensal c) {
    final partes = [
      if (!c.activo) textos.inactivo,
      if (c.tieneAlergias) listaAlergenos(textos, c.alergenos),
      for (final d in c.dietas)
        '${d.tipo.etiqueta} (${d.flexibilidad == Flexibilidad.estricta ? textos.estricta : textos.flexible})'
            .toLowerCase(),
    ];
    return partes.isEmpty ? textos.sinAlergiasNiDietas : partes.join(' · ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/casa'),
        ),
        title: Text(textos.navComensales),
      ),
      floatingActionButton: FloatingActionButton.extended(
        // Las pestañas siguen vivas a la vez: sin héroe para no repetir
        // la etiqueta al abrir otra pantalla.
        heroTag: null,
        onPressed: () => context.push('/comensales/nuevo'),
        icon: const Icon(Icons.person_add_alt),
        label: Text(textos.nuevoComensal),
      ),
      body: Cargando(
        valor: ref.watch(comensalesTodosProvider),
        datos: (comensales) => comensales.isEmpty
            ? ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  EstadoVacio(
                    icono: Icons.people_outline,
                    texto: textos.comensalesVacio,
                  ),
                  Center(
                    child: FilledButton(
                      onPressed: () => context.push('/bienvenida'),
                      child: Text(textos.empezar),
                    ),
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.only(bottom: 88),
                children: [
                  for (final c in comensales)
                    ListTile(
                      leading: CircleAvatar(
                        child: Text(c.nombre.characters.first.toUpperCase()),
                      ),
                      title: Text(c.nombre),
                      subtitle: Text(resumen(textos, c)),
                      onTap: () => context.push('/comensales/${c.id}'),
                    ),
                ],
              ),
      ),
    );
  }
}
