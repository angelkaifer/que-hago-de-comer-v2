import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../l10n/app_localizations.dart';
import '../tema/paleta.dart';
import 'dibujos_glosario.dart';

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

/// Dibujo de una técnica con los colores del tema.
class DibujoTecnica extends StatelessWidget {
  /// Crea el dibujo.
  const DibujoTecnica(this.nombre, {super.key, this.alto = 90});

  /// Nombre de la técnica en el glosario.
  final String nombre;

  /// Alto del dibujo.
  final double alto;

  @override
  Widget build(BuildContext context) {
    final svg = dibujosGlosario[nombre];
    if (svg == null) return SizedBox(height: alto);
    final colores = Paleta.de(context);
    return SvgPicture.string(
      svg
          .replaceAll('{A}', _hex(colores.acento))
          .replaceAll('{G}', _hex(colores.positivo)),
      height: alto,
      theme: SvgTheme(currentColor: colores.texto),
      semanticsLabel: nombre,
    );
  }
}

/// Ficha de una técnica: dibujo, qué es, cuándo está y error típico.
class FichaTecnica extends StatelessWidget {
  /// Crea la ficha.
  const FichaTecnica(this.nombre, {super.key});

  /// Nombre de la técnica.
  final String nombre;

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final colores = Paleta.de(context);
    final e = glosarioCocina[nombre];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            DibujoTecnica(nombre, alto: 72),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                nombre[0].toUpperCase() + nombre.substring(1),
                style: tema.textTheme.titleLarge,
              ),
            ),
          ],
        ),
        if (e != null) ...[
          const SizedBox(height: 12),
          Text(e.definicion, style: tema.textTheme.bodyLarge),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${textos.listoCuando} ',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: colores.positivo,
                  ),
                ),
                TextSpan(text: e.listoCuando),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${textos.errorTipico} ',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: colores.aviso,
                  ),
                ),
                TextSpan(text: e.error),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Abre la ficha de una técnica en una hoja inferior.
///
/// Args:
///   context: contexto de la pantalla.
///   nombre: técnica del glosario.
Future<void> verTecnica(BuildContext context, String nombre) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: FichaTecnica(nombre),
        ),
      ),
    );

/// Glosario completo de técnicas con sus dibujos.
class GlosarioPantalla extends StatelessWidget {
  /// Crea la pantalla.
  const GlosarioPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final colores = Paleta.de(context);
    return Scaffold(
      appBar: AppBar(title: Text(textos.glosario)),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: glosarioCocina.length,
        separatorBuilder: (_, _) => Divider(height: 32, color: colores.borde),
        itemBuilder: (context, i) =>
            FichaTecnica(glosarioCocina.keys.elementAt(i)),
      ),
    );
  }
}
