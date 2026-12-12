import 'package:meta/meta.dart';

import '../dominio/ingrediente.dart';
import '../dominio/receta.dart';
import '../importacion/documento.dart';
import '../importacion/idiomas.dart';
import '../importacion/lector_recetas.dart';
import '../puertos/repositorios.dart';
import '../puertos/traductor.dart';

/// Una receta encontrada al importar, lista para revisar y guardar.
@immutable
class RecetaEncontrada {
  /// Crea una receta encontrada.
  ///
  /// Args:
  ///   receta: la receta con el formato de la app (id 0).
  ///   leida: lo leído, con confianza y dudas; null si venía de una web con
  ///     datos estructurados.
  ///   parecida: una receta que ya está en el recetario y se le parece.
  ///   foto: referencia a la foto candidata (URL o ruta de la fuente).
  const RecetaEncontrada({
    required this.receta,
    this.leida,
    this.parecida,
    this.foto,
  });

  /// La receta.
  final Receta receta;

  /// Lo leído, si se leyó de texto.
  final RecetaLeida? leida;

  /// Receta parecida que ya existe.
  final Receta? parecida;

  /// Foto candidata.
  final String? foto;

  /// Confianza de la lectura (1 si venía estructurada).
  double get confianza => leida?.confianza ?? 1;

  /// Aspectos que conviene revisar.
  List<String> get dudas => [
    ...?leida?.dudas,
    if (parecida != null) 'Ya tienes «${parecida!.titulo}»',
  ];

  /// Se puede guardar sin revisar.
  bool get segura => confianza >= confianzaAlta && dudas.isEmpty;
}

/// Busca recetas en un documento y las prepara para guardar.
///
/// Enlaza los ingredientes con el catálogo, sugiere tipo, alérgenos y
/// dietas, y avisa si alguna ya está en el recetario.
class LeerDocumento {
  /// Crea el caso de uso.
  ///
  /// Args:
  ///   recetas: repositorio, para el catálogo y los duplicados.
  ///   traductor: traducción de frases en el móvil, si la hay.
  ///   idiomaApp: idioma en que se guarda todo (el de la app).
  const LeerDocumento(this.recetas, {this.traductor, this.idiomaApp = 'es'});

  /// Repositorio de recetas.
  final RepositorioRecetas recetas;

  /// Traductor de frases; sin él, solo se traduce el vocabulario.
  final Traductor? traductor;

  /// Idioma de la app: todo lo que se guarda queda en este idioma.
  final String idiomaApp;

  /// Lee el documento.
  ///
  /// Args:
  ///   documento: lo leído de un PDF, una foto, una web o un texto.
  ///   url: enlace de origen, si lo hay.
  ///
  /// Returns:
  ///   Las recetas encontradas, en el orden del documento.
  Future<List<RecetaEncontrada>> call(
    Documento documento, {
    String? url,
  }) async {
    final catalogo = await recetas.ingredientesBase();
    final existentes = await recetas.todas(conArchivadas: true);
    final traduccion = await _traducir([
      for (final l in documento.lineas) l.texto,
    ]);
    final leible = traduccion == null
        ? documento
        : Documento(
            [
              for (final (i, l) in documento.lineas.indexed)
                Linea(
                  traduccion.lineas[i],
                  pagina: l.pagina,
                  x: l.x,
                  y: l.y,
                  ancho: l.ancho,
                  alto: l.alto,
                  negrita: l.negrita,
                ),
            ],
            imagenes: documento.imagenes,
            origen: documento.origen,
          );
    final lectura = leerRecetas(leible, catalogo: catalogo);
    return [
      for (final leida in lectura.recetas)
        _encontrada(
          _conAviso(leida.aReceta(catalogo, url: url), traduccion),
          existentes,
          leida,
        ),
    ];
  }

  /// Texto de una entrada para clasificarla (receta, ticket, lista…).
  ///
  /// Args:
  ///   documento: lo leído.
  ///
  /// Returns:
  ///   El tipo de entrada, sin contar recetas.
  TipoEntrada clasificar(Documento documento) => tipoDeEntrada(
    documento.enOrdenDeLectura().map((l) => l.texto).join('\n'),
  );

