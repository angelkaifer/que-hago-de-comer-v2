import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:nucleo/nucleo.dart';

import '../ajustes/avisos.dart';
import '../ajustes/servicios.dart';
import '../cocina/apuntar.dart';
import '../comun/reloj.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../hoy/peticion.dart';
import '../l10n/app_localizations.dart';

/// Restos al día: al leerlos se dan por tirados los que llevan
/// [diasCierreAutomatico] días pasados de plazo sin respuesta.
final restosProvider = FutureProvider<List<Resto>>((ref) async {
  final repo = ref.watch(repositorioRestosProvider);
  final hoy = Dia.de(ref.watch(relojProvider).ahora());
  final todos = await repo.todos();
  final cierres = cierresAutomaticos(todos, hoy);
  for (final c in cierres) {
    await repo.guardar(c);
  }
  final cerrados = {for (final c in cierres) c.id: c};
  final restos = [for (final r in todos) cerrados[r.id] ?? r];
  final pronto = <RestoAviso>[
    for (final r in restos)
      if (r.vigenteEn(hoy) && r.diasQuedan(hoy) <= 1)
        if (await ref.read(recetaProvider(r.recetaId).future)
            case final receta?)
          (titulo: receta.titulo, caduca: r.caducaEl),
  ];
  unawaited(ref.read(planAvisosProvider.notifier).refrescarRestos(pronto));
  return restos;
});

/// Días que un resto congelado tarda en aparecer en Hoy: solo cuando le
/// queda una semana o menos.
const diasAvisoCongelador = 7;

/// Restos que se proponen en Hoy: los de la nevera y los congelados a los
/// que les queda poco, del que antes caduca al que más tarda.
final restosHoyProvider = FutureProvider<List<Resto>>((ref) async {
  final hoy = Dia.de(ref.watch(relojProvider).ahora());
  final restos = await ref.watch(restosProvider.future);
  return [
    for (final r in restosParaProponer(restos, hoy))
      if (r.lugar == LugarResto.nevera ||
          r.diasQuedan(hoy) <= diasAvisoCongelador)
        r,
  ];
});

/// Restos pendientes cuyo plazo ya pasó: se pregunta qué fue de ellos.
final restosVencidosProvider = FutureProvider<List<Resto>>((ref) async {
  final hoy = Dia.de(ref.watch(relojProvider).ahora());
  final restos = await ref.watch(restosProvider.future);
  return [
    for (final r in restos)
      if (r.vencidoEn(hoy)) r,
  ];
});

/// Raciones que se proponen para una receta que suele sobrar, o null.
final racionesSugeridasProvider = FutureProvider.family<int?, (int, int)>((
  ref,
  clave,
) async {
  final (recetaId, habituales) = clave;
  final sobro = await ref.watch(repositorioRestosProvider).sobrasDe(recetaId);
  return racionesSugeridas(sobro, habituales);
});

/// Anota lo que ha sobrado y, si se puede guardar, crea el resto.
///
/// Args:
///   ref: acceso a los proveedores.
///   receta: receta cocinada.
///   cantidad: cuánto ha sobrado.
///   lugar: nevera o congelador.
///   buscado: se hizo de más a propósito.
///   calibrar: cuenta para ajustar raciones; no si ya se respondió al
///     terminar de cocinar.
///
/// Returns:
///   El resto creado, o null si no sobró.
///
/// Throws:
///   ErrorDominio: si se intenta congelar algo que no se congela.
Future<Resto?> anotarSobras(
  WidgetRef ref,
  Receta receta,
  CantidadResto cantidad, {
  LugarResto lugar = LugarResto.nevera,
  bool buscado = false,
  bool calibrar = true,
}) async {
  final repo = ref.read(repositorioRestosProvider);
  final hoy = Dia.de(ref.read(relojProvider).ahora());
  if (calibrar) {
    await repo.anotarSobra(receta.id, hoy, cantidad, buscado: buscado);
    ref.invalidate(racionesSugeridasProvider);
  }
  // Respondido: la previsión ya no hace falta.
  await ref.read(queTalProvider.notifier).sinPrevision(receta.id);
  final resto = guardarResto(
    receta: receta,
    cantidad: cantidad,
    lugar: lugar,
    hoy: hoy,
    buscado: buscado,
  );
  if (resto == null) return null;
  final guardado = await repo.guardar(resto);
  ref.invalidate(restosProvider);
  return guardado;
}

