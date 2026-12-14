import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/reloj.dart';
import '../datos/proveedores.dart';
import '../hoy/aprender.dart';
import 'menu_vistas.dart' show menuProvider;

/// Clave de la personalización solo para esta semana.
const claveMenuPersonalizadoSemana = 'menu_personalizado_semana';

/// Clave de la personalización guardada como costumbre.
const claveMenuPersonalizadoCostumbre = 'menu_personalizado_costumbre';

/// Personalización efectiva del menú y de dónde viene.
typedef PersonalizacionEfectiva = ({
  PersonalizacionMenu personalizacion,
  Set<String> preferencias,
  Set<String> evitar,
  String origen,
});

/// Personalización precargada desde «Alimentar lo que la app aprende»
/// y el perfil, sin volver a preguntar. Sin respuestas ni ajustes,
/// es la de por defecto: solo patrón y perfil, cero fricción.
PersonalizacionMenu personalizacionPrecargada(RespuestasAprender respuestas) {
  int? minutos(String id) {
    final valor = numeroRespuesta(respuestas, id);
    if (valor == null) return null;
    final minutos = minutosDeslizador[valor.clamp(0, 5)];
    return minutos == 0 ? null : minutos;
  }

  final variedad = numeroRespuesta(respuestas, 'variedad');
  return PersonalizacionMenu(
    minutosSemana: minutos('tiempo_semana'),
    minutosFinde: minutos('tiempo_finde'),
    diasGrupo: variedad == null ? 2 : [0, 1, 2, 3, 4][variedad.clamp(0, 4)],
    aprovecharRestos: textoRespuesta(respuestas, 'restos') == 'aprovechar',
  );
}

/// Lee la personalización efectiva: esta semana manda sobre la
/// costumbre, y la costumbre sobre la precarga del punto 6.
final personalizacionMenuProvider = FutureProvider<PersonalizacionEfectiva>((
  ref,
) async {
  final ajustes = ref.watch(repositorioAjustesProvider);
  final hoy = Dia.de(ref.watch(relojProvider).ahora());
  Future<PersonalizacionEfectiva?> leer(String clave, String origen) async {
    final guardado = await ajustes.leer(clave);
    if (guardado == null || guardado.isEmpty) return null;
    try {
      final datos = jsonDecode(guardado) as Map<String, Object?>;
      if (clave == claveMenuPersonalizadoSemana) {
        final desde = Dia.parse(datos['desde']! as String);
        // Solo esta semana: pasados 7 días deja de mandar.
        if (hoy.diasDesde(desde) < 0 || hoy.diasDesde(desde) >= 7) {
          return null;
        }
      }
      return (
        personalizacion: PersonalizacionMenu.desde(
          datos['personalizacion'] as Map<String, Object?>?,
        ),
        preferencias: {
          for (final v in datos['preferencias'] as List<Object?>? ?? []) '$v',
        },
        evitar: {for (final v in datos['evitar'] as List<Object?>? ?? []) '$v'},
        origen: origen,
      );
    } on Object {
      return null;
    }
  }

  return await leer(claveMenuPersonalizadoSemana, 'esta semana') ??
      await leer(claveMenuPersonalizadoCostumbre, 'tu costumbre') ??
      (
        personalizacion: personalizacionPrecargada(
          await ref.watch(aprenderProvider.future),
        ),
        preferencias: const <String>{},
        evitar: const <String>{},
        origen: 'lo que ya sabemos de tu casa',
      );
});

