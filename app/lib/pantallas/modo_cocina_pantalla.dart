import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../ajustes/servicios.dart';
import '../ajustes/tu_cocina.dart';
import '../cocina/apuntar.dart';
import '../cocina/asistente.dart';
import '../cocina/escucha.dart';
import '../cocina/fin_cocina.dart';
import '../cocina/formato.dart';
import '../cocina/foto_accion.dart';
import '../cocina/pantalla_encendida.dart';
import '../cocina/preparacion_vista.dart';
import '../cocina/quien_come.dart';
import '../cocina/temporizadores.dart';
import '../cocina/voz.dart';
import '../comun/cargando.dart';
import '../comun/reloj.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../hoy/eleccion.dart';
import '../hoy/habeis_comido.dart';
import '../hoy/peticion.dart';
import '../l10n/app_localizations.dart';
import '../recetas/fotos.dart';
import '../recetas/nivel.dart';
import '../recetas/paso_guiado_vista.dart';
import '../restos/restos.dart';
import '../tema/paleta.dart';

/// Datos con los que se abre el modo cocina.
@immutable
class DatosCocina {
  /// Crea los datos.
  ///
  /// Args:
  ///   raciones: raciones elegidas en la ficha.
  ///   yaApuntada: la receta ya está apuntada como comida de hoy.
  ///   nivel: nivel de detalle de los pasos.
  ///   otro: segundo plato que se cocina a la vez, si lo hay.
  const DatosCocina({
    required this.raciones,
    this.yaApuntada = false,
    this.nivel = NivelCocina.normal,
    this.otro,
    this.racionesOtro,
  });

  /// Segundo plato que se cocina a la vez, si lo hay.
  final int? otro;

  /// Raciones del segundo plato: cuántos comen ese plato, que puede
  /// ser solo quien tiene el aparte. Null usa las del primero.
  final int? racionesOtro;

  /// Raciones de un plato de la sesión: 0 el primero, 1 el segundo.
  int racionesDe(int plato) =>
      plato == 0 ? raciones : (racionesOtro ?? raciones);

  /// Nivel de detalle de los pasos.
  final NivelCocina nivel;

  /// Raciones elegidas en la ficha.
  final int raciones;

  /// Si ya está apuntada, al terminar no se ofrece apuntarla.
  final bool yaApuntada;
}

/// Modo cocina con asistente: preparación, plan de tiempos y un paso por
/// pantalla, con letra grande y tema oscuro.
///
/// Empieza con lo que hay que saber antes (tiempo real, hora de empezar,
/// víspera, lo que falta y seguridad). Los pasos siguen el plan de tiempos:
/// en las esperas propone adelantar preparaciones. Lleva varios
/// temporizadores con nombre a la vez, entiende órdenes de voz cerradas y
/// mantiene la pantalla encendida. Al terminar pide opinión, aprende el
/// ritmo de quien cocina y permite apuntar la comida; en ese caso devuelve
/// el apunte a la ficha.
class ModoCocinaPantalla extends ConsumerStatefulWidget {
  /// Crea el modo cocina.
  ///
  /// Args:
  ///   id: receta a cocinar.
  ///   datos: raciones y si ya está apuntada.
  const ModoCocinaPantalla({required this.id, required this.datos, super.key});

  /// Receta.
  final int id;

  /// Raciones y estado del apunte.
  final DatosCocina datos;

  @override
  ConsumerState<ModoCocinaPantalla> createState() => _ModoCocinaEstado();
}

class _ModoCocinaEstado extends ConsumerState<ModoCocinaPantalla> {
  int _paso = 0;
  bool _preparando = true;
  bool _terminado = false;
  bool _escuchando = false;

  /// Estado de la lectura del paso, visible en pantalla.
  EstadoVoz _estadoVoz = EstadoVoz.parada;

  /// Lectura vigente: las que terminan tarde no pisan el estado nuevo.
  int _lectura = 0;

  /// Segundo plato elegido desde la preparación, si se añadió aquí.
  int? _otroElegido;
  bool _recordando = false;
  bool _despues = false;
  DateTime? _inicio;

  /// Temporizador que se muestra en grande (al ponerlo o al acabar) hasta
  /// que se toca la pantalla, y lo que dice el paso sobre cuándo está listo.
  ({int id, String? listoCuando})? _destacado;

  /// Cambios anotados al terminar, por plato: con dos platos, cada uno
  /// tiene los suyos.
  final Map<int, Set<String>> _notas = {};

  /// Fotos propias por paso («receta:índice» → referencia), ya leídas.
  final Map<String, String?> _fotosPropias = {};
  Timer? _tic;
  late final Voz _voz;
  late final Avisos _avisos;
  late final Temporizadores _relojes;
  late final Escucha _escucha;

  /// Base de los ids de los avisos de temporizador.
  static const _idAvisoTemporizador = 9100;

  @override
  void initState() {
    super.initState();
    _voz = ref.read(vozProvider);
    _avisos = ref.read(avisosProvider);
    _relojes = ref.read(temporizadoresProvider.notifier);
    _escucha = ref.read(escuchaProvider);
    unawaited(PantallaEncendida.pedir());
    unawaited(_restaurarSesion());
    // Al volver de segundo plano, los temporizadores se ponen al día ya.
    _ciclo = AppLifecycleListener(onResume: _segundo);
  }

  late final AppLifecycleListener _ciclo;

  @override
  void dispose() {
    _ciclo.dispose();
    _tic?.cancel();
    for (final t in _relojes.lista) {
      _cancelarAviso(t.id);
    }
    unawaited(_voz.callar());
    unawaited(_escucha.parar());
    unawaited(PantallaEncendida.soltar());
    super.dispose();
  }

  void _cancelarAviso(int id) => unawaited(
    _avisos.cancelar(_idAvisoTemporizador + id).catchError((Object _) {}),
  );

  /// Id del segundo plato: el de la ficha o el añadido en preparación.
  int? get _otroId => _otroElegido ?? widget.datos.otro;