/// Da por comido un resto en la comida o cena de ahora.
///
/// Si ese hueco aún está vacío, el resto pasa a ser lo que se come; si ya
/// hay algo apuntado (otro resto o un plato), se conserva y el resto queda
/// como acompañamiento de ese hueco: nunca se pisa el historial. No toca la
/// despensa: no se ha cocinado nada.
///
/// Args:
///   ref: acceso a los proveedores.
///   resto: resto que se come.
///   presentes: quienes se lo comen; por defecto, los de «¿Para quién?».
///   acabado: no queda nada; si queda algo, cuenta como comida una ración
///     por persona y el resto sigue guardado con lo que queda y el mismo
///     plazo.
///
/// Throws:
///   ErrorDominio: si no se puede registrar (p. ej. por una dieta estricta).
Future<void> comerResto(
  WidgetRef ref,
  Resto resto, {
  Set<int>? presentes,
  bool acabado = true,
}) async {
  final ahora = ref.read(relojProvider).ahora();
  final dia = Dia.de(ahora);
  final momento = ref.read(peticionProvider).momentoEn(ahora);
  final apuntada = await ref.read(repositorioComidasProvider).en(dia, momento);
  if (apuntada == null) {
    await apuntarHoy(
      ref,
      resto.recetaId,
      cocinado: false,
      presentes: presentes,
    );
  }
  final Set<int> quienes = presentes ?? ref.read(presentesProvider);
  final reparto = comerParte(
    resto,
    personas: quienes.isEmpty ? 1 : quienes.length,
    dia: dia,
    momento: momento,
    acabado: acabado,
  );
  final repo = ref.read(repositorioRestosProvider);
  await repo.guardar(reparto.comido);
  if (reparto.queda case final queda?) await repo.guardar(queda);
  ref.invalidate(restosProvider);
  ref.invalidate(historialProvider);
}

/// Restos que se comieron en el mismo hueco que una comida apuntada, sin
/// ser esa misma receta: lo que acompañó al plato del historial.
///
/// Args:
///   restos: todos los restos.
///   comida: comida del historial.
///
/// Returns:
///   Los restos comidos ese día y momento.
List<Resto> restosComidosEn(Iterable<Resto> restos, Comida comida) => [
  for (final r in restos)
    if (r.estado == EstadoResto.comido &&
        r.cerradoEl == comida.dia &&
        r.comidoEn == comida.momento &&
        r.recetaId != comida.recetaId)
      r,
];

/// Cierra un resto con la respuesta de la familia.
///
/// Args:
///   ref: acceso a los proveedores.
///   resto: resto a cerrar.
///   estado: comido o tirado.
///   momento: comida o cena en que se comió, si se comió.
Future<void> cerrarResto(
  WidgetRef ref,
  Resto resto,
  EstadoResto estado, {
  Momento? momento,
}) async {
  final hoy = Dia.de(ref.read(relojProvider).ahora());
  await ref
      .read(repositorioRestosProvider)
      .guardar(resto.cerrar(estado, hoy, momento: momento));
  ref.invalidate(restosProvider);
}

/// Clave del «¿qué tal?» pendiente (JSON con receta y hora).
const claveQueTal = 'que_tal';

/// Id del aviso único «¿qué tal?».
const idAvisoQueTal = 9000;

/// Tiempo que se espera tras cocinar para preguntar qué tal.
const esperaQueTal = Duration(hours: 1);

