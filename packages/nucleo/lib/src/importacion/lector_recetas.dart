import 'dart:math' as math;

import 'package:meta/meta.dart';

import '../dominio/cocina.dart';
import '../dominio/grupo_plato.dart';
import '../dominio/ingrediente.dart';
import '../dominio/receta.dart';
import 'documento.dart';
import 'lector_schema_org.dart';
import 'lineas.dart';
import 'sugerencias.dart';

/// Confianza mínima para proponer guardar una receta sin preguntar.
const confianzaAlta = 0.7;

/// Confianza mínima para enseñar un fragmento como posible receta.
const confianzaMinima = 0.4;

/// Una receta encontrada en un documento, antes de guardarla.
@immutable
class RecetaLeida {
  /// Crea una receta leída.
  ///
  /// Args:
  ///   titulo: título, o «Receta sin título» si no se encontró.
  ///   ingredientes: líneas de ingrediente, ya unidas.
  ///   pasos: pasos, ya unidos.
  ///   notas: introducción, consejos o notas del autor.
  ///   raciones: raciones si se indicaban.
  ///   minutos: tiempo total si se indicaba o se pudo deducir.
  ///   confianza: de 0 a 1, cuánto parece una receta.
  ///   dudas: qué conviene revisar.
  ///   paginas: primera y última página del fragmento.
  ///   foto: referencia a la imagen candidata, si la hay.
  RecetaLeida({
    required this.titulo,
    required List<String> ingredientes,
    required List<String> pasos,
    List<String> notas = const [],
    this.raciones,
    this.minutos,
    required this.confianza,
    List<String> dudas = const [],
    this.paginas = (1, 1),
    this.foto,
  }) : ingredientes = List.unmodifiable(ingredientes),
       pasos = List.unmodifiable(pasos),
       notas = List.unmodifiable(notas),
       dudas = List.unmodifiable(dudas);

  /// Título.
  final String titulo;

  /// Ingredientes.
  final List<String> ingredientes;

  /// Pasos.
  final List<String> pasos;

  /// Notas.
  final List<String> notas;

  /// Raciones, si se indicaban.
  final int? raciones;

  /// Minutos, si se conocen.
  final int? minutos;

  /// Confianza de que es una receta, de 0 a 1.
  final double confianza;

  /// Aspectos que conviene revisar.
  final List<String> dudas;

  /// Páginas de origen.
  final (int, int) paginas;

  /// Referencia a la foto candidata.
  final String? foto;

  /// Indica si se puede guardar sin que nadie la mire.
  bool get segura => confianza >= confianzaAlta && dudas.isEmpty;

  /// Convierte la lectura en una receta con el formato de la app.
  ///
  /// El tipo de plato, los alérgenos y las dietas se sugieren; los alérgenos
  /// quedan sin revisar.
  ///
  /// Args:
  ///   catalogo: ingredientes base para enlazar las líneas.
  ///   origen: de dónde viene (importada por defecto).
  ///   url: enlace de origen, si lo hay.
  ///
  /// Returns:
  ///   Una receta con id 0.
  Receta aReceta(
    Iterable<IngredienteBase> catalogo, {
    OrigenReceta origen = OrigenReceta.importada,
    String? url,
  }) {
    final alergenos = sugerirAlergenos(ingredientes);
    final grupo = adivinarGrupo(titulo);
    return Receta(
      id: 0,
      titulo: titulo,
      grupo: grupo == GrupoPlato.otro
          ? adivinarGrupo(ingredientes.take(3).join(' '))
          : grupo,
      minutos: (minutos ?? 30).clamp(1, 24 * 60),
      raciones: (raciones ?? 4).clamp(1, 40),
      origen: origen,
      urlOrigen: url,
      alergenos: alergenos,
      alergenosRevisados: false,
      dietasQueCumple: sugerirDietas(ingredientes, alergenos),
      ingredientes: [
        for (final i in ingredientes)
          LineaIngrediente(texto: i, baseId: reconocerIngrediente(i, catalogo)),
      ],
      pasos: pasos,
      // Trucos y comentarios del autor pasan a la nota de la casa.
      nota: notas.join('\n'),
      temporada: temporadaSugerida(titulo, ingredientes),
    ).conFacetasDeducidas();
  }
}

