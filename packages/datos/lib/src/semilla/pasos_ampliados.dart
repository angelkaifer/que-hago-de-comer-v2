import 'package:nucleo/nucleo.dart';

/// Ampliación de los pasos de las recetas de serie.
///
/// Las recetas cortas traían 3 o 4 pasos que juntaban varias acciones
/// en una frase («raspa el fondo, tapa y guisa 25 minutos»). Aquí cada
/// acción se convierte en su propio paso, sin inventar ingredientes ni
/// cambiar lo que dice la receta, y se añaden los pasos que faltaban
/// para cocinar sin dudas: preparación con los ingredientes de la
/// lista, reposo cuando el plato lo pide, prueba y ajuste, y un último
/// paso de finalización con el aspecto, el punto y la presentación.

/// Verbos en imperativo que suelen empezar una acción nueva dentro de
/// una frase compuesta. Se comparan sin acentos ni pronombres finales.
const _verbos = {
  'anade',
  'agrega',
  'incorpora',
  'junta',
  'mezcla',
  'remueve',
  'tapa',
  'destapa',
  'apaga',
  'enciende',
  'sube',
  'baja',
  'deja',
  'sirve',
  'emplata',
  'retira',
  'saca',
  'pasa',
  'vuelve',
  'echa',
  'vierte',
  'pon',
  'coloca',
  'reparte',
  'cubre',
  'descubre',
  'escurre',
  'cuela',
  'reserva',
  'aparta',
  'dora',
  'frie',
  'sofie',
  'sofrie',
  'pocha',
  'saltea',
  'cuece',
  'cocina',
  'guisa',
  'hornea',
  'asa',
  'gratina',
  'hierve',
  'escalda',
  'blanquea',
  'bate',
  'monta',
  'amasa',
  'estira',
  'extiende',
  'enrolla',
  'rellena',
  'forma',
  'corta',
  'pica',
  'pela',
  'lava',
  'enjuaga',
  'seca',
  'trocea',
  'lamina',
  'ralla',
  'tritura',
  'licua',
  'prensa',
  'machaca',
  'salpimienta',
  'sala',
  'prueba',
  'ajusta',
  'corrige',
  'riega',
  'rocia',
  'espolvorea',
  'decora',
  'adorna',
  'acompana',
  'calienta',
  'enfria',
  'refrigera',
  'congela',
  'descongela',
  'remoja',
  'hidrata',
  'exprime',
  'desmiga',
  'desmenuza',
  'deshuesa',
  'limpia',
  'abre',
  'cierra',
  'sella',
  'marca',
  'tuesta',
  'carameliza',
  'glasea',
  'reduce',
  'espesa',
  'liga',
  'emulsiona',
  'alina',
  'adereza',
  'macera',
  'marina',
  'adoba',
  'empana',
  'reboza',
  'enharina',
  'engrasa',
  'forra',
  'precalienta',
  'funde',
  'derrite',
  'disuelve',
  'infusiona',
  'cuaja',
  'fermenta',
  'leva',
  'reposa',
  'templa',
  'presenta',
  'dispone',
  'arma',
  'dobla',
  'pliega',
  'ata',
  'pincha',
  'flambea',
  'desglasa',
  'raspa',
  'recoge',
  'aprovecha',
  'filtra',
  'clarifica',
  'espuma',
  'desgrasa',
  'guarda',
  'conserva',
  'quita',
  'parte',
  'aplasta',
  'comprueba',
  'mueve',
  'gira',
  'voltea',
  'da',
  'haz',
  'prepara',
  'ten',
  'lleva',
  'trae',
  'ofrece',
};

