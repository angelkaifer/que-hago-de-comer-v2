import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/cargando.dart';
import '../comun/reloj.dart';
import '../despensa/compras.dart';
import '../despensa/textos_compras.dart';
import '../l10n/app_localizations.dart';

/// Gasto de comida en casa por mes y por partida, sacado de los tickets.
///
/// No incluye droguería. Los datos no salen del teléfono.
class GastoPantalla extends ConsumerStatefulWidget {
  /// Crea la pantalla.
  const GastoPantalla({super.key});

  @override
  ConsumerState<GastoPantalla> createState() => _GastoPantallaState();
}

class _GastoPantallaState extends ConsumerState<GastoPantalla> {
  int _atras = 0;

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final ahora = ref.watch(relojProvider).ahora();
    final mes = DateTime(ahora.year, ahora.month - _atras);
    final titulo = toBeginningOfSentenceCase(
      DateFormat('MMMM y', 'es').format(mes),
    );
    return Scaffold(
      appBar: AppBar(title: Text(textos.gastoTitulo)),
      body: Cargando(
        valor: ref.watch(gastosProvider),
        datos: (gastos) {
          final r = resumirGasto(gastos, mes.year, mes.month);
          final maximo = r.porCategoria.values.fold<double>(
            0,
            (m, v) => v > m ? v : m,
          );
          final variacion = r.variacion;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: textos.mesAnterior,
                    onPressed: () => setState(() => _atras++),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(
                      titulo,
                      textAlign: TextAlign.center,
                      style: tema.textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: textos.mesSiguiente,
                    onPressed: _atras == 0
                        ? null
                        : () => setState(() => _atras--),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'El control del gasto en comida de la familia: sale de '
                'los tickets y apoya la despensa, porque lo que compras '
                'entra en casa. Los restos también alimentan esta '
                'cuenta: lo que se estropea se ve abajo como merma.',
              ),
              const SizedBox(height: 12),
              Text(
                euros(r.total),
                style: tema.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (variacion != null)
                Text(
                  variacion >= 0
                      ? textos.gastoMas((variacion * 100).round())
                      : textos.gastoMenos((-variacion * 100).round()),
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              if (r.total == 0)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(textos.gastoVacio),
                ),
              const SizedBox(height: 16),
              for (final MapEntry(:key, :value) in r.porCategoria.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(nombreCategoria(textos, key))),
                          Text(euros(value)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: maximo == 0 ? 0 : value / maximo,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ),
              if (r.mermas > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    textos.mermasMes(euros(r.mermas)),
                    style: tema.textTheme.bodyLarge,
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                textos.gastoAyuda,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
