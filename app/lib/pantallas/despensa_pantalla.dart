import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../ajustes/modulos_opcionales.dart';
import '../comun/cargando.dart';
import '../comun/reloj.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../despensa/compras.dart';
import '../despensa/textos_compras.dart';
import '../importar/lector_entradas.dart';
import '../l10n/app_localizations.dart';
import '../restos/restos_vistas.dart' show abrirAnotarRestos;
import 'ticket_pantalla.dart';

/// Lo que probablemente hay en casa.
///
/// No se escanea la cocina: se dice una vez qué hay siempre y luego bastan
/// gestos de un segundo (apuntar la compra, leer el ticket, contestar una
/// pregunta). Lo cocinado se descuenta solo.
class DespensaPantalla extends ConsumerWidget {
  /// Crea la pantalla.
  const DespensaPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    return Scaffold(
      appBar: AppBar(
        // La despensa es una pestaña: en su raíz no hay atrás. Solo lo
        // hay si se llegó empujando desde otra pantalla.
        leading: context.canPop()
            ? BackButton(onPressed: () => context.pop())
            : null,
        title: Text(textos.navDespensa),
      ),
      body: Cargando(
        valor: ref.watch(despensaProvider),
        datos: (estado) => _Contenido(estado: estado),
      ),
    );
  }
}

class _Contenido extends ConsumerWidget {
  const _Contenido({required this.estado});

  final EstadoDespensaHoy estado;

  Dia _hoy(WidgetRef ref) => Dia.de(ref.read(relojProvider).ahora());

