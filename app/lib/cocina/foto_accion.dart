import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../recetas/fotos.dart';
import '../tema/paleta.dart';

/// Una foto del banco de acciones: qué acción y qué ingrediente enseña.
///
/// La foto solo se enseña si el paso dice esa acción con ese ingrediente.
/// Si ninguna encaja, el paso va sin foto: nunca una genérica ni el plato
/// terminado fingiendo ser el paso.
class FotoAccionBanco {
  /// Crea la entrada del banco.
  const FotoAccionBanco(this.clave, this.verbos, this.ingredientes);

  /// Nombre del fichero en `assets/acciones/<clave>.webp`.
  final String clave;

  /// Raíces del verbo tal como se escribe en los pasos («sofríe», «sofreír»).
  final List<String> verbos;

  /// Ingredientes que la foto enseña; basta que el paso nombre uno.
  final List<String> ingredientes;
}

/// Banco de acciones concretas reutilizables (40-60 fotos con licencia
/// verificada y crédito en `assets/acciones/creditos.json`).
const bancoAcciones = <FotoAccionBanco>[
  FotoAccionBanco('pochar-cebolla', ['pocha', 'pochar'], ['cebolla']),
  FotoAccionBanco('freir-cebolla', ['frie', 'freir', 'dora'], ['cebolla']),
  FotoAccionBanco(
    'sofreir-pollo',
    ['sofri', 'sofreir', 'dora', 'sella'],
    ['pollo'],
  ),
  FotoAccionBanco(
    'dorar-carne',
    ['dora', 'sella', 'sofri'],
    ['carne', 'ternera', 'cerdo', 'cordero'],
  ),
  FotoAccionBanco(
    'cocer-pasta',
    ['cuece', 'cocer', 'hierve'],
    ['pasta', 'macarrones', 'espaguetis', 'fideos'],
  ),
  FotoAccionBanco(
    'escurrir-pasta',
    ['escurre', 'escurrir'],
    ['pasta', 'macarrones', 'espaguetis'],
  ),
  FotoAccionBanco('cocer-arroz', ['cuece', 'cocer', 'hierve'], ['arroz']),
  FotoAccionBanco('paella-sarten', ['paella', 'arroz'], ['paella']),
  FotoAccionBanco('cocer-huevos', ['cuece', 'cocer'], ['huevos']),
  FotoAccionBanco('batir-huevos', ['bate', 'batir'], ['huevos']),
  FotoAccionBanco('revolver-huevos', ['revuelve', 'cuaja'], ['huevos']),
  FotoAccionBanco('freir-huevo', ['frie', 'freir'], ['huevo']),
  FotoAccionBanco(
    'tortilla-sarten',
    ['cuaja', 'vuelca', 'tortilla'],
    ['tortilla'],
  ),
  FotoAccionBanco('freir-patatas', ['frie', 'freir'], ['patatas']),
  FotoAccionBanco('cocer-patatas', ['cuece', 'cocer', 'hierve'], ['patatas']),
  FotoAccionBanco('hornear-patatas', ['hornea', 'hornear', 'asa'], ['patatas']),
  FotoAccionBanco('pelar-patatas', ['pela', 'pelar'], ['patatas']),
  FotoAccionBanco('hornear-pollo', ['hornea', 'hornear', 'asa'], ['pollo']),
  FotoAccionBanco(
    'hornear-pescado',
    ['hornea', 'hornear', 'asa'],
    ['pescado', 'dorada', 'lubina', 'merluza', 'salmon', 'bacalao'],
  ),
  FotoAccionBanco(
    'hornear-verduras',
    ['hornea', 'hornear', 'asa'],
    ['verduras', 'calabacin', 'berenjena', 'pimientos'],
  ),
  FotoAccionBanco('gratinar-queso', ['gratina', 'gratinar'], ['queso']),
  FotoAccionBanco('cortar-cebolla', ['corta', 'pica', 'trocea'], ['cebolla']),
  FotoAccionBanco('cortar-tomate', ['corta', 'trocea', 'pica'], ['tomate']),
  FotoAccionBanco('sofreir-tomate', ['sofri', 'frie', 'cuece'], ['tomate']),
  FotoAccionBanco('rallar-queso', ['ralla', 'rallar'], ['queso']),
  FotoAccionBanco('rallar-zanahoria', ['ralla', 'rallar'], ['zanahoria']),
  FotoAccionBanco('amasar-pan', ['amasa', 'amasar'], ['masa', 'pan', 'harina']),
  FotoAccionBanco('extender-masa', ['extiende', 'estira', 'rodillo'], ['masa']),
  FotoAccionBanco(
    'triturar-sopa',
    ['tritura', 'triturar', 'bate'],
    ['sopa', 'crema', 'pure', 'gazpacho', 'salmorejo'],
  ),
  FotoAccionBanco(
    'hervir-sopa',
    ['hierve', 'hervir', 'cuece'],
    ['sopa', 'caldo', 'crema'],
  ),
  FotoAccionBanco(
    'guisar-carne',
    ['guisa', 'guisar', 'estofa', 'cuece a fuego lento'],
    ['carne', 'ternera', 'cerdo', 'cordero', 'pollo'],
  ),
  FotoAccionBanco(
    'remover-guiso',
    ['remueve', 'remover'],
    ['guiso', 'salsa', 'arroz'],
  ),
  FotoAccionBanco(
    'saltear-verduras',
    ['saltea', 'saltear', 'sofri'],
    ['verduras', 'calabacin', 'pimientos', 'champinones', 'setas', 'judias'],
  ),
  FotoAccionBanco(
    'saltear-gambas',
    ['saltea', 'sofri', 'frie'],
    ['gambas', 'langostinos'],
  ),
  FotoAccionBanco('pelar-gambas', ['pela', 'pelar'], ['gambas', 'langostinos']),
  FotoAccionBanco(
    'plancha-pescado',
    ['plancha', 'asa'],
    ['pescado', 'dorada', 'lubina', 'merluza', 'salmon', 'atun', 'caballa'],
  ),
  FotoAccionBanco(
    'sellar-pescado',
    ['sella', 'dora'],
    ['pescado', 'salmon', 'atun'],
  ),
  FotoAccionBanco(
    'plancha-carne',
    ['plancha', 'asa'],
    ['carne', 'filete', 'ternera', 'cerdo', 'chuleta'],
  ),
  FotoAccionBanco(
    'plancha-verduras',
    ['plancha', 'asa'],
    ['verduras', 'calabacin', 'berenjena', 'esparragos', 'pimientos'],
  ),
  FotoAccionBanco(
    'lavar-verduras',
    ['lava', 'lavar', 'enjuaga'],
    ['verduras', 'lechuga', 'tomate', 'patatas', 'zanahoria'],
  ),
  FotoAccionBanco('cortar-pollo', ['corta', 'trocea', 'deshuesa'], ['pollo']),
  FotoAccionBanco('desmenuzar-pollo', ['desmenuza', 'desmiga'], ['pollo']),
  FotoAccionBanco('tostar-pan', ['tuesta', 'tostar'], ['pan']),
  FotoAccionBanco('cortar-pan', ['corta', 'rebana'], ['pan']),
  FotoAccionBanco(
    'cocer-legumbres',
    ['cuece', 'cocer', 'hierve'],
    ['lentejas', 'garbanzos', 'alubias', 'judias blancas'],
  ),
  FotoAccionBanco(
    'vapor-verduras',
    ['vapor'],
    ['verduras', 'brocoli', 'coliflor', 'judias verdes'],
  ),
  FotoAccionBanco(
    'cocer-verduras',
    ['cuece', 'cocer', 'hierve'],
    [
      'verduras',
      'brocoli',
      'coliflor',
      'judias verdes',
      'acelgas',
      'espinacas',
    ],
  ),
  FotoAccionBanco(
    'mezclar-ensalada',
    ['mezcla', 'aliena', 'remueve'],
    ['ensalada'],
  ),
  FotoAccionBanco('rebozar-pollo', ['reboza', 'empana', 'pasa por'], ['pollo']),
  FotoAccionBanco(
    'enharinar-pescado',
    ['enharina', 'pasa por harina', 'reboza'],
    ['pescado', 'merluza', 'bacalao', 'calamares'],
  ),
  FotoAccionBanco('reducir-salsa', ['reduce', 'reducir', 'espesa'], ['salsa']),
  FotoAccionBanco('picar-ajo', ['pica', 'lamina', 'corta'], ['ajo']),
  FotoAccionBanco('exprimir-limon', ['exprime', 'zumo'], ['limon']),
  FotoAccionBanco(
    'formar-albondigas',
    ['forma', 'haz bolas', 'albondigas'],
    ['albondigas', 'carne picada'],
  ),
  FotoAccionBanco(
    'marinar-carne',
    ['marina', 'marinar', 'adoba'],
    ['carne', 'pollo', 'cerdo', 'ternera'],
  ),
  FotoAccionBanco('montar-nata', ['monta', 'bate'], ['nata', 'claras']),
  FotoAccionBanco('calentar-leche', ['calienta', 'hierve'], ['leche']),
];

