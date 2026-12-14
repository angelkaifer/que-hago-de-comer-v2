import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../recetas/fotos.dart';
import '../tema/paleta.dart';

/// Una foto del banco de acciones: qué acción y qué ingrediente enseña.
///
/// La foto solo se enseña si el paso dice esa acción con ese ingrediente,
/// pegados en la misma frase. Si ninguna encaja con seguridad, el paso va
/// sin foto: nunca una genérica, nunca el plato terminado fingiendo ser el
/// paso y nunca una foto de otro ingrediente.
class FotoAccionBanco {
  /// Crea la entrada del banco.
  ///
  /// Args:
  ///   clave: nombre del fichero en `assets/acciones/<clave>.webp`.
  ///   verbos: raíces del verbo tal como se escribe en los pasos.
  ///   ingredientes: ingredientes que la foto enseña de verdad.
  ///   requiere: palabras que además tienen que salir en la frase (p. ej.
  ///     «vapor» o «empanado») para que la foto sea la de ese paso.
  ///   vetos: palabras que, si salen cerca, descartan la foto porque el
  ///     paso habla de otra cosa (p. ej. pechuga frente a pollo entero).
  ///   proteina: grupo de proteína que enseña la foto, si enseña alguna;
  ///     otra proteína cerca del verbo descarta la foto.
  const FotoAccionBanco(
    this.clave,
    this.verbos,
    this.ingredientes, {
    this.requiere = const [],
    this.vetos = const [],
    this.proteina,
  });

  /// Nombre del fichero en `assets/acciones/<clave>.webp`.
  final String clave;

  /// Raíces del verbo tal como se escribe en los pasos («sofríe», «sofreír»).
  final List<String> verbos;

  /// Ingredientes que la foto enseña; el paso tiene que nombrar uno junto
  /// al verbo, en la misma frase.
  final List<String> ingredientes;

  /// Palabras que además tienen que salir en la frase.
  final List<String> requiere;

  /// Palabras que descartan la foto si salen en la frase.
  final List<String> vetos;

  /// Grupo de proteína de la foto (`pollo`, `carne`, `pescado`, `marisco`
  /// o `huevo`), o null si no enseña ninguna.
  final String? proteina;
}

