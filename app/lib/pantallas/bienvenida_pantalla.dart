import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../ajustes/bienvenida.dart';
import '../ajustes/modulos_opcionales.dart';
import '../ajustes/perfil.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../l10n/app_localizations.dart';

/// Perfil de quien cocina, en pasos sencillos al abrir por primera vez
/// y configurable después desde Ajustes («Tu perfil»).
///
/// 0. Bienvenida (solo la primera vez): qué hace la app y para qué es
///    el perfil, antes de preguntar nada. Se puede saltar.
///
/// 1. Quién cocina: su nombre y cómo quiere que le hable el asistente.
/// 2. Quién más come en casa: la familia entera, incluido él.
/// 3. Alergias: esto es seguridad, con confirmación por persona.
/// 4. Gustos: doce tarjetas rápidas, en pantalla propia.
/// 5. Tu cocina: fuegos, horno y tiempo habitual.
/// 6. Cómo compras y guardas: despensa y restos opcionales. El
///    presupuesto no se pregunta aquí: vive en Ajustes.
/// 7. Resumen editable: «así te conoce la app», con acceso a cada paso.
///
/// Los comensales son la familia; de sus gustos aprende la recomendación.
/// El perfil adapta al asistente a quien cocina. Las tarjetas solo
/// siembran gustos por ingrediente: se corrigen en «Lo que ha aprendido»
/// y nunca preguntan la opinión de un plato sin probar.
class BienvenidaPantalla extends ConsumerStatefulWidget {
  /// Crea el perfil de primera apertura.
  const BienvenidaPantalla({super.key});

  @override
  ConsumerState<BienvenidaPantalla> createState() => _BienvenidaState();
}

class _BienvenidaState extends ConsumerState<BienvenidaPantalla> {
  final _cocinero = TextEditingController();
  final _nombre = TextEditingController();
  final List<String> _nombres = [];
  final Map<String, Set<Alergeno>> _alergias = {};

  /// Personas confirmadas sin ninguna alergia en este paso.
  final Set<String> _sinAlergiaConfirmado = {};

  /// Respuesta por ingrediente base de las tarjetas rápidas.
  final Map<String, GustoIngrediente> _tarjetas = {};
  int _paso = 1;

  /// Salida ya decidida (guardar, saltar o confirmar): no se vuelve a
  /// pedir confirmación al cerrar.
  bool _saliendo = false;
  final _scroll = ScrollController();
  bool _cargado = false;

  /// Comensales ya creados: se precargan y no se duplican al guardar.
  List<Comensal> _existentes = const [];

  Trato _trato = Trato.cercano;
  int _fuegos = 4;
  bool _horno = true;
  int _tiempoSemana = 40;
  int _tiempoFinde = 60;
  Presupuesto _presupuesto = Presupuesto.normal;
  bool _despensa = true;
  bool _restos = true;

  @override
  void initState() {
    super.initState();
    _precargar();
  }

