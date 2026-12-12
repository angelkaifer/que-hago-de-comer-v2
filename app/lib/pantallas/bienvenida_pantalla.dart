import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../l10n/app_localizations.dart';

/// Primer uso: nombres, alergias y doce tarjetas rápidas de gustos.
///
/// Las tarjetas son por familia («esto en casa sí / no / ni probarlo») y
/// solo siembran gustos por ingrediente: se corrigen en «Lo que ha
/// aprendido» y nunca preguntan la opinión de un plato sin probar.
class BienvenidaPantalla extends ConsumerStatefulWidget {
  /// Crea la bienvenida.
  const BienvenidaPantalla({super.key});

  @override
  ConsumerState<BienvenidaPantalla> createState() => _BienvenidaState();
}

class _BienvenidaState extends ConsumerState<BienvenidaPantalla> {
  final _nombre = TextEditingController();
  final List<String> _nombres = [];
  final Map<String, Set<Alergeno>> _alergias = {};

  /// Respuesta por ingrediente base de las tarjetas rápidas.
  final Map<String, GustoIngrediente> _tarjetas = {};
  int _paso = 1;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  void _anadir() {
    final nombre = _nombre.text.trim();
    if (nombre.isEmpty || _nombres.contains(nombre)) return;
    setState(() => _nombres.add(nombre));
    _nombre.clear();
  }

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

  Future<void> _terminar() async {
    final guardar = ref.read(guardarComensalProvider);
    final guardados = <Comensal>[];
    for (final n in _nombres) {
      guardados.add(
        await guardar(
          Comensal(id: 0, nombre: n, alergenos: _alergias[n] ?? const {}),
        ),
      );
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
    ref.invalidate(comensalesProvider);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(textos.bienvenidaPaso(_paso)),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text(textos.saltar),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: _paso == 1
              ? [
                  Text(
                    textos.paraQuienCocinas,
                    style: tema.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(textos.paraQuienCocinasDetalle),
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
                      FilledButton.tonal(
                        onPressed: _anadir,
                        child: Text(textos.anadir),
                      ),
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
                          onDeleted: () => setState(() => _nombres.remove(n)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _nombres.isEmpty
                        ? null
                        : () => setState(() => _paso = 2),
                    child: Text(textos.siguiente),
                  ),
                ]
              : _paso == 2
              ? [
                  Text(
                    textos.alergiasTitulo,
                    style: tema.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(textos.alergiasDetalle),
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
                              final actuales = _alergias.putIfAbsent(
                                n,
                                () => {},
                              );
                              marcado ? actuales.add(a) : actuales.remove(a);
                            }),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => setState(() => _paso = 3),
                    child: Text(textos.siguiente),
                  ),
                ]
              : [
                  Text(
                    textos.bienvenidaTarjetas,
                    style: tema.textTheme.headlineSmall,
                  ),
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
                  const SizedBox(height: 24),
                  FilledButton(onPressed: _terminar, child: Text(textos.listo)),
                ],
        ),
      ),
    );
  }
}