  void _avisar(BuildContext context, String texto) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(texto)));

  Future<void> _apuntar(
    BuildContext context,
    WidgetRef ref,
    String texto, {
    bool ticket = false,
  }) async {
    final textos = Textos.of(context);
    final vistos = await ref
        .read(gestionarDespensaProvider)
        .apuntarCompra(texto, _hoy(ref), ticket: ticket);
    ref.invalidate(despensaProvider);
    if (!context.mounted) return;
    _avisar(
      context,
      vistos.isEmpty
          ? textos.compraNada
          : textos.compraApuntada(vistos.map((b) => b.nombre).join(', ')),
    );
  }

  Future<void> _compra(BuildContext context, WidgetRef ref) async {
    final texto = await showDialog<String>(
      context: context,
      builder: (context) => const _DialogoCompra(),
    );
    if (texto == null || texto.trim().isEmpty || !context.mounted) return;
    await _apuntar(context, ref, texto);
  }

  Future<void> _ticket(BuildContext context, WidgetRef ref) async {
    final textos = Textos.of(context);
    final origen = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(textos.ticketDeDonde)),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(textos.fotoHacer),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(textos.ticketGaleria),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (origen == null || !context.mounted) return;
    await _leerTicketFoto(context, ref, origen);
  }

  /// Hace o elige la foto y la lee, siempre con pantalla de carga y,
  /// si no se reconoce, con su pantalla de no reconocido. Nunca un
  /// aviso abajo en blanco ni una vuelta muda a la despensa.
  Future<void> _leerTicketFoto(
    BuildContext context,
    WidgetRef ref,
    ImageSource origen,
  ) async {
    final foto = await ImagePicker().pickImage(source: origen);
    if (foto == null || !context.mounted) return;
    final navegador = Navigator.of(context);
    // Pantalla de carga con el círculo y «Leyendo el ticket…» mientras
    // el OCR trabaja; se quita al terminar, salga bien o mal.
    navegador.push(
      MaterialPageRoute<void>(builder: (_) => const PantallaLeyendoTicket()),
    );
    String texto;
    try {
      final documento = await ref.read(lectorEntradasProvider).fotos([
        foto.path,
      ]);
      // Se rehacen los renglones por posición: el OCR lee por columnas.
      texto = renglonesDeTicket(documento.lineas);
    } on Object {
      texto = '';
    }
    if (!context.mounted) return;
    navegador.pop();
    if (texto.trim().isEmpty) {
      await navegador.push(
        MaterialPageRoute<void>(
          builder: (contextoError) => PantallaTicketNoReconocido(
            alReintentar: () {
              Navigator.of(contextoError).pop();
              // Intentarlo de nuevo lleva a hacer la foto otra vez.
              _leerTicketFoto(context, ref, ImageSource.camera);
            },
          ),
        ),
      );
      return;
    }
    await navegador.push(
      MaterialPageRoute<void>(
        builder: (contextoTicket) => TicketPantalla(
          texto: texto,
          foto: foto.path,
          alReintentar: () {
            Navigator.of(contextoTicket).pop();
            _leerTicketFoto(context, ref, ImageSource.camera);
          },
        ),
      ),
    );
  }

  Future<void> _estropeado(
    BuildContext context,
    WidgetRef ref,
    IngredienteBase base,
  ) async {
    final textos = Textos.of(context);
    final merma = await seEstropeo(ref, base);
    if (!context.mounted) return;
    _avisar(
      context,
      merma == null
          ? textos.estropeadoSinPrecio(base.nombre)
          : textos.estropeado(base.nombre, euros(merma.importe)),
    );
  }

  Future<void> _cambiar(
    WidgetRef ref,
    IngredienteBase base,
    EstadoDespensa? estado,
  ) async {
    final caso = ref.read(gestionarDespensaProvider);
    if (estado == null) {
      await caso.olvidar(base.id);
    } else {
      await caso.marcar([base.id], estado, _hoy(ref));
    }
    ref.invalidate(despensaProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final recetas = ref.watch(recetasProvider).value ?? const <Receta>[];
    final preguntaId = estado.probable.pregunta(recetas);
    final pregunta = preguntaId == null ? null : estado.catalogo[preguntaId];
    final seguras = estado.con(Certeza.segura);
    final dudosas = estado.con(Certeza.dudosa);
    final faltan = estado.con(Certeza.falta);
    Widget seccion(
      String titulo,
      List<IngredienteBase> lista, [
      String? ayuda,
    ]) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Text(titulo, style: tema.textTheme.titleMedium),
        if (ayuda != null)
          Text(
            ayuda,
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final b in lista)
              _Articulo(
                base: b,
                siempre:
                    estado.probable.articulo(b.id)?.estado ==
                    EstadoDespensa.siempre,
                cambiar: (e) => _cambiar(ref, b, e),
                estropeado: () => _estropeado(context, ref, b),
              ),
          ],
        ),
      ],
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (estado.vacia)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    textos.despensaEmpezarTitulo,
                    style: tema.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(textos.despensaEmpezarDetalle),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.push('/despensa/siempre'),
                    child: Text(textos.despensaSiempre),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => context.push('/despensa/no-tengo'),
                    child: Text(textos.noTengoEditar(estado.noTengo.length)),
                  ),
                ],
              ),
            ),
          ),
        if (pregunta case final base?)
          Card(
            color: tema.colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    textos.despensaPregunta(base.nombre),
                    style: tema.textTheme.titleMedium,
                  ),
                  Text(textos.despensaPreguntaPorQue),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () async {
                          await ref
                              .read(gestionarDespensaProvider)
                              .responder(base.id, hay: false, hoy: _hoy(ref));
                          ref.invalidate(despensaProvider);
                        },
                        child: Text(textos.no),
                      ),
                      FilledButton.tonal(
                        onPressed: () async {
                          await ref
                              .read(gestionarDespensaProvider)
                              .responder(base.id, hay: true, hoy: _hoy(ref));
                          ref.invalidate(despensaProvider);
                        },
                        child: Text(textos.si),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _compra(context, ref),
                icon: const Icon(Icons.shopping_basket_outlined),
                label: Text(textos.apuntarCompra),
              ),
            ),
            if (moduloActivo(ref, ModuloOpcional.tickets)) ...[
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _ticket(context, ref),
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: Text(textos.leerTicket),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.push('/despensa/lista'),
                icon: const Icon(Icons.checklist),
                label: Text(textos.listaCompra),
              ),
            ),
            if (moduloActivo(ref, ModuloOpcional.gasto)) ...[
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/despensa/gasto'),
                  icon: const Icon(Icons.euro),
                  label: Text(textos.gastoTitulo),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        // Para qué sirve la despensa, en llano y en la propia pantalla:
        // las ideas de cada día se ordenan con lo que hay en casa.
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  textos.despensaIdeaTitulo,
                  style: tema.textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(textos.despensaIdeaDetalle),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.go('/hoy'),
                  icon: const Icon(Icons.lightbulb_outline),
                  label: Text(textos.verIdeasConLoQueHay),
                ),
              ],
            ),
          ),
        ),
        if (seguras.isNotEmpty) seccion(textos.despensaHay, seguras),
        if (dudosas.isNotEmpty)
          seccion(textos.despensaQuiza, dudosas, textos.despensaQuizaAyuda),
        if (faltan.isNotEmpty)
          seccion(textos.despensaFalta, faltan, textos.despensaFaltaAyuda),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => context.push('/despensa/siempre'),
              icon: const Icon(Icons.push_pin_outlined),
              label: Text(textos.despensaSiempreEditar(estado.siempre.length)),
            ),
            // Junto a «Lo que siempre hay», su contrario: «No tengo».
            OutlinedButton.icon(
              onPressed: () => context.push('/despensa/no-tengo'),
              icon: const Icon(Icons.remove_shopping_cart_outlined),
              label: Text(textos.noTengoEditar(estado.noTengo.length)),
            ),
            // Anotar lo que ha sobrado, sin esperar a ninguna
            // notificación: también se puede desde aquí, cuando sea.
            OutlinedButton.icon(
              onPressed: () => abrirAnotarRestos(context, ref),
              icon: const Icon(Icons.kitchen_outlined),
              label: const Text('Anotar lo que ha sobrado'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          textos.despensaComoFunciona,
          style: tema.textTheme.bodySmall?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Valor del menú para «Se estropeó».
const _estropeado = 99;

/// Un ingrediente de la despensa; al pulsarlo se cambia su estado.
class _Articulo extends StatelessWidget {
  const _Articulo({
    required this.base,
    required this.siempre,
    required this.cambiar,
    required this.estropeado,
  });

  final IngredienteBase base;
  final bool siempre;
  final void Function(EstadoDespensa?) cambiar;
  final VoidCallback estropeado;

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    // «Olvidar» no tiene estado: se usa la lista de estados más un hueco.
    return PopupMenuButton<int>(
      tooltip: base.nombre,
      onSelected: (i) => i == _estropeado
          ? estropeado()
          : cambiar(
              i < EstadoDespensa.values.length
                  ? EstadoDespensa.values[i]
                  : null,
            ),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: EstadoDespensa.tengo.index,
          child: Text(textos.hay),
        ),
        PopupMenuItem(
          value: EstadoDespensa.noTengo.index,
          child: Text(textos.seAcabo),
        ),
        PopupMenuItem(
          value: EstadoDespensa.siempre.index,
          child: Text(textos.siempreHay),
        ),
        PopupMenuItem(value: _estropeado, child: Text(textos.seEstropeo)),
        PopupMenuItem(
          value: EstadoDespensa.values.length,
          child: Text(textos.olvidar),
        ),
      ],
      child: Chip(
        avatar: siempre ? const Icon(Icons.push_pin_outlined, size: 16) : null,
        label: Text(base.nombre),
      ),
    );
  }
}