String _normalizar(String texto) {
  const conAcento = 'áéíóúüñ';
  const sinAcento = 'aeiouun';
  final bajo = texto.toLowerCase();
  return [
    for (final c in bajo.split(''))
      conAcento.contains(c) ? sinAcento[conAcento.indexOf(c)] : c,
  ].join();
}

/// Foto del banco que enseña lo que dice el paso, o null si ninguna encaja.
///
/// Args:
///   textoPaso: lo que hay que hacer en este paso.
///   ingredientesPaso: cantidades del paso, para nombrar el ingrediente
///     cuando el texto no lo repite.
///
/// Returns:
///   La clave de la foto acorde (acción + ingrediente), o null.
String? fotoAccionPara(
  String textoPaso, [
  List<String> ingredientesPaso = const [],
]) {
  final texto = _normalizar(textoPaso);
  final todo = _normalizar('$textoPaso ${ingredientesPaso.join(' ')}');
  for (final foto in bancoAcciones) {
    final accion = foto.verbos.any(texto.contains);
    final ingrediente = foto.ingredientes.any(todo.contains);
    if (accion && ingrediente) return foto.clave;
  }
  return null;
}

/// Créditos del banco de acciones, por clave.
final creditosAccionesProvider = FutureProvider<Map<String, CreditoFoto>>((
  ref,
) async {
  try {
    final datos = jsonDecode(
      await rootBundle.loadString('assets/acciones/creditos.json'),
    ) as Map<String, Object?>;
    return {
      for (final MapEntry(:key, :value) in datos.entries)
        if (value case {
          'autor': final String autor,
          'licencia': final String licencia,
          'fuente': final String fuente,
        })
          key: CreditoFoto(autor: autor, licencia: licencia, fuente: fuente),
    };
  } on Object {
    return const {};
  }
});

/// Foto de la acción del paso, con su crédito. Si el fichero no está en
/// esta versión de la app, no se enseña nada: hueco honesto.
class FotoDelPaso extends ConsumerWidget {
  /// Crea la foto del paso.
  ///
  /// Args:
  ///   clave: clave del banco elegida por [fotoAccionPara].
  const FotoDelPaso(this.clave, {super.key});

  /// Clave del banco.
  final String clave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final colores = Paleta.de(context);
    final credito = ref.watch(creditosAccionesProvider).value?[clave];
    // Sin crédito no hay foto en el banco para esta acción: sin foto.
    if (credito == null) return const SizedBox.shrink();
    return FutureBuilder(
      future: () async {
        try {
          return await rootBundle.load('assets/acciones/$clave.webp');
        } on Object {
          // El binario aún no está en esta versión: hueco honesto.
          return null;
        }
      }(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done ||
            snap.hasError ||
            snap.data == null) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(colores.radio),
                child: Image.asset(
                  'assets/acciones/$clave.webp',
                  height: 210,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  semanticLabel: textos.fotoDelPaso,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  textos.fotoCredito(credito.autor, credito.licencia),
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: colores.textoSecundario),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
