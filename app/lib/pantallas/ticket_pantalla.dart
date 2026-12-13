import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/reloj.dart';
import '../despensa/compras.dart';
import '../despensa/textos_compras.dart';
import '../l10n/app_localizations.dart';

/// Revisión de un ticket leído: precio y partida de cada línea.
///
/// Lo que se corrige se recuerda para el próximo ticket. La droguería y lo
/// que no es un producto no cuentan como gasto.
class TicketPantalla extends ConsumerStatefulWidget {
  /// Crea la pantalla.
  ///
  /// Args:
  ///   texto: texto leído del ticket.
  ///   foto: foto del ticket, para comparar al revisar.
  const TicketPantalla({
    required this.texto,
    this.foto,
    this.alReintentar,
    super.key,
  });

  /// Texto leído del ticket.
  final String texto;

  /// Ruta de la foto del ticket, si la hay.
  final String? foto;

  /// Volver a hacer la foto del ticket, si quien llama sabe hacerlo.
  /// Sin esto, «Intentarlo de nuevo» vuelve a la despensa.
  final VoidCallback? alReintentar;

  @override
  ConsumerState<TicketPantalla> createState() => _TicketPantallaState();
}

/// Opción del desplegable: una partida, droguería o «no es un producto».
typedef _Opcion = (DestinoLinea, CategoriaGasto);

class _TicketPantallaState extends ConsumerState<TicketPantalla> {
  TicketLeido? _ticket;
  List<LineaTicket>? _originales;
  final List<LineaTicket> _lineas = [];
  bool _guardando = false;

  bool _fallo = false;

  @override
  void initState() {
    super.initState();
    interpretarTicket(ref, widget.texto).then(
      (ticket) {
        if (!mounted) return;
        setState(() {
          _ticket = ticket;
          _originales = ticket.lineas;
          _lineas.addAll(ticket.lineas);
        });
      },
      // Nunca silencio: si algo falla al interpretar, se dice y se
      // ofrece intentarlo de nuevo.
      onError: (Object _) {
        if (mounted) setState(() => _fallo = true);
      },
    );
  }

  /// Avisos sobre el ticket: idioma, moneda, total y fecha.
  List<Widget> _avisos(Textos textos, TicketLeido ticket) {
    final hoy = Dia.de(ref.read(relojProvider).ahora());
    final diferencia = ticket.diferencia;
    final fecha = ticket.fecha;
    return [
      if (ticket.idioma != Idioma.es)
        _Aviso(
          icono: Icons.translate,
          texto: textos.ticketTraducido(ticket.idioma.nombre),
        ),
      if (ticket.moneda != 'EUR')
        _Aviso(
          icono: Icons.currency_exchange,
          texto: textos.ticketOtraMoneda(ticket.moneda),
          importante: true,
        ),
      if (ticket.total case final total? when diferencia != null)
        ticket.cuadra
            ? _Aviso(
                icono: Icons.check_circle_outline,
                texto: textos.ticketCuadra(importeEn(total, ticket.moneda)),
              )
            : _Aviso(
                icono: Icons.error_outline,
                importante: true,
                texto: diferencia > 0
                    ? textos.ticketFaltan(
                        importeEn(diferencia, ticket.moneda),
                        importeEn(total, ticket.moneda),
                      )
                    : textos.ticketSobran(
                        importeEn(-diferencia, ticket.moneda),
                        importeEn(total, ticket.moneda),
                      ),
              ),
      if (fecha != null)
        _Aviso(
          icono: Icons.event_outlined,
          texto: diaDelGasto(fecha, hoy) == fecha
              ? textos.ticketFecha(fecha.dia, fecha.mes, fecha.anio)
              : textos.ticketFechaAntigua(fecha.dia, fecha.mes, fecha.anio),
        ),
    ];
  }

