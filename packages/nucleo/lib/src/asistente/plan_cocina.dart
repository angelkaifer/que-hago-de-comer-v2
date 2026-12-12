/// Plan de tiempos de una receta: qué hacer, cuándo y qué adelantar.
///
/// Cada paso del guion se clasifica como tarea activa (manos ocupadas),
/// vigilada (al fuego, con atención) o de espera (la olla o el horno trabajan
/// solos). Durante las esperas se adelantan tareas de preparación posteriores
/// que no dependen de lo que se está cocinando, como haría un cocinero con
/// oficio: «Mientras se cuecen las lentejas, pica la cebolla del paso 6».
///
/// Las reglas son prudentes: solo se adelanta lo que es preparación pura (sin
/// fuego, sin tiempo y sin referirse a algo ya cocinado), nunca se adelanta
/// nada durante una fritura o un salteado, y lo crudo de origen animal se
/// prepara después de la verdura para no contaminar la tabla.
library;

import 'package:meta/meta.dart';

import '../dominio/cocina.dart';
import '../dominio/guion.dart';
import '../dominio/ingrediente.dart';

/// Cómo ocupa una tarea a quien cocina.
enum TipoTarea {
  /// Manos ocupadas: no se puede hacer otra cosa.
  activa,

  /// Al fuego con atención: se pueden hacer tareas cortas sin alejarse.
  vigilada,

  /// La olla, el horno o el reposo trabajan solos.
  espera,
}

/// Una tarea del plan con su hora relativa.
@immutable
class TareaPlan {
  /// Crea una tarea.
  ///
  /// Args:
  ///   paso: posición del paso en el guion (0..n-1).
  ///   texto: qué hacer.
  ///   tipo: cómo ocupa a quien cocina.
  ///   inicio: minuto en que empieza, desde 0.
  ///   duracion: minutos que dura (estimados si el paso no los dice).
  ///   fase: fase del guion.
  ///   durante: paso de espera o vigilado en el que se adelanta, si aplica.
  ///   estimada: la duración es una estimación del asistente.
  const TareaPlan({
    required this.paso,
    required this.texto,
    required this.tipo,
    required this.inicio,
    required this.duracion,
    required this.fase,
    this.durante,
    this.estimada = false,
  });

  /// Posición del paso en el guion.
  final int paso;

  /// Qué hacer.
  final String texto;

  /// Cómo ocupa a quien cocina.
  final TipoTarea tipo;

  /// Minuto de inicio.
  final int inicio;

  /// Duración en minutos.
  final int duracion;

  /// Fase del guion.
  final String fase;

  /// Paso durante cuya espera se adelanta esta tarea.
  final int? durante;

  /// Si la duración la ha estimado el asistente.
  final bool estimada;

  /// Minuto en que termina.
  int get fin => inicio + duracion;

  /// Si se ha adelantado a una espera.
  bool get adelantada => durante != null;
}

/// Aviso a una hora del plan que no es un paso («enciende el horno»).
@immutable
class AvisoPlan {
  /// Crea un aviso.
  ///
  /// Args:
  ///   minuto: minuto del plan en que salta.
  ///   texto: qué hacer.
  ///   antesDePaso: paso al que prepara.
  const AvisoPlan({
    required this.minuto,
    required this.texto,
    required this.antesDePaso,
  });

  /// Minuto del plan.
  final int minuto;

  /// Qué hacer.
  final String texto;

  /// Paso al que prepara.
  final int antesDePaso;
}

/// Lo que hay que hacer antes del día (remojo, descongelar, marinar).
@immutable
class TareaPrevia {
  /// Crea una tarea previa.
  ///
  /// Args:
  ///   titulo: nombre de la fase («La víspera»).
  ///   texto: qué hacer.
  ///   horas: horas de antelación, si se saben.
  const TareaPrevia({required this.titulo, required this.texto, this.horas});

  /// Nombre de la fase.
  final String titulo;

  /// Qué hacer.
  final String texto;

  /// Horas de antelación.
  final int? horas;
}