/// Horas durante las que se ofrece opinar; luego se olvida sin insistir:
/// sin respuesta, no hay dato (tampoco de lo que pudo sobrar).
const vigenciaQueTal = Duration(hours: 24);

/// Pregunta pendiente «¿qué tal?» tras cocinar una receta.
///
/// [previstas] son las raciones que se cocinaron de más (0 si ninguna):
/// la tarjeta pregunta si sobraron con esa cantidad ya marcada.
typedef QueTal = ({int recetaId, DateTime desde, int previstas});

/// «¿Qué tal?» pendiente: aparece en Hoy pasada [esperaQueTal] desde que se
/// cocinó y hasta [vigenciaQueTal] después; nunca antes de probarlo.
class QueTalControlador extends AsyncNotifier<QueTal?> {
  @override
  Future<QueTal?> build() async {
    final json = await ref.read(repositorioAjustesProvider).leer(claveQueTal);
    if (json == null || json.isEmpty) return null;
    final mapa = jsonDecode(json) as Map<String, dynamic>;
    return (
      recetaId: mapa['r'] as int,
      desde: DateTime.parse(mapa['d'] as String),
      previstas: mapa['p'] as int? ?? 0,
    );
  }

  Future<void> _guardar(QueTal q) async {
    await ref
        .read(repositorioAjustesProvider)
        .escribir(
          claveQueTal,
          jsonEncode({
            'r': q.recetaId,
            'd': q.desde.toIso8601String(),
            'p': q.previstas,
          }),
        );
    state = AsyncData(q);
  }

  /// Programa la pregunta para una receta recién cocinada.
  ///
  /// Si hay avisos activos (y por tanto permiso), también programa una
  /// notificación discreta a la misma hora.
  ///
  /// Args:
  ///   receta: receta cocinada.
  ///   previstas: raciones cocinadas de más para quienes comen.
  Future<void> programar(Receta receta, {int previstas = 0}) async {
    final desde = ref.read(relojProvider).ahora().add(esperaQueTal);
    await _guardar((recetaId: receta.id, desde: desde, previstas: previstas));
    final plan = await ref.read(planAvisosProvider.future);
    if (!plan.automaticos && !plan.conNombreActivos) return;
    final textos = lookupTextos(const Locale('es'));
    try {
      await ref
          .read(avisosProvider)
          .programarUnaVez(
            idAvisoQueTal,
            desde,
            textos.queTalTitulo(receta.titulo),
            textos.queTalCuerpo,
          );
    } on Object {
      // Sin permiso o sin servicio de avisos: queda la tarjeta de Hoy.
    }
  }

  /// Quita la previsión de sobras de una receta (ya se respondió).
  ///
  /// Args:
  ///   recetaId: receta de la que se ha dicho si sobró.
  Future<void> sinPrevision(int recetaId) async {
    final q = await future;
    if (q == null || q.recetaId != recetaId || q.previstas == 0) return;
    await _guardar((recetaId: q.recetaId, desde: q.desde, previstas: 0));
  }

  /// Olvida la pregunta (respondida o «Ahora no»).
  Future<void> olvidar() async {
    await ref.read(repositorioAjustesProvider).escribir(claveQueTal, '');
    state = const AsyncData(null);
  }
}

/// Proveedor del «¿qué tal?» pendiente.
final queTalProvider = AsyncNotifierProvider<QueTalControlador, QueTal?>(
  QueTalControlador.new,
);

/// «¿Qué tal?» que toca mostrar ahora, o null.
final queTalVisibleProvider = Provider<QueTal?>((ref) {
  final q = ref.watch(queTalProvider).value;
  if (q == null) return null;
  final ahora = ref.watch(relojProvider).ahora();
  if (ahora.isBefore(q.desde)) return null;
  if (ahora.isAfter(q.desde.add(vigenciaQueTal))) return null;
  return q;
});