/// Lo que se ha encontrado en un documento.
@immutable
class ResultadoLectura {
  /// Crea un resultado.
  ///
  /// Args:
  ///   recetas: recetas con confianza suficiente, en orden.
  ///   descartado: número de líneas con texto que no forman parte de
  ///     ninguna receta (prólogos, índices…).
  ResultadoLectura(List<RecetaLeida> recetas, {this.descartado = 0})
    : recetas = List.unmodifiable(recetas);

  /// Recetas encontradas.
  final List<RecetaLeida> recetas;

  /// Líneas con texto que no eran de ninguna receta.
  final int descartado;
}

/// Busca recetas en un documento: las separa, decide si cada trozo es una
/// receta y extrae título, raciones, tiempo, ingredientes, pasos y notas.
///
/// No usa red ni modelos de IA: se basa en la forma de las líneas
/// (cantidades, unidades, verbos de cocina, cabeceras, tamaño de letra) y en
/// el catálogo de ingredientes base.
///
/// Args:
///   documento: lo leído de la entrada.
///   catalogo: ingredientes base; mejora el reconocimiento de líneas sin
///     cantidad («Sal», «Perejil»).
///
/// Returns:
///   Las recetas encontradas, de más arriba a más abajo.
ResultadoLectura leerRecetas(
  Documento documento, {
  Iterable<IngredienteBase> catalogo = const [],
}) {
  final lineas = [
    for (final l in documento.enOrdenDeLectura()) LineaAnalizada.de(l),
  ];
  _marcarRepetidas(lineas, documento.paginas);
  _cortarFinDeContenido(lineas);
  _reconocerConCatalogo(lineas, catalogo);
  final grande = _umbralGrande(lineas);
  final nucleos = _nucleos(lineas);
  if (nucleos.isEmpty) {
    final unica = _sinIngredientes(lineas, documento);
    return ResultadoLectura(
      [?unica],
      descartado: unica == null
          ? lineas.where((l) => l.tipo != TipoLinea.vacia).length
          : 0,
    );
  }
  final inicios = <int>[];
  final titulos = <int?>[];
  var limite = 0;
  for (final (k, n) in nucleos.indexed) {
    final t = _buscarTitulo(lineas, n, limite, grande);
    titulos.add(t);
    inicios.add(t ?? n);
    limite = k + 1 < nucleos.length ? _finNucleo(lineas, n) : lineas.length;
  }
  final recetas = <RecetaLeida>[];
  var usadas = 0;
  for (var k = 0; k < nucleos.length; k++) {
    final fin = k + 1 < nucleos.length ? inicios[k + 1] : lineas.length;
    final leida = _extraer(
      lineas.sublist(inicios[k], fin),
      titulos[k] == null ? null : lineas[titulos[k]!],
      documento,
    );
    usadas += lineas
        .sublist(inicios[k], fin)
        .where((l) => l.tipo != TipoLinea.vacia && l.tipo != TipoLinea.ruido)
        .length;
    if (leida.confianza >= confianzaMinima) recetas.add(leida);
  }
  final conTexto = lineas
      .where((l) => l.tipo != TipoLinea.vacia && l.tipo != TipoLinea.ruido)
      .length;
  return ResultadoLectura(recetas, descartado: math.max(0, conTexto - usadas));
}

