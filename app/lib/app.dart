import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'ajustes/modo_sencillo.dart';
import 'ajustes/preferencia_tema.dart';
import 'ajustes/servicios.dart';
import 'comun/reloj.dart';
import 'importar/canal_compartir.dart';
import 'l10n/app_localizations.dart';
import 'rutas.dart';
import 'tema/tema.dart';

/// Raíz de la interfaz: tema, idioma y navegación.
class App extends ConsumerStatefulWidget {
  /// Crea la app.
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  late final GoRouter _rutas = crearRutas();
  final _compartir = CanalCompartir();
  StreamSubscription<String>? _suscripcion;
  late final AppLifecycleListener _ciclo;

  /// Despertador del tema automático en la próxima frontera (20:00 o
  /// 07:00), para cambiar con la app abierta sin esperar a reabrirla.
  Timer? _fronteraTema;

  /// Frontera ya despertada: no se vuelve a programar la misma.
  DateTime? _fronteraHecha;

  @override
  void initState() {
    super.initState();
    // Al volver de segundo plano, lo que depende de «hoy» se recalcula.
    final despertares = ref.read(despertaresProvider.notifier);
    _ciclo = AppLifecycleListener(onResume: despertares.despertar);
    _suscripcion = _compartir.textos.listen(_abrirImportar);
    // Al tocar el aviso de la hora de cocinar: «Ideas de hoy» con la
    // hoja de añadir un plato abierta, para apuntarlo en ese momento.
    alTocarAviso = (carga) {
      if (carga == cargaAnadirPlato) _rutas.go('/hoy?anadir=1');
    };
    unawaited(
      _compartir.pendiente().then((t) => t == null ? null : _abrirImportar(t)),
    );
  }

  void _abrirImportar(String texto) =>
      unawaited(_rutas.push('/importar', extra: texto));

  @override
  void dispose() {
    _ciclo.dispose();
    unawaited(_suscripcion?.cancel());
    unawaited(_compartir.cerrar());
    _rutas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preferencia = ref.watch(preferenciaTemaProvider);
    final sencillo = ref.watch(modoSencilloProvider).value ?? false;
    // En automático manda la hora local; al llegar a la frontera
    // (20:00/07:00) con la app abierta, se repinta sola.
    final ahora = ref.watch(relojProvider).ahora();
    _fronteraTema?.cancel();
    if (preferencia == PreferenciaTema.automatico) {
      final frontera = proximoCambioTemaAutomatico(ahora);
      if (frontera != _fronteraHecha) {
        _fronteraTema = Timer(
          frontera.difference(ahora) + const Duration(seconds: 1),
          () {
            _fronteraHecha = frontera;
            if (mounted) setState(() {});
          },
        );
      }
    }
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      builder: (context, hijo) {
        if (!sencillo) return hijo!;
        final media = MediaQuery.of(context);
        final escala = media.textScaler.scale(1);
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(
              escala < escalaModoSencillo ? escalaModoSencillo : escala,
            ),
          ),
          child: hijo!,
        );
      },
      onGenerateTitle: (context) => Textos.of(context).appTitulo,
      theme: temaClaro,
      darkTheme: temaOscuro,
      themeMode: preferencia.modoEn(ahora),
      locale: const Locale('es'),
      supportedLocales: Textos.supportedLocales,
      localizationsDelegates: const [
        Textos.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: _rutas,
    );
  }
}
