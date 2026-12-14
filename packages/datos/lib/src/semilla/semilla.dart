import 'package:nucleo/nucleo.dart';

import '../base_datos.dart';
import '../repositorios.dart';
import 'alias.dart';
import 'facetas.dart';
import 'fotos.dart';
import 'guiones.dart';
import 'ingredientes.dart';
import 'pasos_ampliados.dart';
import 'recetas.dart';

/// Versión del recetario inicial; súbela al cambiar la semilla.
const versionSemilla = 11;

const _claveVersion = 'version_semilla';

/// Siembra el catálogo de ingredientes y el recetario inicial, o lo pone al
/// día si la base tiene una versión anterior de la semilla.
///
/// Al poner al día solo se añade lo que falta (ingredientes por nombre y
/// recetas por título, también archivadas) y se completan la foto y la
/// temporada de las recetas de serie que no las tienen: nunca se toca lo
/// que el usuario ha cambiado o borrado de su recetario. La excepción son
/// los alérgenos, por seguridad: a toda receta de serie se le añaden los
/// que declara la semilla y le falten (nunca se quita ninguno) y pierde las
/// dietas que esos alérgenos rompen. Con la versión actual no hace nada,
/// así se puede llamar en cada arranque.
///
/// Args:
///   db: base de datos abierta.
///   marca: marca de tiempo para `creada_en`; por defecto, la hora UTC actual.
///
/// Returns:
///   true si sembró o puso al día; false si ya estaba al día.
Future<bool> sembrar(BaseDatos db, [MarcaTiempo? marca]) async {
  final actual = await (db.select(
    db.ajustes,
  )..where((a) => a.clave.equals(_claveVersion))).getSingleOrNull();
  final version = int.tryParse(actual?.valor ?? '') ?? 0;
  if (version >= versionSemilla) return false;
  final recetas = marca == null
      ? RepositorioRecetasSql(db)
      : RepositorioRecetasSql(db, marca);
  await db.transaction(() async {
    final nombres = {
      for (final b in await recetas.ingredientesBase()) b.nombre,
    };
    for (final (nombre, sinonimos, basico) in ingredientesSemilla) {
      if (nombres.contains(normalizar(nombre))) continue;
      await recetas.guardarIngredienteBase(
        IngredienteBase(
          id: 0,
          nombre: nombre,
          sinonimos: sinonimos,
          basico: basico,
        ),
      );
    }
    final catalogo = await recetas.ingredientesBase();
    final existentes = {
      for (final r in await recetas.todas(conArchivadas: true))
        normalizar(r.titulo): r,
    };
    for (final s in recetasSemilla) {
      final nueva = recetaDeSemilla(s, catalogo);
      final ya = existentes[normalizar(s.titulo)];
      if (ya == null) {
        await recetas.guardar(nueva);
      } else if (ya.origen == OrigenReceta.semilla) {
        final puesta = ponerAlDia(ya, nueva, corta: s);
        if (!identical(puesta, ya)) await recetas.guardar(puesta);
      }
    }
    await db
        .into(db.ajustes)
        .insertOnConflictUpdate(
          AjustesCompanion.insert(
            clave: _claveVersion,
            valor: '$versionSemilla',
          ),
        );
  });
  return true;
}