/// Cabeceras y pies que se repiten en muchas páginas son ruido.
void _marcarRepetidas(List<LineaAnalizada> lineas, int paginas) {
  if (paginas < 3) {
    // Texto sin páginas: una línea corta idéntica tres o más veces es una
    // cabecera o un pie copiados con el resto.
    final veces = <String, int>{};
    for (final l in lineas) {
      if (l.norm.isNotEmpty && l.palabras <= 6) {
        veces[l.norm] = (veces[l.norm] ?? 0) + 1;
      }
    }
    bool junto(int i) => [
      for (var d = -2; d <= 2; d++)
        if (d != 0 && i + d >= 0 && i + d < lineas.length) lineas[i + d],
    ].any((x) => x.tipo == TipoLinea.ruido);
    final cercaDeNumero = <String, int>{};
    for (final (i, l) in lineas.indexed) {
      if ((veces[l.norm] ?? 0) >= 3 && junto(i)) {
        cercaDeNumero[l.norm] = (cercaDeNumero[l.norm] ?? 0) + 1;
      }
    }
    for (final l in lineas) {
      final n = veces[l.norm] ?? 0;
      final mayusculas =
          RegExp('[A-ZÑ]').hasMatch(l.texto) &&
          l.texto == l.texto.toUpperCase();
      if (n >= 3 && (mayusculas || (cercaDeNumero[l.norm] ?? 0) * 2 >= n)) {
        l.tipo = TipoLinea.ruido;
      }
    }
    return;
  }
  // Solo cuentan las líneas del borde de la página (cabeceras y pies), para
  // no tomar por ruido un «1 cebolla» que se repite en varias recetas.
  final borde = <LineaAnalizada>{};
  final porPagina = <int, List<LineaAnalizada>>{};
  for (final l in lineas) {
    if (l.tipo != TipoLinea.vacia) (porPagina[l.linea.pagina] ??= []).add(l);
  }
  for (final ls in porPagina.values) {
    final orden = ls.every((l) => l.linea.y != null)
        ? ([...ls]..sort((a, b) => a.linea.y!.compareTo(b.linea.y!)))
        : ls;
    borde.addAll([
      ...orden.take(2),
      ...orden.skip(math.max(2, orden.length - 2)),
    ]);
  }
  final paginasDe = <String, Set<int>>{};
  for (final l in borde) {
    final clave = l.norm.replaceAll(RegExp(r'\d+'), '#');
    (paginasDe[clave] ??= {}).add(l.linea.pagina);
  }
  for (final l in borde) {
    final clave = l.norm.replaceAll(RegExp(r'\d+'), '#');
    if ((paginasDe[clave]?.length ?? 0) >= math.max(3, paginas ~/ 2)) {
      l.tipo = TipoLinea.ruido;
    }
  }
}

/// Tras «Recetas relacionadas», «Deja un comentario»… lo que sigue es
/// ruido hasta que empiece otra lista de ingredientes.
void _cortarFinDeContenido(List<LineaAnalizada> lineas) {
  var cortando = false;
  for (final l in lineas) {
    if (finDeContenido.hasMatch(l.norm)) {
      cortando = true;
    } else if (l.tipo == TipoLinea.cabeceraIngredientes) {
      cortando = false;
    }
    if (cortando && l.tipo != TipoLinea.vacia) l.tipo = TipoLinea.ruido;
  }
}

/// Texto corto sin verbo ni punto final dentro de una lista de
/// ingredientes: «Aceite de oliva virgen extra, sal y pimienta», «Harina
/// para rebozar».
bool _textoDeLista(LineaAnalizada l) =>
    // «Para servir:», «Decoración:»: apartado dentro de la lista.
    (l.texto.endsWith(':') && l.palabras <= 5) ||
    (l.palabras <= 12 &&
        !RegExp(r'[.!?]$').hasMatch(l.texto) &&
        !empiezaConVerbo(l.norm));

/// Una línea corta que nombra un ingrediente del catálogo («Sal»,
/// «Perejil fresco») cuenta como ingrediente.
void _reconocerConCatalogo(
  List<LineaAnalizada> lineas,
  Iterable<IngredienteBase> catalogo,
) {
  if (catalogo.isEmpty) return;
  LineaAnalizada? anterior;
  for (final l in lineas) {
    if (l.tipo == TipoLinea.vacia) continue;
    final enLista =
        anterior?.tipo == TipoLinea.ingrediente ||
        anterior?.tipo == TipoLinea.cabeceraIngredientes;
    if (enLista &&
        l.tipo == TipoLinea.texto &&
        l.palabras <= 5 &&
        !l.cierraFrase &&
        reconocerIngrediente(l.texto, catalogo) != null) {
      l.tipo = TipoLinea.ingrediente;
    }
    anterior = l;
  }
}

