import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/cargando.dart';
import '../comun/estado_vacio.dart';
import '../comun/reloj.dart';
import '../comun/textos_dominio.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../l10n/app_localizations.dart';
import '../restos/restos.dart';
import '../restos/restos_vistas.dart';

/// Días que muestra el historial.
const diasHistorial = 60;

/// Lo comido en los últimos [diasHistorial] días, agrupado por día.
class HistorialPantalla extends ConsumerWidget {
  /// Crea la pantalla.
  const HistorialPantalla({super.key});

  /// Borra una comida del historial y ofrece deshacerlo (HU-16).
  Future<void> _borrar(
    BuildContext context,
    WidgetRef ref,
    Comida comida,
  ) async {
    final textos = Textos.of(context);
    final comidas = ref.read(repositorioComidasProvider);
    await comidas.borrar(comida.dia, comida.momento);
    ref.invalidate(historialProvider);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(textos.entradaBorrada),
          persist: false,
          action: SnackBarAction(
            label: textos.deshacer,
            onPressed: () async {
              await comidas.guardar(comida);
              ref.invalidate(historialProvider);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final hoy = Dia.de(ref.watch(relojProvider).ahora());
    final restos = ref.watch(restosProvider).value ?? const <Resto>[];
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/casa'),
        ),
        title: Text(textos.historialTitulo),
      ),
      body: Cargando(
        valor: ref.watch(historialProvider(diasHistorial)),
        datos: (comidas) {
          if (comidas.isEmpty) {
            return EstadoVacio(
              icono: Icons.history,
              texto: textos.historialVacio,
            );
          }
          final filas = <Widget>[];
          Dia? anterior;
          for (final (:comida, :titulo) in comidas) {
            if (comida.dia != anterior) {
              anterior = comida.dia;
              final fecha = DateFormat("d 'de' MMMM", 'es').format(
                DateTime(comida.dia.anio, comida.dia.mes, comida.dia.dia),
              );
              filas.add(
                TituloBloque('${nombreDia(textos, hoy, comida.dia)}, $fecha'),
              );
            }
            final momento = comida.momento == Momento.comida
                ? textos.momentoComida
                : textos.momentoCena;
            final acompanan = [
              for (final r in restosComidosEn(restos, comida))
                ?ref.watch(recetaProvider(r.recetaId)).value?.titulo,
            ];
            filas.add(
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(titulo),
                subtitle: Text(
                  acompanan.isEmpty
                      ? momento
                      : '$momento · ${textos.yRestoDe(acompanan.join(', '))}',
                ),
                onTap: () => context.push('/receta/${comida.recetaId}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Solo lo reciente: pasados 2 días ya no se guarda.
                    if (hoy.diasDesde(comida.dia) <= 1)
                      IconButton(
                        tooltip: textos.guardeSobras,
                        icon: const Icon(Icons.kitchen_outlined),
                        onPressed: () async {
                          final receta = await ref.read(
                            recetaProvider(comida.recetaId).future,
                          );
                          if (receta == null || !context.mounted) return;
                          await abrirGuardarSobras(context, receta);
                        },
                      ),
                    IconButton(
                      tooltip: textos.borrarEntrada,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _borrar(context, ref, comida),
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: filas,
          );
        },
      ),
    );
  }
}