/// Diálogo para escribir o dictar la compra.
class _DialogoCompra extends StatefulWidget {
  const _DialogoCompra();

  @override
  State<_DialogoCompra> createState() => _DialogoCompraState();
}

class _DialogoCompraState extends State<_DialogoCompra> {
  final _texto = TextEditingController();

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    return AlertDialog(
      title: Text(textos.apuntarCompra),
      content: TextField(
        controller: _texto,
        autofocus: true,
        minLines: 2,
        maxLines: 5,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: textos.compraEjemplo,
          helperText: textos.compraDictar,
          helperMaxLines: 2,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(textos.cancelar),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _texto.text),
          child: Text(textos.apuntar),
        ),
      ],
    );
  }
}

/// Ingredientes que se preguntan uno a uno en el repaso rápido.
const preguntasRepaso = 30;

/// Nombre legible de un ingrediente del catálogo: con tildes si algún
/// sinónimo las tiene y con mayúscula inicial.
///
/// Args:
///   base: ingrediente del catálogo (su nombre está normalizado).
///
/// Returns:
///   «Pimentón», por ejemplo.
String nombreLegible(IngredienteBase base) {
  final conTildes = base.sinonimos.firstWhere(
    (s) => normalizar(s) == base.nombre,
    orElse: () => base.nombre,
  );
  return conTildes.isEmpty
      ? conTildes
      : conTildes[0].toUpperCase() + conTildes.substring(1);
}