/// Altura a partir de la cual una línea se considera de letra grande, o
/// null si la fuente no da tamaños.
double? _umbralGrande(List<LineaAnalizada> lineas) {
  final altos = [
    for (final l in lineas)
      if (l.linea.alto != null && l.tipo != TipoLinea.vacia) l.linea.alto!,
  ]..sort();
  if (altos.length < 5) return null;
  return altos[altos.length ~/ 2] * 1.25;
}

/// Índices donde empieza la lista de ingredientes de cada receta: una
/// cabecera «Ingredientes» o dos ingredientes seguidos sin cabecera.
List<int> _nucleos(List<LineaAnalizada> lineas) {
  final nucleos = <int>[];
  var i = 0;
  while (i < lineas.length) {
    final l = lineas[i];
    if (l.tipo == TipoLinea.cabeceraIngredientes) {
      nucleos.add(i);
      i = _finNucleo(lineas, i);
      continue;
    }
    if (l.tipo == TipoLinea.ingrediente) {
      final fin = _finNucleo(lineas, i);
      final cuantos = lineas
          .sublist(i, fin)
          .where((x) => x.tipo == TipoLinea.ingrediente)
          .length;
      if (cuantos >= 2) {
        nucleos.add(i);
        i = fin;
        continue;
      }
    }
    i++;
  }
  return nucleos;
}

/// Primera línea después de la lista de ingredientes que empieza en [i].
int _finNucleo(List<LineaAnalizada> lineas, int i) {
  var j = i + 1;
  var vacias = 0;
  while (j < lineas.length) {
    final l = lineas[j];
    switch (l.tipo) {
      case TipoLinea.ingrediente || TipoLinea.ruido:
        vacias = 0;
      case TipoLinea.vacia:
        if (++vacias > 2) return j;
      case TipoLinea.texto when _textoDeLista(l):
        // «Perejil fresco», «Aceite de oliva virgen extra, sal y pimienta».
        vacias = 0;
      default:
        return j;
    }
    j++;
  }
  return j;
}

/// Busca el título de la receta cuyo núcleo empieza en [nucleo], sin subir
/// más allá de [limite].
int? _buscarTitulo(
  List<LineaAnalizada> lineas,
  int nucleo,
  int limite,
  double? grande,
) {
  if (grande != null) {
    for (var j = nucleo - 1; j >= limite && j >= nucleo - 25; j--) {
      final l = lineas[j];
      if ((l.linea.alto ?? 0) >= grande &&
          l.tipo != TipoLinea.ruido &&
          l.tipo != TipoLinea.cabeceraIngredientes &&
          l.tipo != TipoLinea.cabeceraPasos &&
          l.palabras <= 12) {
        // Un título largo puede ocupar dos líneas grandes seguidas.
        var inicio = j;
        while (inicio - 1 >= limite &&
            (lineas[inicio - 1].linea.alto ?? 0) >= grande &&
            lineas[inicio - 1].tipo == TipoLinea.texto) {
          inicio--;
        }
        return inicio;
      }
    }
  }
  var vistas = 0;
  for (var j = nucleo - 1; j >= limite && vistas < 10; j--) {
    final l = lineas[j];
    if (l.tipo == TipoLinea.vacia || l.tipo == TipoLinea.ruido) continue;
    vistas++;
    if (l.pareceTitulo) {
      // «BERENJENAS RELLENAS» / «DE CARNE»: el título sigue arriba.
      var inicio = j;
      while (inicio - 1 >= limite &&
          _continuaTitulo(lineas[inicio - 1], lineas[inicio]) &&
          j - inicio < 2) {
        inicio--;
      }
      return inicio;
    }
    // Una instrucción o un ingrediente son de la receta anterior; la prosa
    // (presentación de un blog, anécdotas) se salta.
    if (l.tipo == TipoLinea.ingrediente ||
        (l.tipo == TipoLinea.paso &&
            (l.numero != null || empiezaConVerbo(l.norm)))) {
      return null;
    }
  }
  return null;
}