/// Banco de acciones concretas reutilizables.
///
/// Solo entran claves cuyo fichero y crédito existen de verdad en
/// `assets/acciones/` y cuyo contenido, mirado foto a foto, enseña lo que
/// dice la clave. Quedan fuera, aunque el fichero exista, las que enseñan
/// otra cosa: `hornear-patatas` (una bandeja de carne asada con patatas),
/// `remover-guiso` (una sartén de albóndigas, sin remover nada) y
/// `revolver-huevos` (un arroz con huevo). Y quedan fuera las acciones sin
/// foto en el banco: sin foto antes que una que no corresponda.
const bancoAcciones = <FotoAccionBanco>[
  // Amasar solo masa de pan o harina: «sin amasar de más» la carne con el
  // huevo y el pan rallado no es amasar pan, y la negación también veta.
  FotoAccionBanco(
    'amasar-pan',
    ['amasa'],
    ['masa', 'harina'],
    requiere: ['harina', 'levadura', 'masa de pan', 'pan casero'],
    vetos: ['carne', 'huevo', 'albondiga', 'picada', 'rallado'],
  ),
  FotoAccionBanco(
    'batir-huevos',
    ['bate', 'batir'],
    ['huevos', 'huevo'],
    vetos: ['nata', 'claras'],
    proteina: 'huevo',
  ),
  FotoAccionBanco(
    'cocer-arroz',
    ['cuece', 'cocer', 'cueza', 'hierve'],
    ['arroz'],
  ),
  FotoAccionBanco(
    'cocer-huevos',
    ['cuece', 'cocer', 'cueza'],
    ['huevos', 'huevo'],
    proteina: 'huevo',
  ),
  // La foto es una cazuela de lentejas: solo lentejas, no cualquier legumbre.
  FotoAccionBanco(
    'cocer-legumbres',
    ['cuece', 'cocer', 'cueza', 'hierve'],
    ['lentejas'],
  ),
  // La foto es pasta corta en la cazuela: no espaguetis ni fideos.
  FotoAccionBanco(
    'cocer-pasta',
    ['cuece', 'cocer', 'cueza', 'hierve'],
    ['pasta', 'macarrones', 'penne', 'fusilli'],
    vetos: ['espaguetis', 'fideos', 'tallarines', 'lasana'],
  ),
  FotoAccionBanco(
    'cocer-patatas',
    ['cuece', 'cocer', 'cueza', 'hierve'],
    ['patatas'],
  ),
  // Cazuela de verduras en caldo: sin carne ni pollo en la frase.
  FotoAccionBanco(
    'cocer-verduras',
    ['cuece', 'cocer', 'cueza', 'hierve'],
    ['verduras', 'zanahoria', 'zanahorias'],
    // Al vapor es otra foto; en agua, esta.
    vetos: ['vapor'],
  ),
  FotoAccionBanco(
    'cortar-pan',
    ['corta', 'rebana'],
    ['pan'],
    vetos: ['rallado'],
  ),
  // Pollo crudo troceado en la tabla: no pechuga en tiras ni filetes.
  FotoAccionBanco(
    'cortar-pollo',
    ['trocea', 'deshuesa', 'corta'],
    ['pollo'],
    vetos: ['pechuga', 'tiras', 'filete', 'filetes'],
    proteina: 'pollo',
  ),
  FotoAccionBanco(
    'exprimir-limon',
    ['exprime', 'exprimir'],
    ['limon', 'limones'],
  ),
  FotoAccionBanco(
    'extender-masa',
    ['extiende', 'estira'],
    ['masa'],
    vetos: ['carne', 'albondiga', 'picada'],
  ),
  FotoAccionBanco(
    'formar-albondigas',
    ['forma', 'haz', 'hacer'],
    ['albondigas'],
    proteina: 'carne',
  ),
  FotoAccionBanco(
    'freir-huevo',
    ['frie', 'freir'],
    ['huevo', 'huevos'],
    proteina: 'huevo',
  ),
  FotoAccionBanco('freir-patatas', ['frie', 'freir', 'dora'], ['patatas']),
  FotoAccionBanco(
    'gratinar-queso',
    ['gratina', 'gratinar'],
    ['queso', 'horno', 'gratinador'],
  ),
  // Guiso de ternera con zanahoria: no pollo ni cerdo.
  FotoAccionBanco(
    'guisar-carne',
    ['guisa', 'guisar', 'estofa'],
    ['carne', 'ternera'],
    vetos: ['pollo', 'cerdo', 'cordero'],
    proteina: 'carne',
  ),
  FotoAccionBanco(
    'hervir-sopa',
    ['hierve', 'hervir', 'hierva', 'cuece', 'cueza'],
    ['sopa'],
  ),
  // Filetes de pescado empanados en la bandeja: solo si va empanado.
  FotoAccionBanco(
    'hornear-pescado',
    ['hornea', 'hornear', 'asa'],
    ['pescado', 'merluza', 'bacalao', 'dorada', 'lubina', 'salmon'],
    requiere: ['empanado', 'empanados', 'rebozado', 'rebozados'],
    vetos: ['plancha', 'parrilla', 'sarten'],
    proteina: 'pescado',
  ),
  // Pollo entero asado en la bandeja: no pechugas ni muslos sueltos.
  FotoAccionBanco(
    'hornear-pollo',
    ['hornea', 'hornear', 'asa'],
    ['pollo'],
    vetos: [
      'plancha',
      'parrilla',
      'sarten',
      'pechuga',
      'pechugas',
      'muslo',
      'muslos',
      'contramuslo',
      'contramuslos',
      'alitas',
      'filete',
      'filetes',
      'tiras',
    ],
    proteina: 'pollo',
  ),
  FotoAccionBanco(
    'hornear-verduras',
    ['hornea', 'hornear', 'asa'],
    ['verduras', 'calabacin', 'berenjena', 'pimientos', 'boniato', 'calabaza'],
    // Asar a la plancha no es hornear: la foto es una bandeja de horno.
    vetos: ['plancha', 'parrilla', 'sarten'],
  ),
  FotoAccionBanco(
    'lavar-verduras',
    ['lava', 'lavar', 'enjuaga'],
    [
      'verduras',
      'zanahoria',
      'zanahorias',
      'lechuga',
      'tomate',
      'tomates',
      'pimientos',
      'patatas',
    ],
  ),
  FotoAccionBanco(
    'paella-sarten',
    ['cuece', 'cocina', 'haz', 'prepara'],
    ['paella'],
  ),
  FotoAccionBanco('pelar-patatas', ['pela', 'pelar'], ['patatas', 'patata']),
  FotoAccionBanco('picar-ajo', ['pica', 'lamina', 'corta'], ['ajo', 'ajos']),
  // Filetes a la parrilla: solo carne de filete y con plancha o parrilla.
  FotoAccionBanco(
    'plancha-carne',
    ['asa', 'marca', 'dora', 'haz', 'cocina'],
    [
      'filete',
      'filetes',
      'ternera',
      'chuleta',
      'chuletas',
      'entrecot',
      'solomillo',
    ],
    requiere: ['plancha', 'parrilla', 'brasa'],
    proteina: 'carne',
  ),
  // Un filete grueso de pescado a la parrilla: atún o pez espada, no salmón.
  FotoAccionBanco(
    'plancha-pescado',
    ['asa', 'marca', 'dora', 'haz', 'cocina'],
    ['atun', 'pez espada', 'emperador'],
    requiere: ['plancha', 'parrilla', 'brasa'],
    proteina: 'pescado',
  ),
  // La foto es de espárragos a la plancha, no de verduras en general.
  FotoAccionBanco(
    'plancha-verduras',
    ['asa', 'marca', 'dora', 'haz', 'cocina'],
    ['esparragos'],
    requiere: ['plancha', 'parrilla', 'brasa'],
  ),
  FotoAccionBanco(
    'pochar-cebolla',
    ['pocha', 'pochar', 'sofri', 'frie'],
    ['cebolla'],
  ),
  FotoAccionBanco('rallar-queso', ['ralla', 'rallar'], ['queso']),
  FotoAccionBanco(
    'rallar-zanahoria',
    ['ralla', 'rallar'],
    ['zanahoria', 'zanahorias'],
  ),
  FotoAccionBanco(
    'saltear-gambas',
    ['saltea', 'saltear', 'sofri', 'frie', 'dora'],
    ['gambas', 'langostinos'],
    proteina: 'marisco',
  ),
  FotoAccionBanco(
    'saltear-verduras',
    ['saltea', 'saltear', 'sofri'],
    [
      'verduras',
      'calabacin',
      'pimientos',
      'champinones',
      'setas',
      'judias',
      'brocoli',
      'zanahoria',
      'zanahorias',
    ],
  ),
  // Pollo en trozos salteado con verduras: cocer el pollo no es esto.
  FotoAccionBanco(
    'sofreir-pollo',
    ['sofri', 'saltea', 'dora', 'sella', 'frie'],
    ['pollo'],
    vetos: ['entero'],
    proteina: 'pollo',
  ),
  FotoAccionBanco(
    'sofreir-tomate',
    ['sofri', 'frie', 'cuece', 'cueza'],
    ['tomate', 'tomates'],
  ),
  FotoAccionBanco(
    'tortilla-sarten',
    ['cuaja', 'vuelca'],
    ['tortilla'],
    proteina: 'huevo',
  ),
  FotoAccionBanco(
    'vapor-verduras',
    ['cuece', 'cocer', 'cueza', 'haz', 'prepara'],
    ['verduras', 'brocoli', 'coliflor', 'judias'],
    requiere: ['vapor'],
  ),
];