/// Elegir lo que siempre hay en casa.
///
/// No se da nada por supuesto: cada casa marca lo suyo. Por defecto es un
/// repaso de una pregunta cada vez («¿Suele haber ajo en casa?», Sí / No),
/// con los básicos y lo más usado en el recetario primero; la lista
/// completa con buscador queda para quien prefiera verlo todo.
class DespensaSiemprePantalla extends ConsumerStatefulWidget {
  /// Crea la pantalla.
  const DespensaSiemprePantalla({super.key});

  @override
  ConsumerState<DespensaSiemprePantalla> createState() => _SiempreState();
}

class _SiempreState extends ConsumerState<DespensaSiemprePantalla> {
  Set<int>? _marcados;
  String _filtro = '';
  bool? _lista;
  int _actual = 0;

  /// La lista se abrió desde el repaso: «atrás» vuelve a la misma pregunta.
  bool _desdeRepaso = false;

  Future<void> _guardar() async {
    await ref
        .read(gestionarDespensaProvider)
        .fijarSiempre(_marcados ?? {}, Dia.de(ref.read(relojProvider).ahora()));
    ref.invalidate(despensaProvider);
    if (!mounted) return;
    // Guardar sí sale de la pantalla, aunque la lista viniera del repaso.
    setState(() => _desdeRepaso = false);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) context.pop();
  }

  /// Orden del repaso: básicos y, después, lo que más recetas usan.
  List<IngredienteBase> _orden(
    List<IngredienteBase> catalogo,
    List<Receta> recetas,
  ) {
    final usos = <int, int>{};
    for (final r in recetas) {
      for (final l in r.ingredientes) {
        final id = l.baseId;
        if (id != null) usos.update(id, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    return [...catalogo]..sort((a, b) {
      final basico = (b.basico ? 1 : 0) - (a.basico ? 1 : 0);
      if (basico != 0) return basico;
      final porUso = (usos[b.id] ?? 0) - (usos[a.id] ?? 0);
      return porUso != 0 ? porUso : a.nombre.compareTo(b.nombre);
    });
  }

  void _responder(IngredienteBase b, {required bool hay}) => setState(() {
    hay ? _marcados!.add(b.id) : _marcados!.remove(b.id);
    _actual++;
  });

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final estado = ref.watch(despensaProvider).value;
    final catalogo = ref.watch(ingredientesBaseProvider).value;
    final recetas = ref.watch(recetasProvider).value;
    if (estado == null || catalogo == null || recetas == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final marcados = _marcados ??= {for (final b in estado.siempre) b.id};
    // La primera vez, una pregunta cada vez; si ya hay algo, la lista.
    final lista = _lista ??= marcados.isNotEmpty;
    return PopScope(
      // Desde la lista abierta en mitad del repaso, «atrás» vuelve a la
      // pregunta en la que estaba, con lo marcado guardado.
      canPop: !(lista && _desdeRepaso),
      onPopInvokedWithResult: (salio, _) {
        if (!salio) {
          setState(() {
            _lista = false;
            _desdeRepaso = false;
          });
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(textos.despensaSiempre),
          actions: [
            TextButton(onPressed: _guardar, child: Text(textos.guardar)),
          ],
        ),
        body: lista
            ? _listaCompleta(context, catalogo, marcados)
            : _repaso(context, _orden(catalogo, recetas), marcados),
      ),
    );
  }

  Widget _repaso(
    BuildContext context,
    List<IngredienteBase> orden,
    Set<int> marcados,
  ) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final total = orden.length < preguntasRepaso
        ? orden.length
        : preguntasRepaso;
    final cambiarALista = TextButton.icon(
      onPressed: () => setState(() {
        _lista = true;
        _desdeRepaso = true;
      }),
      icon: const Icon(Icons.list),
      label: Text(textos.verListaCompleta),
    );
    if (_actual >= total) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Icon(Icons.check_circle, size: 64, color: tema.colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            textos.repasoTerminado(marcados.length),
            style: tema.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(textos.repasoTerminadoAyuda, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          FilledButton(onPressed: _guardar, child: Text(textos.guardar)),
          const SizedBox(height: 8),
          cambiarALista,
        ],
      );
    }
    final b = orden[_actual];
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        LinearProgressIndicator(value: _actual / total),
        const SizedBox(height: 8),
        Text(
          textos.repasoProgreso(_actual + 1, total),
          style: tema.textTheme.labelLarge,
        ),
        const SizedBox(height: 32),
        // Deslizar también vale, además de los botones: a la derecha
        // sí, siempre hay; a la izquierda no. La tarjeta no se va:
        // responde y sale la siguiente pregunta.
        Dismissible(
          key: ValueKey('repaso-${b.id}'),
          background: _FondoGesto(
            color: tema.colorScheme.primaryContainer,
            icono: Icons.check,
            texto: textos.siSiempreHay,
            alineacion: Alignment.centerLeft,
          ),
          secondaryBackground: _FondoGesto(
            color: tema.colorScheme.surfaceContainerHighest,
            icono: Icons.close,
            texto: textos.no,
            alineacion: Alignment.centerRight,
          ),
          confirmDismiss: (direccion) async {
            _responder(b, hay: direccion == DismissDirection.startToEnd);
            return false;
          },
          child: Column(
            children: [
              Text(
                textos.sueleHaber,
                style: tema.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                nombreLegible(b),
                style: tema.textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                textos.siempreAyudaGestos,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
        SizedBox(
          height: 64,
          child: FilledButton.icon(
            onPressed: () => _responder(b, hay: true),
            icon: const Icon(Icons.check),
            label: Text(
              textos.siSiempreHay,
              style: tema.textTheme.titleMedium?.copyWith(
                color: tema.colorScheme.onPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 64,
          child: OutlinedButton.icon(
            onPressed: () => _responder(b, hay: false),
            icon: const Icon(Icons.close),
            label: Text(textos.no, style: tema.textTheme.titleMedium),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              onPressed: _actual == 0 ? null : () => setState(() => _actual--),
              icon: const Icon(Icons.undo),
              label: Text(textos.anterior),
            ),
            TextButton(
              onPressed: () => setState(() => _actual = total),
              child: Text(textos.terminarPorAhora),
            ),
          ],
        ),
        const SizedBox(height: 8),
        cambiarALista,
      ],
    );
  }

  Widget _listaCompleta(
    BuildContext context,
    List<IngredienteBase> catalogo,
    Set<int> marcados,
  ) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final filtro = normalizar(_filtro);
    final visibles =
        [
          for (final b in catalogo)
            if (filtro.isEmpty || b.nombre.contains(filtro)) b,
        ]..sort((a, b) {
          final basico = (b.basico ? 1 : 0) - (a.basico ? 1 : 0);
          return basico != 0 ? basico : a.nombre.compareTo(b.nombre);
        });
    void marcar(IngredienteBase b, {required bool hay}) =>
        setState(() => hay ? marcados.add(b.id) : marcados.remove(b.id));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text(textos.despensaSiempreDetalle),
        const SizedBox(height: 12),
        TextField(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: textos.buscarIngrediente,
          ),
          onChanged: (v) => setState(() => _filtro = v),
        ),
        // Para quien se agobia con tanta lista: el repaso de la primera vez.
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() {
              _lista = false;
              _desdeRepaso = false;
              _actual = 0;
            }),
            icon: const Icon(Icons.quiz_outlined),
            label: Text(textos.repasoUnaAUna),
          ),
        ),
        Text(
          textos.despensaMarcados(marcados.length),
          style: tema.textTheme.labelLarge,
        ),
        Text(
          textos.siempreAyudaGestos,
          style: tema.textTheme.bodySmall?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        for (final b in visibles)
          // Deslizar como en la lista de la compra: derecha = sí, siempre
          // hay; izquierda = no. La fila no se va: solo cambia la marca.
          Dismissible(
            key: ValueKey('siempre-${b.id}'),
            background: _FondoGesto(
              color: tema.colorScheme.primaryContainer,
              icono: Icons.check,
              texto: textos.siSiempreHay,
              alineacion: Alignment.centerLeft,
            ),
            secondaryBackground: _FondoGesto(
              color: tema.colorScheme.surfaceContainerHighest,
              icono: Icons.close,
              texto: textos.no,
              alineacion: Alignment.centerRight,
            ),
            confirmDismiss: (direccion) async {
              marcar(b, hay: direccion == DismissDirection.startToEnd);
              return false;
            },
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: marcados.contains(b.id),
              title: Text(nombreLegible(b)),
              onChanged: (si) => marcar(b, hay: si ?? false),
            ),
          ),
      ],
    );
  }
}