/// Pone al día una receta de serie con la versión actual de la semilla.
///
/// Completa la foto, la temporada y las facetas (estilo, técnica y
/// formato) si faltan. Si la receta sigue como la versión corta de la
/// semilla (mismos ingredientes y pasos) y ahora hay guion por fases, la
/// cambia por la versión escrita por niveles; si el usuario la editó, la
/// respeta. Añade los alérgenos que la
/// semilla declara y la receta no tiene, sin quitar ninguno: un alérgeno de
/// menos puede poner en riesgo a un comensal. Las dietas que esos alérgenos
/// rompen se retiran; las que el usuario quitó no vuelven.
///
/// Args:
///   ya: receta de serie guardada en la base.
///   nueva: la misma receta según la semilla actual.
///   corta: la receta de la semilla sin guion, para saber si el usuario
///     tocó los ingredientes o los pasos.
///
/// Returns:
///   La receta puesta al día, o [ya] tal cual si no había nada que cambiar.
Receta ponerAlDia(Receta ya, Receta nueva, {SemillaReceta? corta}) {
  final faltan = nueva.alergenos.difference(ya.alergenos);
  final sinFoto = ya.foto == null && nueva.foto != null;
  final sinTemporada =
      ya.temporada == Temporada.todoElAno &&
      nueva.temporada != Temporada.todoElAno;
  final sinFacetas =
      ya.estilo == null && nueva.estilo != null ||
      ya.tecnica == null && nueva.tecnica != null ||
      ya.formato == null && nueva.formato != null ||
      ya.cultura == null && nueva.cultura != null ||
      ya.coste == null && nueva.coste != null ||
      !ya.aptaDesayuno && nueva.aptaDesayuno;
  final sinAlias = ya.alias.isEmpty && nueva.alias.isNotEmpty;
  final aGuion =
      ya.guion == null &&
      nueva.guion != null &&
      corta != null &&
      _iguales(ya.pasos, corta.pasos) &&
      _iguales([for (final l in ya.ingredientes) l.texto], corta.ingredientes);
  // Pasos ampliados (versión 11): si la receta sigue como la sembró
  // la app —cada frase guardada está en la versión nueva, que solo
  // separa acciones y añade preparación, reposo y finalización— se
  // pone al día. Si la usuaria editó un paso, su frase no estará y
  // se respeta tal cual.
  final pasosAmpliados =
      ya.pasos.length < nueva.pasos.length &&
      _iguales(
        [for (final l in ya.ingredientes) l.texto],
        [for (final l in nueva.ingredientes) l.texto],
      ) &&
      _frasesDe(ya.pasos).every(_frasesDe(nueva.pasos).contains);
  if (faltan.isEmpty &&
      !sinFoto &&
      !sinTemporada &&
      !sinFacetas &&
      !sinAlias &&
      !aGuion &&
      !pasosAmpliados) {
    return ya;
  }
  final alergenos = {...ya.alergenos, ...faltan};
  return ya.copiar(
    guion: aGuion || pasosAmpliados ? nueva.guion : null,
    sinGuion: pasosAmpliados && nueva.guion == null,
    pasos: aGuion || pasosAmpliados ? nueva.pasos : null,
    ingredientes: aGuion ? nueva.ingredientes : null,
    minutos: aGuion ? nueva.minutos : null,
    foto: ya.foto ?? nueva.foto,
    temporada: sinTemporada ? nueva.temporada : ya.temporada,
    alergenos: alergenos,
    estilo: ya.estilo ?? nueva.estilo,
    tecnica: ya.tecnica ?? nueva.tecnica,
    formato: ya.formato ?? nueva.formato,
    cultura: ya.cultura ?? nueva.cultura,
    coste: ya.coste ?? nueva.coste,
    aptaDesayuno: ya.aptaDesayuno || nueva.aptaDesayuno,
    alias: ya.alias.isEmpty ? nueva.alias : ya.alias,
    dietasQueCumple: faltan.isEmpty
        ? ya.dietasQueCumple
        // Sin carne, solo cuentan las dietas que excluyen los alérgenos.
        : ya.dietasQueCumple.intersection(dietasDeducidas(alergenos, '')),
  );
}

/// Frases de unos pasos guardados, sin el «(X min)» del guion plano.
Set<String> _frasesDe(List<String> pasos) => {
  for (final paso in pasos)
    ...dividirFrases(paso.replaceFirst(RegExp(r'\s*\(\d+ min\)$'), '')),
};