final _empiezaConector = RegExp(
  r'^(de|del|con|al|a la|a las|y|en|sin|para|a lo)\b',
);

/// Indica si [siguiente] continúa el título que empieza en [anterior]:
/// dos rótulos en mayúsculas o una segunda línea que empieza por «de»,
/// «con», «al»…
bool _continuaTitulo(LineaAnalizada anterior, LineaAnalizada siguiente) {
  if (anterior.tipo != TipoLinea.texto || siguiente.tipo != TipoLinea.texto) {
    return false;
  }
  bool mayus(LineaAnalizada l) =>
      RegExp('[A-ZÑ]').hasMatch(l.texto) && l.texto == l.texto.toUpperCase();
  return anterior.pareceTitulo &&
      siguiente.palabras <= 6 &&
      ((mayus(anterior) && mayus(siguiente)) ||
          _empiezaConector.hasMatch(siguiente.norm));
}

enum _Seccion { cabecera, ingredientes, pasos, notas }

RecetaLeida _extraer(
  List<LineaAnalizada> trozo,
  LineaAnalizada? titulo,
  Documento documento,
) {
  final ingredientes = <LineaAnalizada>[];
  final pasos = <LineaAnalizada?>[];
  final notas = <String>[];
  int? raciones;
  final tiempos = <String, int>{};
  var seccion = _Seccion.cabecera;
  final lineasTitulo = titulo == null
      ? const <LineaAnalizada>[]
      : _lineasTitulo(trozo, titulo);
  for (final l in trozo) {
    if (lineasTitulo.any((t) => identical(t, l)) ||
        (titulo != null &&
            l.linea.alto != null &&
            l.linea.alto == titulo.linea.alto &&
            seccion == _Seccion.cabecera &&
            l.tipo == TipoLinea.texto)) {
      continue;
    }
    raciones ??= l.tipo == TipoLinea.meta || seccion == _Seccion.cabecera
        ? racionesEn(l.norm)
        : null;
    switch (l.tipo) {
      case TipoLinea.ruido:
        continue;
      case TipoLinea.vacia:
        if (seccion == _Seccion.pasos) pasos.add(null);
      case TipoLinea.cabeceraIngredientes:
        seccion = _Seccion.ingredientes;
        final resto = l.texto.split(':').skip(1).join(':').trim();
        if (resto.isNotEmpty) raciones ??= racionesEn(normalizar(resto));
        // «Ingredientes: 1 yogur, 3 huevos, 2 medidas de harina…».
        for (final item in _listaEnLinea(resto)) {
          ingredientes.add(
            LineaAnalizada.de(Linea(item, pagina: l.linea.pagina)),
          );
        }
      case TipoLinea.cabeceraPasos:
        seccion = _Seccion.pasos;
        final m = minutosEn(l.norm);
        if (m != null) tiempos['total'] = m;
      case TipoLinea.cabeceraNotas:
        seccion = _Seccion.notas;
        final resto = l.texto.split(':').skip(1).join(':').trim();
        if (resto.isNotEmpty) notas.add(resto);
      case TipoLinea.meta:
        final m = minutosEn(l.norm);
        if (m != null) {
          final clave =
              RegExp(r'^(preparacion|coccion|horno|reposo)')
                  .firstMatch(l.norm)
                  ?.group(1) ??
              'total';
          tiempos[clave] = m;
        }
      case TipoLinea.ingrediente:
        if (seccion == _Seccion.pasos && ingredientes.isNotEmpty) {
          pasos.add(l);
        } else if (seccion == _Seccion.notas) {
          notas.add(l.texto);
        } else {
          seccion = _Seccion.ingredientes;
          ingredientes.add(l);
        }
      case TipoLinea.paso:
        if (seccion == _Seccion.cabecera &&
            l.numero == null &&
            !empiezaConVerbo(l.norm)) {
          // Presentación antes de los ingredientes.
          notas.add(l.texto);
        } else if (seccion == _Seccion.notas) {
          notas.add(l.texto);
        } else {
          seccion = _Seccion.pasos;
          pasos.add(l);
        }
      case TipoLinea.texto:
        switch (seccion) {
          case _Seccion.cabecera:
            notas.add(l.texto);
          case _Seccion.ingredientes when _textoDeLista(l):
            ingredientes.add(l);
          case _Seccion.ingredientes || _Seccion.pasos:
            seccion = _Seccion.pasos;
            pasos.add(l);
          case _Seccion.notas:
            notas.add(l.texto);
        }
    }
  }
  final listaIngredientes = _unirIngredientes(ingredientes);
  final listaPasos = _unirPasos(pasos);
  // Despedidas y comentarios al final («¡Ya me dirás qué tal!»).
  while (listaPasos.length > 1 &&
      !tieneVerboCocina(normalizar(listaPasos.last)) &&
      listaPasos.last.split(' ').length <= 8) {
    notas.add(listaPasos.removeLast());
  }
  final minutos =
      tiempos['total'] ??
      _sumar([tiempos['preparacion'], tiempos['coccion'], tiempos['horno']]) ??
      _deducirMinutos(listaPasos);
  final paginas = (
    trozo.first.linea.pagina,
    trozo
        .lastWhere(
          (l) => l.tipo != TipoLinea.vacia && l.tipo != TipoLinea.ruido,
          orElse: () => trozo.last,
        )
        .linea
        .pagina,
  );
  final textoTitulo = titulo == null ? null : _tituloCompleto(lineasTitulo);
  final dudas = [
    if (textoTitulo == null) 'Sin título',
    if (listaPasos.isEmpty) 'Sin pasos',
    if (raciones == null) 'Raciones no indicadas',
    if (minutos == null) 'Tiempo no indicado',
  ];
  return RecetaLeida(
    titulo: textoTitulo ?? 'Receta sin título',
    ingredientes: listaIngredientes,
    pasos: listaPasos,
    notas: [
      for (final n in _unirParrafos(notas))
        if (!_charla.hasMatch(normalizar(n))) _mayuscula(n),
    ],
    raciones: raciones,
    minutos: minutos,
    confianza: _confianza(
      ingredientes: listaIngredientes.length,
      pasos: listaPasos.length,
      pasosDeCocina: listaPasos
          .where((p) => tieneVerboCocina(normalizar(p)))
          .length,
      titulo: textoTitulo != null,
      meta: raciones != null || minutos != null,
      cantidades: ingredientes
          .where((l) => RegExp(r'^\s*[\d½¼¾⅓⅔]').hasMatch(l.texto))
          .length,
    ),
    dudas: dudas,
    paginas: paginas,
    foto: _foto(documento, paginas),
  );
}