/// Proteínas que pueden salir en un paso, por grupo. Si junto al verbo se
/// nombra una proteína distinta de la que enseña la foto, la foto no vale:
/// cocer el pollo nunca lleva la cazuela de gambas.
const _proteinas = <String, List<String>>{
  'pollo': [
    'pollo',
    'pechuga',
    'pechugas',
    'muslo',
    'muslos',
    'contramuslo',
    'contramuslos',
    'alitas',
    'pavo',
  ],
  'carne': [
    'carne',
    'ternera',
    'cerdo',
    'cordero',
    'chorizo',
    'jamon',
    'bacon',
    'panceta',
    'salchicha',
    'salchichas',
    'hamburguesa',
    'hamburguesas',
    'albondiga',
    'albondigas',
  ],
  'pescado': [
    'pescado',
    'merluza',
    'bacalao',
    'dorada',
    'lubina',
    'salmon',
    'atun',
    'caballa',
    'trucha',
    'sardina',
    'sardinas',
    'boqueron',
    'boquerones',
    'emperador',
  ],
  'marisco': [
    'gambas',
    'langostinos',
    'mejillones',
    'almejas',
    'calamares',
    'pulpo',
    'sepia',
    'marisco',
  ],
  'huevo': ['huevo', 'huevos'],
};

