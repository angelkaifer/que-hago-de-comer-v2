import '../aprendizaje/aprendizaje.dart';
import '../aprendizaje/despensa_probable.dart';
import '../aprendizaje/senal.dart';
import '../dominio/dia.dart';
import '../dominio/error_dominio.dart';
import '../dominio/guion.dart';
import '../dominio/momento.dart';
import '../dominio/restos.dart';
import '../motor/motor_propuestas.dart';
import '../motor/pesos.dart';
import '../motor/propuesta.dart';
import '../puertos/reloj.dart';
import '../puertos/repositorios.dart';

/// Reúne los datos y pide al motor las propuestas del momento.
class PedirPropuestas {
  /// Crea el caso de uso con sus dependencias.
  const PedirPropuestas({
    required this.reloj,
    required this.comensales,
    required this.recetas,
    required this.gustos,
    required this.comidas,
    this.senales,
    this.despensa,
    this.restos,
    this.pesos = Pesos.porDefecto,
  });

  /// Días de historial que se usan para aprender.
  static const diasAprendizaje = 365;

  /// Veces que se enseña una receta sin elegirla antes de contar «pasada».
  static const vecesPasada = 3;

  /// Hora actual.
  final Reloj reloj;

  /// Comensales.
  final RepositorioComensales comensales;

  /// Recetas e ingredientes.
  final RepositorioRecetas recetas;

  /// Gustos.
  final RepositorioGustos gustos;

  /// Historial y días especiales.
  final RepositorioComidas comidas;

  /// Señales y propuestas enseñadas; sin ellas no se aprende.
  final RepositorioSenales? senales;

  /// Despensa; sin datos no cuenta.
  final RepositorioDespensa? despensa;

  /// Restos en la nevera.
  final RepositorioRestos? restos;

  /// Pesos de puntuación.
  final Pesos pesos;

  /// Calcula las propuestas.
  ///
  /// Args:
  ///   presentes: ids de quienes comen; al menos uno.
  ///   momento: comida o cena; por defecto, según la hora (corte 17:00).
  ///   minutosMaximos: tiempo disponible, o null sin límite.
  ///   yaMostradas: recetas ya enseñadas («otras tres»).
  ///   nivelCocinero: nivel de quien cocina, si se sabe.
  ///   sorprendeme: se pidió una novedad expresamente.
  ///
  /// Returns:
  ///   Hasta tres propuestas y los descartes por filtro.
  ///
  /// Throws:
  ///   ErrorDominio: si no hay nadie presente o algún id no existe.
  Future<ResultadoPropuestas> call({
    required Set<int> presentes,
    Momento? momento,
    int? minutosMaximos,
    Set<int> yaMostradas = const {},
    NivelCocina? nivelCocinero,
    bool sorprendeme = false,
  }) async {
    exigir(presentes.isNotEmpty, 'Indica quién come.');
    final ahora = reloj.ahora();
    final hoy = Dia.de(ahora);
    final todos = await comensales.todos(soloActivos: false);
    final quienes = todos.where((c) => presentes.contains(c.id)).toList();
    exigir(
      quienes.length == presentes.length,
      'Hay comensales que no existen.',
    );
    final cuando = momento ?? Momento.para(ahora);
    final todas = await recetas.todas();
    final gustosReceta = await gustos.porReceta();
    final desdeAprender = hoy.sumar(-diasAprendizaje);
    final repoSenales = senales;
    final mostradasAntes = repoSenales == null
        ? const <PropuestaMostrada>[]
        : await repoSenales.mostradas(desde: desdeAprender);
    final aprendizaje = repoSenales == null
        ? null
        : prepararAprendizaje(
            senales: await repoSenales.senales(desde: desdeAprender),
            gustos: gustosReceta,
            recetas: todas,
            comensales: [for (final c in todos) c.id],
            comidas: await comidas.entre(desdeAprender, hoy),
            mostradas: mostradasAntes,
            hoy: hoy,
            sorprendeme: sorprendeme,
          );
    final articulos = await despensa?.todo() ?? const [];
    final catalogo = await recetas.ingredientesBase();
    final desde = hoy.sumar(-pesos.diasGrupoRepetido);
    final entrada = EntradaMotor(
      dia: hoy,
      momento: cuando,
      presentes: quienes,
      recetas: todas,
      historial: await comidas.entre(desde, hoy),
      ultimaVez: await comidas.ultimaVezPorReceta(),
      gustosReceta: gustosReceta,
      gustosIngrediente: await gustos.porIngrediente(),
      ingredientesBase: catalogo,
      diasEspeciales: await comidas.diasEspecialesDesde(hoy),
      minutosMaximos: minutosMaximos,
      yaMostradas: yaMostradas,
      aprendizaje: aprendizaje,
      conResto: {
        for (final r in await restos?.todos() ?? const <Resto>[])
          if (r.estado == EstadoResto.pendiente) r.recetaId,
      },
      despensa: articulos.isEmpty
          ? null
          : DespensaProbable(
              articulos: articulos,
              catalogo: catalogo,
              hoy: hoy,
            ),
      nivelCocinero: nivelCocinero,
    );
    final resultado = proponer(entrada, pesos: pesos);
    if (repoSenales != null) {
      await _anotarRonda(
        repoSenales,
        resultado,
        mostradasAntes,
        dia: hoy,
        momento: cuando,
        ronda: yaMostradas.length ~/ 3 + 1,
        cansancio: aprendizaje?.cansancio ?? 0,
        presentes: presentes,
      );
    }
    return resultado;
  }

  /// Guarda lo enseñado y deja «pasada» a lo que se enseña mucho sin elegir.
  ///
  /// Solo cuenta lo enseñado en los últimos 30 días y no elegido; al llegar a
  /// [vecesPasada] se anota una vez. Que se enseñe no es una opinión: solo la
  /// repetición sin elegir dice algo, y poco.
  Future<void> _anotarRonda(
    RepositorioSenales repo,
    ResultadoPropuestas resultado,
    List<PropuestaMostrada> antes, {
    required Dia dia,
    required Momento momento,
    required int ronda,
    required double cansancio,
    required Set<int> presentes,
  }) async {
    final props = resultado.propuestas;
    if (props.isEmpty) return;
    await repo.anotarMostradas([
      for (var i = 0; i < props.length; i++)
        PropuestaMostrada(
          dia: dia,
          momento: momento,
          recetaId: props[i].receta.id,
          posicion: i + 1,
          ronda: ronda,
          paraProbar: props[i].paraProbar,
          cansancio: cansancio,
        ),
    ]);
    final desde = dia.sumar(-30);
    final pasadas = <int>[];
    for (final p in props) {
      final id = p.receta.id;
      final previas = antes.where(
        (m) => m.recetaId == id && m.dia.compareTo(desde) >= 0,
      );
      if (previas.any((m) => m.elegida)) continue;
      if (previas.length + 1 == vecesPasada) pasadas.add(id);
    }
    await repo.anotar([
      for (final id in pasadas)
        for (final c in presentes)
          Senal(
            comensalId: c,
            recetaId: id,
            tipo: TipoSenal.pasada,
            fecha: dia,
          ),
    ]);
  }
}