/// Minutos entre terminar de cocinar y sentarse a la mesa: emplatar,
/// poner la mesa y llamar a todos.
const margenServir = 10;

/// Plan completo de una receta.
@immutable
class PlanCocina {
  /// Crea un plan.
  ///
  /// Args:
  ///   tareas: tareas ordenadas por inicio.
  ///   avisos: avisos a una hora (horno).
  ///   previas: tareas de la víspera, fuera del plan del día.
  ///   enSerie: minutos que llevaría hacer los pasos uno detrás de otro.
  ///   hornoMovido: paso cuyo «Enciende el horno…» pasó a un aviso.
  PlanCocina({
    required List<TareaPlan> tareas,
    this.avisos = const [],
    this.previas = const [],
    required this.enSerie,
    this.hornoMovido,
  }) : tareas = List.unmodifiable(tareas);

  /// Paso del guion del que se quitó «Enciende el horno a X °C» porque el
  /// plan avisa en el momento justo; null si no se movió.
  final int? hornoMovido;

  /// Tareas ordenadas por inicio.
  final List<TareaPlan> tareas;

  /// Avisos a una hora.
  final List<AvisoPlan> avisos;

  /// Tareas de la víspera.
  final List<TareaPrevia> previas;

  /// Minutos haciendo los pasos uno detrás de otro.
  final int enSerie;

  /// Minutos totales con el plan.
  int get total => tareas.fold(0, (m, t) => t.fin > m ? t.fin : m);

  /// Minutos con las manos ocupadas o junto al fuego.
  int get activo => tareas
      .where((t) => t.tipo != TipoTarea.espera)
      .fold(0, (s, t) => s + t.duracion);

  /// Minutos que ahorra el plan frente a hacerlo todo en serie.
  int get ahorro => enSerie - total;

  /// Tareas adelantadas a una espera.
  Iterable<TareaPlan> get adelantadas => tareas.where((t) => t.adelantada);

  /// Hora a la que empezar para terminar a una hora.
  ///
  /// Args:
  ///   objetivo: hora a la que se quiere comer.
  ///   margen: minutos para servir.
  ///
  /// Returns:
  ///   La hora de empezar, redondeada a 5 minutos hacia abajo.
  DateTime empezarPara(DateTime objetivo, {int margen = margenServir}) {
    final bruto = objetivo.subtract(Duration(minutes: total + margen));
    return bruto.subtract(
      Duration(minutes: bruto.minute % 5, seconds: bruto.second),
    );
  }

  /// Tarea que toca en un minuto, o la última si ya terminó.
  ///
  /// Args:
  ///   minuto: minuto del plan.
  ///
  /// Returns:
  ///   La tarea con las manos en curso; si no, la vigilada; si no, la espera.
  TareaPlan? enMinuto(int minuto) {
    TareaPlan? vigilada;
    TareaPlan? espera;
    for (final t in tareas) {
      if (t.inicio <= minuto && minuto < t.fin) {
        if (t.tipo == TipoTarea.activa) return t;
        if (t.tipo == TipoTarea.vigilada) vigilada ??= t;
        espera ??= t;
      }
    }
    return vigilada ?? espera ?? (tareas.isEmpty ? null : tareas.last);
  }
}

/// Paso del guion con su fase, como entrada del planificador.
typedef _Paso = ({PasoGuiado paso, String fase, int indice});

final _espera = RegExp(
  r'\b(horne|horno|cuec|cuez|cocer|cueza|hierv|herv|repos|deja (que|enfriar|'
  r'reposar|templar|macerar|marinar|cocer|hacer|levar|subir|escurrir)|'
  r'marin|macer|enfri|nevera|frigor|congel|levar|leve|tapa y deja|'
  r'guisa|estofa|confit|a fuego (bajo|suave|minimo|lento))',
);

final _siempreActiva = RegExp(
  r'\b(fri[ea]|freir|frit|saltea|saltear|plancha|rebozad|reboza|tuesta|'
  r'tostar|caramel|carameliz|monta|montar|bate|batir|emulsion|flambe|'
  r'sin dejar de remover|sin parar|removiendo(?! de vez)|remueve constantemente)',
);

