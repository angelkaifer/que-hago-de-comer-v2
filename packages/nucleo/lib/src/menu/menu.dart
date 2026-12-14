import 'package:meta/meta.dart';

import '../dominio/comensal.dart';
import '../dominio/dia.dart';
import '../dominio/dieta.dart';
import '../dominio/facetas.dart';
import '../dominio/grupo_plato.dart';
import '../dominio/gusto.dart';
import '../dominio/momento.dart';
import '../dominio/patron.dart';
import '../dominio/receta.dart';

/// Un hueco del menú: un día y un momento, con plato o saltado.
@immutable
class HuecoMenu {
  /// Crea un hueco.
  ///
  /// Args:
  ///   dia: fecha.
  ///   momento: comida o cena.
  ///   recetaId: plato propuesto, o null si no hay plato que encaje.
  ///   saltado: la familia decidió saltárselo; no es un castigo ni una
  ///     señal de gusto, y el resto del menú no se rehace por ello.
  const HuecoMenu({
    required this.dia,
    required this.momento,
    this.recetaId,
    this.saltado = false,
    this.primeroId,
    this.postreId,
    this.aparteId,
    this.apartePara = const [],
  });

  /// Fecha.
  final Dia dia;

  /// Comida o cena.
  final Momento momento;

  /// Plato propuesto, o null.
  final int? recetaId;

  /// Saltado por decisión de la familia.
  final bool saltado;

  /// Primero, si la familia programa primero y segundo.
  final int? primeroId;

  /// Postre, si la familia programa con postre.
  final int? postreId;

  /// Plato aparte propuesto ya en el menú para quien no puede comer
  /// el común por alergia o decisión: se muestra, no es sorpresa, y
  /// la restricción de uno no se propaga a toda la casa.
  final int? aparteId;

  /// Nombres de quienes comen el plato aparte.
  final List<String> apartePara;

  /// Copia con cambios.
  ///
  /// Args:
  ///   recetaId: plato nuevo.
  ///   saltado: si queda saltado.
  ///
  /// Returns:
  ///   El hueco cambiado.
  HuecoMenu copiar({
    int? recetaId,
    bool? saltado,
    int? primeroId,
    int? postreId,
    int? aparteId,
    List<String>? apartePara,
  }) => HuecoMenu(
    dia: dia,
    momento: momento,
    recetaId: recetaId ?? this.recetaId,
    saltado: saltado ?? this.saltado,
    primeroId: primeroId ?? this.primeroId,
    postreId: postreId ?? this.postreId,
    aparteId: aparteId ?? this.aparteId,
    apartePara: apartePara ?? this.apartePara,
  );

  /// Lee un hueco guardado.
  ///
  /// Args:
  ///   datos: mapa guardado.
  ///
  /// Returns:
  ///   El hueco, o null si los datos no cuadran.
  static HuecoMenu? desde(Map<String, Object?> datos) {
    try {
      return HuecoMenu(
        dia: Dia.parse(datos['dia']! as String),
        momento: Momento.values.byName(datos['momento']! as String),
        recetaId: datos['receta'] as int?,
        saltado: datos['saltado'] == true,
        primeroId: datos['primero'] as int?,
        postreId: datos['postre'] as int?,
        aparteId: datos['aparte'] as int?,
        apartePara: [
          for (final n in datos['aparte_para'] as List<Object?>? ?? const [])
            '$n',
        ],
      );
    } on Object {
      return null;
    }
  }

  /// Datos para guardar.
  ///
  /// Returns:
  ///   Mapa con día, momento, receta y saltado.
  Map<String, Object?> aDatos() => {
    'dia': dia.iso,
    'momento': momento.name,
    'receta': recetaId,
    'saltado': saltado,
    'primero': primeroId,
    'postre': postreId,
    'aparte': aparteId,
    'aparte_para': apartePara,
  };
}

