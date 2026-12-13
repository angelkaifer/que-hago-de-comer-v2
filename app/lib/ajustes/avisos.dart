import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/reloj.dart';

import '../datos/consultas.dart' show recetaProvider;
import '../datos/proveedores.dart';
import '../l10n/app_localizations.dart';
import 'plan_avisos.dart';
import 'servicios.dart';

/// Clave del plan de avisos (JSON de [PlanAvisos]).
const clavePlanAvisos = 'avisos';

/// Clave del recordatorio único de versiones anteriores (`HH:MM`).
const claveRecordatorioAntiguo = 'aviso';

/// Resto que acaba pronto, para nombrarlo en el aviso de comida o cena.
typedef RestoAviso = ({String titulo, Dia caduca});

/// Cuerpo de un aviso de comida o cena con los restos que acaban el día en
/// que va a sonar; nunca es un aviso aparte.
///
/// Args:
///   textos: textos de la app.
///   cuerpo: cuerpo normal del aviso.
///   hora: hora a la que suena.
///   ahora: momento actual.
///   restos: restos pendientes que acaban pronto.
///
/// Returns:
///   El cuerpo, con «Último día para…» si toca.
String cuerpoConRestos(
  Textos textos,
  String cuerpo,
  HoraDia hora,
  DateTime ahora,
  List<RestoAviso> restos,
) {
  final hoy = Dia.de(ahora);
  final yaSono = ahora.hour * 60 + ahora.minute >= hora.hora * 60 + hora.minuto;
  final dia = yaSono ? hoy.sumar(1) : hoy;
  final platos = [
    for (final r in restos)
      if (r.caduca == dia) r.titulo,
  ];
  if (platos.isEmpty) return cuerpo;
  return textos.avisoUltimoDia(
    cuerpo,
    platos.join(', '),
    DateFormat('EEEE d', 'es').format(DateTime(dia.anio, dia.mes, dia.dia)),
  );
}

/// Plan de avisos guardado y programado en el sistema.
class AvisosControlador extends AsyncNotifier<PlanAvisos> {
  List<RestoAviso> _restos = const [];

  @override
  Future<PlanAvisos> build() => _leer();

  List<AvisoDiario> _diarios(PlanAvisos plan) {
    final textos = lookupTextos(const Locale('es'));
    final ahora = ref.read(relojProvider).ahora();
    return plan.diarios(
      textoComida: (
        textos.avisoComidaTitulo,
        cuerpoConRestos(
          textos,
          textos.avisoComidaCuerpo,
          plan.comida,
          ahora,
          _restos,
        ),
      ),
      textoCena: (
        textos.avisoCenaTitulo,
        cuerpoConRestos(
          textos,
          textos.avisoCenaCuerpo,
          plan.cena,
          ahora,
          _restos,
        ),
      ),
      cuerpoConNombre: textos.avisoConNombreCuerpo,
    );
  }

  /// Vuelve a programar los avisos de comida y cena con los restos que
  /// acaban pronto. Sin avisos automáticos no hace nada.
  ///
  /// Args:
  ///   restos: restos pendientes que acaban hoy o mañana.
  Future<void> refrescarRestos(List<RestoAviso> restos) async {
    _restos = restos;
    final plan = await future;
    if (!plan.automaticos) return;
    final avisos = ref.read(avisosProvider);
    for (final d in _diarios(plan)) {
      if (d.id > 2) continue;
      try {
        await avisos.programar(d);
      } on Object {
        // Sin permiso o sin servicio: el resto sigue en Hoy y en Avisos.
      }
    }
  }

  Future<PlanAvisos> _leer() async {
    final ajustes = ref.read(repositorioAjustesProvider);
    return PlanAvisos.leer(
      await ajustes.leer(clavePlanAvisos),
      recordatorioAntiguo: await ajustes.leer(claveRecordatorioAntiguo),
    );
  }

  /// Aplica un plan: pide permiso si hace falta, reprograma y guarda.
  ///
  /// Args:
  ///   plan: plan nuevo.
  ///
  /// Returns:
  ///   false si hace falta permiso de notificaciones y no se da; en ese caso
  ///   no se guarda nada.
  Future<bool> aplicar(PlanAvisos plan) async {
    final diarios = _diarios(plan);
    final avisos = ref.read(avisosProvider);
    if (diarios.isNotEmpty && !await avisos.pedirPermiso()) return false;
    await avisos.cancelarTodos();
    for (final d in diarios) {
      await avisos.programar(d);
    }
    // Cancelar todo también se lleva el «¿qué tal?» pendiente, que no
    // depende de este plan: se vuelve a programar tal cual estaba.
    await _reprogramarQueTal();
    final ajustes = ref.read(repositorioAjustesProvider);
    await ajustes.escribir(clavePlanAvisos, plan.aJson());
    await ajustes.escribir(claveRecordatorioAntiguo, '');
    state = AsyncData(plan);
    return true;
  }

  /// Reprograma las notificaciones «¿qué tal?» pendientes tras un
  /// [Avisos.cancelarTodos]. La cola vive en el ajuste `que_tal` (ver
  /// restos); aquí solo se lee para no perder el aviso al tocar el plan
  /// de avisos diarios.
  Future<void> _reprogramarQueTal() async {
    try {
      final json = await ref.read(repositorioAjustesProvider).leer('que_tal');
      if (json == null || json.isEmpty) return;
      final datos = jsonDecode(json);
      final lista = datos is List ? datos : [datos];
      final ahora = ref.read(relojProvider).ahora();
      final avisos = ref.read(avisosProvider);
      for (final q in lista.cast<Map<String, dynamic>>()) {
        final desde = DateTime.parse(q['d'] as String);
        if (!desde.isAfter(ahora)) continue;
        final receta = await ref.read(recetaProvider(q['r'] as int).future);
        if (receta == null) continue;
        final textos = lookupTextos(const Locale('es'));
        await avisos.programarUnaVez(
          9000 + receta.id,
          desde,
          textos.queTalTitulo(receta.titulo),
          'Cuéntanos qué os ha parecido y si ha sobrado algo.',
        );
      }
    } on Object {
      // Sin permiso o sin servicio: queda la tarjeta de Hoy.
    }
  }

  /// Vuelve a leer el plan guardado y lo programa (tras restaurar o borrar).
  ///
  /// Sin permiso de notificaciones se apagan los avisos (conservando horas
  /// y nombres), para no mostrar activado algo que no va a sonar.
  Future<void> recargar() async {
    final plan = await _leer();
    if (!await aplicar(plan)) {
      await aplicar(plan.copiar(automaticos: false, conNombreActivos: false));
    }
  }
}

/// Proveedor del plan de avisos.
final planAvisosProvider = AsyncNotifierProvider<AvisosControlador, PlanAvisos>(
  AvisosControlador.new,
);
