import 'dart:convert';

import 'package:nucleo/nucleo.dart';

/// Hora del día (sin fecha) en que suena un aviso.
class HoraDia {
  /// Crea una hora del día.
  ///
  /// Args:
  ///   hora: hora local (0-23).
  ///   minuto: minuto (0-59).
  ///
  /// Throws:
  ///   ErrorDominio: si la hora o el minuto están fuera de rango.
  HoraDia(this.hora, this.minuto) {
    if (hora < 0 || hora > 23 || minuto < 0 || minuto > 59) {
      throw const ErrorDominio('La hora no es válida.');
    }
  }

  /// Lee una hora en formato `HH:MM`.
  ///
  /// Args:
  ///   texto: hora con dos puntos, p. ej. `18:00`.
  ///
  /// Returns:
  ///   La hora, o null si el texto no es una hora válida.
  static HoraDia? leer(String? texto) {
    final partes = texto?.split(':');
    if (partes == null || partes.length != 2) return null;
    final hora = int.tryParse(partes[0]);
    final minuto = int.tryParse(partes[1]);
    if (hora == null || minuto == null) return null;
    try {
      return HoraDia(hora, minuto);
    } on ErrorDominio {
      return null;
    }
  }

  /// Hora local (0-23).
  final int hora;

  /// Minuto (0-59).
  final int minuto;

  /// Formato `HH:MM`.
  String get texto =>
      '${hora.toString().padLeft(2, '0')}:${minuto.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is HoraDia && other.hora == hora && other.minuto == minuto;

  @override
  int get hashCode => Object.hash(hora, minuto);

  @override
  String toString() => texto;
}

/// Aviso diario con nombre elegido por el usuario (p. ej. «Merienda 18:00»).
class AvisoConNombre {
  /// Crea un aviso con nombre.
  ///
  /// Args:
  ///   id: identificador estable dentro del plan (1 o más).
  ///   nombre: nombre visible; se recortan los espacios.
  ///   hora: hora a la que suena cada día.
  ///
  /// Throws:
  ///   ErrorDominio: si el nombre está vacío o supera [maxNombre] caracteres.
  AvisoConNombre({required this.id, required String nombre, required this.hora})
    : nombre = nombre.trim() {
    if (this.nombre.isEmpty) {
      throw const ErrorDominio('Ponle un nombre al aviso.');
    }
    if (this.nombre.length > maxNombre) {
      throw const ErrorDominio(
        'El nombre del aviso admite como mucho $maxNombre caracteres.',
      );
    }
  }

  /// Longitud máxima del nombre.
  static const maxNombre = 30;

  /// Identificador estable dentro del plan.
  final int id;

  /// Nombre visible, p. ej. «Merienda».
  final String nombre;

  /// Hora a la que suena cada día.
  final HoraDia hora;
}

/// Configuración completa de los avisos de la app.
///
/// Los avisos automáticos recuerdan decidir la comida y la cena; los avisos
/// con nombre son recordatorios diarios que define el usuario.
class PlanAvisos {
  /// Crea un plan de avisos.
  ///
  /// Args:
  ///   automaticos: si suenan los avisos de comida y cena.
  ///   comida: hora del aviso de la comida.
  ///   cena: hora del aviso de la cena.
  ///   conNombreActivos: si suenan los avisos con nombre.
  ///   conNombre: avisos con nombre, en el orden en que se muestran.
  ///
  /// Throws:
  ///   ErrorDominio: si hay más de [maxConNombre] avisos con nombre o algún
  ///   id repetido.
  PlanAvisos({
    required this.automaticos,
    required this.comida,
    required this.cena,
    required this.conNombreActivos,
    required List<AvisoConNombre> conNombre,
  }) : conNombre = List.unmodifiable(conNombre) {
    if (conNombre.length > maxConNombre) {
      throw const ErrorDominio(
        'Puedes tener como mucho $maxConNombre avisos con nombre.',
      );
    }
    if (conNombre.map((a) => a.id).toSet().length != conNombre.length) {
      throw const ErrorDominio('Hay avisos repetidos.');
    }
  }