/// Guarda la personalización, solo esta semana o como costumbre, y
/// vuelve a proponer el menú con ella.
///
/// Args:
///   ref: acceso a los proveedores.
///   efectiva: personalización, preferencias y qué evitar.
///   soloEstaSemana: true para esta semana; false como costumbre.
Future<void> guardarPersonalizacionMenu(
  WidgetRef ref,
  PersonalizacionEfectiva efectiva, {
  required bool soloEstaSemana,
}) async {
  final hoy = Dia.de(ref.read(relojProvider).ahora());
  await ref
      .read(repositorioAjustesProvider)
      .escribir(
        soloEstaSemana
            ? claveMenuPersonalizadoSemana
            : claveMenuPersonalizadoCostumbre,
        jsonEncode({
          'desde': hoy.iso,
          'personalizacion': efectiva.personalizacion.aDatos(),
          'preferencias': efectiva.preferencias.toList(),
          'evitar': efectiva.evitar.toList(),
        }),
      );
  ref.invalidate(personalizacionMenuProvider);
  await ref.read(menuProvider.notifier).proponer();
}

/// Ajustes extra de preferencias y evitar de la semana, por receta.
///
/// Args:
///   preferencias: pastillas elegidas (más pescado, cuchara…).
///   evitar: pastillas a evitar (fritos, picante, horno…).
///   recetas: recetas a ajustar.
///
/// Returns:
///   Puntos por receta.
Map<int, double> ajustesPreferenciasMenu(
  Set<String> preferencias,
  Set<String> evitar,
  List<Receta> recetas,
) {
  final ajustes = <int, double>{};
  for (final receta in recetas) {
    final texto = normalizar(
      '${receta.titulo} ${receta.ingredientes.map((i) => i.texto).join(' ')} '
      '${receta.pasos.join(' ')}',
    );
    var puntos = 0.0;
    if (preferencias.contains('pescado') &&
        receta.grupo == GrupoPlato.pescado) {
      puntos += 3;
    }
    if (preferencias.contains('cuchara') &&
        (receta.grupo == GrupoPlato.legumbre ||
            receta.grupo == GrupoPlato.sopa ||
            receta.tecnica == Tecnica.guisado)) {
      puntos += 3;
    }
    if (preferencias.contains('rapido') && receta.minutos <= 25) {
      puntos += 3;
    }
    if (preferencias.contains('despensa') &&
        {
          GrupoPlato.legumbre,
          GrupoPlato.arroz,
          GrupoPlato.pasta,
        }.contains(receta.grupo)) {
      puntos += 2;
    }
    if (preferencias.contains('nuevo')) puntos += 1;
    if (evitar.contains('fritos') && receta.tecnica == Tecnica.frito) {
      puntos -= 6;
    }
    if (evitar.contains('picante') &&
        ['guindilla', 'cayena', 'chile', 'harissa'].any(texto.contains)) {
      puntos -= 6;
    }
    if (evitar.contains('horno') && receta.tecnica == Tecnica.horno) {
      puntos -= 8;
    }
    if (puntos != 0) ajustes[receta.id] = puntos;
  }
  return ajustes;
}

/// Pantalla «Quiero ajustarlo un poco»: pastillas grandes, todo
/// opcional, precargado de lo aprendido y saltar todo si se quiere.
class AjustarMenuPantalla extends ConsumerStatefulWidget {
  /// Crea la pantalla.
  const AjustarMenuPantalla({super.key});

  @override
  ConsumerState<AjustarMenuPantalla> createState() =>
      _AjustarMenuPantallaState();
}

class _AjustarMenuPantallaState extends ConsumerState<AjustarMenuPantalla> {
  PersonalizacionMenu? _personalizacion;
  Set<String> _preferencias = {};
  Set<String> _evitar = {};
  bool _soloEstaSemana = true;
  bool _cargado = false;

  void _cargar(PersonalizacionEfectiva efectiva) {
    if (_cargado) return;
    _cargado = true;
    _personalizacion = efectiva.personalizacion;
    _preferencias = {...efectiva.preferencias};
    _evitar = {...efectiva.evitar};
  }

  PersonalizacionMenu get _p => _personalizacion ?? const PersonalizacionMenu();

  void _cambiar(PersonalizacionMenu nueva) =>
      setState(() => _personalizacion = nueva);