final _fuegoSuave = RegExp(r'^(bajo|suave|minimo|medio-bajo)');

final _preparacion = RegExp(
  r'^(pica|corta|trocea|pela|lava|ralla|lamina|pesa|mide|bate|'
  r'prepara|seca|maja|exprime|separa|enjuaga|limpia|desgrana|deshoja|'
  r'despalilla|parte|casca|cascar|rompe|machaca|aplasta|escurre '
  r'(los|las|el|la) .* (de bote|en conserva|de lata)|abre|ralla|sazona|'
  r'salpimienta|pon en un bol|en un bol|reune|saca)\b',
);

final _depende = RegExp(
  r'\b(lo |la mezcla|el sofrito|la salsa|el caldo|cocid|escurrid|reservad|'
  r'resultante|anterior|de antes|que has|ya hecho|ya hecha|tibi|templad|'
  r'enfriad|el horno|la olla|la sarten|la cazuela|el agua de|relleno|'
  r'bechamel|la masa|batid|mezcla con)',
);

/// Verbos que, dentro de un paso que prepara, lo convierten en un paso de
/// la cadena principal («enjuaga las alubias y añádelas»).
final _alFuego = RegExp(r'\b(a[nñ]ade|echa|incorpora|vierte|agrega)');

/// Pasos que juntan o terminan lo ya preparado, o que usan lo que sobra de
/// prepararlo (cabezas, cáscaras): necesitan lo anterior.
final _junta = RegExp(
  r'^(ali[nñ]a|mezcla|sirve|emplata|reparte|monta|junta)\b|'
  r'\b(cabezas|cascaras|pieles|espinas)\b',
);

/// Pasos que hablan de lo preparado en general.
final _generico = RegExp(r'\b(la verdura|las verduras|todo)\b');

/// Primer verbo con pronombre («fríelas», «escúrrelo»): trabaja con algo
/// de un paso anterior.
final _conPronombre = RegExp(
  r'^[a-záéíóúñ]*[áéíóú][a-záéíóúñ]*(lo|la|los|las|le|les)\b',
);

final _crudoAnimal = RegExp(
  r'\b(pollo|pavo|carne|ternera|cerdo|lomo|costill|chuleta|solomillo|'
  r'cordero|conejo|picada|hamburgues|albondig|pescado|merluza|bacalao|'
  r'salmon|atun fresco|sardin|boqueron|gamba|langostin|calamar|sepia|'
  r'mejillon|almeja|pulpo|huevo)',
);

final _horno = RegExp(r'^horno(\s+(\d+)\s*°?\s*c)?');

final _precalienta = RegExp(
  r'\b(precalienta|enciende el horno|calienta el horno)',
);

final _hornea = RegExp(r'\b(hornea|asa|gratina|al horno|mete .*horno)');

final _previa = RegExp(r'\b(vispera|la noche|descongel|remojo|el dia antes)');

final _horas = RegExp(r'(\d+)\s*h\b');

/// Minutos que se tarda en una tarea de preparación sin tiempo escrito.
int _estimar(PasoGuiado p) {
  final a = normalizar(p.accion);
  final n = p.ingredientes.isEmpty ? 1 : p.ingredientes.length;
  int acotar(int v, int min, int max) => v < min ? min : (v > max ? max : v);
  if (RegExp(r'^(pica|corta|trocea|lamina|parte|desgrana|deshoja)')
      .hasMatch(a)) {
    return acotar(3 * n, 3, 12);
  }
  if (RegExp(r'^(pela|limpia|casca|ralla)').hasMatch(a)) {
    return acotar(2 * n + 1, 3, 10);
  }
  if (RegExp(r'^(lava|enjuaga|seca|escurre|abre|saca|pesa|mide)').hasMatch(a)) {
    return 2;
  }
  if (RegExp(r'^(bate|maja|tritura|exprime|mezcla)').hasMatch(a)) return 3;
  return n < 2 ? 2 : (n > 6 ? 6 : n);
}