/// Fondo que se ve al deslizar una fila.
class _FondoGesto extends StatelessWidget {
  const _FondoGesto({
    required this.color,
    required this.icono,
    required this.texto,
    required this.alineacion,
  });

  final Color color;
  final IconData icono;
  final String texto;
  final Alignment alineacion;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: color,
    child: Align(
      alignment: alineacion,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [Icon(icono), const SizedBox(width: 8), Text(texto)],
        ),
      ),
    ),
  );
}

/// Marcar lo que no hay en casa («No tengo»), junto a «Lo que siempre
/// hay»: se acabó, las ideas dejan de darlo por hecho y puede ir a la
/// lista de la compra. Desmarcar lo revierte.
class DespensaNoTengoPantalla extends ConsumerStatefulWidget {
  /// Crea la pantalla.
  const DespensaNoTengoPantalla({super.key});

  @override
  ConsumerState<DespensaNoTengoPantalla> createState() => _NoTengoState();
}

class _NoTengoState extends ConsumerState<DespensaNoTengoPantalla> {
  Set<int>? _marcados;
  String _filtro = '';

  Future<void> _guardar() async {
    await ref
        .read(gestionarDespensaProvider)
        .fijarNoTengo(_marcados ?? {}, Dia.de(ref.read(relojProvider).ahora()));
    ref.invalidate(despensaProvider);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final estado = ref.watch(despensaProvider).value;
    final catalogo = ref.watch(ingredientesBaseProvider).value;
    if (estado == null || catalogo == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final marcados = _marcados ??= {for (final b in estado.noTengo) b.id};
    final filtro = normalizar(_filtro);
    final visibles =
        [
          for (final b in catalogo)
            if (filtro.isEmpty || b.nombre.contains(filtro)) b,
        ]..sort((a, b) {
          final marcado =
              (marcados.contains(b.id) ? 1 : 0) -
              (marcados.contains(a.id) ? 1 : 0);
          return marcado != 0 ? marcado : a.nombre.compareTo(b.nombre);
        });
    return Scaffold(
      appBar: AppBar(
        title: Text(textos.noTengo),
        actions: [TextButton(onPressed: _guardar, child: Text(textos.guardar))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(textos.noTengoDetalle),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: textos.buscarIngrediente,
            ),
            onChanged: (v) => setState(() => _filtro = v),
          ),
          const SizedBox(height: 8),
          Text(
            textos.noTengoMarcados(marcados.length),
            style: tema.textTheme.labelLarge,
          ),
          for (final b in visibles)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: marcados.contains(b.id),
              title: Text(nombreLegible(b)),
              subtitle: marcados.contains(b.id) ? Text(textos.noTengo) : null,
              onChanged: (si) => setState(
                () =>
                    (si ?? false) ? marcados.add(b.id) : marcados.remove(b.id),
              ),
            ),
        ],
      ),
    );
  }
}