/// Menú propuesto para un tramo de días, con su patrón.
@immutable
class MenuPropuesto {
  /// Crea un menú.
  ///
  /// Args:
  ///   patron: patrón alimentario elegido.
  ///   huecos: huecos en orden de día y momento.
  MenuPropuesto({required this.patron, required List<HuecoMenu> huecos})
    : huecos = List.unmodifiable(huecos);

  /// Patrón alimentario del menú.
  final PatronAlimentario patron;

  /// Huecos en orden.
  final List<HuecoMenu> huecos;

  /// Primer día del menú, o null si está vacío.
  Dia? get primerDia => huecos.isEmpty ? null : huecos.first.dia;

  /// Hueco de un día y momento, o null.
  ///
  /// Args:
  ///   dia: fecha.
  ///   momento: comida o cena.
  ///
  /// Returns:
  ///   El hueco, o null si ese día no está en el menú.
  HuecoMenu? hueco(Dia dia, Momento momento) {
    for (final h in huecos) {
      if (h.dia == dia && h.momento == momento) return h;
    }
    return null;
  }

  /// Salta un plato o un día entero sin tocar el resto del menú.
  ///
  /// Saltarse algo no deja señal de gusto ni rehace los demás días: el
  /// hueco queda marcado y la familia come otra cosa, fuera o nada de
  /// lo propuesto, sin castigo.
  ///
  /// Args:
  ///   dia: fecha a saltar.
  ///   momento: momento a saltar, o null para el día entero.
  ///   saltado: true para saltar, false para deshacerlo.
  ///
  /// Returns:
  ///   El menú con ese hueco marcado.
  MenuPropuesto saltar(Dia dia, {Momento? momento, bool saltado = true}) =>
      MenuPropuesto(
        patron: patron,
        huecos: [
          for (final h in huecos)
            if (h.dia == dia && (momento == null || h.momento == momento))
              h.copiar(saltado: saltado)
            else
              h,
        ],
      );

  /// Cambia el plato de un hueco sin tocar el resto.
  ///
  /// Args:
  ///   dia: fecha.
  ///   momento: comida o cena.
  ///   recetaId: plato nuevo.
  ///
  /// Returns:
  ///   El menú cambiado; el hueco deja de estar saltado.
  MenuPropuesto cambiarPlato(Dia dia, Momento momento, int recetaId) =>
      MenuPropuesto(
        patron: patron,
        huecos: [
          for (final h in huecos)
            if (h.dia == dia && h.momento == momento)
              HuecoMenu(dia: dia, momento: momento, recetaId: recetaId)
            else
              h,
        ],
      );

  /// Datos para guardar el menú entero.
  ///
  /// Returns:
  ///   Mapa con patrón y huecos.
  Map<String, Object?> aDatos() => {
    'patron': patron.name,
    'huecos': [for (final h in huecos) h.aDatos()],
  };

  /// Lee un menú guardado.
  ///
  /// Args:
  ///   datos: mapa guardado, o null.
  ///
  /// Returns:
  ///   El menú, o null si no hay datos válidos.
  static MenuPropuesto? desde(Map<String, Object?>? datos) {
    if (datos == null) return null;
    final lista = datos['huecos'];
    if (lista is! List) return null;
    final huecos = <HuecoMenu>[];
    for (final h in lista) {
      if (h is Map<String, Object?>) {
        final hueco = HuecoMenu.desde(h);
        if (hueco != null) huecos.add(hueco);
      }
    }
    if (huecos.isEmpty) return null;
    return MenuPropuesto(
      patron: PatronAlimentario.desde(datos['patron'] as String?),
      huecos: huecos,
    );
  }
}