String _normalizar(String texto) {
  const conAcento = 'áéíóúüñ';
  const sinAcento = 'aeiouun';
  final bajo = texto.toLowerCase();
  return [
    for (final c in bajo.split(''))
      conAcento.contains(c) ? sinAcento[conAcento.indexOf(c)] : c,
  ].join();
}

/// Palabras de una frase, ya normalizadas y sin puntuación.
List<String> _palabras(String frase) => [
  for (final p in _normalizar(frase).split(RegExp(r'[^a-z0-9]+')))
    if (p.isNotEmpty) p,
];

/// Si [palabra] es la raíz [raiz] o una forma suya («sofri» → «sofrie»,
/// «sofrir», «sofriendo»), sin cazar palabras distintas que la contengan
/// («pan» dentro de «panceta», «masa» dentro de «masaje»).
bool _esForma(String palabra, String raiz) =>
    palabra == raiz ||
    (palabra.startsWith(raiz) && palabra.length - raiz.length <= 4);

/// Posición de la primera palabra que es [frase] (una o varias palabras),
/// o -1. La última palabra admite plural y formas de la raíz.
int _buscar(List<String> palabras, String frase) {
  final buscadas = frase.split(' ');
  for (var i = 0; i + buscadas.length <= palabras.length; i++) {
    var encaja = true;
    for (var j = 0; j < buscadas.length; j++) {
      final ultima = j == buscadas.length - 1;
      if (ultima
          ? !_esForma(palabras[i + j], buscadas[j])
          : palabras[i + j] != buscadas[j]) {
        encaja = false;
        break;
      }
    }
    if (encaja) return i;
  }
  return -1;
}

/// Si el verbo de la posición [i] va negado («sin amasar», «no frías»,
/// «evita remover»): lo que se dice que no se haga no lleva foto de hacerlo.
bool _negado(List<String> palabras, int i) {
  const negaciones = {'no', 'nunca', 'evita', 'evitar'};
  if (i > 0 && palabras[i - 1] == 'sin') return true;
  for (var j = i - 1; j >= 0 && j >= i - 3; j--) {
    if (negaciones.contains(palabras[j])) return true;
  }
  return false;
}