  /// Segundo plato, si se cocina a la vez y ya está cargado.
  Receta? get _otra => switch (_otroId) {
    final id? => ref.watch(recetaProvider(id)).value,
    null => null,
  };

  /// Elige un segundo plato desde la preparación y cocina los dos a la
  /// vez, sin salir del modo cocina.
  Future<void> _elegirOtro() async {
    final textos = Textos.of(context);
    final recetas = await ref.read(recetasProvider.future);
    if (!mounted) return;
    final otro = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            ListTile(
              title: Text(
                textos.cocinarDosPlatos,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: Text(textos.cocinarDosPlatosDetalle),
            ),
            for (final r in recetas)
              if (r.id != widget.id && r.guion != null && !r.archivada)
                ListTile(
                  leading: const Icon(Icons.restaurant_menu_outlined),
                  title: Text(r.titulo),
                  subtitle: Text(textos.minutos(r.minutos)),
                  onTap: () => Navigator.pop(context, r.id),
                ),
          ],
        ),
      ),
    );
    if (otro != null && mounted) setState(() => _otroElegido = otro);
  }

  /// Receta de cada plato (0 la principal, 1 la segunda).
  Receta _recetaDe(int plato, Receta receta) =>
      plato == 1 ? (_otra ?? receta) : receta;

  /// Plan de los dos platos a la vez; null con un solo plato o si alguno
  /// no tiene guion.
  PlanCombinado? _combinado(Receta receta) {
    final otra = _otra;
    if (otra == null || widget.datos.nivel == NivelCocina.recordatorio) {
      return null;
    }
    final (g1, g2) = (receta.guion, otra.guion);
    if (g1 == null || g2 == null) return null;
    final ritmo = ref.watch(ritmoProvider).value ?? 1;
    return combinar(
      [(g1, planificar(g1, ritmo: ritmo)), (g2, planificar(g2, ritmo: ritmo))],
      cocina: ref.watch(cocinaProvider).value ?? const Cocina(),
      desfase: _despues ? 15 : 0,
    );
  }

  /// Pasos de una receta en el orden de su plan.
  List<(PasoVisible, TareaPlan?)> _pasosDe(Receta receta, PlanCocina? plan) {
    final base = switch (receta.guion) {
      final g? => pasosParaNivel(g, widget.datos.nivel),
      null => pasosSencillos(receta.pasos),
    };
    return pasosDelPlan(base, plan, seguridadDe(receta));
  }

  /// Pasos en el orden del plan, con el de alergias delante si hace falta.
  /// Con dos platos, los pasos de los dos se mezclan por su hora.
  List<(PasoVisible, TareaPlan?, int)> _pasos(Receta receta, PlanCocina? plan) {
    final otra = _otra;
    final alergia = pasoAlergias(ref.watch(alergiasMesaProvider), {
      ...receta.alergenos,
      ...?otra?.alergenos,
    });
    final combinado = _combinado(receta);
    final lista = <(PasoVisible, TareaPlan?, int)>[];
    if (otra == null) {
      lista.addAll([for (final (p, t) in _pasosDe(receta, plan)) (p, t, 0)]);
    } else if (combinado == null) {
      // Sin plan común (algún plato sin guion o nivel recordatorio) los
      // dos platos se cocinan igual: primero los pasos de uno y después
      // los del otro, con el turno bien claro en pantalla. Antes el
      // segundo plato desaparecía de los pasos.
      lista.addAll([for (final (p, t) in _pasosDe(receta, plan)) (p, t, 0)]);
      lista.addAll([for (final (p, t) in _pasosDe(otra, null)) (p, t, 1)]);
    } else {
      final uno = _pasosDe(receta, combinado.planes[0]);
      final dos = _pasosDe(otra, combinado.planes[1]);
      // Un paso sin hora va a la hora del anterior de su plato.
      List<(PasoVisible, TareaPlan?, int, int)> conHora(
        List<(PasoVisible, TareaPlan?)> pasos,
        int plato,
      ) {
        var hora = 0;
        return [
          for (final (p, t) in pasos) (p, t, plato, hora = t?.inicio ?? hora),
        ];
      }

      final todos = [...conHora(uno, 0), ...conHora(dos, 1)];
      // Orden estable: por hora y, a la misma hora, primero el plato 0.
      final orden = [for (var i = 0; i < todos.length; i++) i]
        ..sort((a, b) {
          final x = todos[a].$4 - todos[b].$4;
          return x != 0 ? x : a - b;
        });
      lista.addAll([
        for (final i in orden) (todos[i].$1, todos[i].$2, todos[i].$3),
      ]);
    }
    // Preparación fusionada: los pasos de dejar todo preparado de
    // cada plato se juntan en uno solo, siempre el primero tras el
    // aviso previo de alergias, nunca a mitad de la sesión cuando
    // aparece el segundo plato por primera vez.
    bool esPreparacion(PasoVisible paso) =>
        paso.texto.startsWith('Prepara y deja a mano todos los ingredientes');
    final preparaciones = [
      for (final e in lista)
        if (esPreparacion(e.$1)) e,
    ];
    final resto = [
      for (final e in lista)
        if (!esPreparacion(e.$1)) e,
    ];
    if (preparaciones.isEmpty) {
      return [if (alergia != null) (alergia, null, 0), ...lista];
    }
    String detalle(PasoVisible paso) {
      final i = paso.texto.indexOf(':');
      return i < 0 ? paso.texto : paso.texto.substring(i + 1).trim();
    }

    final fusionada = PasoVisible(
      fase: 'Preparación',
      texto: otra == null
          ? preparaciones.first.$1.texto
          : 'Deja todo preparado antes de empezar, de los dos platos. '
                'Para ${receta.titulo}: ${detalle(preparaciones.firstWhere((e) => e.$3 == 0, orElse: () => preparaciones.first).$1)} '
                'Para ${otra.titulo}: ${detalle(preparaciones.firstWhere((e) => e.$3 == 1, orElse: () => preparaciones.last).$1)} '
                'Con todo medido y a la vista no buscarás nada con el '
                'fuego encendido.',
      porque: preparaciones.first.$1.porque,
    );
    return [
      if (alergia != null) (alergia, null, 0),
      (fusionada, null, 0),
      ...resto,
    ];
  }

  /// Plan del plato principal (o de los dos juntos, para el resumen).
  PlanCocina? _plan(Receta receta) {
    if (widget.datos.nivel == NivelCocina.recordatorio) return null;
    final combinado = _combinado(receta);
    if (combinado != null) {
      return PlanCocina(
        tareas: [for (final t in combinado.tareas) t.tarea],
        avisos: [for (final p in combinado.planes) ...p.avisos],
        previas: [for (final p in combinado.planes) ...p.previas],
        enSerie: combinado.porSeparado,
      );
    }
    return planDe(
      receta,
      ref.watch(ritmoProvider).value ?? 1,
      cocina: ref.watch(cocinaProvider).value ?? const Cocina(),
    );
  }

  /// Plan de un plato con las horas del plan común.
  PlanCocina? _planDe(int plato, Receta receta) =>
      _combinado(receta)?.planes[plato] ?? (plato == 0 ? _plan(receta) : null);

  /// Nombre corto del plato para los relojes y la voz; vacío con un plato.
  String _prefijo(int plato, Receta receta) =>
      _otra == null ? '' : '${_recetaDe(plato, receta).titulo}: ';

  void _alternarReloj(
    int id,
    String nombre,
    Duration total, {
    String? listoCuando,
  }) {
    final t = _relojes.alternar(id, nombre, total);
    if (t.enMarcha) {
      // Que se note que ha empezado: sonido, vibración y el reloj en grande.
      unawaited(SystemSound.play(SystemSoundType.click));
      unawaited(HapticFeedback.mediumImpact());
      setState(() => _destacado = (id: id, listoCuando: listoCuando));
      final cuando = ref.read(relojProvider).ahora().add(t.restante);
      final textos = Textos.of(context);
      unawaited(
        _avisos
            .programarUnaVez(
              _idAvisoTemporizador + id,
              cuando,
              textos.temporizadorListo(nombre),
              textos.temporizadorListoCuerpo,
            )
            .catchError((Object _) {}),
      );
    } else {
      _cancelarAviso(id);
    }
    _asegurarTic();
  }

  void _asegurarTic() {
    final alguno = _relojes.lista.any((t) => t.enMarcha && !t.cumplido);
    if (alguno && _tic == null) {
      _tic = Timer.periodic(const Duration(seconds: 1), (_) => _segundo());
    } else if (!alguno) {
      _tic?.cancel();
      _tic = null;
    }
  }

  void _segundo() {
    if (!mounted) return;
    final cumplidos = _relojes.tic();
    if (cumplidos.isNotEmpty) {
      setState(() => _destacado = (id: cumplidos.last.id, listoCuando: null));
    }
    for (final t in cumplidos) {
      unawaited(HapticFeedback.vibrate());
      unawaited(SystemSound.play(SystemSoundType.alert));
      // Sin aviso abajo: taparía los botones; lo dice la vista grande.
      unawaited(_voz.leer(Textos.of(context).temporizadorListo(t.nombre)));
    }
    _asegurarTic();
  }

  /// Clave de la sesión de cocina en curso: plato(s) y paso, para
  /// retomar donde iba si se cierra la app a mitad de cocinar.
  static const _claveSesion = 'sesion_cocina';

  Future<void> _guardarSesion() => ref
      .read(repositorioAjustesProvider)
      .escribir(
        _claveSesion,
        jsonEncode({
          'id': widget.id,
          'otro': _otroId,
          'paso': _paso,
          'preparando': _preparando,
        }),
      );

  Future<void> _restaurarSesion() async {
    final guardado = await ref
        .read(repositorioAjustesProvider)
        .leer(_claveSesion);
    if (guardado == null || guardado.isEmpty || !mounted) return;
    try {
      final datos = jsonDecode(guardado) as Map<String, Object?>;
      if (datos['id'] != widget.id) return;
      setState(() {
        if (datos['otro'] is int && widget.datos.otro == null) {
          _otroElegido = datos['otro']! as int;
        }
        _paso = datos['paso'] is int ? datos['paso']! as int : 0;
        _preparando = datos['preparando'] != false;
        if (!_preparando) _inicio ??= ref.read(relojProvider).ahora();
      });
    } on Object {
      // Sesión ilegible: se empieza de cero, sin bloquear cocinar.
    }
  }

  void _ir(int paso) {
    _lectura++;
    unawaited(_voz.callar());
    setState(() {
      _paso = paso;
      _estadoVoz = EstadoVoz.parada;
    });
    unawaited(_guardarSesion());
  }

  void _empezar() {
    setState(() {
      _preparando = false;
      _inicio = ref.read(relojProvider).ahora();
    });
    unawaited(_guardarSesion());
  }

  void _terminar(Receta receta, PlanCocina? plan) {
    setState(() => _terminado = true);
    unawaited(ref.read(repositorioAjustesProvider).escribir(_claveSesion, ''));
    unawaited(
      tocaRecuerdaGuardar(ref.read(repositorioAjustesProvider)).then((si) {
        if (mounted && si) setState(() => _recordando = true);
      }),
    );
    // El «¿qué tal?» se programa para cada plato cocinado, también el
    // segundo: gustos y restos de los dos.
    for (final r in [receta, ?_otra]) {
      unawaited(
        ref
            .read(queTalProvider.notifier)
            .programar(
              r,
              previstas: racionesDeMas(
                widget.datos.raciones,
                ref.read(presentesProvider).length,
              ),
            ),
      );
    }
    // Tras «¡Listo! Buen provecho», en «Ideas de hoy» aparecerá
    // «Habéis comido:» por cada plato para preguntar si gustó,
    // cuando ya han comido. Quién comió cada plato sale de la
    // elección; si no había elección, de quienes están marcados.
    final eleccion = ref.read(eleccionProvider).value;
    final presentesIds = ref.read(presentesProvider);
    final todos = ref.read(comensalesTodosProvider).value ?? const [];
    unawaited(
      registrarCocinados(ref, [
        for (final r in [receta, ?_otra])
          (
            receta: r,
            paraIds:
                eleccion?.platos
                    .where((p) => p.recetaId == r.id)
                    .firstOrNull
                    ?.paraIds ??
                presentesIds.toList(),
            paraNombres:
                eleccion?.platos
                    .where((p) => p.recetaId == r.id)
                    .firstOrNull
                    ?.paraNombres ??
                [
                  for (final c in todos)
                    if (presentesIds.contains(c.id)) c.nombre,
                ],
          ),
      ]),
    );
    for (final r in [receta, ?_otra]) {
      unawaited(
        ref
            .read(anotarGestoProvider)
            .cocinada(
              r.id,
              ref.read(presentesProvider),
              Dia.de(ref.read(relojProvider).ahora()),
            ),
      );
    }
    final inicio = _inicio;
    if (plan != null && inicio != null) {
      final real = ref.read(relojProvider).ahora().difference(inicio).inMinutes;
      // Menos de 5 minutos: se ha pasado los pasos sin cocinar.
      if (real >= 5) unawaited(aprenderRitmo(ref, plan.total, real));
    }
  }

  Future<void> _apuntar() async {
    if (!await asegurarQuienCome(context, ref)) return;
    try {
      final apunte = await apuntarHoy(ref, widget.id);
      if (mounted) context.pop(apunte);
    } on ErrorDominio catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.mensaje)));
    }
  }

  /// Escucha una orden y la ejecuta.
  Future<void> _escuchar(Receta receta) async {
    final textos = Textos.of(context);
    final mensajero = ScaffoldMessenger.of(context);
    await _voz.callar();
    setState(() => _escuchando = true);
    final (frase, fallo) = await _escucha.escuchar();
    if (!mounted) return;
    setState(() => _escuchando = false);
    if (fallo != null) {
      mensajero
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(switch (fallo) {
              FalloEscucha.sinPermiso => textos.vozSinPermiso,
              FalloEscucha.noDisponible => textos.vozNoDisponible,
              FalloEscucha.silencio => textos.vozSilencio,
            }),
          ),
        );
      return;
    }
    final orden = interpretarOrden(frase!);
    if (orden == null) {
      mensajero
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(textos.vozNoEntendida(frase))));
      return;
    }
    _ejecutar(orden, receta);
  }

  void _ejecutar(OrdenVoz orden, Receta receta) {
    final textos = Textos.of(context);
    final plan = _plan(receta);
    final pasos = _pasos(receta, plan);
    final (paso, tarea, _) = pasos[_paso.clamp(0, pasos.length - 1)];
    void decir(String t) => unawaited(_voz.leer(t));
    switch (orden) {
      case Siguiente():
        if (_preparando) {
          _empezar();
        } else if (_paso < pasos.length - 1) {
          _ir(_paso + 1);
          _leerPaso(pasos, _paso);
        } else {
          _terminar(receta, plan);
        }
      case Atras():
        if (_paso > 0) {
          _ir(_paso - 1);
          _leerPaso(pasos, _paso);
        }
      case Repite():
        _leerPaso(pasos, _paso);
      case CuantoQueda():
        final activos = [
          for (final t in _relojes.lista)
            if (!t.cumplido) textos.quedaReloj(t.nombre, hablado(t.restante)),
        ];
        decir(activos.isEmpty ? textos.sinTemporizadores : activos.join('. '));
      case PonTemporizador(:final minutos):
        _alternarReloj(
          2000 + minutos,
          textos.minutos(minutos),
          Duration(minutes: minutos),
        );
        decir(textos.temporizadorPuesto(minutos));
      case Pausa():
        _relojes.pausarTodos();
        for (final t in _relojes.lista) {
          if (!t.enMarcha) _cancelarAviso(t.id);
        }
        _asegurarTic();
      case Cantidad(:final ingrediente):
        final lineas = [
          for (final r in [receta, ?_otra])
            for (final l in r.ingredientes)
              escalarIngrediente(
                l.texto,
                widget.datos.racionesDe(r.id == receta.id ? 0 : 1) / r.raciones,
              ),
        ];
        decir(
          lineaDeCantidad(ingrediente, lineas) ?? textos.noLoVeo(ingrediente),
        );
      case QueHagoMientras():
        decir(
          _mientras(pasos, _paso, paso, tarea, textos) ?? textos.nadaMientras,
        );
      case Ayuda():
        decir(textos.vozAyuda);
    }
  }

  void _leerPaso(List<(PasoVisible, TareaPlan?, int)> pasos, int i) {
    final (paso, _, plato) = pasos[i.clamp(0, pasos.length - 1)];
    final textos = Textos.of(context);
    final receta = ref.read(recetaProvider(widget.id)).value;
    final lectura = ++_lectura;
    setState(() => _estadoVoz = EstadoVoz.leyendo);
    unawaited(
      _voz
          .leer(
            [
              // El aviso previo no cuenta como paso de la receta.
              '${textos.pasoDe(pasos.take(i + 1).where((p) => !p.$1.esPrevio).length, pasos.where((p) => !p.$1.esPrevio).length)}.',
              if (receta != null)
                _prefijo(plato, receta) + paso.texto
              else
                paso.texto,
              ?paso.listoCuando,
              ...paso.criticos,
            ].join(' '),
          )
          .then((_) {
            // Al terminar sola vuelve a «parada»; si se pausó, el estado
            // ya es otro y no se pisa.
            if (mounted &&
                lectura == _lectura &&
                _estadoVoz == EstadoVoz.leyendo) {
              setState(() => _estadoVoz = EstadoVoz.parada);
            }
          }),
    );
  }

  /// Pausa la lectura del paso donde va.
  void _pausarLectura() {
    setState(() => _estadoVoz = EstadoVoz.pausada);
    unawaited(_voz.pausar());
  }

  /// Sigue leyendo el paso donde se pausó.
  void _reanudarLectura() {
    final lectura = _lectura;
    setState(() => _estadoVoz = EstadoVoz.leyendo);
    unawaited(
      _voz.reanudar().then((_) {
        if (mounted && lectura == _lectura && _estadoVoz == EstadoVoz.leyendo) {
          setState(() => _estadoVoz = EstadoVoz.parada);
        }
      }),
    );
  }

  /// Qué hacer durante la espera del paso actual: la siguiente tarea
  /// adelantada, o lo que propone la receta.
  String? _mientras(
    List<(PasoVisible, TareaPlan?, int)> pasos,
    int i,
    PasoVisible paso,
    TareaPlan? tarea,
    Textos textos,
  ) {
    if (tarea == null || tarea.tipo == TipoTarea.activa) return null;
    if (i + 1 < pasos.length) {
      final (siguiente, t, _) = pasos[i + 1];
      if (t?.durante == tarea.paso) return siguiente.texto;
    }
    return paso.mientras ??
        (tarea.tipo == TipoTarea.espera && tarea.duracion >= 5
            ? textos.recogeMientras
            : null);
  }

  String _claveFotoPropia(int recetaId, int indice) =>
      'foto_paso_${recetaId}_$indice';

  /// Foto propia de este paso, si la usuaria ya hizo una. Manda sobre la
  /// del banco de acciones.
  Future<String?> _fotoPropia(int recetaId, int indice) async {
    final clave = _claveFotoPropia(recetaId, indice);
    if (_fotosPropias.containsKey(clave)) return _fotosPropias[clave];
    final foto = await ref.read(repositorioAjustesProvider).leer(clave);
    _fotosPropias[clave] = foto;
    return foto;
  }

  /// Guarda una foto propia para este paso (cámara o galería).
  Future<void> _ponerFotoPropia(int recetaId, int indice) async {
    final textos = Textos.of(context);
    final fuente = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(textos.importarCamara),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(textos.importarGaleria),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (fuente == null) return;
    final elegida = await ImagePicker().pickImage(
      source: fuente,
      maxWidth: 1280,
      imageQuality: 80,
    );
    if (elegida == null || !mounted) return;
    final foto = await ref.read(almacenFotosProvider).importar(elegida.path);
    if (foto == null || !mounted) return;
    final clave = _claveFotoPropia(recetaId, indice);
    await ref.read(repositorioAjustesProvider).escribir(clave, foto);
    setState(() => _fotosPropias[clave] = foto);
  }

  // Sigue el tema elegido: claro «Clara y directa» de día y oscuro
  // «Noche en la cocina» de noche, sin imponer uno al cocinar.
  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    // Mantiene vivos los temporizadores mientras dura la sesión.
    ref.watch(temporizadoresProvider);
    final receta = ref.watch(recetaProvider(widget.id));
    final r = receta.value;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: textos.salirCocina,
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        centerTitle: true,
        title: Text(
          [
            if (_otra case final o?)
              textos.dosPlatos(r?.titulo ?? '', o.titulo)
            else
              r?.titulo ?? '',
            textos.raciones(widget.datos.raciones),
          ].join(' · '),
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Paleta.de(context).textoSecundario),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (r != null && !_terminado)
            IconButton(
              tooltip: _escuchando ? textos.escuchando : textos.ordenVoz,
              isSelected: _escuchando,
              onPressed: _escuchando ? null : () => _escuchar(r),
              icon: const Icon(Icons.mic_none),
              selectedIcon: const Icon(Icons.mic),
            ),
          Tooltip(
            message: textos.pantallaEncendida,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Icon(
                Icons.light_mode_outlined,
                color: Paleta.de(context).positivo,
                semanticLabel: textos.pantallaEncendida,
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(child: _cuerpo(context, receta)),
          if (_destacado case final d?)
            Positioned.fill(
              child: RelojDestacado(
                temporizador: ref
                    .watch(temporizadoresProvider)
                    .where((t) => t.id == d.id)
                    .firstOrNull,
                listoCuando: d.listoCuando,
                alTocar: () => setState(() => _destacado = null),
              ),
            ),
        ],
      ),
    );
  }

  Widget _cuerpo(BuildContext context, AsyncValue<Receta?> receta) {
    final textos = Textos.of(context);
    return Cargando(
      valor: receta,
      datos: (receta) => receta == null
          ? Center(child: Text(textos.recetaNoExiste))
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: _terminado && _recordando
                    ? RecuerdaGuardar(
                        receta: receta,
                        alTerminar: () => setState(() => _recordando = false),
                      )
                    : _terminado
                    ? _fin(context, receta)
                    : _otroId != null && _otra == null
                    ? const Center(child: CircularProgressIndicator())
                    : _preparando
                    ? PreparacionVista(
                        receta: receta,
                        raciones: widget.datos.raciones,
                        racionesOtra: widget.datos.racionesOtro,
                        plan: _plan(receta),
                        seguridad: [
                          ...seguridadDe(receta),
                          if (_otra case final o?) ...seguridadDe(o),
                        ],
                        alEmpezar: _empezar,
                        otra: _otra,
                        combinado: _combinado(receta),
                        despues: _despues,
                        alCambiarDespues: (v) => setState(() => _despues = v),
                        alAnadirOtro: receta.guion == null ? null : _elegirOtro,
                      )
                    : _pasoActual(context, receta),
              ),
            ),
    );
  }

  Widget _pasoActual(BuildContext context, Receta receta) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final c = Paleta.de(context);
    final plan = _plan(receta);
    final pasos = _pasos(receta, plan);
    final total = pasos.length;
    final indice = _paso.clamp(0, total - 1);
    final (paso, tarea, plato) = pasos[indice];
    // Al cambiar de plato dejando algo reposando o sin usar, el paso
    // termina diciéndolo y nombrando el plato al que se pasa.
    final cambiaSiguiente =
        indice + 1 < total && _otra != null && pasos[indice + 1].$3 != plato;
    final dejaAlgo =
        tarea?.tipo == TipoTarea.espera ||
        tarea?.tipo == TipoTarea.vigilada ||
        RegExp(
          r'repos|reserva|aparta|deja|tapa',
          caseSensitive: false,
        ).hasMatch(paso.texto);
    final texto = cambiaSiguiente && !paso.esPrevio
        ? '${paso.texto} ${dejaAlgo ? 'Reserva lo de ${_recetaDe(plato, receta).titulo} y pasemos' : 'Pasemos'} '
              'al otro plato: '
              '${_recetaDe(pasos[indice + 1].$3, receta).titulo}.'
        : paso.texto;
    final suya = _recetaDe(plato, receta);
    final planSuyo = _planDe(plato, receta);
    final factor = widget.datos.racionesDe(plato) / suya.raciones;
    final lineas = [for (final l in suya.ingredientes) l.texto];
    final usa = cantidadesDe(paso, lineas, factor);
    final duracion = duracionDe(paso);
    final ultimo = indice == total - 1;
    final relojes = ref.watch(temporizadoresProvider);
    // Cada plato tiene sus relojes: el del segundo va en otra centena.
    final idReloj = plato * 5000 + (tarea?.paso ?? 1000 + indice);
    final nombreReloj =
        _prefijo(plato, receta) + (tarea?.fase ?? textos.pasoN(indice + 1));
    final relojAqui = relojes.where((t) => t.id == idReloj).firstOrNull;
    final mostrado = relojAqui?.restante ?? duracion;
    final mientras = _mientras(pasos, indice, paso, tarea, textos);
    final durante = tarea?.durante == null
        ? null
        : planSuyo?.tareas.where((t) => t.paso == tarea!.durante).firstOrNull;
    final avisos = [
      for (final a in plan?.avisos ?? const <AvisoPlan>[])
        if (tarea != null &&
            tarea.inicio <= a.minuto &&
            (indice + 1 >= total ||
                (pasos[indice + 1].$2?.inicio ?? 1 << 30) > a.minuto))
          a.texto,
    ];
    final siguiente = ultimo
        ? null
        : _prefijo(pasos[indice + 1].$3, receta) + pasos[indice + 1].$1.texto;
    // Turno de cada plato: en qué paso va cada uno y si el siguiente
    // paso cambia de plato, para que nunca haya duda de qué toca.
    final pasosDelPlato = pasos.where((p) => p.$3 == plato).length;
    final pasoEnPlato = pasos
        .take(indice + 1)
        .where((p) => p.$3 == plato)
        .length;
    final cambiaDePlato =
        !ultimo && _otra != null && pasos[indice + 1].$3 != plato;
    final colorPlato = plato == 0 ? c.aviso : c.positivo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var i = 0; i < total; i++)
              Expanded(
                child: Container(
                  height: i == indice ? 9 : 5,
                  margin: EdgeInsets.only(right: i < total - 1 ? 6 : 0),
                  decoration: BoxDecoration(
                    // Cada tramo lleva el color de su plato: se ve de un
                    // vistazo cuánto queda de cada uno.
                    color: i <= indice
                        ? (_otra == null
                              ? c.acento
                              : pasos[i].$3 == 0
                              ? c.aviso
                              : c.positivo)
                        : c.borde,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          paso.esPrevio
              ? 'ANTES DE EMPEZAR · AVISO PREVIO'
              : textos
                    .pasoDe(
                      pasos
                          .take(indice + 1)
                          .where((p) => !p.$1.esPrevio)
                          .length,
                      pasos.where((p) => !p.$1.esPrevio).length,
                    )
                    .toUpperCase(),
          style: tema.textTheme.labelLarge?.copyWith(
            color: c.acento,
            letterSpacing: 0.6,
          ),
        ),
        if (_otra != null && !paso.esPrevio) ...[
          const SizedBox(height: 8),
          // Turno bien claro: qué plato toca ahora, con su color y en
          // qué paso va ese plato. El otro espera su turno.
          Semantics(
            liveRegion: true,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colorPlato.withValues(alpha: 0.16),
                border: Border.all(color: colorPlato, width: 2),
                borderRadius: BorderRadius.circular(c.radio),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: colorPlato,
                      child: Text(
                        '${plato + 1}',
                        style: tema.textTheme.titleMedium?.copyWith(
                          color: c.fondo,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ahora toca: ${suya.titulo}',
                            style: tema.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Paso $pasoEnPlato de $pasosDelPlato de este '
                            'plato · el otro plato espera su turno'
                            '${indice > 0 && !pasos[indice - 1].$1.esPrevio ? '\nVenías de ${_recetaDe(pasos[indice - 1].$3, receta).titulo}: ${_primeraFrase(pasos[indice - 1].$1.texto)}' : ''}',
                            style: tema.textTheme.bodySmall?.copyWith(
                              color: c.textoSecundario,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        if (relojes.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in relojes)
                  InputChip(
                    avatar: CircleAvatar(
                      radius: 9,
                      backgroundColor: _otra == null
                          ? c.acento
                          : t.id >= 5000
                          ? c.positivo
                          : c.aviso,
                      child: Icon(
                        t.cumplido
                            ? Icons.notifications_active_outlined
                            : (t.enMarcha ? Icons.timer_outlined : Icons.pause),
                        size: 12,
                        color: c.fondo,
                      ),
                    ),
                    label: Text(
                      t.cumplido
                          ? textos.temporizadorListo(t.nombre)
                          : '${t.nombre} · ${reloj(t.restante)}',
                    ),
                    onPressed: t.cumplido
                        ? null
                        : () => _alternarReloj(t.id, t.nombre, t.total),
                    onDeleted: () {
                      _relojes.quitar(t.id);
                      _cancelarAviso(t.id);
                      _asegurarTic();
                    },
                    deleteButtonTooltipMessage: textos.quitarTemporizador,
                  ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Expanded(
          child: SingleChildScrollView(
            // Margen inferior: nada queda oculto tras la fila fija.
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (tarea != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _TipoTareaEtiqueta(tarea: tarea),
                  ),
                if (durante != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      textos.aprovechaEspera(_primeraFrase(durante.texto)),
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: c.positivo,
                      ),
                    ),
                  ),
                for (final a in avisos)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(Icons.local_fire_department, color: c.aviso),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(a, style: tema.textTheme.titleMedium),
                        ),
                      ],
                    ),
                  ),
                if (paso.fase case final f?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      f,
                      style: tema.textTheme.titleMedium?.copyWith(
                        color: c.textoSecundario,
                      ),
                    ),
                  ),
                // Foto acorde al paso concreto: la propia si existe; si
                // no, la del banco de acciones que encaje con la acción
                // y el ingrediente; si ninguna encaja, sin foto.
                FutureBuilder<String?>(
                  future: _fotoPropia(suya.id, pasoEnPlato - 1),
                  builder: (context, snap) {
                    final propia = snap.data;
                    if (propia != null) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: FotoReceta(propia, alto: 280, radio: c.radio),
                      );
                    }
                    final claveBanco = fotoAccionPara(texto, usa);
                    return claveBanco == null
                        ? const SizedBox.shrink()
                        : FotoDelPaso(claveBanco);
                  },
                ),
                Text(
                  texto,
                  style: tema.textTheme.headlineSmall?.copyWith(height: 1.3),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _ponerFotoPropia(suya.id, pasoEnPlato - 1),
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(textos.miFotoPaso),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    fotoAccionPara(texto, usa) == null
                        ? textos.sinFotoPasoAyuda
                        : textos.miFotoPasoAyuda,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: c.textoSecundario,
                    ),
                  ),
                ),
                DetallesPaso(paso),
                if (mientras != null && paso.mientras == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      textos.mientrasEspera(mientras),
                      style: tema.textTheme.bodyLarge?.copyWith(
                        color: c.positivo,
                      ),
                    ),
                  ),
                // «En este paso», el cronómetro, «Después» y el estado de
                // la voz van dentro del desplazamiento: el paso y su foto
                // son los protagonistas y ningún pie fijo los tapa. Solo
                // quedan fijos Anterior / Hecho, para no perderlos de vista.
                const SizedBox(height: 16),
                if (usa.isNotEmpty) ...[
                  Text(
                    textos.enEstePaso,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: c.textoSecundario,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final u in usa)
                        Chip(
                          label: Text(u),
                          backgroundColor: c.superficie,
                          side: BorderSide.none,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                if (duracion != null && mostrado != null) ...[
                  Semantics(
                    button: true,
                    label: textos.temporizadorDe(reloj(mostrado)),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(72),
                        backgroundColor: c.superficie,
                        side: BorderSide(color: c.borde),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: () => _alternarReloj(
                        idReloj,
                        nombreReloj,
                        duracion,
                        listoCuando: paso.listoCuando,
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.timer_outlined, color: c.acento),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Semantics(
                              liveRegion: relojAqui?.cumplido ?? false,
                              child: Text(
                                relojAqui?.cumplido ?? false
                                    ? textos.tiempoCumplido(indice + 1)
                                    : _otra == null
                                    ? reloj(mostrado)
                                    : '${suya.titulo}: ${reloj(mostrado)}',
                                style:
                                    (relojAqui?.cumplido ?? false
                                            ? tema.textTheme.titleLarge
                                            : tema.textTheme.headlineMedium)
                                        ?.copyWith(
                                          color: relojAqui?.cumplido ?? false
                                              ? c.acento
                                              : c.texto,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                              ),
                            ),
                          ),
                          Text(
                            relojAqui != null && relojAqui.enMarcha
                                ? textos.pausar
                                : textos.iniciar,
                            style: tema.textTheme.titleMedium?.copyWith(
                              color: c.acento,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (siguiente != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      cambiaDePlato
                          ? 'Después cambias de plato, a '
                                '${_recetaDe(pasos[indice + 1].$3, receta).titulo}: '
                                '${_primeraFrase(pasos[indice + 1].$1.texto)}'
                          : textos.despues(_primeraFrase(siguiente)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: c.textoSecundario,
                      ),
                    ),
                  ),
                if (_estadoVoz != EstadoVoz.parada)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Icon(
                          _estadoVoz == EstadoVoz.leyendo
                              ? Icons.volume_up_outlined
                              : Icons.pause_circle_outline,
                          color: c.acento,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _estadoVoz == EstadoVoz.leyendo
                                ? textos.leyendoPaso
                                : textos.lecturaPausada,
                            style: tema.textTheme.titleMedium?.copyWith(
                              color: c.acento,
                            ),
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: _estadoVoz == EstadoVoz.leyendo
                              ? _pausarLectura
                              : _reanudarLectura,
                          icon: Icon(
                            _estadoVoz == EstadoVoz.leyendo
                                ? Icons.pause
                                : Icons.play_arrow,
                          ),
                          label: Text(
                            _estadoVoz == EstadoVoz.leyendo
                                ? textos.pausarLectura
                                : textos.seguirLeyendo,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: IconButton.outlined(
                tooltip: switch (_estadoVoz) {
                  EstadoVoz.parada => textos.leerPaso,
                  EstadoVoz.leyendo => textos.pausarLectura,
                  EstadoVoz.pausada => textos.seguirLeyendo,
                },
                onPressed: switch (_estadoVoz) {
                  EstadoVoz.parada => () => _leerPaso(pasos, indice),
                  EstadoVoz.leyendo => _pausarLectura,
                  EstadoVoz.pausada => _reanudarLectura,
                },
                icon: Icon(switch (_estadoVoz) {
                  EstadoVoz.parada => Icons.volume_up_outlined,
                  EstadoVoz.leyendo => Icons.pause,
                  EstadoVoz.pausada => Icons.play_arrow,
                }),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(64),
                ),
                onPressed: indice == 0
                    ? () => setState(() => _preparando = true)
                    : () => _ir(indice - 1),
                child: Text(textos.anterior),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(64),
                ),
                onPressed: ultimo
                    ? () => _terminar(receta, plan)
                    : () => _ir(indice + 1),
                child: Text(ultimo ? textos.terminar : textos.hechoSiguiente),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Añade a la nota de la casa un cambio rápido, con la fecha.
  Future<void> _anotar(Receta receta, String nota) async {
    setState(() => (_notas[receta.id] ??= {}).add(nota));
    final dia = Dia.de(ref.read(relojProvider).ahora());
    final linea = '${dia.dia}/${dia.mes}: $nota';
    final actual = (await ref.read(repositorioRecetasProvider).porId(receta.id))
        ?.nota;
    await ref
        .read(repositorioRecetasProvider)
        .guardar(
          receta.copiar(
            nota: actual == null || actual.isEmpty ? linea : '$actual\n$linea',
          ),
        );
    ref.invalidate(recetaProvider(receta.id));
  }

  /// Cambios rápidos de un toque para la próxima vez.
  List<String> _rapidas(Textos textos) => [
    textos.notaMenosSal,
    textos.notaMasSal,
    textos.notaMasTiempo,
    textos.notaMenosTiempo,
  ];

  /// «Otro…»: un cambio escrito (o dictado con el teclado) que se guarda
  /// tal cual en la nota de la casa; no hace falta interpretarlo.
  Future<void> _anotarOtro(Receta receta) async {
    final texto = await showDialog<String>(
      context: context,
      builder: (context) => const _DialogoCambio(),
    );
    final limpio = texto?.trim() ?? '';
    if (limpio.isEmpty || !mounted) return;
    await _anotar(receta, limpio);
  }

  Widget _fin(BuildContext context, Receta receta) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final c = Paleta.de(context);
    final momento = ref
        .watch(peticionProvider)
        .momentoEn(ref.watch(relojProvider).ahora());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              const SizedBox(height: 32),
              Align(
                alignment: Alignment.centerLeft,
                child: Icon(
                  Icons.check_circle_outline,
                  size: 48,
                  color: c.positivo,
                ),
              ),
              const SizedBox(height: 10),
              Semantics(
                header: true,
                child: Text(
                  textos.buenProvecho,
                  style: tema.textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                [receta.titulo, if (_otra case final o?) o.titulo].join(' y '),
                style: tema.textTheme.bodyLarge?.copyWith(
                  color: c.textoSecundario,
                ),
              ),
              const SizedBox(height: 8),
              // Al terminar se pregunta cuánta comida se ha hecho, la
              // dificultad y qué cambiar la próxima vez, por plato. Si
              // ha gustado no se pregunta ahora: primero a comer; eso
              // lo pregunta el «¿qué tal?» una hora después.
              Text(
                'Cuando hayáis comido, en «Ideas de hoy» verás «Habéis comido» '
                'para contar si os ha gustado.',
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: c.textoSecundario,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Si sobra, déjalo enfriar un poco, guárdalo tapado en '
                'la nevera cuanto antes y cómetelo en pocos días; si '
                'dudas de cómo ha estado guardado, no lo aproveches.',
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: c.textoSecundario,
                ),
              ),
              // Un bloque por plato cocinado, con su cuestionario y sus
              // cambios: con dos platos, dos bloques bien separados.
              for (final plato in [receta, ?_otra]) ...[
                const SizedBox(height: 20),
                CuestionarioFinal(receta: plato, conTitulo: _otra != null),
                Text(textos.comoHaSalido, style: tema.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final nota in _rapidas(textos))
                      FilterChip(
                        label: Text(nota),
                        selected: _notas[plato.id]?.contains(nota) ?? false,
                        onSelected: _notas[plato.id]?.contains(nota) ?? false
                            ? null
                            : (_) => _anotar(plato, nota),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.edit_outlined, size: 18),
                      label: Text(textos.notaOtro),
                      onPressed: () => _anotarOtro(plato),
                    ),
                  ],
                ),
                for (final nota in (_notas[plato.id] ?? const <String>{}).where(
                  (n) => !_rapidas(textos).contains(n),
                ))
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      textos.anotadoEnNota(nota),
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: c.positivo,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
        if (!widget.datos.yaApuntada)
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: _apuntar,
            child: Text(
              momento == Momento.comida
                  ? textos.apuntarComidaHoy
                  : textos.apuntarCenaHoy,
            ),
          ),
        TextButton(
          // Tras cocinar no tiene sentido volver a la receta: al inicio.
          onPressed: () => context.go('/hoy'),
          child: Text(textos.volverInicio),
        ),
      ],
    );
  }
}