/// Por qué un comensal no puede comer un plato, en llano, o null si
/// sí puede según lo apuntado.
///
/// Args:
///   receta: plato candidato.
///   comensal: quién comería.
///   dia: día del hueco, para la vigencia de las decisiones.
///   dietasPropias: dietas creadas por la familia para ese comensal.
///
/// Returns:
///   El motivo («tiene alergia a gluten»…) o null si puede comerlo.
String? motivoNoPuedeComer(
  Receta receta,
  Comensal comensal,
  Dia dia, {
  List<DietaPropia> dietasPropias = const [],
  Map<int, PatronAlimentario> patronesPorComensal = const {},
}) {
  final comunes = comensal.alergenos.intersection(receta.alergenos);
  if (comunes.isNotEmpty) {
    return 'tiene alergia a '
        '${comunes.map((a) => a.etiqueta.toLowerCase()).join(', ')}';
  }
  if (comensal.tieneAlergias && !receta.alergenosRevisados) {
    return 'los alérgenos de la receta están sin revisar';
  }
  for (final d in comensal.dietas) {
    if (d.flexibilidad == Flexibilidad.estricta &&
        d.vigenteEn(dia) &&
        !receta.dietasQueCumple.contains(d.tipo)) {
      return 'sigue la decisión ${d.tipo.etiqueta.toLowerCase()}';
    }
  }
  final patron = patronesPorComensal[comensal.id];
  if (patron?.dieta case final exigida?
      when !receta.dietasQueCumple.contains(exigida)) {
    return 'sigue la dieta ${patron!.nombre.toLowerCase()}';
  }
  for (final propia in dietasPropias.where(
    (d) => d.comensalId == comensal.id,
  )) {
    if (!propia.admite(
      ingredientes: receta.ingredientes.map((i) => i.texto),
      dietasQueCumple: receta.dietasQueCumple,
    )) {
      return 'sigue su dieta «${propia.nombre}»';
    }
  }
  return null;
}

/// Quiénes no podrían comer un plato y por qué, para avisar por nombre
/// antes de apuntarlo y recordar añadir su plato aparte.
///
/// Args:
///   receta: plato candidato.
///   comensales: quienes comen.
///   dia: día de la comida.
///   dietasPropias: dietas creadas por la familia.
///
/// Returns:
///   Pares (comensal, motivo) de quienes quedan fuera.
List<(Comensal, String)> quienesNoPuedenComer(
  Receta receta,
  List<Comensal> comensales,
  Dia dia, {
  List<DietaPropia> dietasPropias = const [],
  Map<int, PatronAlimentario> patronesPorComensal = const {},
}) => [
  for (final c in comensales)
    if (motivoNoPuedeComer(
          receta,
          c,
          dia,
          dietasPropias: dietasPropias,
          patronesPorComensal: patronesPorComensal,
        )
        case final motivo?)
      (c, motivo),
];

/// Indica si un plato es seguro para quienes comen, según lo apuntado.
///
/// Seguridad condicionada: se mira lo que la receta declara en sus
/// ingredientes apuntados. Un alérgeno de un comensal descarta el plato
/// siempre; una decisión estricta vigente (sin cerdo, vegetariana…)
/// también, y una dieta propia de un comensal también. Las flexibles
/// no descartan en el menú: ordenan, no prohíben.
///
/// Args:
///   receta: plato candidato.
///   comensales: quienes comen.
///   dia: día del hueco, para la vigencia de las decisiones.
///   dietasPropias: dietas creadas por la familia.
///
/// Returns:
///   true si ningún comensal queda expuesto según lo apuntado.
bool esSeguraPara(
  Receta receta,
  List<Comensal> comensales,
  Dia dia, {
  List<DietaPropia> dietasPropias = const [],
  Map<int, PatronAlimentario> patronesPorComensal = const {},
}) => quienesNoPuedenComer(
  receta,
  comensales,
  dia,
  dietasPropias: dietasPropias,
  patronesPorComensal: patronesPorComensal,
).isEmpty;

