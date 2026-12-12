import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/reloj.dart';
import '../datos/consultas.dart';
import '../l10n/app_localizations.dart';
import 'restos.dart';
import 'restos_vistas.dart' show textoEuros;

/// Días de historial que hacen falta para comparar con el mes anterior.
const diasResumenMes = 62;

/// Resumen del mes en Avisos: variedad, racha, plato estrella y lo que se
/// aprovechó. Pensado para dar ganas de seguir apuntando.
class ResumenMesTarjeta extends ConsumerWidget {
  /// Crea la tarjeta.
  const ResumenMesTarjeta({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final hoy = Dia.de(ref.watch(relojProvider).ahora());
    final historial = ref.watch(historialProvider(diasResumenMes)).value;
    final restos = ref.watch(restosProvider).value;
    final recetas = ref.watch(recetasProvider).value;
    if (historial == null || restos == null || recetas == null) {
      return const SizedBox.shrink();
    }
    final porId = {for (final r in recetas) r.id: r};
    final r = resumirMes(
      [for (final h in historial) h.comida],
      restos,
      porId,
      hoy,
    );
    if (r.vacio) return const SizedBox.shrink();
    final numero = NumberFormat('0.#', 'es');
    final mes = DateFormat.MMMM('es').format(DateTime(hoy.anio, hoy.mes));
    final estrella = porId[r.estrellaId]?.titulo;
    final lineas = <(IconData, String)>[
      if (r.comidas > 0)
        (
          Icons.restaurant_menu,
          textos.mesComidas(r.comidas, r.platosDistintos),
        ),
      if (r.diasSeguidos >= 2)
        (Icons.local_fire_department_outlined, textos.mesRacha(r.diasSeguidos)),
      if (estrella != null)
        (Icons.star_outline, textos.mesEstrella(estrella, r.vecesEstrella)),
      if (r.restos.racionesComidas > 0)
        (
          Icons.eco_outlined,
          textos.mesAprovechado(
            numero.format(r.restos.racionesComidas),
            textoEuros(r.restos.euros),
            numero.format(r.kilosAprovechados),
          ),
        ),
      if (r.restosMesAnterior.racionesComidas > 0 && r.mejoraRestos > 0)
        (Icons.trending_up, textos.mesMejora(numero.format(r.mejoraRestos))),
      if (r.restos.racionesTiradas > 0)
        (
          Icons.tune,
          textos.mesTiradas(numero.format(r.restos.racionesTiradas)),
        ),
    ];
    final variado = r.comidas >= 4 && r.platosDistintos / r.comidas >= 0.7;
    return Card(
      margin: const EdgeInsets.only(top: 16),
      color: tema.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                textos.mesTitulo(mes),
                style: tema.textTheme.titleLarge?.copyWith(
                  color: tema.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (final (icono, texto) in lineas)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icono, color: tema.colorScheme.onSecondaryContainer),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        texto,
                        style: tema.textTheme.bodyLarge?.copyWith(
                          color: tema.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (variado)
              Text(
                textos.mesVariado,
                style: tema.textTheme.titleSmall?.copyWith(
                  color: tema.colorScheme.onSecondaryContainer,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