String _sinAcentos(String texto) => texto
    .replaceAll('á', 'a')
    .replaceAll('é', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ü', 'u');

bool _esVerbo(String palabra) {
  final limpia = _sinAcentos(
    palabra.toLowerCase().replaceAll(RegExp(r'[.,;:()«»]'), ''),
  );
  if (_verbos.contains(limpia)) return true;
  for (final pronombre in ['las', 'los', 'les', 'la', 'lo', 'le', 'me', 'se']) {
    if (limpia.endsWith(pronombre)) {
      final base = limpia.substring(0, limpia.length - pronombre.length);
      if (_verbos.contains(base) || _verbos.contains('${base}e')) return true;
    }
  }
  return false;
}

/// Frases de un paso: parte por punto y por las acciones que van
/// unidas con coma o con «y» seguidas de un verbo en imperativo.
///
/// Args:
///   paso: texto del paso tal como lo trae la receta.
///
/// Returns:
///   Cada acción como frase propia, con mayúscula y punto final.
List<String> dividirFrases(String paso) {
  final frases = paso
      .split(RegExp(r'(?<=[.!?])\s+(?=[A-ZÁÉÍÓÚÑ¡¿0-9])'))
      .map((f) => f.trim())
      .where((f) => f.isNotEmpty);
  final acciones = <String>[];
  for (final frase in frases) {
    for (final trozo in frase.split('; ')) {
      acciones.addAll(_dividirClausulas(trozo));
    }
  }
  // Un fragmento muy corto («Sofríelo.») se queda con el anterior:
  // solo, no explica nada.
  final resultado = <String>[];
  for (final accion in acciones) {
    if (accion.length <= 11 && resultado.isNotEmpty) {
      final anterior = resultado.removeLast();
      final sinPunto = anterior.endsWith('.')
          ? anterior.substring(0, anterior.length - 1)
          : anterior;
      final minuscula = accion[0].toLowerCase() + accion.substring(1);
      resultado.add('$sinPunto y $minuscula');
    } else {
      resultado.add(accion);
    }
  }
  return resultado;
}

List<String> _dividirClausulas(String trozo) {
  final partes = <String>[];
  var actual = '';
  var i = 0;
  final separador = RegExp(r',\s+|\s+y\s+');
  while (i < trozo.length) {
    final resto = trozo.substring(i);
    final encontrado = separador.firstMatch(resto);
    if (encontrado == null) {
      actual += resto;
      break;
    }
    final antes = resto.substring(0, encontrado.start);
    final despues = resto.substring(encontrado.end);
    final primera = despues.split(RegExp(r'\s+')).first;
    final candidato = actual + antes;
    if (candidato.trim().length > 12 && _esVerbo(primera)) {
      partes.add(candidato);
      actual = '';
      i += encontrado.end;
    } else {
      actual = candidato + encontrado.group(0)!;
      i += encontrado.end;
    }
  }
  if (actual.trim().isNotEmpty) partes.add(actual);
  return [
    for (final parte in partes)
      if (parte.trim().isNotEmpty) _frase(parte),
  ];
}

String _frase(String texto) {
  var limpio = texto.trim();
  while (limpio.endsWith('.')) {
    limpio = limpio.substring(0, limpio.length - 1).trim();
  }
  if (limpio.isEmpty) return limpio;
  return '${limpio[0].toUpperCase()}${limpio.substring(1)}.';
}

/// Nombre corto de un ingrediente de la lista, sin la cantidad.
String _nombreIngrediente(String linea) {
  var nombre = linea.trim();
  nombre = nombre.replaceFirst(
    RegExp(
      r'^[\d.,/½¼¾]+\s*'
      r'(g|kg|mg|ml|cl|l|cucharadas?|cucharaditas?|cdas?\.?|dientes?|'
      r'ramas?|hojas?|latas?|paquetes?|unidades?|pizcas?|chorro|cdtas?\.?|punados?|'
      r'vasos?|tazas?|lonchas?|filetes?|piezas?)?\s*(de\s+)?',
      caseSensitive: false,
    ),
    '',
  );
  nombre = nombre.replaceFirst(RegExp(r'^(un|una|unos|unas)\s+'), '');
  // Fuera el paréntesis y la aclaración tras la coma: «cebolla,
  // picada» es cebolla y «conejo (1,2 kg)» es conejo.
  nombre = nombre.replaceAll(RegExp(r'\([^)]*\)'), '').trim();
  nombre = nombre.split(',').first.trim();
  return nombre.isEmpty ? linea.trim() : nombre;
}

bool _contiene(String texto, List<String> palabras) =>
    palabras.any(texto.contains);

/// Paso de preparación con los ingredientes reales de la receta.
String _pasoPreparacion(List<String> ingredientes, {required bool enCrudo}) {
  final nombres = [for (final i in ingredientes) _nombreIngrediente(i)];
  final visibles = nombres.take(7).join(', ');
  final resto = nombres.length > 7 ? ' y el resto de la lista' : '';
  return enCrudo
      ? 'Prepara y deja a mano todos los ingredientes: $visibles$resto. '
            'Con todo a la vista montarás el plato sin prisas ni olvidos.'
      : 'Prepara y deja a mano todos los ingredientes: $visibles$resto. '
            'Con todo medido y a la vista no tendrás que buscar nada '
            'con el fuego encendido.';
}

/// Último paso: aspecto, punto y presentación según el tipo de plato.
String _pasoFinal(String titulo, String grupo, String texto) {
  final t = _sinAcentos(titulo.toLowerCase());
  final dulce = _contiene(t, [
    'tarta',
    'flan',
    'helado',
    'batido',
    'bizcocho',
    'galleta',
    'mousse',
    'natillas',
    'arroz con leche',
    'torrija',
    'churro',
    'magdalena',
    'brownie',
    'pudin',
    'crema catalana',
    'sorbet',
    'smoothie',
    'zumo',
    'limonada',
  ]);
  if (dulce) {
    return 'Comprueba el punto y el aspecto: debe estar en su textura, '
        'sin grumos ni líquido suelto, y con buen aspecto al cortarlo '
        'o servirlo. Sirve en porciones o vasos, bien presentado, '
        'y a disfrutarlo.';
  }
  if (_contiene(t, ['ensalada', 'ensaladilla', 'poke', 'bol de'])) {
    return 'Comprueba el punto: el aliño debe estar repartido, todo '
        'brillante y sin charco en el fondo. Sirve en una fuente '
        'amplia o en platos, con lo más vistoso por encima, '
        'y a la mesa al momento.';
  }
  return switch (grupo) {
    'sopa' =>
      'Comprueba el punto: debe estar bien caliente, con el caldo '
          'ligado y la verdura tierna sin deshacerse. Sirve en platos '
          'hondos, repartiendo el tropezón por igual, y lleva a la '
          'mesa al momento.',
    'arroz' =>
      'Comprueba el punto: el grano debe estar tierno y suelto, sin '
          'caldo en el fondo. Sirve en platos llanos, extendiendo el '
          'arroz para que se vea el conjunto, y a la mesa sin esperar.',
    'pasta' =>
      'Comprueba el punto: la pasta al dente, la salsa brillante y '
          'pegada a la pasta, sin líquido suelto en el fondo. Sirve '
          'en platos hondos, con la salsa bien repartida, y a la '
          'mesa al momento.',
    'legumbre' =>
      'Comprueba el punto: la legumbre tierna, que se deshace al '
          'apretarla, y el caldo espesito. Sirve en platos hondos, '
          'repartiendo legumbre y caldo por igual, bien caliente.',
    'pescado' =>
      'Comprueba el punto: el pescado jugoso, que se separa en '
          'láminas y ya no está translúcido en el centro. Sirve en '
          'platos llanos con su salsa o su jugo por encima, y a la '
          'mesa al momento.',
    'carne' =>
      'Comprueba el punto: la carne tierna y jugosa al cortarla, con '
          'la salsa brillante y ligada. Sirve en platos llanos, con '
          'la salsa por encima, y a la mesa bien caliente.',
    'huevo' =>
      'Comprueba el punto: cuajado a tu gusto, jugoso por dentro y '
          'sin líquido crudo. Sirve en platos llanos, tal cual sale '
          'de la sartén, y a la mesa al momento.',
    'verdura' =>
      'Comprueba el punto: la verdura tierna pero con su color, sin '
          'pasarse ni quedar cruda. Sirve en una fuente o en platos, '
          'bien repartida, y a la mesa al momento.',
    _ =>
      'Comprueba el punto y el aspecto: debe estar en su punto, con '
          'buen color y sin líquido suelto en el fondo. Sirve en '
          'platos, repartiendo por igual, y a la mesa al momento.',
  };
}

/// Pasos de cierre que faltan: reposo, prueba y ajuste, finalización.
List<String> _pasosCierre({
  required String titulo,
  required String grupo,
  required List<String> ingredientes,
  required List<String> pasosOriginales,
}) {
  final texto = _sinAcentos(pasosOriginales.join(' ').toLowerCase());
  final t = _sinAcentos(titulo.toLowerCase());
  final cierre = <String>[];
  final reposa = _contiene(texto, ['repos']);
  final pideReposo =
      {'legumbre', 'arroz', 'carne', 'sopa'}.contains(grupo) ||
      _contiene(t, ['guiso', 'estofado', 'asado', 'horno', 'cocido']);
  if (pideReposo && !reposa) {
    cierre.add(
      texto.contains('horno')
          ? 'Saca del horno y deja reposar 5 minutos antes de servir: '
                'el plato se asienta y se corta o se reparte mejor.'
          : 'Apaga el fuego y deja reposar 5 minutos tapado antes de '
                'servir: el plato se asienta y gana sabor.',
    );
  }
  final ingredientesTexto = ingredientes.join(' ').toLowerCase();
  final dulce = _contiene(ingredientesTexto, ['azúcar', 'azucar', 'miel']);
  if (grupo != 'huevo' &&
      !_contiene(texto, [
        'ajusta de sal',
        'prueba y ajusta',
        'rectifica',
        'prueba, sala',
        'prueba y sala',
      ])) {
    if (dulce && grupo == 'otro') {
      cierre.add(
        'Prueba y ajusta el dulzor a tu gusto antes de servir: '
        'es el momento de dejarlo como os gusta en casa.',
      );
    } else if (ingredientesTexto.contains('sal')) {
      cierre.add(
        'Prueba y ajusta de sal si hace falta: es el momento de '
        'dejarlo a tu gusto, antes de servir.',
      );
    }
  }
  cierre.add(_pasoFinal(titulo, grupo, texto));
  return cierre;
}

/// Amplía los pasos en texto de una receta de serie.
///
/// Args:
///   titulo: título de la receta.
///   grupo: nombre del grupo del plato.
///   ingredientes: líneas de ingredientes de la receta.
///   pasos: pasos originales.
///
/// Returns:
///   Preparación, cada acción por separado y cierre completo.
List<String> ampliarPasosTexto({
  required String titulo,
  required String grupo,
  required List<String> ingredientes,
  required List<String> pasos,
}) {
  final texto = _sinAcentos(pasos.join(' ').toLowerCase());
  final enCrudo =
      !texto.contains('fuego') &&
      !texto.contains('horno') &&
      !texto.contains('sarten') &&
      !texto.contains('cazuela');
  final ampliados = <String>[
    _pasoPreparacion(ingredientes, enCrudo: enCrudo),
    for (final paso in pasos) ...dividirFrases(paso),
    ..._pasosCierre(
      titulo: titulo,
      grupo: grupo,
      ingredientes: ingredientes,
      pasosOriginales: pasos,
    ),
  ];
  // Ninguna receta se queda en 3 o 4 pasos: si aun así faltan, se
  // preparan los platos de servir, que siempre hace falta.
  if (ampliados.length < 6) {
    ampliados.insert(
      1,
      'Ten a mano los platos o vasos donde vas a servir, para '
      'emplatar en cuanto esté en su punto.',
    );
  }
  if (ampliados.length < 6) {
    ampliados.insert(
      1,
      'Ten a mano una cuchara, un plato para ir dejando lo hecho y '
      'un paño limpio: cocinar con todo cerca es más tranquilo.',
    );
  }
  return ampliados;
}

/// Amplía un guion por fases con el mismo criterio que el texto.
///
/// El temporizador queda en la acción que nombra el tiempo, los
/// ingredientes en la primera acción y el «listo cuando», el porqué y
/// el error típico en la última, que es donde se comprueban.
///
/// Args:
///   guion: guion original de la receta.
///   titulo: título de la receta.
///   grupo: nombre del grupo del plato.
///   ingredientes: líneas de ingredientes del guion.
///
/// Returns:
///   El guion con preparación, acciones separadas y cierre.
GuionReceta ampliarGuion(
  GuionReceta guion, {
  required String titulo,
  required String grupo,
  required List<String> ingredientes,
}) {
  final originales = [for (final p in guion.pasos) p.accion];
  final texto = _sinAcentos(originales.join(' ').toLowerCase());
  final enCrudo = !_contiene(texto, [
    'fuego',
    'horno',
    'sarten',
    'cazuela',
    'guisa',
    'dora',
    'frie',
    'cuece',
    'hierve',
    'saltea',
    'sofrie',
    'pocha',
    'cuaja',
  ]);
  final cierre = _pasosCierre(
    titulo: titulo,
    grupo: grupo,
    ingredientes: ingredientes,
    pasosOriginales: originales,
  );
  final fases = <FaseGuion>[];
  for (var i = 0; i < guion.fases.length; i++) {
    final fase = guion.fases[i];
    final pasos = <PasoGuiado>[
      if (i == 0)
        PasoGuiado(
          accion: _pasoPreparacion(ingredientes, enCrudo: enCrudo),
          porque: 'Con todo a la vista no buscas nada con el fuego encendido.',
        ),
      for (final paso in fase.pasos) ..._dividirPaso(paso),
      if (i == guion.fases.length - 1)
        for (final textoCierre in cierre)
          PasoGuiado(
            accion: textoCierre,
            listoCuando: textoCierre.startsWith('Comprueba el punto')
                ? 'Se ve en su punto y bien presentado al servirlo.'
                : null,
          ),
    ];
    fases.add(
      FaseGuion(
        titulo: fase.titulo,
        tiempo: fase.tiempo,
        resumen: fase.resumen,
        pasos: pasos,
      ),
    );
  }
  final resultado = GuionReceta(
    utensilios: guion.utensilios,
    clave: guion.clave,
    fases: fases,
  );
  if (resultado.pasos.length >= 6) return resultado;
  // Como en el texto: ninguna receta en 3 o 4 pasos.
  final ultima = fases.last;
  fases[fases.length - 1] = FaseGuion(
    titulo: ultima.titulo,
    tiempo: ultima.tiempo,
    resumen: ultima.resumen,
    pasos: [
      ...ultima.pasos.take(ultima.pasos.length - 1),
      PasoGuiado(
        accion:
            'Prepara los platos o la fuente donde vas a servir, para '
            'emplatar en cuanto esté en su punto y que no se enfríe.',
      ),
      ultima.pasos.last,
    ],
  );
  return GuionReceta(
    utensilios: guion.utensilios,
    clave: guion.clave,
    fases: fases,
  );
}

List<PasoGuiado> _dividirPaso(PasoGuiado paso) {
  final acciones = dividirFrases(paso.accion);
  if (acciones.length == 1) return [paso];
  var conTiempo = acciones.length - 1;
  for (var i = 0; i < acciones.length; i++) {
    final a = _sinAcentos(acciones[i].toLowerCase());
    if (a.contains('minuto') || a.contains('hora')) conTiempo = i;
  }
  return [
    for (var i = 0; i < acciones.length; i++)
      PasoGuiado(
        accion: acciones[i],
        ingredientes: i == 0 ? paso.ingredientes : const [],
        fuego: i == 0 ? paso.fuego : null,
        minutos: i == conTiempo ? paso.minutos : null,
        listoCuando: i == acciones.length - 1 ? paso.listoCuando : null,
        porque: i == acciones.length - 1 ? paso.porque : null,
        error: i == acciones.length - 1 ? paso.error : null,
        mientras: i == acciones.length - 1 ? paso.mientras : null,
        tecnica: i == acciones.length - 1 ? paso.tecnica : null,
        higiene: i == acciones.length - 1 ? paso.higiene : null,
        higieneCritica: i == 0 ? paso.higieneCritica : null,
      ),
  ];
}
