import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/reloj.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../l10n/app_localizations.dart';
import 'anadir_plato.dart';
import 'peticion.dart';

/// Clave de las respuestas a «¿qué comisteis ayer?» (JSON).
const claveQueComisteis = 'que_comisteis';

/// Si toca preguntar qué se comió ayer: ayer no se apuntó nada y aún no
/// se ha respondido ni aplazado para ese día.
final tocaPreguntarAyerProvider = FutureProvider<bool>((ref) async {
  final hoy = Dia.de(ref.watch(relojProvider).ahora());
  final ayer = hoy.sumar(-1);
  final comidas = await ref.watch(repositorioComidasProvider).entre(ayer, ayer);
  if (comidas.isNotEmpty) return false;
  final guardado = await ref
      .watch(repositorioAjustesProvider)
      .leer(claveQueComisteis);
  if (guardado == null || guardado.isEmpty) return true;
  try {
    final respuestas = jsonDecode(guardado) as Map<String, Object?>;
    return !respuestas.containsKey(ayer.iso);
  } on Object {
    return true;
  }
});

/// Tarjeta «Ayer no apuntaste nada. ¿Qué comisteis?».
///
/// Alimenta la memoria y la rotación con lo que de verdad se comió, sin
/// suponer que se siguió la recomendación y sin preguntar la opinión
/// antes de probarlo: solo qué fue (receta de la app, otra cosa o fuera
/// de casa). Apuntar una receta de ayer no deja señal de gusto.
class TarjetaQueComisteis extends ConsumerStatefulWidget {
  /// Crea la tarjeta.
  const TarjetaQueComisteis({super.key});

  @override
  ConsumerState<TarjetaQueComisteis> createState() =>
      _TarjetaQueComisteisState();
}

class _TarjetaQueComisteisState extends ConsumerState<TarjetaQueComisteis> {
  final _otra = TextEditingController();
  bool _escribiendoOtra = false;

  @override
  void dispose() {
    _otra.dispose();
    super.dispose();
  }

  Future<void> _responder(String tipo, {Receta? receta, String? texto}) async {
    final textos = Textos.of(context);
    final mensajero = ScaffoldMessenger.of(context);
    final hoy = Dia.de(ref.read(relojProvider).ahora());
    final ayer = hoy.sumar(-1);
    final ajustes = ref.read(repositorioAjustesProvider);
    final guardado = await ajustes.leer(claveQueComisteis);
    final respuestas = <String, Object?>{};
    if (guardado != null && guardado.isNotEmpty) {
      try {
        respuestas.addAll(jsonDecode(guardado) as Map<String, Object?>);
      } on Object {
        // Respuestas ilegibles: se empieza de nuevo sin perder la de hoy.
      }
    }
    respuestas[ayer.iso] = {
      'tipo': tipo,
      if (receta != null) 'receta': receta.id,
      if (texto != null && texto.trim().isNotEmpty) 'texto': texto.trim(),
    };
    await ajustes.escribir(claveQueComisteis, jsonEncode(respuestas));
    if (receta != null) {
      // Lo comido ayer entra en el historial para la rotación, sin señal
      // de gusto: que se comiera no dice que gustara.
      final presentes = ref.read(presentesProvider);
      if (presentes.isNotEmpty) {
        await ref
            .read(repositorioComidasProvider)
            .guardar(
              Comida(
                dia: ayer,
                momento: Momento.cena,
                recetaId: receta.id,
                comensales: presentes,
              ),
            );
        ref.invalidate(historialProvider);
      }
    }
    ref.invalidate(tocaPreguntarAyerProvider);
    mensajero
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(textos.queComisteisGracias)));
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final toca = ref.watch(tocaPreguntarAyerProvider).value ?? false;
    if (!toca) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(textos.queComisteisTitulo, style: tema.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(textos.queComisteisDetalle, style: tema.textTheme.bodySmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () async {
                    final receta = await elegirPlato(
                      context,
                      titulo: textos.queComisteisReceta,
                    );
                    if (receta != null) {
                      await _responder('receta', receta: receta);
                    }
                  },
                  child: Text(textos.queComisteisReceta),
                ),
                OutlinedButton(
                  onPressed: () => setState(() => _escribiendoOtra = true),
                  child: Text(textos.queComisteisOtra),
                ),
                OutlinedButton(
                  onPressed: () => _responder('fuera'),
                  child: Text(textos.queComisteisFuera),
                ),
                TextButton(
                  onPressed: () => _responder('aplazado'),
                  child: Text(textos.queComisteisAhoraNo),
                ),
              ],
            ),
            if (_escribiendoOtra) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _otra,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: textos.queComisteisOtraHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () async {
                  final texto = _otra.text.trim();
                  if (texto.isEmpty) return;
                  // Si lo escrito es una receta de la app, cuenta como
                  // esa receta para la rotación; si no, queda como texto.
                  final recetas = await ref.read(recetasProvider.future);
                  final coincidencia = recetas
                      .where(
                        (r) =>
                            normalizar(r.titulo) == normalizar(texto) ||
                            r.alias.any(
                              (a) => normalizar(a) == normalizar(texto),
                            ),
                      )
                      .firstOrNull;
                  await _responder(
                    coincidencia == null ? 'otra' : 'receta',
                    receta: coincidencia,
                    texto: texto,
                  );
                },
                child: Text(textos.queComisteisGuardar),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
