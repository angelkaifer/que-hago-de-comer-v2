import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/textos_dominio.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../hoy/peticion.dart';
import '../l10n/app_localizations.dart';
import '../tema/paleta.dart';

/// Alérgenos de la receta que un comensal no puede tomar.
///
/// Args:
///   comensal: quien come.
///   receta: receta que se va a comer.
///
/// Returns:
///   Los alérgenos en común; vacío si puede comerla.
Set<Alergeno> alergenosPara(Comensal comensal, Receta receta) =>
    comensal.alergenos.intersection(receta.alergenos);

/// Comensales en el orden de «¿Para quién?»: primero los habituales.
///
/// Args:
///   todos: todos los comensales registrados.
///
/// Returns:
///   La lista ordenada, sin cambiar el orden dentro de cada grupo.
List<Comensal> ordenParaQuien(List<Comensal> todos) => [
  ...todos.where((c) => c.activo),
  ...todos.where((c) => !c.activo),
];

/// Grupo «¿Para quién?»: cada comensal con su casilla y, si come, su gusto.
///
/// Es el único sitio donde se elige quién come. Los habituales salen
/// marcados; un toque los desmarca. Quien es alérgico a algo de la receta
/// lo dice en su tarjeta; si [bloquearAlergicos] es true, no se puede
/// marcar (p. ej. para comerse un resto que ya está hecho).
class ParaQuien extends ConsumerWidget {
  /// Crea el grupo.
  ///
  /// Args:
  ///   receta: receta que se va a comer.
  ///   marcados: comensales marcados.
  ///   alternar: marca o desmarca a un comensal.
  ///   titulo: cabecera; por defecto «¿Para quién?».
  ///   conGustos: muestra Le encanta / Le gusta / No le gusta.
  ///   bloquearAlergicos: impide marcar a quien es alérgico.
  ///   error: resalta el grupo porque falta elegir.
  ///   alAnadir: comensal recién creado desde el grupo.
  const ParaQuien({
    required this.receta,
    required this.marcados,
    required this.alternar,
    this.titulo,
    this.conGustos = true,
    this.bloquearAlergicos = false,
    this.error = false,
    this.alAnadir,
    super.key,
  });

  /// Receta que se va a comer.
  final Receta receta;

  /// Comensales marcados.
  final Set<int> marcados;

  /// Marca o desmarca a un comensal.
  final void Function(int id) alternar;

  /// Cabecera opcional.
  final String? titulo;

  /// Si se muestran los gustos de quien come.
  final bool conGustos;

  /// Si los alérgicos a la receta no se pueden marcar.
  final bool bloquearAlergicos;

  /// Si se resalta porque falta elegir.
  final bool error;

  /// Comensal recién creado con «Añadir comensal».
  final void Function(int id)? alAnadir;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final colores = Paleta.de(context);
    final todos = ordenParaQuien(
      ref.watch(comensalesTodosProvider).value ?? const <Comensal>[],
    );
    final gustos = ref.watch(gustosRecetaProvider).value ?? const {};
    final porIngrediente =
        ref.watch(gustosIngredienteProvider).value ?? const {};
    final catalogo = <int, String>{
      for (final b
          in ref.watch(ingredientesBaseProvider).value ??
              const <IngredienteBase>[])
        b.id: b.nombre,
    };
    final bases = {
      for (final l in receta.ingredientes)
        if (l.baseId != null) l.baseId!,
    };

    Future<void> fijar(int comensalId, GustoReceta? gusto) async {
      await ref.read(valorarProvider).receta(comensalId, receta.id, gusto);
      ref.invalidate(gustosRecetaProvider);
    }

    Future<void> anadir() async {
      final id = await context.push<int>('/comensales/nuevo');
      if (id != null) alAnadir?.call(id);
    }

