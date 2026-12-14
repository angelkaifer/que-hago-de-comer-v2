import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../ajustes/avisos.dart';
import '../ajustes/perfil.dart';
import '../ajustes/plan_avisos.dart';
import '../comun/reloj.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../l10n/app_localizations.dart';
import 'anadir_plato.dart';
import 'aprender.dart';
import 'peticion.dart';

/// Clave de las respuestas a «¿qué comisteis?» (JSON por hueco).
const claveQueComisteis = 'que_comisteis';

/// Clave del día en que se creó el perfil: antes de ese día la app no
/// existía para esta familia y no se pregunta por lo que cenó ayer.
const clavePerfilCreadoEl = 'perfil_creado_el';

/// Hueco (día y momento) por el que toca preguntar qué se comió.
///
/// Recién creado el perfil no se pregunta por ayer: ni se tenía la app.
/// Solo se pregunta por un hueco cuya hora fijada de comida o cena ya
/// pasó, que no se apuntó en la app y que aún no se ha respondido ni
/// aplazado. Se pregunta por el hueco perdido más reciente.
///
/// Args:
///   ahora: hora actual.
///   horaComida: hora fijada de la comida.
///   horaCena: hora fijada de la cena.
///   perfilCreado: día en que se creó el perfil.
///   apuntados: huecos con comida apuntada.
///   respondidos: claves `día|momento` ya respondidas o aplazadas.
///
/// Returns:
///   El hueco a preguntar, o null si no toca preguntar nada.
(Dia, Momento)? huecoQuePreguntar({
  required DateTime ahora,
  required HoraDia horaComida,
  required HoraDia horaCena,
  required Dia perfilCreado,
  required Set<(Dia, Momento)> apuntados,
  required Set<String> respondidos,
}) {
  final hoy = Dia.de(ahora);
  final minutos = ahora.hour * 60 + ahora.minute;
  bool paso(HoraDia hora) => minutos >= hora.hora * 60 + hora.minuto;
  final candidatos = <(Dia, Momento)>[
    if (paso(horaCena)) (hoy, Momento.cena),
    if (paso(horaComida)) (hoy, Momento.comida),
    (hoy.sumar(-1), Momento.cena),
    (hoy.sumar(-1), Momento.comida),
  ];
  for (final hueco in candidatos) {
    // Nada de antes de crear el perfil, ni el propio día de crearlo:
    // ese día la app acababa de llegar.
    if (hueco.$1.compareTo(perfilCreado) <= 0) continue;
    if (apuntados.contains(hueco)) continue;
    if (respondidos.contains('${hueco.$1.iso}|${hueco.$2.name}')) continue;
    // Clave antigua: la respuesta de ayer valía para la cena.
    if (hueco.$2 == Momento.cena && respondidos.contains(hueco.$1.iso)) {
      continue;
    }
    return hueco;
  }
  return null;
}

/// Hueco del tramo fijo ya pasado por el que preguntar qué se comió.
///
/// Sin selector comida/cena: si ya pasó la hora fijada de la cena se
/// pregunta por la cena de hoy; si solo pasó la de la comida, por la
/// comida de hoy; si no pasó ninguna, por la cena de ayer.
///
/// Args:
///   ahora: hora actual.
///   horaComida: hora fijada de la comida.
///   horaCena: hora fijada de la cena.
///
/// Returns:
///   El hueco que toca preguntar.
(Dia, Momento) huecoTramoFijo({
  required DateTime ahora,
  required HoraDia horaComida,
  required HoraDia horaCena,
}) {
  final hoy = Dia.de(ahora);
  final minutos = ahora.hour * 60 + ahora.minute;
  if (minutos >= horaCena.hora * 60 + horaCena.minuto) {
    return (hoy, Momento.cena);
  }
  if (minutos >= horaComida.hora * 60 + horaComida.minuto) {
    return (hoy, Momento.comida);
  }
  return (hoy.sumar(-1), Momento.cena);
}

