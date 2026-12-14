import 'package:nucleo/nucleo.dart';

/// Reloj que siempre devuelve la misma hora.
class RelojFijo implements Reloj {
  RelojFijo(this.valor);

  DateTime valor;

  @override
  DateTime ahora() => valor;
}

/// Repositorios en memoria para probar los casos de uso.
class MemoriaComensales implements RepositorioComensales {
  final Map<int, Comensal> datos = {};

  @override
  Future<Comensal> guardar(Comensal comensal) async {
    final id = comensal.id == 0 ? datos.length + 1 : comensal.id;
    return datos[id] = comensal.copiar(id: id);
  }

  @override
  Future<List<Comensal>> todos({bool soloActivos = true}) async =>
      datos.values.where((c) => !soloActivos || c.activo).toList();
}

class MemoriaRecetas implements RepositorioRecetas {
  final Map<int, Receta> datos = {};
  final List<IngredienteBase> catalogo = [];

  @override
  Future<Receta> guardar(Receta receta) async {
    final id = receta.id == 0 ? datos.length + 1 : receta.id;
    return datos[id] = receta.copiar(id: id);
  }

  @override
  Future<List<IngredienteBase>> ingredientesBase() async => catalogo;

  @override
  Future<Receta?> porId(int id) async => datos[id];

  @override
  Future<Receta?> porUrl(String url) async =>
      datos.values.where((r) => r.urlOrigen == url).firstOrNull;

  @override
  Future<List<Receta>> todas({bool conArchivadas = false}) async =>
      datos.values.where((r) => conArchivadas || !r.archivada).toList();
}

class MemoriaGustos implements RepositorioGustos {
  final Map<(int, int), GustoReceta> recetas = {};
  final Map<(int, int), GustoIngrediente> ingredientes = {};

  @override
  Future<void> fijarPorIngrediente(
    int comensalId,
    int baseId,
    GustoIngrediente? gusto,
  ) async {
    gusto == null
        ? ingredientes.remove((comensalId, baseId))
        : ingredientes[(comensalId, baseId)] = gusto;
  }

  @override
  Future<void> fijarPorReceta(
    int comensalId,
    int recetaId,
    GustoReceta? gusto,
  ) async {
    gusto == null
        ? recetas.remove((comensalId, recetaId))
        : recetas[(comensalId, recetaId)] = gusto;
  }

  @override
  Future<Map<(int, int), GustoIngrediente>> porIngrediente() async =>
      ingredientes;

  @override
  Future<Map<(int, int), GustoReceta>> porReceta() async => recetas;
}

class MemoriaComidas implements RepositorioComidas {
  final List<Comida> datos = [];
  final List<DiaEspecial> especiales = [];

  @override
  Future<List<DiaEspecial>> diasEspecialesDesde(Dia desde) async =>
      especiales.where((e) => e.dia.compareTo(desde) >= 0).toList();

  @override
  Future<Comida?> en(Dia dia, Momento momento) async =>
      datos.where((c) => c.dia == dia && c.momento == momento).firstOrNull;

  @override
  Future<List<Comida>> entre(Dia desde, Dia hasta) async => datos
      .where((c) => c.dia.compareTo(desde) >= 0 && c.dia.compareTo(hasta) <= 0)
      .toList();

  @override
  Future<void> guardar(Comida comida) async {
    datos
      ..removeWhere((c) => c.dia == comida.dia && c.momento == comida.momento)
      ..add(comida);
  }

  @override
  Future<void> anadir(Comida comida) async {
    datos
      ..removeWhere(
        (c) =>
            c.dia == comida.dia &&
            c.momento == comida.momento &&
            c.recetaId == comida.recetaId,
      )
      ..add(comida);
  }

  @override
  Future<void> borrarPlato(Dia dia, Momento momento, int recetaId) async =>
      datos.removeWhere(
        (c) => c.dia == dia && c.momento == momento && c.recetaId == recetaId,
      );

  @override
  Future<void> borrar(Dia dia, Momento momento) async =>
      datos.removeWhere((c) => c.dia == dia && c.momento == momento);

  @override
  Future<void> borrarDiaEspecial(Dia dia, Momento? momento) async =>
      especiales.removeWhere((e) => e.dia == dia && e.momento == momento);