  PersonalizacionMenu _copia({
    Set<Momento>? momentos,
    int? platosPorComida,
    bool? conPostre,
    int? minutosSemana,
    bool sinMinutosSemana = false,
    int? minutosFinde,
    bool sinMinutosFinde = false,
    bool? repetirPlato,
    int? diasGrupo,
    bool? aprovecharRestos,
    Set<int>? diasFuera,
    Set<int>? diasInvitados,
    String? flexibilidad,
  }) => PersonalizacionMenu(
    momentos: momentos ?? _p.momentos,
    platosPorComida: platosPorComida ?? _p.platosPorComida,
    conPostre: conPostre ?? _p.conPostre,
    minutosSemana: sinMinutosSemana ? null : minutosSemana ?? _p.minutosSemana,
    minutosFinde: sinMinutosFinde ? null : minutosFinde ?? _p.minutosFinde,
    repetirPlato: repetirPlato ?? _p.repetirPlato,
    diasGrupo: diasGrupo ?? _p.diasGrupo,
    aprovecharRestos: aprovecharRestos ?? _p.aprovecharRestos,
    diasFuera: diasFuera ?? _p.diasFuera,
    diasInvitados: diasInvitados ?? _p.diasInvitados,
    flexibilidad: flexibilidad ?? _p.flexibilidad,
  );