  /// Plan inicial: todo apagado, comida a las 12:30 y cena a las 20:00.
  factory PlanAvisos.inicial() => PlanAvisos(
    automaticos: false,
    comida: HoraDia(12, 30),
    cena: HoraDia(20, 0),
    conNombreActivos: false,
    conNombre: const [],
  );

  /// Lee el plan guardado.
  ///
  /// Un JSON dañado o ausente da el plan inicial; así un fallo en los
  /// ajustes nunca impide abrir la app.
  ///
  /// Args:
  ///   json: plan guardado con [aJson], o null.
  ///   recordatorioAntiguo: hora `HH:MM` del recordatorio único de versiones
  ///     anteriores; si no hay plan, activa los automáticos con esa hora para
  ///     la comida.
  ///
  /// Returns:
  ///   El plan.
  factory PlanAvisos.leer(String? json, {String? recordatorioAntiguo}) {
    final inicial = PlanAvisos.inicial();
    if (json == null || json.isEmpty) {
      final antigua = HoraDia.leer(recordatorioAntiguo);
      return antigua == null
          ? inicial
          : inicial.copiar(automaticos: true, comida: antigua);
    }
    try {
      final mapa = jsonDecode(json) as Map<String, dynamic>;
      return PlanAvisos(
        automaticos: mapa['automaticos'] as bool,
        comida: HoraDia.leer(mapa['comida'] as String) ?? inicial.comida,
        cena: HoraDia.leer(mapa['cena'] as String) ?? inicial.cena,
        conNombreActivos: mapa['conNombreActivos'] as bool,
        conNombre: [
          for (final a in mapa['conNombre'] as List<dynamic>)
            AvisoConNombre(
              id: (a as Map<String, dynamic>)['id'] as int,
              nombre: a['nombre'] as String,
              hora: HoraDia.leer(a['hora'] as String)!,
            ),
        ],
      );
    } on Object {
      return inicial;
    }
  }

  /// Máximo de avisos con nombre.
  static const maxConNombre = 10;

  /// Si suenan los avisos de comida y cena.
  final bool automaticos;

  /// Hora del aviso de la comida.
  final HoraDia comida;

  /// Hora del aviso de la cena.
  final HoraDia cena;

  /// Si suenan los avisos con nombre.
  final bool conNombreActivos;

  /// Avisos con nombre, en orden de alta.
  final List<AvisoConNombre> conNombre;

  /// Hora del aviso automático de un momento.
  ///
  /// Args:
  ///   momento: comida o cena.
  ///
  /// Returns:
  ///   Su hora.
  HoraDia horaDe(Momento momento) => switch (momento) {
    Momento.comida => comida,
    Momento.cena => cena,
  };

  /// Copia el plan cambiando lo indicado.
  ///
  /// Args:
  ///   automaticos: nuevo estado de los automáticos.
  ///   comida: nueva hora de la comida.
  ///   cena: nueva hora de la cena.
  ///   conNombreActivos: nuevo estado de los avisos con nombre.
  ///   conNombre: nueva lista de avisos con nombre.
  ///
  /// Returns:
  ///   El plan nuevo.
  PlanAvisos copiar({
    bool? automaticos,
    HoraDia? comida,
    HoraDia? cena,
    bool? conNombreActivos,
    List<AvisoConNombre>? conNombre,
  }) => PlanAvisos(
    automaticos: automaticos ?? this.automaticos,
    comida: comida ?? this.comida,
    cena: cena ?? this.cena,
    conNombreActivos: conNombreActivos ?? this.conNombreActivos,
    conNombre: conNombre ?? this.conNombre,
  );