/// Hueco por el que toca preguntar qué se comió, o null.
final huecoQuePreguntarProvider = FutureProvider<(Dia, Momento)?>((ref) async {
  final ahora = ref.watch(relojProvider).ahora();
  final hoy = Dia.de(ahora);
  final ajustes = ref.watch(repositorioAjustesProvider);
  var creado = await ajustes.leer(clavePerfilCreadoEl);
  if (creado == null || creado.isEmpty) {
    // Primera vez que se mira con perfil hecho: se apunta hoy como día
    // de creación y no se pregunta por ayer.
    final hecho = await ajustes.leer(clavePerfilHecho);
    if (hecho != '1') return null;
    creado = hoy.iso;
    await ajustes.escribir(clavePerfilCreadoEl, creado);
  }
  final plan = await ref.watch(planAvisosProvider.future);
  final comidas = await ref
      .watch(repositorioComidasProvider)
      .entre(hoy.sumar(-1), hoy);
  final guardado = await ajustes.leer(claveQueComisteis);
  var respondidos = <String>{};
  if (guardado != null && guardado.isNotEmpty) {
    try {
      respondidos = (jsonDecode(guardado) as Map<String, Object?>).keys.toSet();
    } on Object {
      respondidos = {};
    }
  }
  return huecoQuePreguntar(
    ahora: ahora,
    horaComida: plan.comida,
    horaCena: plan.cena,
    perfilCreado: Dia.parse(creado),
    apuntados: {for (final c in comidas) (c.dia, c.momento)},
    respondidos: respondidos,
  );
});

/// Si toca preguntar qué se comió (compatibilidad con quien lo lee).
final tocaPreguntarAyerProvider = FutureProvider<bool>(
  (ref) async => await ref.watch(huecoQuePreguntarProvider.future) != null,
);

/// Pantalla «Alimentar lo que la app aprende»: centro de bloques
/// progresivo y opcional, más el «¿qué comisteis?» de siempre.
///
/// Cada respuesta alimenta de verdad la recomendación y devuelve algo
/// visible al instante; salir guarda lo hecho sin castigar.
class AlimentarModeloPantalla extends StatelessWidget {
  /// Crea la pantalla.
  const AlimentarModeloPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alimentar lo que la app aprende')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: const [
          CentroAprender(),
          SizedBox(height: 24),
          Text(
            'Y si comisteis algo sin apuntarlo, cuéntalo aquí: así la '
            'app aprende y no repite plato sin querer.',
          ),
          TarjetaQueComisteis(forzada: true),
        ],
      ),
    );
  }
}

/// Tarjeta «¿Qué comisteis?» para el hueco que toca.
///
/// Alimenta la memoria y la rotación con lo que de verdad se comió, sin
/// suponer que se siguió la recomendación y sin preguntar la opinión
/// antes de probarlo: solo qué fue (receta de la app, otra cosa o fuera
/// de casa). Apuntar una receta pasada no deja señal de gusto.
///
/// Con [forzada] se enseña siempre (pantalla de alimentar el modelo),
/// preguntando por el tramo fijo ya pasado que toca, sin selector
/// comida/cena.
class TarjetaQueComisteis extends ConsumerStatefulWidget {
  /// Crea la tarjeta.
  const TarjetaQueComisteis({super.key, this.forzada = false});

  /// Enseñarla aunque no toque preguntar.
  final bool forzada;

  @override
  ConsumerState<TarjetaQueComisteis> createState() =>
      _TarjetaQueComisteisState();
}

class _TarjetaQueComisteisState extends ConsumerState<TarjetaQueComisteis> {
  final _otra = TextEditingController();
  bool _escribiendoOtra = false;
  bool _respondida = false;

  @override
  void dispose() {
    _otra.dispose();
    super.dispose();
  }

