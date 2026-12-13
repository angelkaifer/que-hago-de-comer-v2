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

  @override
  void initState() {
    super.initState();
    // Al volver de segundo plano, lo que depende de «hoy» se recalcula.
    final despertares = ref.read(despertaresProvider.notifier);
    _ciclo = AppLifecycleListener(onResume: despertares.despertar);
    _suscripcion = _compartir.textos.listen(_abrirImportar);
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
      themeMode: preferencia.modo,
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