/// Diálogo de «Otro…»: dueño de su campo de texto, que se libera cuando
/// el diálogo termina de cerrarse.
class _DialogoCambio extends StatefulWidget {
  const _DialogoCambio();

  @override
  State<_DialogoCambio> createState() => _DialogoCambioEstado();
}

class _DialogoCambioEstado extends State<_DialogoCambio> {
  final _control = TextEditingController();

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    return AlertDialog(
      title: Text(textos.notaOtroTitulo),
      content: TextField(
        controller: _control,
        autofocus: true,
        maxLength: 120,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(helperText: textos.notaOtroAyuda),
        onSubmitted: (t) => Navigator.pop(context, t),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(textos.cancelar),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _control.text),
          child: Text(textos.guardar),
        ),
      ],
    );
  }
}

String _primeraFrase(String texto) {
  final i = texto.indexOf('. ');
  return i < 0 ? texto : texto.substring(0, i + 1);
}

/// Cómo ocupa el paso a quien cocina.
class _TipoTareaEtiqueta extends StatelessWidget {
  const _TipoTareaEtiqueta({required this.tarea});

  final TareaPlan tarea;

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final c = Paleta.de(context);
    final (icono, texto, color) = switch (tarea.tipo) {
      TipoTarea.activa => (
        Icons.back_hand_outlined,
        textos.tareaActiva,
        c.texto,
      ),
      TipoTarea.vigilada => (
        Icons.local_fire_department_outlined,
        textos.tareaVigilada,
        c.aviso,
      ),
      TipoTarea.espera => (
        Icons.hourglass_bottom,
        textos.tareaEspera(tarea.duracion),
        c.positivo,
      ),
    };
    return Row(
      children: [
        Icon(icono, size: 18, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            texto,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