/// Clasifica un paso.
///
/// Args:
///   p: paso del guion.
///
/// Returns:
///   Activa, vigilada o espera.
TipoTarea tipoDePaso(PasoGuiado p) {
  final texto = normalizar('${p.accion} ${p.tecnica ?? ''}');
  final fuego = normalizar(p.fuego ?? '');
  final minutos = p.minutos;
  if (minutos == null) return TipoTarea.activa;
  if (_siempreActiva.hasMatch(texto)) return TipoTarea.activa;
  if (fuego.startsWith('horno')) return TipoTarea.espera;
  final suave =
      _fuegoSuave.hasMatch(fuego) ||
      RegExp(r'luego (a )?(bajo|suave|minimo)').hasMatch(fuego);
  if (_espera.hasMatch(texto)) {
    // Un hervor fuerte o un fuego medio piden estar cerca.
    if (fuego.isEmpty || suave && minutos >= 10) return TipoTarea.espera;
    return TipoTarea.vigilada;
  }
  if (texto.contains('de vez en cuando')) {
    return suave && minutos >= 10 ? TipoTarea.espera : TipoTarea.vigilada;
  }
  if (suave && minutos >= 10) return TipoTarea.espera;
  if (fuego.isEmpty) {
    return minutos >= 5 ? TipoTarea.espera : TipoTarea.activa;
  }
  return TipoTarea.vigilada;
}

/// Si un paso es preparación pura que se puede adelantar.
///
/// Args:
///   p: paso del guion.
///
/// Returns:
///   true si no lleva fuego ni tiempo ni se refiere a algo ya cocinado.
bool esAdelantable(PasoGuiado p) {
  if (p.minutos != null || p.fuego != null) return false;
  final a = normalizar(p.accion);
  return _preparacion.hasMatch(a) &&
      !_depende.hasMatch(a) &&
      !_alFuego.hasMatch(a) &&
      !_conPronombre.hasMatch(p.accion.trim().toLowerCase());
}

/// Si un paso manipula alimentos crudos de origen animal.
bool _tocaCrudo(PasoGuiado p) => _crudoAnimal.hasMatch(
  normalizar('${p.accion} ${p.ingredientes.join(' ')}'),
);

bool _esPrevia(FaseGuion f) {
  final t = normalizar('${f.titulo} ${f.tiempo}');
  final h = _horas.firstMatch(t);
  return _previa.hasMatch(t) || (h != null && int.parse(h.group(1)!) >= 2);
}

/// Prepara el plan de tiempos de un guion.
///
/// Args:
///   guion: receta estructurada.
///   ritmo: factor personal sobre las tareas activas estimadas (1 = normal;
///     1,2 = tarda un 20 % más), aprendido de sesiones anteriores.
///
/// Returns:
///   El plan, con las tareas de la víspera aparte.
PlanCocina planificar(GuionReceta guion, {double ritmo = 1}) {
  final previas = <TareaPrevia>[];
  final pasos = <_Paso>[];
  var indice = 0;
  for (final f in guion.fases) {
    if (_esPrevia(f)) {
      final h = _horas.firstMatch(normalizar(f.tiempo));
      previas.add(
        TareaPrevia(
          titulo: f.titulo,
          texto: f.resumen,
          horas: h == null ? null : int.parse(h.group(1)!),
        ),
      );
      indice += f.pasos.length;
      continue;
    }
    for (final p in f.pasos) {
      pasos.add((paso: p, fase: f.titulo, indice: indice++));
    }
  }
  _verduraAntesQueCrudo(pasos);
  final enSerie = pasos.fold(0, (s, p) => s + _duracion(p.paso, ritmo));
  final primero = _programar(pasos, ritmo, const {});
  final horno = _avisoHorno(pasos, primero);
  if (horno == null) {
    return PlanCocina(tareas: primero, previas: previas, enSerie: enSerie);
  }
  final (aviso, paso, minimo, movido) = horno;
  final tareas = minimo == null
      ? primero
      : _programar(pasos, ritmo, {paso: minimo});
  return PlanCocina(
    tareas: tareas,
    avisos: [?aviso],
    previas: previas,
    enSerie: enSerie,
    hornoMovido: movido,
  );
}