/// Personalización opcional del menú: todo lo no tocado sigue el
/// patrón elegido y el perfil, con cero fricción. Se precarga desde
/// «Alimentar lo que la app aprende» sin volver a preguntar.
@immutable
class PersonalizacionMenu {
  /// Crea la personalización; por defecto, nada tocado.
  const PersonalizacionMenu({
    this.momentos = const {Momento.comida, Momento.cena},
    this.platosPorComida = 1,
    this.conPostre = false,
    this.minutosSemana,
    this.minutosFinde,
    this.repetirPlato = false,
    this.diasGrupo = 2,
    this.aprovecharRestos = false,
    this.diasFuera = const {},
    this.diasInvitados = const {},
    this.flexibilidad = 'todos',
  });

  /// Momentos a programar: comida, cena o ambas.
  final Set<Momento> momentos;

  /// Platos por comida: 1, o 2 (primero y segundo).
  final int platosPorComida;

  /// Con postre.
  final bool conPostre;

  /// Minutos máximos entre semana y el finde; null sin límite.
  final int? minutosSemana;
  final int? minutosFinde;

  /// Se puede repetir plato dentro del menú.
  final bool repetirPlato;

  /// Días antes de repetir grupo sin penalizar.
  final int diasGrupo;

  /// Aprovechar restos: los platos con resto entran y suben.
  final bool aprovecharRestos;

  /// Días de la semana fuera (1 lunes a 7 domingo): hueco saltado.
  final Set<int> diasFuera;

  /// Días de la semana con invitados: plato lucido que cunda.
  final Set<int> diasInvitados;

  /// Flexibilidad para saltar: `todos`, `finde`, `nunca` o un número
  /// de veces por semana como texto.
  final String flexibilidad;

  /// Si hoy se puede saltar según la flexibilidad elegida.
  ///
  /// Args:
  ///   dia: día a saltar.
  ///
  /// Returns:
  ///   true si el salto está permitido ese día.
  bool puedeSaltar(Dia dia) => switch (flexibilidad) {
    'nunca' => false,
    'finde' => dia.diaSemana >= 6,
    _ => true,
  };

  /// Datos para guardar.
  Map<String, Object?> aDatos() => {
    'momentos': [for (final m in momentos) m.name],
    'platos': platosPorComida,
    'postre': conPostre,
    'minutosSemana': minutosSemana,
    'minutosFinde': minutosFinde,
    'repetir': repetirPlato,
    'diasGrupo': diasGrupo,
    'restos': aprovecharRestos,
    'diasFuera': diasFuera.toList(),
    'diasInvitados': diasInvitados.toList(),
    'flexibilidad': flexibilidad,
  };

  /// Lee una personalización guardada; sin datos, la de por defecto.
  static PersonalizacionMenu desde(Map<String, Object?>? datos) {
    if (datos == null) return const PersonalizacionMenu();
    Set<int> dias(String clave) => {
      for (final v in datos[clave] as List<Object?>? ?? const [])
        if (v is num) v.round(),
    };
    return PersonalizacionMenu(
      momentos: {
        for (final v in datos['momentos'] as List<Object?>? ?? const [])
          Momento.values.byName('$v'),
      },
      platosPorComida: (datos['platos'] as num?)?.round() ?? 1,
      conPostre: datos['postre'] == true,
      minutosSemana: (datos['minutosSemana'] as num?)?.round(),
      minutosFinde: (datos['minutosFinde'] as num?)?.round(),
      repetirPlato: datos['repetir'] == true,
      diasGrupo: (datos['diasGrupo'] as num?)?.round() ?? 2,
      aprovecharRestos: datos['restos'] == true,
      diasFuera: dias('diasFuera'),
      diasInvitados: dias('diasInvitados'),
      flexibilidad: datos['flexibilidad'] as String? ?? 'todos',
    );
  }
}

