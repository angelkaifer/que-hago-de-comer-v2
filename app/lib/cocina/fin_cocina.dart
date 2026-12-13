import 'dart:convert';

import 'package:datos/datos.dart' show RepositorioAjustesSql;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/reloj.dart';
import '../datos/proveedores.dart';
import '../l10n/app_localizations.dart';
import '../restos/restos.dart';
import '../restos/restos_vistas.dart' show AvisoSensible, abrirGuardarSobras;
import '../tema/paleta.dart';
import 'formato.dart';
import 'temporizadores.dart';

/// Ajuste: «1» si se pidió no volver a mostrar «Recuerda» al terminar.
const claveRecuerdaOculto = 'recuerda_guardar_oculto';

/// Ajuste: veces que se ha terminado de cocinar (para espaciar «Recuerda»).
const claveRecuerdaVeces = 'recuerda_guardar_veces';

/// Decide si «Recuerda» sale al terminar esta vez y cuenta la vez.
///
/// Solo deja de salir para siempre si se marcó «No volver a mostrarlo
/// nunca»; si no, vuelve cada vez más espaciado ([tocaRecordar]).
///
/// Args:
///   ajustes: repositorio de ajustes.
///
/// Returns:
///   true si toca mostrarlo.
Future<bool> tocaRecuerdaGuardar(RepositorioAjustesSql ajustes) async {
  if (await ajustes.leer(claveRecuerdaOculto) == '1') return false;
  final vez =
      (int.tryParse(await ajustes.leer(claveRecuerdaVeces) ?? '') ?? 0) + 1;
  await ajustes.escribir(claveRecuerdaVeces, '$vez');
  return tocaRecordar(vez);
}

/// Ajuste: dificultad percibida por receta (JSON id → lista de 1..3).
const claveDificultad = 'dificultad_recetas';

/// Consejos para guardar lo que sobra, tras el último paso.
///
/// Solo informa: no pregunta si ha sobrado (quien acaba de cocinar va a
/// comer o a recoger). Lo que se guarde se anota más tarde, en el
/// «¿qué tal?».
class RecuerdaGuardar extends ConsumerStatefulWidget {
  /// Crea la tarjeta.
  ///
  /// Args:
  ///   receta: receta cocinada.
  ///   alTerminar: se llama con «Entendido» o «No volver a mostrar».
  const RecuerdaGuardar({
    required this.receta,
    required this.alTerminar,
    super.key,
  });

  /// Receta cocinada.
  final Receta receta;

  /// Paso siguiente.
  final VoidCallback alTerminar;

  @override
  ConsumerState<RecuerdaGuardar> createState() => _RecuerdaGuardarEstado();
}

class _RecuerdaGuardarEstado extends ConsumerState<RecuerdaGuardar> {
  bool _nunca = false;

  Future<void> _entendido() async {
    if (_nunca) {
      await ref
          .read(repositorioAjustesProvider)
          .escribir(claveRecuerdaOculto, '1');
    }
    widget.alTerminar();
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final c = Paleta.de(context);
    final tipo = conservacionDe(widget.receta);
    final consejos = [
      if (tipo == TipoConservacion.ensalada)
        textos.consejoEnsalada
      else ...[
        if (tipo == TipoConservacion.arroz)
          textos.consejoNeveraArroz
        else
          textos.consejoNevera,
        if (tipo.congelador != null) textos.consejoCongelador,
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              const SizedBox(height: 24),
              Row(
                children: [
                  Icon(Icons.info_outline, color: c.positivo, size: 32),
                  const SizedBox(width: 12),
                  Semantics(
                    header: true,
                    child: Text(
                      textos.recuerda,
                      style: tema.textTheme.headlineMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(textos.recuerdaIntro, style: tema.textTheme.bodyLarge),
              const SizedBox(height: 16),
              for (final consejo in consejos)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check, color: c.positivo, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(consejo, style: tema.textTheme.bodyLarge),
                      ),
                    ],
                  ),
                ),
              if (tipo.sensible) AvisoSensible(texto: textos.avisoSensible),
              const SizedBox(height: 12),
              Text(
                textos.fuenteAesan,
                style: tema.textTheme.labelSmall?.copyWith(
                  color: c.textoSecundario,
                ),
              ),
            ],
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          onPressed: _entendido,
          child: Text(textos.entendido),
        ),
        // Solo la casilla lo oculta para siempre: un toque rápido en
        // «Entendido» no basta, y volverá cada vez más espaciado.
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _nunca,
          onChanged: (v) => setState(() => _nunca = v ?? false),
          title: Text(
            textos.noVolverAMostrar,
            style: tema.textTheme.bodyMedium?.copyWith(
              color: c.textoSecundario,
            ),
          ),
        ),
      ],
    );
  }
}