/// En cada tramo seguido de preparaciones, lo crudo de origen animal va al
/// final: así la tabla y el cuchillo no pasan de la carne a la verdura.
void _verduraAntesQueCrudo(List<_Paso> pasos) {
  var i = 0;
  while (i < pasos.length) {
    if (!esAdelantable(pasos[i].paso)) {
      i++;
      continue;
    }
    var j = i;
    while (j < pasos.length && esAdelantable(pasos[j].paso)) {
      j++;
    }
    final tramo = pasos.sublist(i, j);
    final ordenado = [
      ...tramo.where((p) => !_tocaCrudo(p.paso)),
      ...tramo.where((p) => _tocaCrudo(p.paso)),
    ];
    pasos.setRange(i, j, ordenado);
    i = j;
  }
}

int _duracion(PasoGuiado p, double ritmo) =>
    p.minutos ?? (_estimar(p) * ritmo).round().clamp(1, 60);

/// Posición del paso principal anterior a [j] en la receta, o -1.
int _principalAntes(List<_Paso> pasos, int j) {
  for (var k = j - 1; k >= 0; k--) {
    if (!esAdelantable(pasos[k].paso)) return k;
  }
  return -1;
}

/// Paso principal que necesita lo que prepara un paso adelantable.
///
/// En este orden:
/// 1. el siguiente paso principal, si trabaja con lo anterior: con
///    pronombre («fríelas»), juntando («aliña», «mezcla»), con lo que sobra
///    de prepararlo («las cabezas») o sin ingredientes propios;
/// 2. el primero posterior que nombra alguno de sus ingredientes;
/// 3. el primero que habla de algo genérico («la verdura», «todo»);
/// 4. el siguiente paso principal.
int? _consumidor(List<_Paso> pasos, int i) {
  final lineas = pasos[i].paso.ingredientes;
  final principales = [
    for (var k = i + 1; k < pasos.length; k++)
      if (!esAdelantable(pasos[k].paso)) k,
  ];
  if (principales.isEmpty) return null;
  final siguiente = principales.first;
  final q = pasos[siguiente].paso;
  if (lineas.isEmpty ||
      q.ingredientes.isEmpty && tipoDePaso(q) == TipoTarea.activa ||
      _junta.hasMatch(normalizar(q.accion)) ||
      _conPronombre.hasMatch(q.accion.trim().toLowerCase())) {
    return siguiente;
  }
  for (final k in principales) {
    final p = pasos[k].paso;
    if (ingredientesDelPaso(
      '${p.accion} ${p.ingredientes.join(' ')}',
      lineas,
    ).isNotEmpty) {
      return k;
    }
  }
  for (final k in principales) {
    if (_generico.hasMatch(normalizar(pasos[k].paso.accion))) return k;
  }
  return siguiente;
}

