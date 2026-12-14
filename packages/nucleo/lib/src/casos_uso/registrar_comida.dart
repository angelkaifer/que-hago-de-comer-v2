import '../aprendizaje/senal.dart';
import '../dominio/comida.dart';
import '../dominio/dia.dart';
import '../dominio/dieta.dart';
import '../dominio/error_dominio.dart';
import '../dominio/momento.dart';
import '../puertos/repositorios.dart';

/// Apunta lo que se come (R6), o lo cambia ese mismo día.
class RegistrarComida {
  /// Crea el caso de uso.
  const RegistrarComida({
    required this.comensales,
    required this.recetas,
    required this.comidas,
    this.senales,
  });

  /// Comensales.
  final RepositorioComensales comensales;

  /// Recetas.
  final RepositorioRecetas recetas;

  /// Historial.
  final RepositorioComidas comidas;

  /// Señales de gusto; sin ellas no se aprende del apunte.
  final RepositorioSenales? senales;

  /// Apunta la receta elegida para un día y momento.
  ///
  /// Si ya había una comida apuntada, se sustituye. La receta nunca puede
  /// contener un alérgeno de quien come ni tener alérgenos sin revisar si
  /// alguien tiene alergias, y debe cumplir las dietas estrictas de los
  /// presentes. Por eso, con una dieta estricta solo se puede cambiar por
  /// recetas que la cumplan.
  ///
  /// Con señales, elegir algo enseñado deja «elegida»; apuntar algo que no
  /// se propuso deja «pedida» (alguien lo quería), y cambiar lo apuntado ese
  /// día deja «cambiada» en lo anterior. Apuntar no supone que se cocine.
  ///
  /// Args:
  ///   dia: día de la comida.
  ///   momento: comida o cena.
  ///   recetaId: receta elegida.
  ///   presentes: ids de quienes comen.
  ///
  /// Returns:
  ///   La comida que había antes en ese hueco, o null; sirve para deshacer.
  ///
  /// Throws:
  ///   ErrorDominio: si la receta no existe o no es segura para los presentes.
  Future<Comida?> call({
    required Dia dia,
    required Momento momento,
    required int recetaId,
    required Set<int> presentes,
  }) async {
    final receta = await recetas.porId(recetaId);
    exigir(receta != null, 'La receta no existe.');
    final quienes = (await comensales.todos(soloActivos: false))
        .where((c) => presentes.contains(c.id))
        .toList();
    exigir(
      quienes.length == presentes.length,
      'Hay comensales que no existen.',
    );
    for (final c in quienes) {
      final comunes = c.alergenos.intersection(receta!.alergenos);
      exigir(
        comunes.isEmpty,
        '${c.nombre} es alérgico a ${comunes.map((a) => a.etiqueta).join(', ')}.',
      );
      exigir(
        receta.alergenosRevisados || !c.tieneAlergias,
        'Revisa los alérgenos de la receta antes de cocinarla para ${c.nombre}.',
      );
      for (final d in c.dietas.where((d) => d.vigenteEn(dia))) {
        exigir(
          d.flexibilidad != Flexibilidad.estricta ||
              receta.dietasQueCumple.contains(d.tipo),
          'La receta no cumple la dieta ${d.tipo.etiqueta.toLowerCase()} de '
          '${c.nombre}.',
        );
      }
    }
    final previa = await comidas.en(dia, momento);
    // Cambiar el común sustituye el común anterior, pero no borra
    // el plato aparte de quien no podía comerlo: conviven en el
    // historial. El aparte es el plato cuyos comensales no se
    // solapan con los de este apunte.
    if (previa != null &&
        previa.recetaId != recetaId &&
        previa.comensales.intersection(presentes).isNotEmpty) {
      await comidas.borrarPlato(dia, momento, previa.recetaId);
    }
    await comidas.anadir(
      Comida(
        dia: dia,
        momento: momento,
        recetaId: recetaId,
        comensales: presentes,
      ),
    );
    final repo = senales;
    if (repo != null && previa?.recetaId != recetaId) {
      final propuesta = await repo.marcarElegida(dia, momento, recetaId);
      Senal senal(int c, int r, TipoSenal t) =>
          Senal(comensalId: c, recetaId: r, tipo: t, fecha: dia);
      await repo.anotar([
        if (previa != null)
          for (final c in previa.comensales)
            senal(c, previa.recetaId, TipoSenal.cambiada),
        for (final c in presentes)
          senal(c, recetaId, propuesta ? TipoSenal.elegida : TipoSenal.pedida),
      ]);
    }
    return previa;
  }
}

/// Deshace el último apunte de un hueco y deja lo que había antes.
class DeshacerComida {
  /// Crea el caso de uso.
  const DeshacerComida(this.comidas);

  /// Historial.
  final RepositorioComidas comidas;

  /// Restaura el hueco.
  ///
  /// Args:
  ///   dia: día de la comida.
  ///   momento: comida o cena.
  ///   previa: lo que devolvió [RegistrarComida]; null deja el hueco vacío.
  Future<void> call(Dia dia, Momento momento, Comida? previa) =>
      previa == null ? comidas.borrar(dia, momento) : comidas.guardar(previa);
}

/// Gestos sueltos que enseñan algo sobre los gustos.
class AnotarGesto {
  /// Crea el caso de uso.
  const AnotarGesto(this.senales);

  /// Señales de gusto.
  final RepositorioSenales senales;

  /// «Hoy no»: no apetece ahora; aparta la receta unos días sin cambiar el
  /// gusto de fondo.
  ///
  /// Args:
  ///   recetaId: receta apartada.
  ///   presentes: quienes comen.
  ///   dia: día del gesto.
  Future<void> hoyNo(int recetaId, Set<int> presentes, Dia dia) =>
      _anotar(recetaId, presentes, dia, TipoSenal.hoyNo);

  /// Deshace el «hoy no» de hoy: la idea vuelve y no queda señal.
  Future<void> deshacerHoyNo(int recetaId, Dia dia) =>
      senales.borrarHoyNo(recetaId, dia);

  /// Se llegó al final del modo cocina.
  ///
  /// Args:
  ///   recetaId: receta cocinada.
  ///   presentes: quienes comen.
  ///   dia: día del gesto.
  Future<void> cocinada(int recetaId, Set<int> presentes, Dia dia) =>
      _anotar(recetaId, presentes, dia, TipoSenal.cocinada);

  Future<void> _anotar(
    int recetaId,
    Set<int> presentes,
    Dia dia,
    TipoSenal tipo,
  ) => senales.anotar([
    for (final c in presentes)
      Senal(comensalId: c, recetaId: recetaId, tipo: tipo, fecha: dia),
  ]);
}