/// Preguntas de un toque al terminar, todas opcionales: cuánta comida
/// se ha hecho (para ajustar raciones) y qué tal de dificultad. Cada
/// respuesta se agradece en el momento.
///
/// No se pregunta si ha gustado: se acaba de cocinar y aún no han
/// comido. Eso lo pregunta el «¿qué tal?» una hora después.
class CuestionarioFinal extends ConsumerStatefulWidget {
  /// Crea el cuestionario.
  ///
  /// Args:
  ///   receta: receta cocinada.
  ///   conTitulo: enseña el nombre del plato encima, para cuando se han
  ///     cocinado dos a la vez y hay un cuestionario por plato.
  const CuestionarioFinal({
    required this.receta,
    this.conTitulo = false,
    super.key,
  });

  /// Receta cocinada.
  final Receta receta;

  /// Enseña el nombre del plato encima de las preguntas.
  final bool conTitulo;

  @override
  ConsumerState<CuestionarioFinal> createState() => _CuestionarioFinalState();
}

/// Cuánta comida se hizo, a ojo de quien cocina.
enum CantidadHecha {
  /// La justa.
  justa,

  /// Ha sobrado.
  sobra,

  /// Se ha quedado corta.
  corta,
}

class _CuestionarioFinalState extends ConsumerState<CuestionarioFinal> {
  CantidadHecha? _cantidad;
  int? _dificultad;

  Future<void> _responderCantidad(CantidadHecha c) async {
    setState(() => _cantidad = c);
    final hoy = Dia.de(ref.read(relojProvider).ahora());
    if (c == CantidadHecha.corta) {
      await anotarEnNota(
        ref,
        widget.receta,
        Textos.of(context).notaMasCantidad,
      );
      return;
    }
    await ref
        .read(repositorioRestosProvider)
        .anotarSobra(
          widget.receta.id,
          hoy,
          c == CantidadHecha.justa ? CantidadResto.nada : CantidadResto.poco,
        );
    ref.invalidate(racionesSugeridasProvider);
  }

  Future<void> _responderDificultad(int valor) async {
    setState(() => _dificultad = valor);
    final ajustes = ref.read(repositorioAjustesProvider);
    final json = await ajustes.leer(claveDificultad);
    final mapa = json == null || json.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(json) as Map<String, dynamic>;
    final clave = '${widget.receta.id}';
    mapa[clave] = [...(mapa[clave] as List<dynamic>? ?? const []), valor];
    await ajustes.escribir(claveDificultad, jsonEncode(mapa));
  }

