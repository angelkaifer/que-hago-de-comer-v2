import 'package:meta/meta.dart';

import 'alergeno.dart';
import 'dieta.dart';
import 'error_dominio.dart';
import 'facetas.dart';
import 'grupo_plato.dart';
import 'guion.dart';
import 'ingrediente.dart';
import 'momento.dart';

/// Plato que la app puede proponer.
@immutable
class Receta {
  /// Crea una receta validando sus datos.
  ///
  /// Args:
  ///   id: identificador (0 si aún no se ha guardado).
  ///   titulo: nombre del plato, no vacío.
  ///   grupo: familia del plato.
  ///   aptaComida: sirve para la comida.
  ///   aptaCena: sirve para la cena.
  ///   minutos: tiempo total, mayor que cero.
  ///   raciones: raciones, mayor que cero.
  ///   origen: semilla, propia o importada.
  ///   urlOrigen: enlace de la importación.
  ///   alergenos: alérgenos que contiene.
  ///   alergenosRevisados: alguien revisó los alérgenos a mano.
  ///   dietasQueCumple: dietas para las que es apta.
  ///   ingredientes: lista de ingredientes en orden.
  ///   pasos: pasos de la elaboración.
  ///   archivada: oculta; no se propone.
  ///   estilo: estilo del plato (cuchara, italiana…), o null si no se sabe.
  ///   tecnica: técnica principal de cocción, o null.
  ///   formato: papel en la comida (único, primero…), o null.
  ///   guion: pasos estructurados por fases para leer por niveles, o null
  ///     si la receta solo tiene pasos en texto.
  ///   cultura: cocina de la que viene el plato, o null si no se sabe.
  ///   coste: coste aproximado de los ingredientes, o null.
  ///   aptaDesayuno: sirve también para desayuno o merienda.
  ///   alias: otros nombres con los que se conoce el plato en cada
  ///     sitio («papas» por patatas, «frijoles» por judías…); el
  ///     buscador encuentra la receta por cualquiera de ellos.
  ///
  /// Throws:
  ///   ErrorDominio: si algún dato no es válido.
  Receta({
    required this.id,
    required String titulo,
    required this.grupo,
    required this.minutos,
    required this.raciones,
    this.aptaComida = true,
    this.aptaCena = true,
    this.origen = OrigenReceta.propia,
    this.urlOrigen,
    Set<Alergeno> alergenos = const {},
    this.alergenosRevisados = true,
    Set<TipoDieta> dietasQueCumple = const {},
    List<LineaIngrediente> ingredientes = const [],
    List<String> pasos = const [],
    this.archivada = false,
    String? nota,
    this.foto,
    this.temporada = Temporada.todoElAno,
    Set<String> etiquetas = const {},
    this.versionDe,
    this.estilo,
    this.tecnica,
    this.formato,
    this.guion,
    this.cultura,
    this.coste,
    this.aptaDesayuno = false,
    List<String> alias = const [],
  }) : titulo = textoObligatorio(titulo, 'El título'),
       nota = (nota ?? '').trim().isEmpty ? null : nota!.trim(),
       etiquetas = Set.unmodifiable(
         etiquetas.map((e) => e.trim()).where((e) => e.isNotEmpty),
       ),
       alergenos = Set.unmodifiable(alergenos),
       dietasQueCumple = Set.unmodifiable(dietasQueCumple),
       ingredientes = List.unmodifiable(ingredientes),
       pasos = List.unmodifiable(
         pasos.map((p) => p.trim()).where((p) => p.isNotEmpty),
       ),
       alias = List.unmodifiable(
         alias.map((a) => a.trim()).where((a) => a.isNotEmpty),
       ) {
    exigir(aptaComida || aptaCena, 'La receta debe servir para comida o cena.');
    exigir(minutos > 0, 'El tiempo debe ser mayor que cero.');
    exigir(raciones > 0, 'Las raciones deben ser más de cero.');
  }