/// Foto del banco que enseña lo que dice el paso, o null si ninguna encaja
/// con seguridad.
///
/// La coincidencia tiene que ser fuerte: el verbo y el ingrediente que
/// enseña la foto, pegados en la misma frase del paso (a lo sumo cinco
/// palabras entre uno y otro), sin negación, sin otra proteína junto al
/// verbo y sin ninguna palabra vetada. Los ingredientes del paso no
/// cuentan: que las gambas estén en la lista del paso no convierte
/// «cuece el pollo» en una foto de gambas. Si dos fotos distintas encajan
/// en el mismo paso, hay duda y el paso va sin foto.
///
/// Args:
///   textoPaso: lo que hay que hacer en este paso.
///   ingredientesPaso: cantidades del paso. Ya no se usan para elegir la
///     foto; se aceptan por compatibilidad con quien llama.
///
/// Returns:
///   La clave de la foto acorde (acción + ingrediente), o null.
String? fotoAccionPara(
  String textoPaso, [
  List<String> ingredientesPaso = const [],
]) {
  // Frases del paso: cada una es una acción; no se mezcla el verbo de una
  // con el ingrediente de la siguiente.
  final frases = textoPaso.split(RegExp(r'[.;:,\n]'));
  final encajan = <String>{};
  for (final frase in frases) {
    final palabras = _palabras(frase);
    if (palabras.isEmpty) continue;
    for (final foto in bancoAcciones) {
      if (foto.vetos.any((v) => _buscar(palabras, v) >= 0)) continue;
      if (foto.requiere.isNotEmpty &&
          !foto.requiere.any((r) => _buscar(palabras, r) >= 0)) {
        continue;
      }
      // Posiciones del verbo (sin negar) y del ingrediente en la frase.
      final verbos = [
        for (var i = 0; i < palabras.length; i++)
          if (foto.verbos.any((v) => _esForma(palabras[i], v)) &&
              // «Pollo asado» al servir no es asar el pollo ahora.
              !RegExp(
                r'(ado|ada|ados|adas|ido|ida|idos|idas|ito|ita|itos|itas)$',
              ).hasMatch(palabras[i]) &&
              !_negado(palabras, i))
            i,
      ];
      final objetos = [
        for (final ingrediente in foto.ingredientes)
          if (_buscar(palabras, ingrediente) case final i when i >= 0) i,
      ];
      var vale = false;
      for (final verbo in verbos) {
        for (final objeto in objetos) {
          // Pegados: el ingrediente es el objeto del verbo, no algo que
          // se nombra de pasada al final de la frase.
          if ((objeto - verbo).abs() > 5) continue;
          // El ingrediente delante del verbo solo vale pegado («la
          // cebolla se pocha»); si hay una «y» en medio, el ingrediente
          // era de la acción anterior («saca el pollo y saltea…»).
          if (objeto < verbo &&
              (verbo - objeto > 2 ||
                  // «Cubre con queso y gratina» sí vale: el verbo cierra
                  // la frase y el queso es lo que se gratina.
                  (palabras.sublist(objeto, verbo).contains('y') &&
                      verbo < palabras.length - 1))) {
            continue;
          }
          // Otra proteína junto al verbo descarta la foto.
          final desde = verbo - 2 < 0 ? 0 : verbo - 2;
          final hasta = objeto + 4 > palabras.length
              ? palabras.length
              : objeto + 4;
          final ajena = _proteinas.entries.any(
            (grupo) =>
                grupo.key != foto.proteina &&
                grupo.value.any((p) {
                  final i = _buscar(palabras, p);
                  return i >= desde && i < hasta;
                }),
          );
          if (!ajena) vale = true;
        }
      }
      if (vale) encajan.add(foto.clave);
    }
  }
  // Una sola foto clara, o ninguna: con dos acciones distintas en el paso
  // no se sabe cuál enseña la foto, y ante la duda, sin foto.
  return encajan.length == 1 ? encajan.single : null;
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
                  height: 280,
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
