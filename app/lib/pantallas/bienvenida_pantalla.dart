import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../ajustes/bienvenida.dart';
import '../ajustes/modulos_opcionales.dart';
import '../ajustes/perfil.dart';
import '../ajustes/servicios.dart';
import '../ajustes/tu_cocina.dart'
    show ayudaCocinaHorarios, tituloCocinaHorarios;
import '../cocina/asistente.dart' show horaObjetivoProvider;
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../despensa/textos_compras.dart'
    show explicacionListaCompra, tituloListaCompra;
import '../l10n/app_localizations.dart';

/// Perfil de quien cocina, en pasos sencillos al abrir por primera vez
/// y configurable después desde Ajustes («Tu perfil»).
///
/// 0. Bienvenida (solo la primera vez): qué hace la app y para qué es
///    el perfil, antes de preguntar nada. Se puede saltar.
///
/// 1. Quién cocina: su nombre y cómo quiere que le hable el asistente.
/// 2. Quién más come en casa: la familia entera, incluido él.
/// 3. Alergias: esto es seguridad, con confirmación por persona. Ahí
///    mismo se marca sin cerdo, vegetariano o vegano por persona.
/// 4. Gustos: doce tarjetas rápidas, en pantalla propia.
/// 5. Tu cocina y tus horarios: fuegos, horno, tiempo habitual y hora
///    de comida y de cena.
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

  /// Sin cerdo, vegetariano o vegano por persona, marcados en el paso
  /// de alergias y guardados como dietas del comensal.
  final Map<String, Map<TipoDieta, Dieta>> _dietas = {};

  /// El aviso de nombre obligatorio ya ha salido: el cuadro se remarca.
  bool _errorNombre = false;
  final _focoNombre = FocusNode();

  /// Personas confirmadas sin ninguna alergia en este paso.
  final Set<String> _sinAlergiaConfirmado = {};

  /// Respuesta por persona e ingrediente de las tarjetas rápidas: el
  /// gusto de uno no se siembra igual a toda la familia.
  final Map<String, Map<String, GustoIngrediente>> _tarjetas = {};

  /// Persona cuyas tarjetas se están respondiendo.
  String? _personaTarjetas;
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
  (int, int) _horaComida = (14, 0);
  (int, int) _horaCena = (21, 0);
  // El gasto no se pregunta en el perfil: vive solo en Ajustes y no
  // se guarda como elección si nadie lo ha elegido allí.
  Presupuesto _presupuesto = Presupuesto.sinFijar;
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
        _dietas[c.nombre] = {
          for (final d in c.dietas)
            if (_dietasDelPaso.contains(d.tipo)) d.tipo: d,
        };
      }
      _cocinero.text = perfil.nombre;
      _trato = perfil.trato;
      _fuegos = perfil.fuegos;
      _horno = perfil.horno;
      _tiempoSemana = perfil.tiempoSemana;
      _tiempoFinde = perfil.tiempoFinde;
      _horaComida = perfil.horaComida;
      _horaCena = perfil.horaCena;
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
    _focoNombre.dispose();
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

  /// Dietas que se marcan en el paso de alergias, sin tener que ir
  /// después a Comensales.
  static const _dietasDelPaso = [
    TipoDieta.sinCerdo,
    TipoDieta.vegetariana,
    TipoDieta.vegana,
  ];

  /// Nombre visible de cada dieta del paso, como la diría la persona.
  static const _etiquetaDieta = {
    TipoDieta.sinCerdo: 'Sin cerdo',
    TipoDieta.vegetariana: 'Vegetariano',
    TipoDieta.vegana: 'Vegano',
  };

  /// Ingredientes de las tarjetas rápidas, por su nombre de catálogo.
  ///
  /// No son aleatorios: son los que más aparecen como protagonistas en
  /// el recetario (cobertura recalculada sobre las recetas de serie:
  /// patata, ternera, pimiento y zanahoria entran; gamba, espinaca,
  /// champiñón y cerdo salen de las 12 porque representan mucho menos
  /// y agruparlos engañaría al modelo desde el primer minuto).
  static const _ingredientesTarjeta = [
    'pollo',
    'ternera',
    'huevo',
    'queso',
    'lenteja',
    'garbanzo',
    'pasta',
    'arroz',
    'patata',
    'tomate',
    'pimiento',
    'zanahoria',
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
        // Cambian sus alergias y las dietas de este paso; el resto de
        // dietas, activo y gustos se quedan como estaban.
        guardados.add(
          await guardar(
            existente.copiar(
              alergenos: _alergias[nombre] ?? const {},
              dietas: [
                for (final d in existente.dietas)
                  if (!_dietasDelPaso.contains(d.tipo)) d,
                ...?_dietas[nombre]?.values,
              ],
            ),
          ),
        );
      } else {
        guardados.add(
          await guardar(
            Comensal(
              id: 0,
              nombre: nombre,
              alergenos: _alergias[nombre] ?? const {},
              dietas: [...?_dietas[nombre]?.values],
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
        final suyas = _tarjetas[comensal.nombre] ?? const {};
        for (final MapEntry(key: nombre, value: gusto) in suyas.entries) {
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
            horaComida: _horaComida,
            horaCena: _horaCena,
            presupuesto: _presupuesto,
          ),
        );
    ref.invalidate(comensalesProvider);
    ref.invalidate(horaObjetivoProvider(Momento.comida));
    ref.invalidate(horaObjetivoProvider(Momento.cena));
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
    if (_paso == 1) {
      // El nombre es obligatorio: Siguiente se puede pulsar siempre,
      // pero sin nombre salta el aviso, se remarca el cuadro y no se
      // avanza.
      if (_cocinero.text.trim().isEmpty) {
        setState(() => _errorNombre = true);
        _focoNombre.requestFocus();
        return;
      }
      _incluirCocinero();
    }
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
        focusNode: _focoNombre,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: textos.tuNombre,
          errorText: _errorNombre ? 'Nombre es un campo obligatorio' : null,
        ),
        onChanged: (_) => setState(() {
          if (_cocinero.text.trim().isNotEmpty) _errorNombre = false;
        }),
      ),
      if (_cocinero.text.trim().isEmpty && !_errorNombre) ...[
        const SizedBox(height: 8),
        Text(
          'Escribe tu nombre para poder seguir: la app te hablará a ti.',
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
        const SizedBox(height: 12),
        Text(
          'Y si $n no come cerdo, es vegetariano o es vegano, márcalo '
          'aquí mismo:',
          style: tema.textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final tipo in _dietasDelPaso)
              FilterChip(
                label: Text(_etiquetaDieta[tipo]!),
                selected: _dietas[n]?.containsKey(tipo) ?? false,
                onSelected: (marcado) => setState(() {
                  final actuales = _dietas.putIfAbsent(n, () => {});
                  if (marcado) {
                    actuales[tipo] = Dieta(tipo: tipo);
                  } else {
                    actuales.remove(tipo);
                  }
                }),
              ),
          ],
        ),
      ],
    ];
  }

  List<Widget> _pasoTarjetas(Textos textos) {
    final tema = Theme.of(context);
    final persona =
        _personaTarjetas ?? (_nombres.isEmpty ? null : _nombres.first);
    final suyas = persona == null
        ? const <String, GustoIngrediente>{}
        : (_tarjetas[persona] ?? const <String, GustoIngrediente>{});
    return [
      Text(textos.gustosTarjetasTitulo, style: tema.textTheme.headlineSmall),
      const SizedBox(height: 8),
      Text(textos.gustosTarjetasDetalle),
      const SizedBox(height: 8),
      Text(textos.bienvenidaTarjetasDetalle),
      const SizedBox(height: 8),
      const Text(
        'Estos 12 son los ingredientes que más protagonizan las '
        'recetas de la app: con ellos las primeras ideas ya tienen '
        'sentido. Responde por persona, que no a todos os gusta lo '
        'mismo; lo que no marques, no se supone.',
      ),
      if (_nombres.length > 1) ...[
        const SizedBox(height: 16),
        const Text('¿De quién son estos gustos?'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final n in _nombres)
              ChoiceChip(
                label: Text(n),
                selected: persona == n,
                onSelected: (_) => setState(() => _personaTarjetas = n),
              ),
          ],
        ),
      ],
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
                selected: suyas[nombre] == gusto,
                onSelected: persona == null
                    ? null
                    : (marcado) => setState(() {
                        final mapa = _tarjetas.putIfAbsent(persona, () => {});
                        if (marcado) {
                          mapa[nombre] = gusto;
                        } else {
                          mapa.remove(nombre);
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
      Text(tituloCocinaHorarios, style: tema.textTheme.headlineSmall),
      const SizedBox(height: 8),
      const Text(ayudaCocinaHorarios),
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
      const SizedBox(height: 20),
      Text(
        '¿A qué hora soléis comer y cenar?',
        style: tema.textTheme.titleMedium,
      ),
      const SizedBox(height: 4),
      Text(
        'Toca una hora para cambiarla. Si no la cambias, se queda la '
        'habitual: comida a las 14:00 y cena a las 21:00.',
        style: tema.textTheme.bodyMedium?.copyWith(
          color: tema.colorScheme.onSurfaceVariant,
        ),
      ),
      _filaHora(
        etiqueta: 'Hora de la comida',
        hora: _horaComida,
        cambiar: (h) => _horaComida = h,
      ),
      _filaHora(
        etiqueta: 'Hora de la cena',
        hora: _horaCena,
        cambiar: (h) => _horaCena = h,
      ),
    ];
  }

  /// Una hora de comida o cena, tocable para cambiarla con el reloj.
  Widget _filaHora({
    required String etiqueta,
    required (int, int) hora,
    required ValueChanged<(int, int)> cambiar,
  }) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: const Icon(Icons.schedule_outlined),
    title: Text(etiqueta),
    trailing: Text(
      textoHora(hora),
      style: Theme.of(context).textTheme.titleMedium,
    ),
    onTap: () async {
      final elegida = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: hora.$1, minute: hora.$2),
      );
      if (elegida != null) {
        setState(() => cambiar((elegida.hour, elegida.minute)));
      }
    },
  );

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
      Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    color: tema.colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      tituloListaCompra,
                      style: tema.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(explicacionListaCompra, style: tema.textTheme.bodyMedium),
            ],
          ),
        ),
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
      fila(
        textos.gustosTitulo,
        textos.tarjetasMarcadas(
          _tarjetas.values.fold(0, (a, m) => a + m.length),
        ),
        4,
      ),
      fila(
        tituloCocinaHorarios,
        '${textos.tuCocinaDetalle(_fuegos, _horno ? 'si' : 'no')} · '
        'Comida a las ${textoHora(_horaComida)} · '
        'Cena a las ${textoHora(_horaCena)}',
        5,
      ),
      fila(
        textos.tiempoSemana,
        '${_etiquetaTiempo(textos, _tiempoSemana)} · '
        '${textos.tiempoFinde}: ${_etiquetaTiempo(textos, _tiempoFinde)}',
        5,
      ),
      fila(
        textos.comprasTitulo,
        '${textos.moduloDespensa}: ${_despensa ? textos.si : textos.no} · '
        '${textos.moduloRestos}: ${_restos ? textos.si : textos.no}',
        6,
      ),
      const SizedBox(height: 20),
      Text('Avisos en el móvil', style: tema.textTheme.titleMedium),
      const SizedBox(height: 8),
      const Text(
        'Si activas los avisos, la app te puede avisar a la hora de '
        'cocinar y preguntarte después de comer qué tal ha salido el '
        'plato. Sin activarlos, todo sigue funcionando dentro de la '
        'app y no te pediremos el permiso al terminar de cocinar. '
        'Se cambia cuando quieras en Ajustes.',
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: () async {
          final dado = await ref.read(avisosProvider).pedirPermiso();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  dado
                      ? 'Avisos activados. Gracias.'
                      : 'Sin avisos: no pasa nada, se activa en Ajustes '
                            'cuando quieras.',
                ),
              ),
            );
          }
        },
        icon: const Icon(Icons.notifications_outlined),
        label: const Text('Activar avisos'),
      ),
    ];
  }
}