  Future<void> _responder(
    (Dia, Momento) hueco,
    String tipo, {
    Receta? receta,
    String? texto,
  }) async {
    final textos = Textos.of(context);
    final mensajero = ScaffoldMessenger.of(context);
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
    respuestas['${hueco.$1.iso}|${hueco.$2.name}'] = {
      'tipo': tipo,
      if (receta != null) 'receta': receta.id,
      if (texto != null && texto.trim().isNotEmpty) 'texto': texto.trim(),
    };
    await ajustes.escribir(claveQueComisteis, jsonEncode(respuestas));
    if (receta != null) {
      // Lo comido entra en el historial para la rotación, sin señal de
      // gusto: que se comiera no dice que gustara.
      final presentes = ref.read(presentesProvider);
      if (presentes.isNotEmpty) {
        await ref
            .read(repositorioComidasProvider)
            .guardar(
              Comida(
                dia: hueco.$1,
                momento: hueco.$2,
                recetaId: receta.id,
                comensales: presentes,
              ),
            );
        ref.invalidate(historialProvider);
      }
    }
    if (mounted) setState(() => _respondida = true);
    ref.invalidate(huecoQuePreguntarProvider);
    mensajero
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(textos.queComisteisGracias)));
  }

  /// «Otra cosa»: si no está en el recetario, se ofrece crear la receta;
  /// si no se quiere crear, se toma como que se comió fuera.
  Future<void> _otraCosa((Dia, Momento) hueco) async {
    final texto = _otra.text.trim();
    if (texto.isEmpty) return;
    final recetas = await ref.read(recetasProvider.future);
    final coincidencia = recetas
        .where(
          (r) =>
              normalizar(r.titulo) == normalizar(texto) ||
              r.alias.any((a) => normalizar(a) == normalizar(texto)),
        )
        .firstOrNull;
    if (coincidencia != null) {
      await _responder(hueco, 'receta', receta: coincidencia, texto: texto);
      return;
    }
    if (!mounted) return;
    final crear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('No está en el recetario'),
        content: Text(
          '«$texto» no está en el recetario. ¿Quieres crear la receta '
          'para que la app la conozca? Si no, se apunta como que '
          'comisteis fuera.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No, comimos fuera'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Crear la receta'),
          ),
        ],
      ),
    );
    if (crear == null || !mounted) return;
    if (!crear) {
      await _responder(hueco, 'fuera', texto: texto);
      return;
    }
    await context.push(
      '/recetario/nueva',
      extra: Receta(
        id: 0,
        titulo: texto,
        grupo: GrupoPlato.otro,
        minutos: 30,
        raciones: 4,
        alergenosRevisados: false,
      ),
    );
    if (mounted) await _responder(hueco, 'otra', texto: texto);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    if (_respondida) return const SizedBox.shrink();
    final ahora = ref.watch(relojProvider).ahora();
    final hoy = Dia.de(ahora);
    final plan = ref.watch(planAvisosProvider).value;
    final hueco = widget.forzada
        ? huecoTramoFijo(
            ahora: ahora,
            horaComida: plan?.comida ?? HoraDia(14, 0),
            horaCena: plan?.cena ?? HoraDia(21, 0),
          )
        : ref.watch(huecoQuePreguntarProvider).value;
    if (hueco == null) return const SizedBox.shrink();
    final esAyerCena = hueco.$1 == hoy.sumar(-1) && hueco.$2 == Momento.cena;
    final titulo = esAyerCena
        ? textos.queComisteisTitulo
        : 'No apuntasteis ${hueco.$2 == Momento.comida ? 'la comida' : 'la cena'}'
              '${hueco.$1 == hoy ? ' de hoy' : ' de ayer'}. ¿Qué comisteis?';
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(titulo, style: tema.textTheme.titleMedium),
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
                      await _responder(hueco, 'receta', receta: receta);
                    }
                  },
                  child: Text(textos.queComisteisReceta),
                ),
                OutlinedButton(
                  onPressed: () => setState(() => _escribiendoOtra = true),
                  child: Text(textos.queComisteisOtra),
                ),
                OutlinedButton(
                  onPressed: () => _responder(hueco, 'fuera'),
                  child: Text(textos.queComisteisFuera),
                ),
                TextButton(
                  onPressed: () => _responder(hueco, 'aplazado'),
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
                onPressed: () => _otraCosa(hueco),
                child: Text(textos.queComisteisGuardar),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
