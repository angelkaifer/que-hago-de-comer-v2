import '../aprendizaje/aprendizaje.dart';
import '../aprendizaje/despensa_probable.dart';
import '../aprendizaje/senal.dart';
import '../dominio/comensal.dart';
import '../dominio/comida.dart';
import '../dominio/dia.dart';
import '../dominio/dieta.dart';
import '../dominio/error_dominio.dart';
import '../dominio/guion.dart';
import '../dominio/momento.dart';
import '../dominio/restos.dart';
import '../menu/menu.dart';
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
    final senalesAprender = repoSenales == null
        ? null
        : await repoSenales.senales(desde: desdeAprender);
    final comidasAprender = repoSenales == null
        ? const <Comida>[]
        : await comidas.entre(desdeAprender, hoy);
    // El aprendizaje se calcula para quien come en cada entrada: la
    // común del resto no debe arrastrar los gustos de quien tiene plato
    // aparte, ni el aparte los del resto.
    final aprendizajePorGrupo = <String, Aprendizaje?>{};
    Aprendizaje? aprendizajePara(List<Comensal> presentesMotor) {
      if (senalesAprender == null) return null;
      final clave = [for (final c in presentesMotor) c.id].join(',');
      return aprendizajePorGrupo.putIfAbsent(
        clave,
        () => prepararAprendizaje(
          senales: senalesAprender,
          gustos: gustosReceta,
          recetas: todas,
          comensales: [for (final c in presentesMotor) c.id],
          comidas: comidasAprender,
          mostradas: mostradasAntes,
          hoy: hoy,
          sorprendeme: sorprendeme,
        ),
      );
    }

    final articulos = await despensa?.todo() ?? const [];
    final catalogo = await recetas.ingredientesBase();
    final desde = hoy.sumar(-pesos.diasGrupoRepetido);
    final historial = await comidas.entre(desde, hoy);
    final ultimaVez = await comidas.ultimaVezPorReceta();
    final gustosIngrediente = await gustos.porIngrediente();
    final diasEspeciales = await comidas.diasEspecialesDesde(hoy);
    final conResto = {
      for (final r in await restos?.todos() ?? const <Resto>[])
        if (r.estado == EstadoResto.pendiente) r.recetaId,
    };
    EntradaMotor entradaPara(List<Comensal> presentesMotor) => EntradaMotor(
      dia: hoy,
      momento: cuando,
      presentes: presentesMotor,
      recetas: todas,
      historial: historial,
      ultimaVez: ultimaVez,
      gustosReceta: gustosReceta,
      gustosIngrediente: gustosIngrediente,
      ingredientesBase: catalogo,
      diasEspeciales: diasEspeciales,
      minutosMaximos: minutosMaximos,
      yaMostradas: yaMostradas,
      aprendizaje: aprendizajePara(presentesMotor),
      conResto: conResto,
      despensa: articulos.isEmpty
          ? null
          : DespensaProbable(
              articulos: articulos,
              catalogo: catalogo,
              hoy: hoy,
            ),
      nivelCocinero: nivelCocinero,
    );
    var resultado = proponer(entradaPara(quienes), pesos: pesos);
    // Común + aparte: si la recomendación del resto de la familia no le
    // encaja a alguien por su alergia o su restricción estricta, la
    // común pasa a ser la del resto y a esa persona se le propone un
    // plato aparte, seguro para ella según lo apuntado. Si lo del
    // resto también le vale, la común de todos basta y no hay aparte.
    final aparte = _platoAparte(quienes, entradaPara, hoy);
    if (aparte != null) {
      resultado = ResultadoPropuestas(
        propuestas: aparte.$2,
        descartes: resultado.descartes,
        aparte: aparte.$1,
      );
    }
    if (repoSenales != null) {
      await _anotarRonda(
        repoSenales,
        resultado,
        mostradasAntes,
        dia: hoy,
        momento: cuando,
        ronda: yaMostradas.length ~/ 3 + 1,
        cansancio: aprendizajePara(quienes)?.cansancio ?? 0,
        presentes: presentes,
      );
    }
    return resultado;
  }

  /// Común del resto + plato aparte para quien no encaja en ella.
  ///
  /// Returns:
  ///   El plato aparte y las propuestas comunes del resto, o null si la
  ///   recomendación común de todos ya encaja a toda la familia.
  (PlatoAparte, List<Propuesta>)? _platoAparte(
    List<Comensal> quienes,
    EntradaMotor Function(List<Comensal>) entradaPara,
    Dia hoy,
  ) {
    if (quienes.length < 2) return null;
    bool restringido(Comensal c) =>
        c.tieneAlergias ||
        c.dietas.any(
          (d) => d.flexibilidad == Flexibilidad.estricta && d.vigenteEn(hoy),
        );
    final candidatos = quienes.where(restringido).toList()
      ..sort(
        (a, b) => (b.alergenos.length + b.dietas.length).compareTo(
          a.alergenos.length + a.dietas.length,
        ),
      );
    for (final c in candidatos) {
      final resto = [
        for (final otro in quienes)
          if (otro.id != c.id) otro,
      ];
      final comunResto = proponer(entradaPara(resto), pesos: pesos);
      if (comunResto.propuestas.isEmpty) continue;
      // Si todo lo del resto también le vale a esta persona, encaja en
      // la común y no necesita plato aparte.
      final noEncaja = comunResto.propuestas.any(
        (p) => !esSeguraPara(p.receta, [c], hoy),
      );
      if (!noEncaja) continue;
      final solo = proponer(entradaPara([c]), pesos: pesos, cuantas: 3);
      final comunes = {for (final p in comunResto.propuestas) p.receta.id};
      final propuesta = solo.propuestas
          .where((p) => !comunes.contains(p.receta.id))
          .firstOrNull;
      if (propuesta == null) continue;
      return (
        PlatoAparte(comensalId: c.id, nombre: c.nombre, propuesta: propuesta),
        comunResto.propuestas,
      );
    }
    return null;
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
