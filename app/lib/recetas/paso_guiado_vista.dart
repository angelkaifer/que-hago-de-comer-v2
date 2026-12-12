import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../l10n/app_localizations.dart';
import '../tema/paleta.dart';
import 'glosario_vista.dart';

/// Duración de un paso: la del guion o la que se lee en el texto.
Duration? duracionDe(PasoVisible p) => p.duracion ?? duracionEnPaso(p.texto);

/// Cantidades de un paso ya escaladas a las raciones elegidas.
///
/// Args:
///   p: paso visible.
///   lineas: ingredientes de la receta, para recetas sin guion.
///   factor: raciones elegidas entre raciones de la receta.
///
/// Returns:
///   Las cantidades del paso.
List<String> cantidadesDe(PasoVisible p, List<String> lineas, double factor) =>
    p.ingredientes.isNotEmpty
    ? [for (final i in p.ingredientes) escalarIngrediente(i, factor)]
    : [
        for (final j in ingredientesDelPaso(p.texto, lineas))
          escalarIngrediente(lineas[j], factor),
      ];

/// Detalle de un paso según el nivel: cuándo está, por qué, error típico,
/// qué hacer mientras, técnica, higiene y avisos de seguridad.
class DetallesPaso extends StatelessWidget {
  /// Crea el detalle.
  const DetallesPaso(this.paso, {super.key, this.oscuro = false});

  /// Paso a detallar.
  final PasoVisible paso;

  /// Usa la paleta oscura del modo cocina.
  final bool oscuro;

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final c = oscuro ? Paleta.oscuro : Paleta.de(context);
    Widget linea(String etiqueta, String texto, Color color, IconData icono) =>
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icono, size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$etiqueta ',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                      TextSpan(
                        text: texto,
                        style: TextStyle(color: c.texto),
                      ),
                    ],
                  ),
                  style: tema.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final critico in paso.criticos)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.aviso.withValues(alpha: 0.12),
              border: Border.all(color: c.aviso),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, size: 18, color: c.aviso),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    critico,
                    style: tema.textTheme.bodyMedium?.copyWith(color: c.texto),
                  ),
                ),
              ],
            ),
          ),
        if (paso.fuego case final f?)
          linea(
            textos.fuego,
            f,
            c.acento,
            Icons.local_fire_department_outlined,
          ),
        if (paso.listoCuando case final l?)
          linea(textos.listoCuando, l, c.positivo, Icons.check_circle_outline),
        if (paso.porque case final w?)
          linea(textos.porQue, w, c.textoSecundario, Icons.lightbulb_outline),
        if (paso.error case final e?)
          linea(textos.errorTipico, e, c.aviso, Icons.error_outline),
        if (paso.mientras case final p?)
          linea(textos.mientrasTanto, p, c.textoSecundario, Icons.update),
        if (paso.higiene case final h?)
          linea(textos.higiene, h, c.positivo, Icons.clean_hands_outlined),
        if (paso.tecnica case final t?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ActionChip(
                avatar: DibujoTecnica(t, alto: 20),
                label: Text(textos.verTecnica(t)),
                onPressed: () => verTecnica(context, t),
              ),
            ),
          ),
      ],
    );
  }
}