/// Coloca los pasos en el tiempo con una sola persona cocinando.
///
/// Los pasos de fuego, horno y montaje forman la cadena principal, en su
/// orden. Las preparaciones (picar, pelar, lavar…) se hacen en su orden pero
/// lo más tarde posible: justo antes del paso que las necesita o, mejor, en
/// la espera de un paso anterior. Junto al fuego solo caben tareas cortas, y
/// ninguna si [conFuego] es false.
List<TareaPlan> _programar(
  List<_Paso> pasos,
  double ritmo,
  Map<int, int> inicioMinimo, {
  bool conFuego = true,
}) {
  final tareas = <TareaPlan>[];
  final pendientes = <int>[
    for (final (i, p) in pasos.indexed)
      if (esAdelantable(p.paso)) i,
  ];
  final consumidor = {for (final i in pendientes) i: _consumidor(pasos, i)};
  // Una preparación no se adelanta a la espera de un paso anterior al que
  // la precede en la receta, ni si nada posterior la necesita (va al final).
  bool cabeEn(int j, int i) {
    if (consumidor[j] == null) return false;
    final k = _principalAntes(pasos, j);
    if (k <= i) return true;
    final q = pasos[k].paso;
    return ingredientesDelPaso(
      '${q.accion} ${q.ingredientes.join(' ')}',
      pasos[j].paso.ingredientes,
    ).isEmpty;
  }

  var libre = 0; // minuto en que quien cocina queda libre
  var listo = 0; // minuto en que termina lo último de la cadena principal

  void preparar(int i, {int? durante, int? desde}) {
    final p = pasos[i];
    final d = _duracion(p.paso, ritmo);
    final inicio = desde ?? libre;
    tareas.add(
      TareaPlan(
        paso: p.indice,
        texto: p.paso.accion,
        tipo: TipoTarea.activa,
        inicio: inicio,
        duracion: d,
        fase: p.fase,
        durante: durante,
        estimada: true,
      ),
    );
    libre = inicio + d;
  }

  for (final (i, p) in pasos.indexed) {
    if (esAdelantable(p.paso)) continue;
    // Antes del paso, lo que necesita (y lo anterior en la cola, para no
    // cambiar el orden de las preparaciones).
    final ultima = pendientes.lastIndexWhere((j) => consumidor[j] == i);
    for (final j in pendientes.sublist(0, ultima + 1)) {
      preparar(j);
    }
    pendientes.removeRange(0, ultima + 1);
    final tipo = tipoDePaso(p.paso);
    final dur = _duracion(p.paso, ritmo);
    var inicio = libre > listo ? libre : listo;
    final minimo = inicioMinimo[p.indice];
    if (minimo != null && inicio < minimo) {
      // Mientras se calienta el horno se adelanta lo que quepa.
      while (pendientes.isNotEmpty &&
          cabeEn(pendientes.first, i) &&
          libre + _duracion(pasos[pendientes.first].paso, ritmo) <= minimo) {
        preparar(pendientes.removeAt(0));
      }
      inicio = minimo > libre ? minimo : libre;
    }
    tareas.add(
      TareaPlan(
        paso: p.indice,
        texto: p.paso.accion,
        tipo: tipo,
        inicio: inicio,
        duracion: dur,
        fase: p.fase,
        estimada: p.paso.minutos == null,
      ),
    );
    listo = inicio + dur;
    if (tipo == TipoTarea.activa) {
      libre = listo;
      continue;
    }
    if (tipo == TipoTarea.vigilada && !conFuego) {
      libre = listo;
      continue;
    }
    // Espera o fuego vigilado: se adelantan preparaciones que caben en el
    // hueco; junto al fuego, solo tareas de 5 minutos o menos.
    libre = inicio + (tipo == TipoTarea.vigilada ? 0 : 1);
    final tope = tipo == TipoTarea.vigilada ? 5 : dur;
    while (pendientes.isNotEmpty && cabeEn(pendientes.first, i)) {
      final d = _duracion(pasos[pendientes.first].paso, ritmo);
      if (d > tope || libre + d > listo) break;
      preparar(pendientes.removeAt(0), durante: p.indice);
    }
    if (libre < inicio) libre = inicio;
  }
  // Lo que ningún paso posterior necesita (pelar lo asado, emplatar…) se
  // hace al final, cuando ya ha terminado el último paso principal.
  if (libre < listo) libre = listo;
  for (final j in pendientes) {
    preparar(j);
  }
  // A la misma hora, primero lo que pone en marcha la espera (el fuego) y
  // luego lo que se hace durante ella.
  tareas.sort(
    (a, b) => a.inicio != b.inicio
        ? a.inicio - b.inicio
        : (a.durante == null) != (b.durante == null)
        ? (a.durante == null ? -1 : 1)
        : a.paso - b.paso,
  );
  return tareas;
}