    final comen = todos.where((c) => marcados.contains(c.id)).length;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(
          color: error ? tema.colorScheme.error : colores.borde,
          width: error ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              titulo ?? textos.paraQuien,
              style: tema.textTheme.titleMedium,
            ),
          ),
          if (error)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                textos.paraQuienError,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.colorScheme.error,
                ),
              ),
            ),
          const SizedBox(height: 8),
          // Compacto: una pastilla por comensal en vez de una fila
          // larga por persona; con 4 en casa ya no hay scroll
          // infinito hasta llegar a lo reseñable.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in todos)
                FilterChip(
                  avatar: Icon(
                    alergenosPara(c, receta).isNotEmpty
                        ? Icons.warning_amber_rounded
                        : Icons.person_outline,
                    size: 18,
                  ),
                  label: Text(c.nombre),
                  selected:
                      marcados.contains(c.id) &&
                      !(bloquearAlergicos &&
                          alergenosPara(c, receta).isNotEmpty),
                  onSelected:
                      bloquearAlergicos && alergenosPara(c, receta).isNotEmpty
                      ? null
                      : (_) => alternar(c.id),
                ),
            ],
          ),
          for (final c in todos)
            if (alergenosPara(c, receta).isNotEmpty ||
                unirLista([
                  for (final b in bases)
                    if (porIngrediente[(c.id, b)] == GustoIngrediente.noLoCome)
                      ?catalogo[b],
                ], textos.y).isNotEmpty ||
                !c.activo)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  [
                    if (alergenosPara(c, receta).isNotEmpty)
                      bloquearAlergicos
                          ? textos.noPuedeComer(
                              c.nombre,
                              listaAlergenos(textos, alergenosPara(c, receta)),
                            )
                          : '${c.nombre}: ${textos.llevaAlergeno(listaAlergenos(textos, alergenosPara(c, receta)))}',
                    if (unirLista([
                          for (final b in bases)
                            if (porIngrediente[(c.id, b)] ==
                                GustoIngrediente.noLoCome)
                              ?catalogo[b],
                        ], textos.y)
                        case final noCome when noCome.isNotEmpty)
                      '${c.nombre}: ${textos.noCome(noCome)}',
                    if (!c.activo) '${c.nombre}: ${textos.noSueleComer}',
                  ].join(' · '),
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: alergenosPara(c, receta).isNotEmpty
                        ? tema.colorScheme.error
                        : colores.textoSecundario,
                    fontWeight: alergenosPara(c, receta).isNotEmpty
                        ? FontWeight.w600
                        : null,
                  ),
                ),
              ),
          if (conGustos)
            for (final c in todos)
              if (marcados.contains(c.id))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('${c.nombre}:', style: tema.textTheme.bodyMedium),
                      for (final (valor, etiqueta) in [
                        (GustoReceta.leEncanta, textos.leEncanta),
                        (GustoReceta.leGusta, textos.leGusta),
                        (GustoReceta.noLeGusta, textos.noLeGusta),
                      ])
                        ChoiceChip(
                          label: Text(etiqueta),
                          selected: gustos[(c.id, receta.id)] == valor,
                          onSelected: (si) => fijar(c.id, si ? valor : null),
                        ),
                    ],
                  ),
                ),
          Row(
            children: [
              Expanded(
                child: alAnadir != null
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: anadir,
                          icon: const Icon(Icons.person_add_alt),
                          label: Text(
                            textos.anadirComensal,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                    : const SizedBox(height: 40),
              ),
              Text(
                textos.nComensales(comen),
                style: tema.textTheme.bodySmall?.copyWith(
                  color: colores.textoSecundario,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// «¿Para quién?» de ahora, enlazado con la elección del día y momento.
///
/// Args:
///   receta: receta de la ficha.
///   error: resalta el grupo porque falta elegir.
class ParaQuienAhora extends ConsumerWidget {
  /// Crea el grupo enlazado.
  const ParaQuienAhora({required this.receta, this.error = false, super.key});

  /// Receta de la ficha.
  final Receta receta;

  /// Si se resalta porque falta elegir.
  final bool error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marcados = ref.watch(presentesProvider);
    final para = ref.watch(ahoraParaProvider);
    final control = ref.read(peticionProvider.notifier);
    return ParaQuien(
      receta: receta,
      marcados: marcados,
      error: error,
      alternar: (id) => control.alternar(id, ref.read(presentesProvider), para),
      alAnadir: (id) =>
          control.fijarPresentes({...ref.read(presentesProvider), id}, para),
    );
  }
}