  /// Identificador.
  final int id;

  /// Nombre del plato.
  final String titulo;

  /// Familia del plato.
  final GrupoPlato grupo;

  /// Sirve para la comida.
  final bool aptaComida;

  /// Sirve para la cena.
  final bool aptaCena;

  /// Tiempo total en minutos.
  final int minutos;

  /// Raciones.
  final int raciones;

  /// Procedencia.
  final OrigenReceta origen;

  /// Enlace de origen si se importó.
  final String? urlOrigen;

  /// Alérgenos que contiene.
  final Set<Alergeno> alergenos;

  /// Alérgenos comprobados a mano.
  final bool alergenosRevisados;

  /// Dietas para las que es apta.
  final Set<TipoDieta> dietasQueCumple;

  /// Ingredientes en orden.
  final List<LineaIngrediente> ingredientes;

  /// Pasos en orden.
  final List<String> pasos;

  /// Oculta y fuera de las propuestas.
  final bool archivada;

  /// Nota de la casa («A Lucía, la cebolla triturada»).
  final String? nota;

  /// Nombre del fichero de la foto en la carpeta de fotos de la app.
  final String? foto;

  /// Temporada en la que apetece.
  final Temporada temporada;

  /// Etiquetas propias (Tupper, Domingo…).
  final Set<String> etiquetas;

  /// Receta de la que esta es una versión.
  final int? versionDe;

  /// Estilo del plato.
  final Estilo? estilo;

  /// Técnica principal de cocción.
  final Tecnica? tecnica;

  /// Papel del plato en la comida.
  final Formato? formato;

  /// Pasos estructurados por fases, para leerlos por nivel de cocina.
  final GuionReceta? guion;

  /// Cocina de la que viene el plato, o null si no se sabe.
  final Cultura? cultura;

  /// Coste aproximado de los ingredientes, o null si no se sabe.
  final Coste? coste;

  /// Sirve también para desayuno o merienda.
  final bool aptaDesayuno;

  /// Otros nombres del plato según el sitio; se busca también por ellos.
  final List<String> alias;

  /// Indica si el texto buscado encaja con el título o con algún alias,
  /// sin acentos ni mayúsculas.
  ///
  /// Args:
  ///   texto: lo que escribió la familia en el buscador.
  ///
  /// Returns:
  ///   True si el texto vacío o contenido en el título o en un alias.
  bool coincideConBusqueda(String texto) {
    // Sin acentos y con la ñ como n: quien busca «espanola» o «tajin»
    // encuentra la tortilla española y el tajín.
    String plano(String s) => normalizar(s.trim()).replaceAll('ñ', 'n');
    final buscado = plano(texto);
    if (buscado.isEmpty) return true;
    return plano(titulo).contains(buscado) ||
        alias.any((a) => plano(a).contains(buscado));
  }

  /// Ingredientes base reconocidos en la receta.
  Set<int> get bases =>
      ingredientes.map((i) => i.baseId).whereType<int>().toSet();

  /// Indica si sirve para un momento.
  bool sirvePara(Momento momento) =>
      momento == Momento.comida ? aptaComida : aptaCena;