bool _iguales(List<String> a, List<String> b) =>
    a.length == b.length &&
    [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((x) => x);

/// Convierte una receta de la semilla en una receta del dominio.
///
/// Las dietas se deducen de los alérgenos y de si lleva carne o cerdo. Si
/// hay guion por fases, sus ingredientes, pasos y tiempo sustituyen a los
/// de la versión corta.
///
/// Args:
///   s: receta de la semilla.
///   catalogo: ingredientes base para enlazar las líneas.
///
/// Returns:
///   La receta, con id 0 y origen semilla.
///
/// Throws:
///   ArgumentError: si un grupo, alérgeno o momento no existe.
Receta recetaDeSemilla(
  SemillaReceta s,
  List<IngredienteBase> catalogo, {
  bool conGuion = true,
}) {
  final g = conGuion ? guionesSemilla[s.titulo] : null;
  // Las recetas de la ampliación traen pasos claros con tiempos y
  // fuegos; su guion es una fase con esos pasos, para que el modo
  // cocina las lea igual que las demás.
  final pasosAmpliados = ampliarPasosTexto(
    titulo: s.titulo,
    grupo: s.grupo,
    ingredientes: g?.ingredientes ?? s.ingredientes,
    pasos: s.pasos,
  );
  final guion =
      (g == null
          ? null
          : ampliarGuion(
              g.aGuion(),
              titulo: s.titulo,
              grupo: s.grupo,
              ingredientes: g.ingredientes,
            )) ??
      (conGuion && s.estilo != null
          ? GuionReceta(
              fases: [
                FaseGuion(
                  titulo: 'A cocinar',
                  tiempo: '${s.minutos} min',
                  resumen: s.pasos.first,
                  pasos: [
                    for (final paso in pasosAmpliados) PasoGuiado(accion: paso),
                  ],
                ),
              ],
            )
          : null);
  final lineas = g?.ingredientes ?? s.ingredientes;
  final alergenos = {for (final a in s.alergenos) Alergeno.values.byName(a)};
  if (!const {'cc', 'c', 'n'}.contains(s.momentos)) {
    throw ArgumentError.value(s.momentos, 'momentos');
  }
  if (!const {'', 'carne', 'cerdo'}.contains(s.carne)) {
    throw ArgumentError.value(s.carne, 'carne');
  }
  return Receta(
    id: 0,
    titulo: s.titulo,
    grupo: GrupoPlato.values.byName(s.grupo),
    minutos: g?.minutos ?? s.minutos,
    raciones: s.raciones,
    aptaComida: s.momentos != 'n',
    aptaCena: s.momentos != 'c',
    origen: OrigenReceta.semilla,
    alergenos: alergenos,
    dietasQueCumple: {...dietasDeducidas(alergenos, s.carne)}
      ..removeWhere(
        // La miel y la gelatina no son alérgenos, pero rompen la dieta
        // vegana; un caldo de pollo, carne o pescado rompe también la
        // vegetariana aunque la receta se declare sin carne. Se busca
        // por palabra entera: «Miel para servir» al principio de la
        // línea también cuenta.
        (d) =>
            (d == TipoDieta.vegana &&
                _algunaPalabra(lineas, const ['miel', 'gelatina'])) ||
            ((d == TipoDieta.vegana || d == TipoDieta.vegetariana) &&
                _algunaPalabra(lineas, const [
                  'caldo de pollo',
                  'caldo de carne',
                  'caldo de pescado',
                ])),
      ),
    ingredientes: [
      for (final texto in lineas)
        LineaIngrediente(
          texto: texto,
          baseId: reconocerIngrediente(texto, catalogo),
        ),
    ],
    pasos: conGuion ? (guion?.pasosPlanos ?? pasosAmpliados) : s.pasos,
    guion: guion,
    temporada: temporadaSugerida(s.titulo, s.ingredientes),
    foto: fotoSemilla(s.titulo),
    estilo: s.estilo == null
        ? facetasSemilla[s.titulo]?.$1
        : Estilo.values.byName(s.estilo!),
    tecnica: s.tecnica == null
        ? facetasSemilla[s.titulo]?.$2
        : Tecnica.values.byName(s.tecnica!),
    formato: s.formato == null
        ? facetasSemilla[s.titulo]?.$3
        : Formato.values.byName(s.formato!),
    cultura: Cultura.values.byName(_culturaAnterior[s.titulo] ?? s.cultura),
    coste: Coste.values.byName(_costeAnterior[s.titulo] ?? s.coste),
    aptaDesayuno: s.aptaDesayuno,
    alias: aliasDe(s.titulo),
  );
}

/// Deduce las dietas que cumple una receta.
///
/// Args:
///   alergenos: alérgenos de la receta.
///   carne: `''` sin carne, `carne` sin cerdo o `cerdo`.
///
/// Returns:
///   Las dietas cumplidas.
Set<TipoDieta> dietasDeducidas(Set<Alergeno> alergenos, String carne) {
  const animalesMar = {
    Alergeno.pescado,
    Alergeno.crustaceos,
    Alergeno.moluscos,
  };
  final vegetariana =
      carne.isEmpty && alergenos.intersection(animalesMar).isEmpty;
  return {
    if (vegetariana) TipoDieta.vegetariana,
    if (vegetariana &&
        !alergenos.contains(Alergeno.huevo) &&
        !alergenos.contains(Alergeno.lacteos))
      TipoDieta.vegana,
    if (carne != 'cerdo') TipoDieta.sinCerdo,
    if (!alergenos.contains(Alergeno.gluten)) TipoDieta.sinGluten,
    if (!alergenos.contains(Alergeno.lacteos)) TipoDieta.sinLactosa,
  };
}

/// Indica si alguna línea contiene alguna de las palabras, enteras.
bool _algunaPalabra(List<String> lineas, List<String> palabras) {
  final textos = [for (final l in lineas) normalizar(l)];
  return palabras.any(
    (p) => textos.any(
      (t) =>
          RegExp('(^|[^a-zñ])${RegExp.escape(normalizar(p))}s?(\$|[^a-zñ])')
              .hasMatch(t),
    ),
  );
}

/// Cultura de las recetas de serie anteriores a la ampliación, cuando no
/// es la española por defecto.
const _culturaAnterior = <String, String>{
  'Fajitas de pollo': 'mexico',
  'Cuscús con verduras': 'marroqui',
  'Hummus con crudités': 'mediterranea',
  'Falafel con salsa de yogur': 'mediterranea',
  'Wok de verduras y tofu': 'internacional',
  'Tofu salteado con brócoli': 'internacional',
  'Arroz tres delicias': 'internacional',
  'Risotto de champiñones': 'italia',
  'Pizza casera de verduras': 'italia',
  'Lasaña de carne': 'italia',
  'Macarrones con tomate': 'italia',
  'Espaguetis a la boloñesa': 'italia',
  'Espaguetis carbonara': 'italia',
  'Pasta con verduras': 'italia',
  'Macarrones gratinados con atún': 'italia',
  'Macarrones con chorizo': 'italia',
  'Espaguetis con almejas': 'italia',
  'Ensalada de pasta': 'italia',
  'Tallarines con gambas y ajo': 'italia',
  'Pasta al pesto': 'italia',
  'Canelones de pollo': 'italia',
  'Quiche de verduras': 'internacional',
  'Vichyssoise': 'internacional',
  'Pavo al curry con arroz': 'internacional',
};

/// Coste de las recetas de serie anteriores a la ampliación, cuando no
/// es el medio por defecto: despensa, verdura, huevo y pasta salen
/// baratos; pescado, marisco y ternera, caros. Sin esto todo era
/// «medio» y el presupuesto ajustado castigaba la cocina española de
/// diario frente a la ampliación.
const _costeAnterior = <String, String>{
  'Lentejas estofadas': 'barato',
  'Garbanzos con espinacas': 'barato',
  'Alubias blancas con verduras': 'barato',
  'Judías pintas con arroz': 'barato',
  'Potaje de garbanzos con calabaza': 'barato',
  'Alubias rojas con verduras': 'barato',
  'Ensalada de lentejas': 'barato',
  'Ensalada de garbanzos': 'barato',
  'Hummus con crudités': 'barato',
  'Macarrones con tomate': 'barato',
  'Pasta con verduras': 'barato',
  'Tortilla de patatas': 'barato',
  'Sopa castellana': 'barato',
  'Crema de verduras': 'barato',
  'Judías verdes con patata': 'barato',
  'Repollo rehogado con patatas': 'barato',
  'Arroz con verduras y huevo': 'barato',
  'Ensalada de arroz': 'barato',
  'Huevos rellenos': 'barato',
  'Boniato asado con verduras': 'barato',
  'Escalivada': 'barato',
  'Crema de calabacín': 'barato',
  'Crema de calabaza': 'barato',
  'Crema de puerros': 'barato',
  'Crema de zanahoria y jengibre': 'barato',
  'Espinacas a la catalana': 'barato',
  'Tortilla de calabacín': 'barato',
  'Tortilla de espinacas': 'barato',
  'Champiñones al ajillo': 'barato',
  'Gazpacho andaluz': 'barato',
  'Salmorejo': 'barato',
  'Pisto con huevo': 'barato',
  'Menestra de verduras': 'barato',
  'Ensalada de patata': 'barato',
  'Ensalada mixta': 'barato',
  'Arroz a la cubana': 'barato',
  'Cuscús con verduras': 'barato',
  'Sopa de fideos con pollo': 'barato',
  'Caldo de pollo con fideos': 'barato',
  'Espaguetis carbonara': 'barato',
  'Macarrones con chorizo': 'barato',
  'Lentejas con chorizo': 'barato',
  'Pollo al ajillo': 'barato',
  'Huevos rotos con jamón': 'barato',
  'Cordero asado': 'caro',
  'Pulpo a la gallega': 'caro',
  'Rape en salsa marinera': 'caro',
  'Arroz caldoso de marisco': 'caro',
  'Garbanzos con langostinos': 'caro',
  'Salmón al horno con verduras': 'caro',
  'Salmón a la plancha con ensalada': 'caro',
  'Dorada a la espalda': 'caro',
  'Carrillada en salsa': 'caro',
  'Cocido madrileño': 'caro',
  'Fabada asturiana': 'caro',
  'Lasaña de carne': 'caro',
  'Fideuá': 'caro',
  'Sopa de pescado': 'caro',
  'Ternera guisada con patatas': 'caro',
  'Estofado de ternera con guisantes': 'caro',
  'Calamares en su tinta': 'caro',
  'Trucha a la navarra': 'caro',
  'Sepia con guisantes': 'caro',
  'Arroz negro': 'caro',
  'Pechugas de pollo rellenas': 'caro',
  'Espaguetis con almejas': 'caro',
  'Atún encebollado': 'caro',
};
