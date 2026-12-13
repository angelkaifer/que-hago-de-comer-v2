import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/reloj.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../l10n/app_localizations.dart';
import 'textos_compras.dart' show explicacionListaCompraCorta;

/// Clave del día hasta el que la invitación a la despensa está callada.
const claveInvitacionDespensa = 'invitacion_despensa';

/// Comidas apuntadas antes de invitar a usar la despensa.
const comidasAntesDeInvitar = 3;

/// Días que calla la invitación tras «Ahora no».
const diasSilencioInvitacion = 21;

/// Día hasta el que la invitación está callada, o null.
final silencioInvitacionProvider = FutureProvider<Dia?>((ref) async {
  final texto = await ref
      .watch(repositorioAjustesProvider)
      .leer(claveInvitacionDespensa);
  return texto == null || texto.isEmpty ? null : Dia.parse(texto);
});

/// Invitación discreta a la despensa en Hoy.
///
/// La despensa es opcional: el núcleo funciona sin ella. Solo se invita
/// cuando ya se han apuntado unas comidas y la despensa sigue sin usarse;
/// «Ahora no» la calla unas semanas y nunca se insiste.
class InvitacionDespensa extends ConsumerWidget {
  /// Crea la invitación.
  const InvitacionDespensa({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hoy = Dia.de(ref.watch(relojProvider).ahora());
    final despensa = ref.watch(despensaProvider).value;
    final comidas = ref.watch(historialProvider(30)).value?.length ?? 0;
    final silencio = ref.watch(silencioInvitacionProvider);
    final callada = silencio.value;
    if (despensa == null ||
        !despensa.vacia ||
        comidas < comidasAntesDeInvitar ||
        !silencio.hasValue ||
        (callada != null && hoy.compareTo(callada) <= 0)) {
      return const SizedBox.shrink();
    }
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(textos.invitacionDespensa, style: tema.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              '${textos.invitacionDespensaDetalle} '
              '$explicacionListaCompraCorta',
              style: tema.textTheme.bodySmall,
            ),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  onPressed: () async {
                    await ref
                        .read(repositorioAjustesProvider)
                        .escribir(
                          claveInvitacionDespensa,
                          hoy.sumar(diasSilencioInvitacion).iso,
                        );
                    ref.invalidate(silencioInvitacionProvider);
                  },
                  child: Text(textos.ahoraNo),
                ),
                FilledButton.tonal(
                  onPressed: () => context.push('/despensa'),
                  child: Text(textos.vamos),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