  @override
  Future<void> guardarDiaEspecial(DiaEspecial dia) async {
    especiales
      ..removeWhere((e) => e.dia == dia.dia && e.momento == dia.momento)
      ..add(dia);
  }

  @override
  Future<Map<int, Dia>> ultimaVezPorReceta() async {
    final ultima = <int, Dia>{};
    for (final c in datos) {
      final previa = ultima[c.recetaId];
      if (previa == null || c.dia.compareTo(previa) > 0) {
        ultima[c.recetaId] = c.dia;
      }
    }
    return ultima;
  }
}

/// Receta mínima para pruebas.
Receta receta(
  int id, {
  GrupoPlato grupo = GrupoPlato.otro,
  int minutos = 30,
  Set<Alergeno> alergenos = const {},
  bool revisados = true,
  Set<TipoDieta> dietas = const {},
  List<LineaIngrediente> ingredientes = const [],
  bool comida = true,
  bool cena = true,
  bool archivada = false,
}) => Receta(
  id: id,
  titulo: 'Receta $id',
  grupo: grupo,
  minutos: minutos,
  raciones: 4,
  alergenos: alergenos,
  alergenosRevisados: revisados,
  dietasQueCumple: dietas,
  ingredientes: ingredientes,
  aptaComida: comida,
  aptaCena: cena,
  archivada: archivada,
);

class MemoriaDespensa implements RepositorioDespensa {
  final Map<int, ArticuloDespensa> datos = {};

  @override
  Future<void> fijar(Iterable<ArticuloDespensa> articulos) async {
    for (final a in articulos) {
      datos[a.baseId] = a;
    }
  }

  @override
  Future<void> olvidar(int baseId) async => datos.remove(baseId);

  @override
  Future<List<ArticuloDespensa>> todo() async => datos.values.toList();
}

class MemoriaSenales implements RepositorioSenales {
  @override
  Future<void> borrarHoyNo(int recetaId, Dia dia) async => datos.removeWhere(
    (s) =>
        s.recetaId == recetaId && s.fecha == dia && s.tipo == TipoSenal.hoyNo,
  );

  final List<Senal> datos = [];
  final List<PropuestaMostrada> vistas = [];

  @override
  Future<void> anotar(Iterable<Senal> senales) async => datos.addAll(senales);

  @override
  Future<void> anotarMostradas(Iterable<PropuestaMostrada> mostradas) async {
    for (final m in mostradas) {
      vistas.add(
        PropuestaMostrada(
          id: vistas.length + 1,
          dia: m.dia,
          momento: m.momento,
          recetaId: m.recetaId,
          posicion: m.posicion,
          ronda: m.ronda,
          paraProbar: m.paraProbar,
          cansancio: m.cansancio,
          elegida: m.elegida,
        ),
      );
    }
  }

  @override
  Future<bool> marcarElegida(Dia dia, Momento momento, int recetaId) async {
    final i = vistas.lastIndexWhere(
      (m) => m.dia == dia && m.momento == momento && m.recetaId == recetaId,
    );
    if (i < 0) return false;
    final m = vistas[i];
    vistas[i] = PropuestaMostrada(
      id: m.id,
      dia: m.dia,
      momento: m.momento,
      recetaId: m.recetaId,
      posicion: m.posicion,
      ronda: m.ronda,
      paraProbar: m.paraProbar,
      cansancio: m.cansancio,
      elegida: true,
    );
    return true;
  }

  @override
  Future<List<PropuestaMostrada>> mostradas({required Dia desde}) async =>
      vistas.where((m) => m.dia.compareTo(desde) >= 0).toList();

  @override
  Future<List<Senal>> senales({required Dia desde}) async =>
      datos.where((s) => s.fecha.compareTo(desde) >= 0).toList();
}

class MemoriaRestos implements RepositorioRestos {
  final List<Resto> datos = [];

  @override
  Future<void> anotarSobra(
    int recetaId,
    Dia dia,
    CantidadResto cantidad, {
    bool buscado = false,
  }) async {}

  @override
  Future<Resto> guardar(Resto resto) async {
    datos.add(resto);
    return resto;
  }

  @override
  Future<List<bool>> sobrasDe(int recetaId) async => const [];

  @override
  Future<List<Resto>> todos() async => datos;
}