/// Propone un menú de [dias] días desde [desde] con un patrón.
///
/// Es una función pura y determinista: con los mismos datos sale el
/// mismo menú. Ordena por el patrón, la variedad de grupos, cuánto hace
/// que no se come cada plato y el tiempo (la cena, más ligera de
/// tiempo). Nunca repite plato dentro del menú si hay alternativas, y
/// nunca propone un plato inseguro para un comensal según lo apuntado.
/// Los huecos saltados o ya cambiados a mano en [conservar] se quedan
/// como están: regenerar no castiga ni deshace decisiones.
///
/// Args:
///   recetas: recetario candidato.
///   comensales: quienes comen en casa.
///   patron: patrón alimentario elegido.
///   desde: primer día.
///   dias: cuántos días (7 semana, 30 mes, 1 día).
///   ultimaVez: última fecha en que se comió cada receta.
///   conservar: menú anterior del que se respetan saltados y cambios
///     de los huecos que caigan en el tramo, si es del mismo patrón.
///   dietasPropias: dietas creadas por la familia por comensal; un plato
///     que las rompe no entra.
///   patronesPorComensal: dieta (patrón) que sigue cada comensal; el
///     plato debe admitirla y ordena a su favor.
///   gustos: lo aprendido de la familia, gusto por (comensal, receta);
///     lo que gusta sube y lo que no gusta baja.
///
/// Returns:
///   El menú propuesto, con hueco sin plato donde nada encaje.
MenuPropuesto generarMenu({
  required List<Receta> recetas,
  required List<Comensal> comensales,
  required PatronAlimentario patron,
  required Dia desde,
  required int dias,
  Map<int, Dia> ultimaVez = const {},
  MenuPropuesto? conservar,
  List<DietaPropia> dietasPropias = const [],
  Map<int, PatronAlimentario> patronesPorComensal = const {},
  Map<(int, int), GustoReceta> gustos = const {},
  PresupuestoCompra presupuesto = PresupuestoCompra.normal,
  Set<int> conResto = const {},
  bool sinHorno = false,
  Map<int, double> ajustes = const {},
  PersonalizacionMenu personalizacion = const PersonalizacionMenu(),
}) {
  final conservados = <(Dia, Momento), HuecoMenu>{
    if (conservar != null && conservar.patron == patron)
      for (final h in conservar.huecos) (h.dia, h.momento): h,
  };
  final usadas = <int>{for (final h in conservados.values) ?h.recetaId};
  final porId = {for (final r in recetas) r.id: r};
  final gruposRecientes = <Object>[
    for (final h in conservados.values) ?porId[h.recetaId]?.grupo,
  ];
  // Cuántas veces va cada grupo en este menú: sin balance, el patrón
  // dejaba fuera pasta, arroz, huevo y carne durante todo un año
  // simulado y repetía los mismos platos frecuentes.
  final conteoGrupos = <Object, int>{};
  for (final g in gruposRecientes) {
    conteoGrupos[g] = (conteoGrupos[g] ?? 0) + 1;
  }
  final huecos = <HuecoMenu>[];
  for (var i = 0; i < dias; i++) {
    final dia = desde.sumar(i);
    for (final momento in Momento.values) {
      // Días fuera y momentos no programados: hueco saltado, sin
      // castigo y sin deshacer el resto del menú.
      if (!personalizacion.momentos.contains(momento) ||
          personalizacion.diasFuera.contains(dia.diaSemana)) {
        huecos.add(HuecoMenu(dia: dia, momento: momento, saltado: true));
        continue;
      }
      final previo = conservados[(dia, momento)];
      if (previo != null && (previo.saltado || previo.recetaId != null)) {
        huecos.add(previo);
        continue;
      }
      Receta? mejor;
      var mejorPuntos = double.negativeInfinity;
      for (final receta in recetas) {
        if (receta.archivada ||
            !receta.sirvePara(momento) ||
            (!personalizacion.repetirPlato && usadas.contains(receta.id)) ||
            (!personalizacion.aprovecharRestos &&
                conResto.contains(receta.id)) ||
            (sinHorno && receta.tecnica == Tecnica.horno) ||
            !patron.admite(receta)) {
          continue;
        }
        // El común es el normal de la casa: la alergia o decisión de
        // uno no se propaga a todos. Quien quede fuera tendrá su
        // plato aparte propuesto en el mismo hueco; si nadie puede
        // comerlo o no hay aparte posible, no vale como común.
        final fuera = quienesNoPuedenComer(
          receta,
          comensales,
          dia,
          dietasPropias: dietasPropias,
          patronesPorComensal: patronesPorComensal,
        );
        if (comensales.isNotEmpty && fuera.length >= comensales.length) {
          continue;
        }
        if (fuera.isNotEmpty &&
            !recetas.any(
              (r) =>
                  r.id != receta.id &&
                  !r.archivada &&
                  r.sirvePara(momento) &&
                  esSeguraPara(
                    r,
                    [for (final f in fuera) f.$1],
                    dia,
                    dietasPropias: dietasPropias,
                    patronesPorComensal: patronesPorComensal,
                  ),
            )) {
          continue;
        }
        var puntos = patron.ajuste(receta) * 2 - fuera.length * 6;
        // La dieta de cada comensal también ordena, y lo aprendido de
        // los gustos de la familia manda sobre el patrón.
        for (final p in patronesPorComensal.values) {
          puntos += p.ajuste(receta);
        }
        for (final c in comensales) {
          final gusto = gustos[(c.id, receta.id)];
          if (gusto == GustoReceta.leEncanta) puntos += 3;
          if (gusto == GustoReceta.leGusta) puntos += 1.5;
          if (gusto == GustoReceta.noLeGusta) puntos -= 3;
        }
        // Variedad: el grupo de ayer y anteayer baja.
        final recientes = gruposRecientes.reversed
            .take(personalizacion.diasGrupo * 2)
            .toList();
        if (recientes.isNotEmpty && recientes.first == receta.grupo) {
          puntos -= 4;
        }
        if (recientes.contains(receta.grupo)) puntos -= 1.5;
        // Balance del tramo: cada grupo ya puesto baja un poco, para
        // que la semana no sea solo los grupos frecuentes del patrón.
        // La legumbre baja la mitad: el aviso del patrón pide legumbres
        // al menos 4 veces por semana y el balance la dejaba en unas 3.
        final pesoBalance =
            receta.grupo == GrupoPlato.legumbre &&
                patron.frecuentes.contains(GrupoPlato.legumbre)
            ? 0.75
            : 1.5;
        puntos -= pesoBalance * (conteoGrupos[receta.grupo] ?? 0);
        // Rotación: cuanto más hace que no se come, más sube.
        final ultima = ultimaVez[receta.id];
        // Nunca cocinada sube más que una olvidada: si no, el menú
        // repetía siempre los mismos platos conocidos.
        puntos += ultima == null
            ? 3.5
            : (dia.diasDesde(ultima) / 14).clamp(0, 3).toDouble();
        // La cena, sin platos largos; la comida admite más tiempo.
        if (momento == Momento.cena && receta.minutos > 45) puntos -= 2;
        if (receta.minutos <= 30) puntos += 0.5;
        // Temporada: un caldo en agosto baja, un gazpacho en enero
        // también; como en el motor, ordena sin prohibir.
        final temporada = Temporada.delMes(dia.mes);
        if (receta.temporada == temporada) {
          puntos += 1;
        } else if (receta.temporada != Temporada.todoElAno) {
          puntos -= 2;
        }
        // Presupuesto de la compra: ordena el menú, no lo recorta.
        puntos += presupuesto.ajuste(receta.coste);
        // Lo contado en casa y lo personalizado ordena igual que en
        // las ideas: preferencias, evitar, picante y temporada.
        puntos += ajustes[receta.id] ?? 0;
        if (personalizacion.aprovecharRestos && conResto.contains(receta.id)) {
          puntos += 4;
        }
        // Tiempo real de la casa: pasarse penaliza fuerte.
        final limite = dia.diaSemana >= 6
            ? personalizacion.minutosFinde
            : personalizacion.minutosSemana;
        if (limite != null && limite > 0 && receta.minutos > limite) {
          puntos -= 10;
        }
        // Día de invitados: lucido y que cunda.
        if (personalizacion.diasInvitados.contains(dia.diaSemana) &&
            (receta.raciones >= 6 || receta.formato == Formato.unico)) {
          puntos += 3;
        }
        // Desempate estable: mismo menú con los mismos datos.
        puntos -= receta.id / 100000;
        if (puntos > mejorPuntos) {
          mejorPuntos = puntos;
          mejor = receta;
        }
      }
      int? primeroId;
      int? postreId;
      int? aparteId;
      var apartePara = const <String>[];
      if (mejor != null) {
        final fueraMejor = quienesNoPuedenComer(
          mejor,
          comensales,
          dia,
          dietasPropias: dietasPropias,
          patronesPorComensal: patronesPorComensal,
        );
        if (fueraMejor.isNotEmpty) {
          final candidatos = [
            for (final r in recetas)
              if (r.id != mejor.id &&
                  !r.archivada &&
                  r.sirvePara(momento) &&
                  esSeguraPara(
                    r,
                    [for (final f in fueraMejor) f.$1],
                    dia,
                    dietasPropias: dietasPropias,
                    patronesPorComensal: patronesPorComensal,
                  ))
                r,
          ]..sort((a, b) => a.minutos.compareTo(b.minutos));
          aparteId = candidatos.firstOrNull?.id;
          apartePara = [for (final f in fueraMejor) f.$1.nombre];
        }
        usadas.add(mejor.id);
        gruposRecientes.add(mejor.grupo);
        conteoGrupos[mejor.grupo] = (conteoGrupos[mejor.grupo] ?? 0) + 1;
        // Primero y postre pueden repetirse otro día: solo se evita
        // repetir el plato principal y el acompañante de este hueco.
        Receta? acompanante(bool Function(Receta) encaja) {
          Receta? elegido;
          var puntosElegido = double.negativeInfinity;
          for (final receta in recetas) {
            if (receta.archivada ||
                receta.id == mejor!.id ||
                receta.id == primeroId ||
                !encaja(receta) ||
                !patron.admite(receta) ||
                !esSeguraPara(
                  receta,
                  comensales,
                  dia,
                  dietasPropias: dietasPropias,
                )) {
              continue;
            }
            final puntos = patron.ajuste(receta) + (ajustes[receta.id] ?? 0);
            if (puntos > puntosElegido) {
              puntosElegido = puntos;
              elegido = receta;
            }
          }
          return elegido;
        }

        if (personalizacion.platosPorComida >= 2) {
          primeroId = acompanante(
            (r) =>
                r.formato == Formato.primero ||
                r.formato == Formato.ligero ||
                r.grupo == GrupoPlato.sopa ||
                r.grupo == GrupoPlato.verdura,
          )?.id;
        }
        if (personalizacion.conPostre) {
          postreId = acompanante((r) {
            final titulo = r.titulo.toLowerCase();
            return [
              'flan',
              'tarta',
              'natillas',
              'arroz con leche',
              'helado',
              'mousse',
              'bizcocho',
              'torrija',
              'crema catalana',
              'fruta',
              'yogur',
              'cuajada',
            ].any(titulo.contains);
          })?.id;
        }
      }
      huecos.add(
        HuecoMenu(
          dia: dia,
          momento: momento,
          recetaId: mejor?.id,
          primeroId: primeroId,
          postreId: postreId,
          aparteId: aparteId,
          apartePara: apartePara,
        ),
      );
    }
  }
  return MenuPropuesto(patron: patron, huecos: huecos);
}