  Widget _pregunta(
    String titulo,
    List<(String, bool, VoidCallback)> opciones,
    bool respondida,
  ) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: tema.textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (texto, elegida, alElegir) in opciones)
                ChoiceChip(
                  label: Text(texto),
                  selected: elegida,
                  onSelected: respondida ? null : (_) => alElegir(),
                ),
            ],
          ),
          if (respondida)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Icon(
                    Icons.favorite,
                    size: 16,
                    color: Paleta.de(context).positivo,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    Textos.of(context).graciasRespuesta,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: Paleta.de(context).positivo,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.conTitulo)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              header: true,
              child: Text(
                widget.receta.titulo,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
        _pregunta(textos.cuantaComida, [
          for (final (c, t) in [
            (CantidadHecha.justa, textos.cantidadJusta),
            (CantidadHecha.sobra, textos.cantidadSobra),
            (CantidadHecha.corta, textos.cantidadCorta),
          ])
            (t, _cantidad == c, () => _responderCantidad(c)),
        ], _cantidad != null),
        if (_cantidad == CantidadHecha.sobra)
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextButton.icon(
                onPressed: () => abrirGuardarSobras(context, widget.receta),
                icon: const Icon(Icons.kitchen_outlined),
                label: Text(textos.teHaSobradoApuntalo),
              ),
            ),
          ),
        _pregunta(textos.queTalDificultad, [
          for (final (v, t) in [
            (1, textos.dificultadFacil),
            (2, textos.dificultadNormal),
            (3, textos.dificultadDificil),
          ])
            (t, _dificultad == v, () => _responderDificultad(v)),
        ], _dificultad != null),
      ],
    );
  }
}

/// Añade a la nota de la casa de una receta una línea con la fecha.
///
/// Args:
///   ref: acceso a los proveedores.
///   receta: receta.
///   nota: texto a añadir.
Future<void> anotarEnNota(WidgetRef ref, Receta receta, String nota) async {
  final dia = Dia.de(ref.read(relojProvider).ahora());
  final linea = '${dia.dia}/${dia.mes}: $nota';
  final recetas = ref.read(repositorioRecetasProvider);
  final actual = (await recetas.porId(receta.id))?.nota;
  await recetas.guardar(
    receta.copiar(
      nota: actual == null || actual.isEmpty ? linea : '$actual\n$linea',
    ),
  );
}

/// El temporizador en grande, encima de todo, al ponerlo o al acabar. Un
/// toque en cualquier sitio lo quita y deja la pantalla como estaba.
class RelojDestacado extends StatelessWidget {
  /// Crea la vista.
  ///
  /// Args:
  ///   temporizador: el temporizador (null si ya se quitó).
  ///   listoCuando: señal del paso para saber que está listo.
  ///   alTocar: quita la vista.
  const RelojDestacado({
    required this.temporizador,
    required this.listoCuando,
    required this.alTocar,
    super.key,
  });

  /// El temporizador.
  final Temporizador? temporizador;

  /// Señal de que está listo.
  final String? listoCuando;

  /// Quita la vista.
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final c = Paleta.de(context);
    final t = temporizador;
    final fin = t?.fin;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: alTocar,
      child: Semantics(
        button: true,
        label: textos.tocaParaSeguir,
        child: ColoredBox(
          color: c.fondo.withValues(alpha: 0.98),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    t?.cumplido ?? true
                        ? Icons.notifications_active
                        : Icons.timer,
                    size: 56,
                    color: c.acento,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    t == null
                        ? ''
                        : t.cumplido
                        ? textos.tiempoDe(t.nombre)
                        : t.nombre,
                    textAlign: TextAlign.center,
                    style: tema.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  if (t != null && !t.cumplido)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        reloj(t.restante),
                        style: tema.textTheme.displayLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  if (fin != null)
                    Text(
                      textos.listoALas(DateFormat.Hm('es').format(fin)),
                      style: tema.textTheme.titleMedium?.copyWith(
                        color: c.positivo,
                      ),
                    ),
                  if (listoCuando case final l?) ...[
                    const SizedBox(height: 16),
                    Text(
                      textos.estaraListoCuando(l),
                      textAlign: TextAlign.center,
                      style: tema.textTheme.bodyLarge,
                    ),
                  ],
                  const SizedBox(height: 32),
                  Text(
                    textos.tocaParaSeguir,
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: c.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