  double get _total => gastosDeTicket(
    _lineas,
    Dia(2000, 1, 1),
  ).fold<double>(0, (s, g) => s + g.importe);

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    final textos = Textos.of(context);
    final mensajero = ScaffoldMessenger.of(context);
    final ticket = _ticket!;
    final total = await guardarTicket(
      ref,
      _originales!,
      _lineas,
      fecha: ticket.fecha,
      enEuros: ticket.moneda == 'EUR',
    );
    mensajero.showSnackBar(
      SnackBar(content: Text(textos.ticketGuardado(euros(total)))),
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final originales = _originales;
    final opciones = <_Opcion, String>{
      for (final c in CategoriaGasto.values)
        (DestinoLinea.gasto, c): nombreCategoria(textos, c),
      (DestinoLinea.drogueria, CategoriaGasto.otros): textos.drogueriaNoCuenta,
      (DestinoLinea.ninguno, CategoriaGasto.otros): textos.noEsProducto,
    };
    // Sin productos reconocidos no es un ticket legible: pantalla de no
    // reconocido, con recomendación y reintento, nunca una lista vacía
    // muda ni una vuelta silenciosa a la despensa.
    if (_fallo || (originales != null && originales.isEmpty)) {
      return PantallaTicketNoReconocido(alReintentar: widget.alReintentar);
    }
    return Scaffold(
      appBar: AppBar(title: Text(textos.revisarTicket)),
      body: originales == null
          ? const CuerpoLeyendoTicket()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Text(textos.revisarTicketAyuda),
                ..._avisos(textos, _ticket!),
                if (widget.foto case final foto?)
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    leading: const Icon(Icons.receipt_long_outlined),
                    title: Text(textos.verFotoTicket),
                    children: [
                      Image.file(
                        File(foto),
                        semanticLabel: textos.fotoTicket,
                        cacheWidth:
                            (MediaQuery.sizeOf(context).width *
                                    MediaQuery.devicePixelRatioOf(context))
                                .round(),
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                if (_lineas.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Text(textos.ticketVacio),
                  ),
                for (var i = 0; i < _lineas.length; i++) ...[
                  // Lo dudoso va al final, aparte: no cuenta si no se marca.
                  if (originales[i].revisar &&
                      (i == 0 || !originales[i - 1].revisar))
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: Text(
                        textos.ticketRevisar,
                        style: tema.textTheme.titleSmall?.copyWith(
                          color: tema.colorScheme.primary,
                        ),
                      ),
                    ),
                  _Linea(
                    moneda: _ticket!.moneda,
                    key: ValueKey(i),
                    linea: _lineas[i],
                    opciones: opciones,
                    cambiar: (l) => setState(() => _lineas[i] = l),
                  ),
                ],
                if (_ticket!.datos.isNotEmpty)
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    leading: const Icon(Icons.info_outline),
                    title: Text(textos.ticketDatos(_ticket!.datos.length)),
                    subtitle: Text(textos.ticketDatosAyuda),
                    children: [
                      for (final d in _ticket!.datos)
                        ListTile(dense: true, title: Text(d)),
                    ],
                  ),
                const SizedBox(height: 16),
                if (_ticket!.moneda == 'EUR')
                  Text(
                    textos.totalGasto(euros(_total)),
                    style: tema.textTheme.titleMedium,
                  ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _guardando || _lineas.isEmpty ? null : _guardar,
                  child: Text(textos.guardarCompra),
                ),
              ],
            ),
    );
  }
}

class _Linea extends StatelessWidget {
  const _Linea({
    required this.moneda,
    required this.linea,
    required this.opciones,
    required this.cambiar,
    super.key,
  });

