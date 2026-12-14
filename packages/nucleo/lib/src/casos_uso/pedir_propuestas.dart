import '../aprendizaje/aprendizaje.dart';
import '../aprendizaje/despensa_probable.dart';
import '../aprendizaje/senal.dart';
import '../dominio/comensal.dart';
import '../dominio/comida.dart';
import '../dominio/dia.dart';
import '../dominio/dieta.dart';
import '../dominio/error_dominio.dart';
import '../dominio/facetas.dart';
import '../dominio/guion.dart';
import '../dominio/momento.dart';
import '../dominio/patron.dart';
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
  ///   momento: comida o cena; por defecto, según la hora (franjas 04:00-18:30 comida, 18:30-04:00 cena).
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
    List<DietaPropia> dietasPropias = const [],
    Map<int, PatronAlimentario> patronesPorComensal = const {},
    PresupuestoCompra presupuesto = PresupuestoCompra.normal,
    bool sinHorno = false,
    Map<int, (double, String)> ajustesContados = const {},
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
      dietasPropias: dietasPropias,
      presupuesto: presupuesto,
      sinHorno: sinHorno,
      ajustesContados: ajustesContados,
      dietasExigidas: {
        for (final c in presentesMotor) ?patronesPorComensal[c.id]?.dieta,
      },
    );
    final comunesTodos = proponer(entradaPara(quienes), pesos: pesos);
    // Común + aparte grande: las ideas principales son las del resto de
    // la familia. Si ninguna de las tres vale para un comensal por su
    // alergia o su decisión estricta, ese comensal no se queda mirando:
    // tiene su apartado «Para [nombre], un plato aparte» con sus tres
    // opciones. Si un plato vale para dos excluidos, comparten apartado
    // («Para [A] y [B], un plato aparte»), priorizado sobre dar tres
    // ideas a cada uno. Y si entre las principales hay una que gusta y
    // podrían comer todos, va la primera y destacada.
    bool restringido(Comensal c) =>
        esCasoEspecial(c, hoy) ||
        dietasPropias.any((d) => d.comensalId == c.id) ||
        patronesPorComensal[c.id]?.dieta != null;
    final restringidos = quienes.where(restringido).toList();
    final resto = quienes.where((c) => !restringido(c)).toList();
    var resultado = comunesTodos;
    if (restringidos.isNotEmpty && resto.isNotEmpty) {
      final principales = proponer(entradaPara(resto), pesos: pesos);
      if (principales.propuestas.isNotEmpty) {
        final excluidos = [
          for (final c in restringidos)
            if (!principales.propuestas.any(
              (p) => esSeguraPara(
                p.receta,
                [c],
                hoy,
                dietasPropias: dietasPropias,
                patronesPorComensal: patronesPorComensal,
              ),
            ))
              c,
        ];
        final apartes = _apartados(
          excluidos,
          entradaPara,
          principales.propuestas.map((p) => p.receta.id).toSet(),
        );
        // Destacada para todos: gusta y la pueden comer todos.
        Propuesta? destacada;
        for (final p in principales.propuestas) {
          final gusta = p.motivos.any((m) => m is LeGusta || m is LeToca);
          if (gusta &&
              esSeguraPara(
                p.receta,
                quienes,
                hoy,
                dietasPropias: dietasPropias,
                patronesPorComensal: patronesPorComensal,
              )) {
            destacada = p;
            break;
          }
        }
        resultado = ResultadoPropuestas(
          propuestas: [
            ?destacada,
            for (final p in principales.propuestas)
              if (p != destacada) p,
          ],
          descartes: principales.descartes,
          apartes: apartes,
          // Quien encaja en la común se nombra junto a ella: «Para
          // Celiaca: puede comer …», sin apartado duplicado.
          encajanEnComun: [
            for (final c in restringidos)
              if (!excluidos.contains(c))
                EncajaEnComun(
                  nombre: c.nombre,
                  titulos: [
                    for (final p in principales.propuestas)
                      if (esSeguraPara(
                        p.receta,
                        [c],
                        hoy,
                        dietasPropias: dietasPropias,
                        patronesPorComensal: patronesPorComensal,
                      ))
                        p.receta.titulo,
                  ],
                ),
          ],
          destacadaParaTodosId: destacada?.receta.id,
        );
      }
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

  /// Apartados de plato aparte para los excluidos de las principales.
  ///
  /// Se busca primero el grupo más grande que puede compartir plato
  /// (priorizar la combinación), y así hasta que nadie queda fuera.
  /// Cada apartado lleva hasta tres opciones, distintas de las
  /// principales y, si se puede, de los demás apartados.
  ///
  /// Args:
  ///   excluidos: comensales para quienes ninguna principal vale.
  ///   entradaPara: entrada del motor para un grupo de comensales.
  ///   principalesIds: recetas ya enseñadas como principales.
  ///
  /// Returns:
  ///   Los apartados, en orden de grupo mayor a menor.
  List<PlatoAparte> _apartados(
    List<Comensal> excluidos,
    EntradaMotor Function(List<Comensal>) entradaPara,
    Set<int> principalesIds,
  ) {
    final apartes = <PlatoAparte>[];
    final usadas = {...principalesIds};
    var restantes = [...excluidos];
    while (restantes.isNotEmpty) {
      PlatoAparte? mejor;
      // Grupo más grande primero: compartir plato manda.
      for (
        var tamano = restantes.length;
        tamano >= 1 && mejor == null;
        tamano--
      ) {
        for (final grupo in _combinaciones(restantes, tamano)) {
          final opciones =
              proponer(entradaPara(grupo), pesos: pesos, cuantas: 6).propuestas
                  .where((p) => !usadas.contains(p.receta.id))
                  .take(3)
                  .toList();
          if (opciones.isEmpty) continue;
          mejor = PlatoAparte(
            comensalesIds: [for (final c in grupo) c.id],
            nombres: [for (final c in grupo) c.nombre],
            propuestas: opciones,
          );
          break;
        }
      }
      if (mejor == null) break;
      apartes.add(mejor);
      usadas.addAll(mejor.propuestas.map((p) => p.receta.id));
      final cubiertos = mejor.comensalesIds.toSet();
      restantes = [
        for (final c in restantes)
          if (!cubiertos.contains(c.id)) c,
      ];
    }
    return apartes;
  }

  /// Combinaciones de [tamano] comensales, en orden de la lista.
  static List<List<Comensal>> _combinaciones(List<Comensal> lista, int tamano) {
    if (tamano == 0) return [[]];
    if (lista.length < tamano) return [];
    return [
      for (var i = 0; i <= lista.length - tamano; i++)
        for (final resto in _combinaciones(lista.sublist(i + 1), tamano - 1))
          [lista[i], ...resto],
    ];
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
