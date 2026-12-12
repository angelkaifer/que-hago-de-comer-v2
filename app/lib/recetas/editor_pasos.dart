import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Marca invisible al principio de cada paso: si el usuario la borra es que
/// ha pulsado «borrar» al inicio del paso, y entonces se une al anterior.
/// Así funciona también con teclados de móvil, que no avisan de esa tecla
/// en un campo vacío.
const _marca = '​';

/// Editor de pasos: cada paso es un campo con su titular «Paso N:».
///
/// Pulsar Intro crea el paso siguiente debajo y pasa a él; borrar al
/// principio de un paso lo une al anterior y deja el cursor justo donde
/// acababa. Pegar un texto con varias líneas crea un paso por línea.
class EditorPasos extends StatefulWidget {
  /// Crea el editor.
  ///
  /// Args:
  ///   inicial: pasos de partida.
  ///   alCambiar: recibe los pasos escritos (sin vacíos) tras cada cambio.
  const EditorPasos({
    required this.inicial,
    required this.alCambiar,
    super.key,
  });

  /// Pasos de partida.
  final List<String> inicial;

  /// Se llama con los pasos escritos tras cada cambio.
  final ValueChanged<List<String>> alCambiar;

  @override
  State<EditorPasos> createState() => _EditorPasosState();
}

class _Paso {
  _Paso(String texto)
    : texto = TextEditingController(text: '$_marca$texto'),
      foco = FocusNode();

  final TextEditingController texto;
  final FocusNode foco;

  String get limpio => texto.text.replaceAll(_marca, '');

  void dispose() {
    texto.dispose();
    foco.dispose();
  }
}

class _EditorPasosState extends State<EditorPasos> {
  late final List<_Paso> _pasos = [
    for (final p in widget.inicial.isEmpty ? [''] : widget.inicial) _Paso(p),
  ];

  @override
  void dispose() {
    for (final p in _pasos) {
      p.dispose();
    }
    super.dispose();
  }

  void _avisar() => widget.alCambiar([
    for (final p in _pasos)
      if (p.limpio.trim().isNotEmpty) p.limpio.trim(),
  ]);

  /// Lleva el foco a un paso y coloca el cursor en [posicion] (sin contar la
  /// marca); por defecto, al final.
  void _ir(int indice, [int? posicion]) {
    final p = _pasos[indice];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      p.foco.requestFocus();
      p.texto.selection = TextSelection.collapsed(
        offset: posicion == null ? p.texto.text.length : posicion + 1,
      );
    });
  }

  void _cambio(int indice) {
    final p = _pasos[indice];
    final texto = p.texto.text;
    if (!texto.startsWith(_marca)) {
      // Se ha borrado la marca: unir con el anterior (o reponerla).
      if (indice == 0) {
        p.texto.value = TextEditingValue(
          text: '$_marca${texto.replaceAll(_marca, '')}',
          selection: const TextSelection.collapsed(offset: 1),
        );
        return;
      }
      final anterior = _pasos[indice - 1];
      final union = anterior.limpio.length;
      setState(() {
        anterior.texto.text = '$_marca${anterior.limpio}${p.limpio}';
        _pasos.removeAt(indice).dispose();
      });
      _ir(indice - 1, union);
    } else if (texto.contains('\n')) {
      // Texto pegado con varias líneas: un paso por línea.
      final lineas = texto.replaceAll(_marca, '').split('\n');
      setState(() {
        p.texto.text = '$_marca${lineas.first}';
        _pasos.insertAll(indice + 1, [
          for (final l in lineas.skip(1)) _Paso(l.trim()),
        ]);
      });
      _ir(indice + lineas.length - 1);
    }
    _avisar();
  }

  void _nuevoTras(int indice) {
    final p = _pasos[indice];
    final cursor = p.texto.selection.baseOffset;
    final texto = p.texto.text;
    // Intro a mitad de un paso lo parte en dos.
    final corte = cursor < 1 || cursor > texto.length ? texto.length : cursor;
    setState(() {
      p.texto.text = texto.substring(0, corte);
      _pasos.insert(indice + 1, _Paso(texto.substring(corte).trim()));
    });
    _ir(indice + 1, 0);
    _avisar();
  }

  @override
  Widget build(BuildContext context) {
    final textos = Textos.of(context);
    final estilo = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(textos.pasosTitulo, style: estilo.titleSmall),
        const SizedBox(height: 4),
        Text(textos.pasosAyuda, style: estilo.bodySmall),
        for (final (i, p) in _pasos.indexed)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TextField(
              key: ValueKey(p),
              controller: p.texto,
              focusNode: p.foco,
              minLines: 1,
              maxLines: null,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                prefixText: '${textos.pasoNumero(i + 1)} ',
                prefixStyle: estilo.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.primary,
                ),
                hintText: i == 0 ? textos.pasoPista : null,
              ),
              onChanged: (_) => _cambio(i),
              onSubmitted: (_) => _nuevoTras(i),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => _nuevoTras(_pasos.length - 1),
            icon: const Icon(Icons.add),
            label: Text(textos.anadirPaso),
          ),
        ),
      ],
    );
  }
}