  /// Precarga comensales, perfil guardado y módulos opcionales: al
  /// actualizar con comensales ya creados no se piden nombres otra vez,
  /// y desde Ajustes se cambia cualquier paso sin duplicar a nadie.
  Future<void> _precargar() async {
    final comensales = await ref.read(comensalesProvider.future);
    final perfil = await ref.read(perfilProvider.future);
    final modulos = await ref.read(modulosOpcionalesProvider.future);
    final primeraVez = !await ref.read(bienvenidaHechaProvider.future);
    if (!mounted) return;
    setState(() {
      _existentes = comensales;
      _nombres.addAll(comensales.map((c) => c.nombre));
      for (final c in comensales) {
        _alergias[c.nombre] = {...c.alergenos};
      }
      _cocinero.text = perfil.nombre;
      _trato = perfil.trato;
      _fuegos = perfil.fuegos;
      _horno = perfil.horno;
      _tiempoSemana = perfil.tiempoSemana;
      _tiempoFinde = perfil.tiempoFinde;
      _presupuesto = perfil.presupuesto;
      _despensa = modulos[ModuloOpcional.despensa] ?? true;
      _restos = modulos[ModuloOpcional.restos] ?? true;
      // La bienvenida solo sale la primera vez; desde Ajustes se entra
      // directa al perfil, que ya se conoce.
      if (primeraVez) _paso = 0;
      _cargado = true;
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _cocinero.dispose();
    _nombre.dispose();
    super.dispose();
  }

  void _anadir() {
    final nombre = _nombre.text.trim();
    if (nombre.isEmpty || _nombres.contains(nombre)) return;
    setState(() => _nombres.add(nombre));
    _nombre.clear();
  }

  /// Quien cocina forma parte de la familia: entra como comensal si no
  /// está ya en la lista.
  void _incluirCocinero() {
    final nombre = _cocinero.text.trim();
    if (nombre.isNotEmpty && !_nombres.contains(nombre)) {
      _nombres.add(nombre);
    }
  }

  /// Cambia de paso volviendo arriba del todo.
  void _irA(int paso) {
    setState(() => _paso = paso);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  // El nombre es opcional: sin nombre se avanza igual y el saludo va
  // sin nombre hasta que se ponga en Ajustes.

  /// Ingredientes de las tarjetas rápidas, por su nombre de catálogo.
  static const _ingredientesTarjeta = [
    'pollo',
    'cerdo',
    'huevo',
    'queso',
    'gamba',
    'lenteja',
    'garbanzo',
    'pasta',
    'arroz',
    'tomate',
    'champiñon',
    'espinaca',
  ];

  /// Guarda perfil, comensales, alergias, tarjetas y módulos sin
  /// duplicar comensales ni borrar gustos ya aprendidos.
  Future<void> _terminar() async {
    _incluirCocinero();
    final guardar = ref.read(guardarComensalProvider);
    final guardados = <Comensal>[];
    for (final nombre in _nombres) {
      final existente = _existentes
          .where((c) => c.nombre == nombre)
          .firstOrNull;
      if (existente != null) {
        // Solo cambian sus alergias; dietas, activo y gustos se quedan.
        guardados.add(
          await guardar(
            existente.copiar(alergenos: _alergias[nombre] ?? const {}),
          ),
        );
      } else {
        guardados.add(
          await guardar(
            Comensal(
              id: 0,
              nombre: nombre,
              alergenos: _alergias[nombre] ?? const {},
            ),
          ),
        );
      }
    }
    if (_tarjetas.isNotEmpty) {
      final bases = await ref.read(ingredientesBaseProvider.future);
      final porNombre = {for (final b in bases) b.nombre: b.id};
      final valorar = ref.read(valorarProvider);
      for (final comensal in guardados) {
        for (final MapEntry(key: nombre, value: gusto) in _tarjetas.entries) {
          final baseId = porNombre[nombre];
          if (baseId != null) {
            await valorar.ingrediente(comensal.id, baseId, gusto);
          }
        }
      }
      ref.invalidate(gustosIngredienteProvider);
    }
    final modulos = ref.read(modulosOpcionalesProvider.notifier);
    await modulos.fijar(ModuloOpcional.despensa, activo: _despensa);
    await modulos.fijar(ModuloOpcional.restos, activo: _restos);
    await ref
        .read(perfilProvider.notifier)
        .guardar(
          PerfilCocinero(
            nombre: _cocinero.text.trim(),
            trato: _trato,
            fuegos: _fuegos,
            horno: _horno,
            tiempoSemana: _tiempoSemana,
            tiempoFinde: _tiempoFinde,
            presupuesto: _presupuesto,
          ),
        );
    ref.invalidate(comensalesProvider);
    await ref.read(bienvenidaHechaProvider.notifier).marcarHecha();
    _saliendo = true;
    if (mounted) context.pop();
  }

  /// Salta el perfil y lo marca para no volver a abrirlo solo.
  Future<void> _saltar() async {
    await ref.read(repositorioAjustesProvider).escribir(clavePerfilHecho, '1');
    await ref.read(bienvenidaHechaProvider.notifier).marcarHecha();
    _saliendo = true;
    if (mounted) context.pop();
  }

  /// Salir arriba a la izquierda (o con el botón atrás del móvil) pide
  /// confirmación en llano: sin guardar, y dónde retomarlo. Si se sale,
  /// cuenta como saltar: el perfil no se vuelve a abrir solo.
  Future<void> _confirmarSalir() async {
    if (_saliendo) return;
    final textos = Textos.of(context);
    final salir = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(textos.salirSinGuardarPregunta),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(textos.seguirConPerfil),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(textos.salirSinGuardar),
          ),
        ],
      ),
    );
    if (salir == true && mounted) await _saltar();
  }

  /// Avanza un paso; en alergias, confirma persona a persona a quien no
  /// tenga ninguna marcada antes de seguir. Sin confirmación no avanza.
  Future<void> _siguiente(Textos textos) async {
    if (_paso == 1) _incluirCocinero();
    if (_paso == 3) {
      for (final nombre in _nombres) {
        if ((_alergias[nombre] ?? const {}).isNotEmpty ||
            _sinAlergiaConfirmado.contains(nombre)) {
          continue;
        }
        final ninguna = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            content: Text(textos.ningunaAlergiaPregunta(nombre)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(textos.volverAMirar),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(textos.ninguna),
              ),
            ],
          ),
        );
        if (ninguna != true || !mounted) return;
        _sinAlergiaConfirmado.add(nombre);
      }
    }
    if (mounted) _irA(_paso + 1);
  }

  String _etiquetaTrato(Textos textos, Trato trato) => switch (trato) {
    Trato.directo => textos.tratoDirecto,
    Trato.cercano => textos.tratoCercano,
    Trato.conHumor => textos.tratoHumor,
  };

  String _etiquetaPresupuesto(Textos textos, Presupuesto presupuesto) =>
      switch (presupuesto) {
        Presupuesto.sinFijar => textos.presupuestoSinFijar,
        Presupuesto.ajustado => textos.presupuestoAjustado,
        Presupuesto.normal => textos.presupuestoNormal,
        Presupuesto.holgado => textos.presupuestoHolgado,
      };

  String _etiquetaTiempo(Textos textos, int minutos) =>
      minutos == 0 ? textos.sinLimite : textos.minutos(minutos);

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    return PopScope(
      canPop: _saliendo,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _confirmarSalir();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: textos.salirSinGuardar,
            icon: const Icon(Icons.close),
            onPressed: _confirmarSalir,
          ),
          title: Text(
            _paso == 0 ? textos.appTitulo : textos.bienvenidaPaso(_paso),
          ),
          actions: [
            if (_paso > 0)
              TextButton(onPressed: _saltar, child: Text(textos.saltar)),
          ],
        ),
        // Atrás y Siguiente siempre visibles, sin bajar hasta el final.
        bottomNavigationBar: !_cargado
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: _paso == 0
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            FilledButton(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(56),
                              ),
                              onPressed: () => _irA(1),
                              child: Text(textos.crearMiPerfil),
                            ),
                            TextButton(
                              onPressed: _saltar,
                              child: Text(textos.saltarPorAhora),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            if (_paso > 1)
                              TextButton(
                                onPressed: () => _irA(_paso - 1),
                                child: Text(textos.atras),
                              ),
                            const Spacer(),
                            if (_paso < 7)
                              FilledButton(
                                onPressed: () => _siguiente(textos),
                                child: Text(textos.siguiente),
                              )
                            else
                              FilledButton(
                                onPressed: _terminar,
                                child: Text(textos.guardarPerfil),
                              ),
                          ],
                        ),
                ),
              ),
        body: SafeArea(
          child: !_cargado
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: switch (_paso) {
                    0 => _pasoBienvenida(textos),
                    1 => _pasoQuienCocina(textos),
                    2 => _pasoFamilia(textos),
                    3 => _pasoAlergias(textos),
                    4 => _pasoTarjetas(textos),
                    5 => _pasoCocina(textos),
                    6 => _pasoCompras(textos),
                    _ => _pasoResumen(textos),
                  },
                ),
        ),
      ),
    );
  }

  /// Bienvenida de la primera apertura: qué hace la app, para qué es el
  /// perfil y la frase de confianza, antes de preguntar nada.
  List<Widget> _pasoBienvenida(Textos textos) {
    final tema = Theme.of(context);
    Widget bloque(IconData icono, String texto) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: tema.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(texto, style: tema.textTheme.bodyLarge)),
        ],
      ),
    );
    return [
      const SizedBox(height: 16),
      Icon(
        Icons.restaurant_menu_outlined,
        size: 56,
        color: tema.colorScheme.primary,
      ),
      const SizedBox(height: 16),
      Semantics(
        header: true,
        child: Text(
          textos.bienvenidaTitulo,
          style: tema.textTheme.headlineSmall,
        ),
      ),
      const SizedBox(height: 20),
      bloque(Icons.lightbulb_outline, textos.bienvenidaQueHace),
      bloque(Icons.family_restroom_outlined, textos.bienvenidaParaQuePerfil),
      bloque(Icons.phone_android_outlined, textos.bienvenidaPrivacidad),
    ];
  }

  List<Widget> _pasoQuienCocina(Textos textos) {
    final tema = Theme.of(context);
    return [
      Text(textos.quienCocinaCasa, style: tema.textTheme.headlineSmall),
      const SizedBox(height: 8),
      Text(
        textos.confianzaMovil,
        style: tema.textTheme.bodyMedium?.copyWith(
          color: tema.colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 8),
      Text(textos.quienCocinaCasaDetalle),
      const SizedBox(height: 16),
      TextField(
        controller: _cocinero,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: textos.tuNombre),
        onChanged: (_) => setState(() {}),
      ),
      if (_cocinero.text.trim().isEmpty) ...[
        const SizedBox(height: 8),
        Text(
          textos.nombreAyuda,
          style: tema.textTheme.bodyMedium?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
      const SizedBox(height: 20),
      Text(textos.tratoTitulo, style: tema.textTheme.titleMedium),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (trato, detalle) in [
            (Trato.directo, textos.tratoDirectoDetalle),
            (Trato.cercano, textos.tratoCercanoDetalle),
            (Trato.conHumor, textos.tratoHumorDetalle),
          ])
            ChoiceChip(
              label: Text('${_etiquetaTrato(textos, trato)} · $detalle'),
              selected: _trato == trato,
              onSelected: (_) => setState(() => _trato = trato),
            ),
        ],
      ),
    ];
  }

  List<Widget> _pasoFamilia(Textos textos) {
    final tema = Theme.of(context);
    return [
      Text(textos.quienMasCome, style: tema.textTheme.headlineSmall),
      const SizedBox(height: 8),
      Text(textos.quienMasComeDetalle),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _nombre,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: textos.nombre),
              onSubmitted: (_) => _anadir(),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonal(onPressed: _anadir, child: Text(textos.anadir)),
        ],
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final n in _nombres)
            InputChip(
              label: Text(n),
              deleteButtonTooltipMessage: textos.quitarNombre(n),
              // Los ya creados se gestionan en Comensales: quitarlos aquí
              // no debe borrar a nadie ni sus gustos.
              onDeleted: _existentes.any((c) => c.nombre == n)
                  ? null
                  : () => setState(() => _nombres.remove(n)),
            ),
        ],
      ),
    ];
  }

  List<Widget> _pasoAlergias(Textos textos) {
    final tema = Theme.of(context);
    return [
      Text(textos.alergiasSeguridadTitulo, style: tema.textTheme.headlineSmall),
      const SizedBox(height: 8),
      Text(textos.alergiasSeguridadDetalle),
      for (final n in _nombres) ...[
        const SizedBox(height: 16),
        Text(n, style: tema.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final a in Alergeno.values)
              FilterChip(
                label: Text(a.etiqueta),
                selected: _alergias[n]?.contains(a) ?? false,
                onSelected: (marcado) => setState(() {
                  final actuales = _alergias.putIfAbsent(n, () => {});
                  marcado ? actuales.add(a) : actuales.remove(a);
                  _sinAlergiaConfirmado.remove(n);
                }),
              ),
          ],
        ),
      ],
    ];
  }

  List<Widget> _pasoTarjetas(Textos textos) {
    final tema = Theme.of(context);
    return [
      Text(textos.gustosTarjetasTitulo, style: tema.textTheme.headlineSmall),
      const SizedBox(height: 8),
      Text(textos.gustosTarjetasDetalle),
      const SizedBox(height: 8),
      Text(textos.bienvenidaTarjetasDetalle),
      for (final nombre in _ingredientesTarjeta) ...[
        const SizedBox(height: 16),
        Text(
          nombre[0].toUpperCase() + nombre.substring(1),
          style: tema.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (etiqueta, gusto) in [
              (textos.tarjetaSi, GustoIngrediente.leGusta),
              (textos.tarjetaNo, GustoIngrediente.noLeGusta),
              (textos.tarjetaNiProbarlo, GustoIngrediente.noLoCome),
            ])
              ChoiceChip(
                label: Text(etiqueta),
                selected: _tarjetas[nombre] == gusto,
                onSelected: (marcado) => setState(() {
                  if (marcado) {
                    _tarjetas[nombre] = gusto;
                  } else {
                    _tarjetas.remove(nombre);
                  }
                }),
              ),
          ],
        ),
      ],
    ];
  }

  Widget _tiempoChips(
    Textos textos,
    String etiqueta,
    int valor,
    ValueChanged<int> cambiar,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 20),
      Text(etiqueta, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final minutos in [20, 40, 60, 0])
            ChoiceChip(
              label: Text(_etiquetaTiempo(textos, minutos)),
              selected: valor == minutos,
              onSelected: (_) => setState(() => cambiar(minutos)),
            ),
        ],
      ),
    ],
  );

  List<Widget> _pasoCocina(Textos textos) {
    final tema = Theme.of(context);
    return [
      Text(textos.tuCocina, style: tema.textTheme.headlineSmall),
      const SizedBox(height: 8),
      Text(textos.tuCocinaAyuda),
      const SizedBox(height: 20),
      Text(textos.fuegos, style: tema.textTheme.titleMedium),
      const SizedBox(height: 8),
      SegmentedButton<int>(
        showSelectedIcon: false,
        segments: [
          for (var n = 1; n <= 6; n++)
            ButtonSegment(value: n, label: Text('$n')),
        ],
        selected: {_fuegos},
        onSelectionChanged: (s) => setState(() => _fuegos = s.single),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(textos.hayHorno),
        value: _horno,
        onChanged: (v) => setState(() => _horno = v),
      ),
      _tiempoChips(
        textos,
        textos.tiempoSemana,
        _tiempoSemana,
        (m) => _tiempoSemana = m,
      ),
      _tiempoChips(
        textos,
        textos.tiempoFinde,
        _tiempoFinde,
        (m) => _tiempoFinde = m,
      ),
    ];
  }

  List<Widget> _pasoCompras(Textos textos) {
    final tema = Theme.of(context);
    // Cada módulo se presenta como lo que es: una ayuda interesante
    // para cualquier familia, con un ejemplo concreto de lo que gana.
    // Apagarlo no deja la app incompleta.
    Widget modulo({
      required IconData icono,
      required String titulo,
      required String detalle,
      required bool valor,
      required ValueChanged<bool> cambiar,
    }) => Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, color: tema.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(titulo, style: tema.textTheme.titleMedium),
                ),
                Switch(value: valor, onChanged: cambiar),
              ],
            ),
            const SizedBox(height: 6),
            Text(detalle, style: tema.textTheme.bodyMedium),
          ],
        ),
      ),
    );
    return [
      Text(textos.comprasTitulo, style: tema.textTheme.headlineSmall),
      const SizedBox(height: 8),
      Text(textos.comprasDetalle),
      const SizedBox(height: 16),
      modulo(
        icono: Icons.kitchen_outlined,
        titulo: textos.comprasDespensaTitulo,
        detalle: textos.comprasDespensaDetalle,
        valor: _despensa,
        cambiar: (v) => setState(() => _despensa = v),
      ),
      modulo(
        icono: Icons.soup_kitchen_outlined,
        titulo: textos.comprasRestosTitulo,
        detalle: textos.comprasRestosDetalle,
        valor: _restos,
        cambiar: (v) => setState(() => _restos = v),
      ),
      Text(
        textos.comprasSinActivar,
        style: tema.textTheme.bodyMedium?.copyWith(
          color: tema.colorScheme.onSurfaceVariant,
        ),
      ),
    ];
  }

  List<Widget> _pasoResumen(Textos textos) {
    final tema = Theme.of(context);
    Widget fila(String etiqueta, String valor, int paso) => ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(etiqueta),
      subtitle: Text(valor),
      trailing: TextButton(
        onPressed: () => _irA(paso),
        child: Text(textos.cambiar),
      ),
    );
    return [
      Text(textos.resumenTitulo, style: tema.textTheme.headlineSmall),
      const SizedBox(height: 8),
      Text(textos.resumenDetalle),
      const SizedBox(height: 12),
      fila(
        textos.tuNombre,
        '${_cocinero.text.trim()} · ${_etiquetaTrato(textos, _trato)}',
        1,
      ),
      fila(textos.quienMasCome, _nombres.join(', '), 2),
      fila(textos.gustosTitulo, textos.tarjetasMarcadas(_tarjetas.length), 4),
      fila(
        textos.tuCocina,
        textos.tuCocinaDetalle(_fuegos, _horno ? 'si' : 'no'),
        5,
      ),
      fila(
        textos.tiempoSemana,
        '${_etiquetaTiempo(textos, _tiempoSemana)} · '
        '${textos.tiempoFinde}: ${_etiquetaTiempo(textos, _tiempoFinde)}',
        3,
      ),
      fila(
        textos.comprasTitulo,
        '${textos.moduloDespensa}: ${_despensa ? textos.si : textos.no} · '
        '${textos.moduloRestos}: ${_restos ? textos.si : textos.no} · '
        '${textos.presupuestoTitulo}: '
        '${_etiquetaPresupuesto(textos, _presupuesto)}',
        4,
      ),
    ];
  }
}