  /// Cambia la hora del aviso automático de un momento.
  ///
  /// Args:
  ///   momento: comida o cena.
  ///   hora: nueva hora.
  ///
  /// Returns:
  ///   El plan nuevo.
  PlanAvisos conHora(Momento momento, HoraDia hora) => switch (momento) {
    Momento.comida => copiar(comida: hora),
    Momento.cena => copiar(cena: hora),
  };

  /// Añade o sustituye un aviso con nombre.
  ///
  /// Args:
  ///   nombre: nombre del aviso.
  ///   hora: hora del aviso.
  ///   id: aviso a sustituir; null para añadir uno nuevo.
  ///
  /// Returns:
  ///   El plan nuevo; añadir activa los avisos con nombre.
  ///
  /// Throws:
  ///   ErrorDominio: si el nombre no es válido o se supera el máximo.
  PlanAvisos guardarConNombre(String nombre, HoraDia hora, {int? id}) {
    if (id == null) {
      final nuevoId = conNombre.fold(0, (m, a) => a.id > m ? a.id : m) + 1;
      return copiar(
        conNombreActivos: true,
        conNombre: [
          ...conNombre,
          AvisoConNombre(id: nuevoId, nombre: nombre, hora: hora),
        ],
      );
    }
    return copiar(
      conNombre: [
        for (final a in conNombre)
          a.id == id ? AvisoConNombre(id: id, nombre: nombre, hora: hora) : a,
      ],
    );
  }

  /// Quita un aviso con nombre.
  ///
  /// Args:
  ///   id: aviso a quitar.
  ///
  /// Returns:
  ///   El plan nuevo.
  PlanAvisos quitarConNombre(int id) =>
      copiar(conNombre: [...conNombre.where((a) => a.id != id)]);

  /// Avisos que deben sonar cada día según el plan.
  ///
  /// Los automáticos usan los ids 1 (comida) y 2 (cena); los avisos con
  /// nombre, 100 más su id, para que nunca se pisen.
  ///
  /// Args:
  ///   textoComida: título y cuerpo del aviso de la comida.
  ///   textoCena: título y cuerpo del aviso de la cena.
  ///   cuerpoConNombre: cuerpo de un aviso con nombre a partir de su nombre.
  ///
  /// Returns:
  ///   Los avisos a programar; vacío si todo está apagado.
  List<AvisoDiario> diarios({
    required (String, String) textoComida,
    required (String, String) textoCena,
    required String Function(String nombre) cuerpoConNombre,
  }) => [
    if (automaticos) ...[
      AvisoDiario(1, comida, textoComida.$1, textoComida.$2),
      AvisoDiario(2, cena, textoCena.$1, textoCena.$2),
    ],
    if (conNombreActivos)
      for (final a in conNombre)
        AvisoDiario(100 + a.id, a.hora, a.nombre, cuerpoConNombre(a.nombre)),
  ];

  /// Serializa el plan para guardarlo en los ajustes.
  ///
  /// Returns:
  ///   El JSON del plan.
  String aJson() => jsonEncode({
    'automaticos': automaticos,
    'comida': comida.texto,
    'cena': cena.texto,
    'conNombreActivos': conNombreActivos,
    'conNombre': [
      for (final a in conNombre)
        {'id': a.id, 'nombre': a.nombre, 'hora': a.hora.texto},
    ],
  });
}

/// Aviso diario listo para programar en el sistema.
class AvisoDiario {
  /// Crea un aviso diario.
  ///
  /// Args:
  ///   id: identificador de la notificación en el sistema.
  ///   hora: hora a la que suena cada día.
  ///   titulo: título de la notificación.
  ///   cuerpo: texto de la notificación.
  const AvisoDiario(this.id, this.hora, this.titulo, this.cuerpo);

  /// Identificador de la notificación en el sistema.
  final int id;

  /// Hora a la que suena cada día.
  final HoraDia hora;

  /// Título de la notificación.
  final String titulo;

  /// Texto de la notificación.
  final String cuerpo;
}