/// Frase «Enciende el horno a X °C.» (o «Precalienta…») al principio de un
/// paso, que se puede quitar para avisar en el momento justo.
final _fraseEncender = RegExp(
  r'^\s*(enciende|precalienta|calienta) el horno( a (\d+)\s*°\s*c)?\.\s*',
  caseSensitive: false,
);

/// Quita «Enciende el horno a X °C.» del principio de un texto.
///
/// Args:
///   texto: texto de un paso.
///
/// Returns:
///   El texto sin esa frase, con la primera letra en mayúscula.
String sinEncenderHorno(String texto) {
  final resto = texto.replaceFirst(_fraseEncender, '');
  if (resto.isEmpty) return texto;
  return resto[0].toUpperCase() + resto.substring(1);
}

/// Minutos que tarda el horno en calentarse: 15 a 220 °C o más, 10 si no.
int _precalentarA(String? grados) =>
    (int.tryParse(grados ?? '') ?? 0) >= 220 ? 15 : 10;

/// Aviso de encender el horno justo antes del primer paso que asa u
/// hornea: 10 minutos antes (15 a 220 °C o más).
///
/// Si la receta lo enciende mucho antes de usarlo, esa frase se quita del
/// paso y se avisa en el momento justo (ahorra luz). Si el horno entra
/// enseguida, se deja donde está y el paso de horno espera a que caliente.
///
/// Returns:
///   El aviso (o null), el paso del horno, el minuto mínimo al que debe
///   empezar ese paso si hay que esperar a que caliente, y el paso del que
///   se quitó «Enciende el horno» (o null).
(AvisoPlan?, int, int?, int?)? _avisoHorno(
  List<_Paso> pasos,
  List<TareaPlan> tareas,
) {
  int inicioDe(int indice) => tareas.firstWhere((t) => t.paso == indice).inicio;
  int? encendido;
  int? pasoEncendido;
  String? grados;
  for (final p in pasos) {
    final accion = normalizar(p.paso.accion);
    if (_precalienta.hasMatch(accion) && encendido == null) {
      encendido = inicioDe(p.indice);
      pasoEncendido = p.indice;
      grados ??= _fraseEncender.firstMatch(p.paso.accion)?.group(3);
    }
    final m = _horno.firstMatch(normalizar(p.paso.fuego ?? ''));
    if (m != null) grados ??= m.group(2);
    final enHorno =
        m != null ||
        (grados != null || encendido != null) && _hornea.hasMatch(accion);
    if (!enHorno || p.paso.minutos == null) continue;
    final inicio = inicioDe(p.indice);
    final precalentar = _precalentarA(grados);
    final texto = grados == null
        ? 'Enciende ahora el horno: lo necesitarás en $precalentar min.'
        : 'Enciende ahora el horno a $grados °C: lo necesitarás en '
              '$precalentar min.';
    if (encendido != null) {
      final frase = pasos
          .firstWhere((q) => q.indice == pasoEncendido)
          .paso
          .accion;
      // Solo se mueve si el paso tiene algo más que hacer.
      final movible =
          pasoEncendido != p.indice &&
          _fraseEncender.hasMatch(frase) &&
          frase.replaceFirst(_fraseEncender, '').trim().isNotEmpty;
      if (movible && inicio - precalentar > encendido) {
        // Encendido demasiado pronto: se avisa en el momento justo.
        return (
          AvisoPlan(
            minuto: inicio - precalentar,
            texto: texto,
            antesDePaso: p.indice,
          ),
          p.indice,
          null,
          pasoEncendido,
        );
      }
      if (encendido + precalentar <= inicio) {
        return (null, p.indice, null, null);
      }
      // La receta ya lo enciende y no da tiempo a avisar antes: sin aviso,
      // pero el paso de horno espera a que se caliente.
      return (null, p.indice, encendido + precalentar, null);
    }
    final aviso = AvisoPlan(
      minuto: inicio < precalentar ? 0 : inicio - precalentar,
      texto: texto,
      antesDePaso: p.indice,
    );
    return (aviso, p.indice, inicio < precalentar ? precalentar : null, null);
  }
  return null;
}