/// Líneas que forman el título: la primera y las que la continúan (mismo
/// tamaño de letra o, sin tamaños, rótulo partido en dos líneas).
List<LineaAnalizada> _lineasTitulo(
  List<LineaAnalizada> trozo,
  LineaAnalizada titulo,
) {
  final alto = titulo.linea.alto;
  final i = trozo.indexOf(titulo);
  final partes = [titulo];
  for (var j = i + 1; j < trozo.length && partes.length < 3; j++) {
    final l = trozo[j];
    final sigue = alto != null
        ? l.linea.alto == alto && l.tipo == TipoLinea.texto
        : _continuaTitulo(partes.last, l);
    if (!sigue) break;
    partes.add(l);
  }
  return partes;
}

/// Coletillas de blog que sobran en un título: «Pollo al chilindrón, la
/// receta de mi abuela» → «Pollo al chilindrón».
final _coletilla = RegExp(
  r'\s*(?:[,:|]|\s[-–—]\s)\s*(?:la |una |mi |nuestra )?'
  r'(?:receta|mi abuela|mi madre|facil|casera|tradicional|paso a paso|'
  r'la mejor|de siempre|en \d+ min|rapida|sencilla|thermomix|truco|'
  r'como hacer|deliciosa|espectacular)\b.*$',
);