  Widget _pastillas(
    String titulo,
    List<(String, String)> opciones,
    Set<String> elegidas,
    void Function(Set<String>) alCambiar,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (valor, etiqueta) in opciones)
              FilterChip(
                label: Text(etiqueta),
                selected: elegidas.contains(valor),
                onSelected: (si) {
                  final nuevas = {...elegidas};
                  if (si) {
                    nuevas.add(valor);
                  } else {
                    nuevas.remove(valor);
                  }
                  alCambiar(nuevas);
                },
              ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _una(
    String titulo,
    List<(String, String)> opciones,
    String elegida,
    void Function(String) alCambiar,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (valor, etiqueta) in opciones)
              ChoiceChip(
                label: Text(etiqueta),
                selected: elegida == valor,
                onSelected: (_) => alCambiar(valor),
              ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final efectiva = ref.watch(personalizacionMenuProvider).value;
    if (efectiva == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    _cargar(efectiva);
    final respuestas = ref.watch(aprenderProvider).value ?? const {};
    final chips = chipsAprendido(respuestas);
    const diasSemana = [
      (1, 'Lunes'),
      (2, 'Martes'),
      (3, 'Miércoles'),
      (4, 'Jueves'),
      (5, 'Viernes'),
      (6, 'Sábado'),
      (7, 'Domingo'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustar mi menú')),
      // Crear y saltar siempre visibles: cero fricción.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(64),
                ),
                onPressed: () async {
                  await guardarPersonalizacionMenu(ref, (
                    personalizacion: _p,
                    preferencias: _preferencias,
                    evitar: _evitar,
                    origen: _soloEstaSemana ? 'esta semana' : 'tu costumbre',
                  ), soloEstaSemana: _soloEstaSemana);
                  if (context.mounted) Navigator.of(context).pop();
                },
                child: const Text('Crear mi menú así'),
              ),
              const SizedBox(height: 8),
              TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: () async {
                  await ref.read(menuProvider.notifier).proponer();
                  if (context.mounted) Navigator.of(context).pop();
                },
                child: const Text(
                  'Saltar todo: crear con el patrón y mi perfil',
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const Text(
              'Todo opcional: lo que no toques sigue el patrón elegido '
              'y tu perfil. Sin tocar nada, cero fricción.',
            ),
            if (chips.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Ya sabemos de tu casa… No te lo volvemos a preguntar:',
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final chip in chips) Chip(label: Text(chip.$2)),
                ],
              ),
            ],
            const SizedBox(height: 20),
            _una(
              'Platos por comida',
              const [
                ('1', '1 plato'),
                ('2', 'Primero y segundo'),
                ('postre', '1 plato con postre'),
              ],
              _p.conPostre ? 'postre' : '${_p.platosPorComida}',
              (valor) => _cambiar(
                _copia(
                  platosPorComida: valor == '2' ? 2 : 1,
                  conPostre: valor == 'postre',
                ),
              ),
            ),
            _pastillas(
              'Qué programar',
              const [('comida', 'Comida'), ('cena', 'Cena')],
              {for (final m in _p.momentos) m.name},
              (elegidas) => _cambiar(
                _copia(
                  momentos: {
                    for (final m in Momento.values)
                      if (elegidas.contains(m.name)) m,
                  },
                ),
              ),
            ),
            _pastillas(
              'Preferencias de la semana',
              const [
                ('pescado', 'Más pescado'),
                ('cuchara', 'Cuchara'),
                ('nuevo', 'Probar algo nuevo'),
                ('rapido', 'Rápido entre semana'),
                ('despensa', 'Aprovechar despensa y restos'),
              ],
              _preferencias,
              (nuevas) => setState(() {
                _preferencias = nuevas;
                if (nuevas.contains('despensa')) {
                  _personalizacion = _copia(aprovecharRestos: true);
                }
              }),
            ),
            _pastillas(
              'Qué evitar',
              const [
                ('fritos', 'Fritos'),
                ('picante', 'Picante'),
                ('horno', 'Horno esta semana'),
                ('repetir', 'Repetir plato'),
              ],
              {..._evitar, if (!_p.repetirPlato) 'repetir'},
              (nuevas) => setState(() {
                _evitar = nuevas.difference({'repetir'});
                _personalizacion = _copia(
                  repetirPlato: !nuevas.contains('repetir'),
                );
              }),
            ),
            _una(
              'Tiempo entre semana',
              const [
                ('0', 'Sin límite'),
                ('20', '20 min'),
                ('30', '30 min'),
                ('40', '40 min'),
                ('60', '1 hora'),
              ],
              '${_p.minutosSemana ?? 0}',
              (valor) => _cambiar(
                valor == '0'
                    ? _copia(sinMinutosSemana: true)
                    : _copia(minutosSemana: int.parse(valor)),
              ),
            ),
            _una(
              'Tiempo el fin de semana',
              const [
                ('0', 'Sin límite'),
                ('20', '20 min'),
                ('30', '30 min'),
                ('40', '40 min'),
                ('60', '1 hora'),
              ],
              '${_p.minutosFinde ?? 0}',
              (valor) => _cambiar(
                valor == '0'
                    ? _copia(sinMinutosFinde: true)
                    : _copia(minutosFinde: int.parse(valor)),
              ),
            ),
            _pastillas(
              'Días fuera (no se programa)',
              [for (final d in diasSemana) ('${d.$1}', d.$2)],
              {for (final d in _p.diasFuera) '$d'},
              (elegidas) => _cambiar(
                _copia(diasFuera: {for (final v in elegidas) int.parse(v)}),
              ),
            ),
            _pastillas(
              'Días con invitados',
              [for (final d in diasSemana) ('${d.$1}', d.$2)],
              {for (final d in _p.diasInvitados) '$d'},
              (elegidas) => _cambiar(
                _copia(diasInvitados: {for (final v in elegidas) int.parse(v)}),
              ),
            ),
            _una(
              'Saltar un día',
              const [
                ('todos', 'Todos los días'),
                ('finde', 'Solo fines de semana'),
                ('nunca', 'Nunca'),
              ],
              _p.flexibilidad,
              (valor) => _cambiar(_copia(flexibilidad: valor)),
            ),
            _una(
              'Guardar estos ajustes',
              const [
                ('semana', 'Solo esta semana'),
                ('costumbre', 'Como mi costumbre'),
              ],
              _soloEstaSemana ? 'semana' : 'costumbre',
              (valor) => setState(() => _soloEstaSemana = valor == 'semana'),
            ),
          ],
        ),
      ),
    );
  }
}
