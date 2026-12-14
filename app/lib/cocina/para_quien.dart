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
          const SizedBox(height: 4),
          for (final c in todos)
            _Fila(
              comensal: c,
              marcado: marcados.contains(c.id),
              alergenos: alergenosPara(c, receta),
              bloqueado:
                  bloquearAlergicos && alergenosPara(c, receta).isNotEmpty,
              noCome: unirLista([
                for (final b in bases)
                  if (porIngrediente[(c.id, b)] == GustoIngrediente.noLoCome)
                    ?catalogo[b],
              ], textos.y),
              gusto: conGustos ? gustos[(c.id, receta.id)] : null,
              conGustos: conGustos,
              alternar: () => alternar(c.id),
              fijar: (g) => fijar(c.id, g),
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

class _Fila extends StatelessWidget {
  const _Fila({
    required this.comensal,
    required this.marcado,
    required this.alergenos,
    required this.bloqueado,
    required this.noCome,
    required this.gusto,
    required this.conGustos,
    required this.alternar,
    required this.fijar,
  });

  final Comensal comensal;
  final bool marcado;
  final Set<Alergeno> alergenos;
  final bool bloqueado;
  final String noCome;
  final GustoReceta? gusto;
  final bool conGustos;
  final VoidCallback alternar;
  final void Function(GustoReceta?) fijar;

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final colores = Paleta.de(context);
    final detalle = tema.textTheme.bodySmall?.copyWith(
      color: colores.textoSecundario,
    );
    final lleva = listaAlergenos(textos, alergenos);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Toda la fila marca o desmarca: es el gesto que se espera.
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: bloqueado ? null : alternar,
            child: Row(
              children: [
                Checkbox(
                  value: marcado && !bloqueado,
                  onChanged: bloqueado ? null : (_) => alternar(),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        comensal.nombre,
                        style: tema.textTheme.titleSmall?.copyWith(
                          color: marcado ? null : colores.textoSecundario,
                        ),
                      ),
                      if (alergenos.isNotEmpty)
                        Text(
                          bloqueado
                              ? textos.noPuedeComer(comensal.nombre, lleva)
                              : textos.llevaAlergeno(lleva),
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (noCome.isNotEmpty)
                        Text(textos.noCome(noCome), style: detalle),
                      if (!comensal.activo)
                        Text(textos.noSueleComer, style: detalle),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (conGustos && marcado)
            Padding(
              padding: const EdgeInsets.only(left: 48, bottom: 4),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final (valor, etiqueta) in [
                    (GustoReceta.leEncanta, textos.leEncanta),
                    (GustoReceta.leGusta, textos.leGusta),
                    (GustoReceta.noLeGusta, textos.noLeGusta),
                  ])
                    ChoiceChip(
                      label: Text(etiqueta),
                      selected: gusto == valor,
                      onSelected: (si) => fijar(si ? valor : null),
                    ),
                ],
              ),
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