/// Saludos y llamadas del autor de un blog, que no aportan a la receta.
final _charla = RegExp(
  r'(^¡?hola\b|\bos (traigo|dejo|enseño|ensen|cuento|presento)\b|ya vereis|'
  r'no olvideis|espero que (os|te) guste|dejadme|contadme|\bsuscrib|'
  r'ya me (dira|direis)s?)',
);

String _tituloCompleto(List<LineaAnalizada> partes) {
  final texto = _capitalizar(partes.map((l) => l.texto).join(' '));
  final corte = _coletilla.firstMatch(normalizar(texto));
  // normalizar conserva las posiciones (solo cambia tildes y mayúsculas).
  if (corte != null && corte.start >= 3) {
    return texto.substring(0, corte.start).trim();
  }
  return texto;
}

/// «LENTEJAS CON CHORIZO» → «Lentejas con chorizo».
String _capitalizar(String t) {
  final limpio = t.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (limpio != limpio.toUpperCase()) return limpio;
  final minus = limpio.toLowerCase();
  return minus.isEmpty ? minus : minus[0].toUpperCase() + minus.substring(1);
}

final _conector = RegExp(
  r'(\b(de|del|y|o|con|en|a|al|para|la|el|los|las|sin|u)|[,\-–])$',
  caseSensitive: false,
);

/// Ingredientes escritos seguidos en una línea, separados por comas.
///
/// Solo si hay al menos dos elementos y alguno lleva cantidad; el último se
/// separa por «y» si lo que sigue empieza por una cantidad.
List<String> _listaEnLinea(String texto) {
  final partes = texto
      .replaceAll(RegExp(r'[.;]\s*$'), '')
      .split(RegExp(r',\s*'))
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .toList();
  if (partes.length < 2) return const [];
  final y = RegExp(
    r'^(.+?)\s+y\s+((?:\d|un |una |unos |unas |medio |media ).+)$',
  ).firstMatch(partes.last);
  if (y != null) {
    partes
      ..removeLast()
      ..addAll([y.group(1)!, y.group(2)!]);
  }
  final conCantidad = partes.where(
    (p) =>
        RegExp(r'^[\d½¼¾⅓⅔]|^(un|una|unos|unas|medio|media)\s')
            .hasMatch(normalizar(p)),
  );
  return conCantidad.isEmpty ? const [] : partes;
}

List<String> _unirIngredientes(List<LineaAnalizada> ls) {
  final salida = <String>[];
  for (final l in ls) {
    final t = l.texto;
    if (salida.isNotEmpty &&
        !l.vineta &&
        _conector.hasMatch(salida.last) &&
        RegExp(r'^[a-zñáéíóú(]').hasMatch(t)) {
      salida.last = _juntar(salida.last, t);
    } else {
      salida.add(t);
    }
  }
  return salida;
}

List<String> _unirPasos(List<LineaAnalizada?> ls) {
  final numerados = ls.any((l) => l?.numero != null);
  final salida = <String>[];
  var cortar = true;
  for (final l in ls) {
    if (l == null) {
      cortar = true;
      continue;
    }
    final nuevo =
        salida.isEmpty ||
        (numerados
            ? l.numero != null
            : cortar ||
                  l.vineta ||
                  (empiezaConVerbo(l.norm) &&
                      !_conector.hasMatch(salida.last)) ||
                  (RegExp(r'[.!?)]$').hasMatch(salida.last) &&
                      RegExp(r'^[A-ZÁÉÍÓÚÑ¡¿]').hasMatch(l.texto) &&
                      l.linea.x == null));
    if (nuevo) {
      salida.add(l.texto);
    } else {
      salida.last = _juntar(salida.last, l.texto);
    }
    cortar = false;
  }
  return [
    for (final p in salida)
      if (p.trim().isNotEmpty) ..._partirParrafo(_mayuscula(p.trim())),
  ];
}