  /// Pasa unas líneas al idioma de la app, o null si ya lo están.
  ///
  /// Las cabeceras, las medidas y los ingredientes van por vocabulario;
  /// las frases (pasos, títulos) por el traductor del móvil, si lo hay.
  /// Sin traductor, las frases se dejan en su idioma y se avisa.
  Future<({List<String> lineas, Idioma idioma, bool completa})?> _traducir(
    List<String> lineas,
  ) async {
    final texto = lineas.join('\n');
    final idioma = detectarIdioma(texto).idioma;
    if (idioma.codigo == idiomaApp) return null;
    if (idioma == Idioma.es && idiomaApp == 'es') return null;
    final salida = [...lineas];
    final pendientes = <int>[];
    for (final (i, linea) in lineas.indexed) {
      if (linea.trim().isEmpty) continue;
      final t = traducirLinea(linea, idioma);
      final conCantidad = RegExp(r'^\s*[\d½¼¾⅓⅔⅛]').hasMatch(linea);
      if (t.sinTraducir == 0 && (t.traducida || conCantidad)) {
        salida[i] = t.texto;
      } else if (conCantidad) {
        // Ingrediente a medias: con el traductor, entero; sin él, lo que
        // se sepa del vocabulario.
        salida[i] = t.texto;
        pendientes.add(i);
      } else if (RegExp('[a-zA-ZÀ-ÿ]{3,}').hasMatch(linea)) {
        pendientes.add(i);
      }
    }
    var completa = pendientes.isEmpty;
    final t = traductor;
    if (!completa && t != null) {
      final codigo = idioma.codigo ?? await t.identificar(texto);
      if (codigo != null && codigo != idiomaApp) {
        final hechas = await t.traducir(
          [for (final i in pendientes) lineas[i]],
          de: codigo,
          a: idiomaApp,
        );
        if (hechas != null && hechas.length == pendientes.length) {
          for (final (j, i) in pendientes.indexed) {
            salida[i] = aCelsius(hechas[j]);
          }
          completa = true;
        }
      }
    }
    return (lineas: salida, idioma: idioma, completa: completa);
  }

  /// Añade a la nota de dónde viene la traducción.
  Receta _conAviso(
    Receta receta,
    ({List<String> lineas, Idioma idioma, bool completa})? traduccion,
  ) {
    if (traduccion == null) return receta;
    final aviso = traduccion.completa
        ? 'Traducida del ${traduccion.idioma.nombre}.'
        : 'Traducida del ${traduccion.idioma.nombre} en parte: algunas '
              'frases siguen en el idioma original.';
    final nota = receta.nota;
    return receta.copiar(
      nota: nota == null || nota.isEmpty ? aviso : '$nota\n$aviso',
    );
  }

  /// Prepara una receta que ya viene estructurada (schema.org).
  ///
  /// Args:
  ///   receta: receta leída de la página.
  ///   foto: URL de la foto, si la hay.
  ///
  /// Returns:
  ///   La receta encontrada, con la parecida si existe.
  Future<RecetaEncontrada> estructurada(Receta receta, {String? foto}) async {
    final existentes = await recetas.todas(conArchivadas: true);
    final catalogo = await recetas.ingredientesBase();
    final lineas = [
      receta.titulo,
      for (final i in receta.ingredientes) i.texto,
      ...receta.pasos,
    ];
    final t = await _traducir(lineas);
    var traducida = receta;
    if (t != null) {
      final n = receta.ingredientes.length;
      traducida = _conAviso(
        receta.copiar(
          titulo: t.lineas.first,
          ingredientes: [
            for (final texto in t.lineas.sublist(1, n + 1))
              LineaIngrediente(
                texto: texto,
                baseId: reconocerIngrediente(texto, catalogo),
              ),
          ],
          pasos: t.lineas.sublist(n + 1),
        ),
        t,
      );
    }
    return _encontrada(traducida, existentes, null, foto: foto);
  }

  RecetaEncontrada _encontrada(
    Receta receta,
    List<Receta> existentes,
    RecetaLeida? leida, {
    String? foto,
  }) => RecetaEncontrada(
    receta: receta,
    leida: leida,
    parecida: recetaParecida(receta, existentes),
    foto: foto ?? leida?.foto,
  );
}

/// Busca en el recetario una receta que parezca la misma.
///
/// Dos recetas se parecen si su título normalizado coincide, o si comparten
/// casi todas las palabras del título y la mayoría de ingredientes base.
///
/// Args:
///   receta: receta nueva.
///   existentes: recetas guardadas.
///
/// Returns:
///   La más parecida, o null.
Receta? recetaParecida(Receta receta, Iterable<Receta> existentes) {
  Set<String> palabras(String t) =>
      normalizar(t)
          .replaceAll(RegExp(r'[^a-zñ0-9 ]'), ' ')
          .split(' ')
          .where((p) => p.length > 2)
          .toSet();
  Set<int> bases(Receta r) =>
      r.ingredientes.map((l) => l.baseId).nonNulls.toSet();
  double jaccard<T>(Set<T> a, Set<T> b) =>
      a.isEmpty && b.isEmpty ? 0 : a.intersection(b).length / a.union(b).length;
  final titulo = palabras(receta.titulo);
  final suyas = bases(receta);
  Receta? mejor;
  var puntos = 0.0;
  for (final r in existentes) {
    if (normalizar(r.titulo) == normalizar(receta.titulo)) return r;
    final t = jaccard(titulo, palabras(r.titulo));
    final i = jaccard(suyas, bases(r));
    final p = t >= 0.6 && i >= 0.6 ? t + i : 0.0;
    if (p > puntos) {
      puntos = p;
      mejor = r;
    }
  }
  return mejor;
}