  final LineaTicket linea;
  final String moneda;
  final Map<_Opcion, String> opciones;
  final ValueChanged<LineaTicket> cambiar;

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final cuenta = linea.destino == DestinoLinea.gasto;
    final actual = (
      linea.destino,
      cuenta ? linea.categoria : CategoriaGasto.otros,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  linea.unidades > 1
                      ? '${linea.texto} × ${linea.unidades}'
                      : linea.texto,
                  style: tema.textTheme.bodyLarge?.copyWith(
                    decoration: cuenta || linea.revisar
                        ? null
                        : TextDecoration.lineThrough,
                  ),
                ),
                if (linea.original case final original?)
                  Text(
                    textos.enElTicket(original),
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                DropdownButton<_Opcion>(
                  isDense: true,
                  value: actual,
                  items: [
                    for (final MapEntry(:key, :value) in opciones.entries)
                      DropdownMenuItem(value: key, child: Text(value)),
                  ],
                  onChanged: (o) => o == null
                      ? null
                      : cambiar(linea.copiar(destino: o.$1, categoria: o.$2)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 96,
            child: TextFormField(
              initialValue: linea.importe
                  ?.toStringAsFixed(2)
                  .replaceAll('.', ','),
              enabled: cuenta,
              decoration: InputDecoration(
                labelText: textos.precio,
                suffixText: simboloMoneda(moneda),
                isDense: true,
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              onChanged: (t) {
                final v = double.tryParse(t.replaceAll(',', '.'));
                if (v != null) cambiar(linea.copiar(importe: v));
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Aviso de una línea con icono sobre el ticket.
class _Aviso extends StatelessWidget {
  const _Aviso({
    required this.icono,
    required this.texto,
    this.importante = false,
  });

  final IconData icono;
  final String texto;
  final bool importante;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final color = importante
        ? tema.colorScheme.error
        : tema.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 20, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: tema.textTheme.bodyMedium?.copyWith(
                color: importante ? color : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pantalla de carga mientras se lee la foto del ticket: círculo girando
/// y «Leyendo el ticket…», para que nunca parezca que no pasa nada.
class PantallaLeyendoTicket extends StatelessWidget {
  /// Crea la pantalla de carga.
  const PantallaLeyendoTicket({super.key});

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    // Sin atrás mientras lee: la quita quien la puso al terminar, y
    // así nunca se cierra la despensa por error.
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: Text(textos.leerTicket),
          automaticallyImplyLeading: false,
        ),
        body: const CuerpoLeyendoTicket(),
      ),
    );
  }
}

/// Círculo girando y «Leyendo el ticket…», sin marco de pantalla.
class CuerpoLeyendoTicket extends StatelessWidget {
  /// Crea el cuerpo de carga.
  const CuerpoLeyendoTicket({super.key});

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 20),
          Semantics(
            liveRegion: true,
            child: Text(
              textos.ticketLeyendo,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// «No hemos podido reconocer el ticket»: qué ha pasado, cómo hacer la
/// foto para que se lea y dos salidas claras, intentarlo de nuevo (a la
/// cámara) o volver a la despensa.
class PantallaTicketNoReconocido extends StatelessWidget {
  /// Crea la pantalla.
  ///
  /// Args:
  ///   alReintentar: vuelve a hacer la foto; si es null, el botón vuelve
  ///     a la despensa, igual que atrás.
  const PantallaTicketNoReconocido({this.alReintentar, super.key});

  /// Volver a hacer la foto del ticket.
  final VoidCallback? alReintentar;

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    void volver() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/despensa');
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(textos.leerTicket),
        // Atrás lleva a la despensa, de donde se vino.
        leading: BackButton(onPressed: volver),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 56,
              color: tema.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 20),
            Semantics(
              header: true,
              child: Text(
                'No hemos podido reconocer el ticket, '
                'por favor intente de nuevo',
                style: tema.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Para que se lea bien: pon el ticket plano sobre la mesa, '
              'con buena luz y sin sombras, encuadra el ticket entero '
              'sin cortar los bordes y acerca el móvil hasta que las '
              'letras se vean grandes y nítidas antes de hacer la foto.',
              style: tema.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: alReintentar ?? volver,
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Intentarlo de nuevo'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: volver,
              child: const Text('Volver a la despensa'),
            ),
          ],
        ),
      ),
    );
  }
}