  /// Copia con cambios.
  Receta copiar({
    int? id,
    String? titulo,
    bool? alergenosRevisados,
    Set<Alergeno>? alergenos,
    Set<TipoDieta>? dietasQueCumple,
    bool? archivada,
    List<LineaIngrediente>? ingredientes,
    String? foto,
    bool sinFoto = false,
    String? nota,
    Temporada? temporada,
    Set<String>? etiquetas,
    int? versionDe,
    OrigenReceta? origen,
    Estilo? estilo,
    Tecnica? tecnica,
    Formato? formato,
    List<String>? pasos,
    int? minutos,
    GuionReceta? guion,
    bool sinGuion = false,
    Cultura? cultura,
    Coste? coste,
    bool? aptaDesayuno,
    List<String>? alias,
  }) => Receta(
    id: id ?? this.id,
    titulo: titulo ?? this.titulo,
    grupo: grupo,
    minutos: minutos ?? this.minutos,
    raciones: raciones,
    aptaComida: aptaComida,
    aptaCena: aptaCena,
    origen: origen ?? this.origen,
    urlOrigen: urlOrigen,
    alergenos: alergenos ?? this.alergenos,
    alergenosRevisados: alergenosRevisados ?? this.alergenosRevisados,
    dietasQueCumple: dietasQueCumple ?? this.dietasQueCumple,
    ingredientes: ingredientes ?? this.ingredientes,
    pasos: pasos ?? this.pasos,
    archivada: archivada ?? this.archivada,
    nota: nota ?? this.nota,
    foto: sinFoto ? null : foto ?? this.foto,
    temporada: temporada ?? this.temporada,
    etiquetas: etiquetas ?? this.etiquetas,
    versionDe: versionDe ?? this.versionDe,
    estilo: estilo ?? this.estilo,
    tecnica: tecnica ?? this.tecnica,
    formato: formato ?? this.formato,
    guion: sinGuion ? null : guion ?? this.guion,
    cultura: cultura ?? this.cultura,
    coste: coste ?? this.coste,
    aptaDesayuno: aptaDesayuno ?? this.aptaDesayuno,
    alias: alias ?? this.alias,
  );

  /// Completa las facetas que falten (estilo, técnica, formato) con lo que
  /// se deduce del título, los pasos y el grupo; las que ya tiene se
  /// respetan.
  ///
  /// Returns:
  ///   La receta con las facetas completadas, o esta misma si no faltaba
  ///   ninguna.
  Receta conFacetasDeducidas() {
    if (estilo != null && tecnica != null && formato != null) return this;
    final f = inferirFacetas(
      titulo: titulo,
      pasos: pasos,
      grupo: grupo,
      minutos: minutos,
    );
    return copiar(
      estilo: estilo ?? f.estilo,
      tecnica: tecnica ?? f.tecnica,
      formato: formato ?? f.formato,
    );
  }

  /// Crea una versión nueva de esta receta («Lentejas rápidas»), sin id,
  /// sin enlace de origen y sin gustos: cada versión aprende los suyos.
  ///
  /// Args:
  ///   titulo: título de la versión.
  ///
  /// Returns:
  ///   La receta nueva, que apunta a esta en [versionDe].
  Receta version(String titulo) => Receta(
    id: 0,
    titulo: titulo,
    grupo: grupo,
    minutos: minutos,
    raciones: raciones,
    aptaComida: aptaComida,
    aptaCena: aptaCena,
    alergenos: alergenos,
    alergenosRevisados: alergenosRevisados,
    dietasQueCumple: dietasQueCumple,
    ingredientes: ingredientes,
    pasos: pasos,
    nota: nota,
    foto: foto,
    temporada: temporada,
    etiquetas: etiquetas,
    versionDe: versionDe ?? id,
    estilo: estilo,
    tecnica: tecnica,
    formato: formato,
    guion: guion,
    cultura: cultura,
    coste: coste,
    aptaDesayuno: aptaDesayuno,
  );
}

/// Temporada en la que apetece una receta.
enum Temporada {
  /// Cualquier época.
  todoElAno('Todo el año'),

  /// Primavera y verano.
  calor('Primavera-verano'),

  /// Otoño e invierno.
  frio('Otoño-invierno');

  const Temporada(this.etiqueta);

  /// Texto para mostrar.
  final String etiqueta;

  /// Temporada de una fecha en España: calor de abril a septiembre.
  ///
  /// Args:
  ///   mes: mes de 1 a 12.
  ///
  /// Returns:
  ///   [calor] o [frio].
  static Temporada delMes(int mes) =>
      mes >= 4 && mes <= 9 ? Temporada.calor : Temporada.frio;
}