/// Un párrafo largo con varias instrucciones («Bate los huevos. Añade el
/// yogur. Hornea 35 minutos.») se parte en un paso por frase que empieza
/// con un verbo de cocina.
List<String> _partirParrafo(String p) {
  if (p.length < 100) return [p];
  final frases = p.split(RegExp(r'(?<=[.!])\s+(?=[A-ZÁÉÍÓÚÑ¡¿])'));
  if (frases.length < 3) return [p];
  final pasos = <String>[];
  for (final f in frases) {
    if (pasos.isEmpty || empiezaConVerbo(normalizar(f))) {
      pasos.add(f);
    } else {
      pasos.last = '${pasos.last} $f';
    }
  }
  return pasos;
}

String _mayuscula(String t) => t[0].toUpperCase() + t.substring(1);

List<String> _unirParrafos(List<String> ls) {
  final salida = <String>[];
  for (final t in ls) {
    if (salida.isNotEmpty && !RegExp(r'[.!?:]$').hasMatch(salida.last)) {
      salida.last = _juntar(salida.last, t);
    } else {
      salida.add(t);
    }
  }
  return salida;
}

/// Une dos trozos de una misma frase, quitando el guion de partición.
String _juntar(String a, String b) {
  if (RegExp(r'[a-zñáéíóú]-$').hasMatch(a) &&
      RegExp(r'^[a-zñáéíóú]').hasMatch(b)) {
    return a.substring(0, a.length - 1) + b;
  }
  return '$a $b';
}

int? _sumar(List<int?> partes) {
  final hay = partes.whereType<int>();
  return hay.isEmpty ? null : hay.reduce((a, b) => a + b);
}

/// Suma los tiempos de los pasos y añade diez minutos de preparación.
int? _deducirMinutos(List<String> pasos) {
  final total = pasos
      .map(duracionEnPaso)
      .whereType<Duration>()
      .fold(Duration.zero, (a, b) => a + b);
  return total == Duration.zero ? null : total.inMinutes + 10;
}

/// Sin un solo paso con un verbo de cocina no es una receta, aunque tenga
/// una lista con cantidades: así se descartan listas de la compra y tickets.
const _sinCocinar = 0.3;

double _confianza({
  required int ingredientes,
  required int pasos,
  required int pasosDeCocina,
  required bool titulo,
  required bool meta,
  required int cantidades,
}) {
  var c = 0.0;
  if (ingredientes >= 2) c += 0.3;
  if (ingredientes >= 4) c += 0.1;
  if (pasos >= 1) c += 0.25;
  if (pasos >= 2) c += 0.1;
  if (titulo) c += 0.15;
  if (meta) c += 0.05;
  if (ingredientes > 0 && cantidades / ingredientes >= 0.5) c += 0.05;
  if (pasosDeCocina == 0) c = math.min(c, _sinCocinar);
  return c.clamp(0, 1).toDouble();
}

String? _foto(Documento documento, (int, int) paginas) {
  final candidatas =
      documento.imagenes
          .where(
            (i) =>
                i.pagina >= paginas.$1 &&
                i.pagina <= paginas.$2 &&
                i.area >= 0.04,
          )
          .toList()
        ..sort((a, b) => b.area.compareTo(a.area));
  return candidatas.isEmpty ? null : candidatas.first.ref;
}

/// Último recurso: un texto sin lista de ingredientes reconocible pero con
/// título y pasos se ofrece como receta dudosa.
RecetaLeida? _sinIngredientes(
  List<LineaAnalizada> lineas,
  Documento documento,
) {
  final pasos = lineas
      .where((l) => l.tipo == TipoLinea.paso && tieneVerboCocina(l.norm))
      .length;
  if (pasos < 2) return null;
  final titulo = lineas.where((l) => l.pareceTitulo).firstOrNull;
  final leida = _extraer(lineas, titulo, documento);
  return RecetaLeida(
    titulo: leida.titulo,
    ingredientes: leida.ingredientes,
    pasos: leida.pasos,
    notas: leida.notas,
    raciones: leida.raciones,
    minutos: leida.minutos,
    confianza: math.min(leida.confianza, 0.5),
    dudas: [...leida.dudas, 'No encuentro la lista de ingredientes'],
    paginas: leida.paginas,
    foto: leida.foto,
  );
}
