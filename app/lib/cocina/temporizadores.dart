import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Un temporizador con nombre del modo cocina.
///
/// Cuenta contra la hora de fin, no segundo a segundo: si el móvil congela
/// la app en segundo plano, al volver marca lo que de verdad queda.
@immutable
class Temporizador {
  /// Crea un temporizador.
  ///
  /// Args:
  ///   id: identificador (el paso del guion o un número libre).
  ///   nombre: para qué es («Lentejas»).
  ///   total: duración completa.
  ///   restante: lo que faltaba la última vez que se miró.
  ///   fin: hora a la que acaba, si está en marcha.
  const Temporizador({
    required this.id,
    required this.nombre,
    required this.total,
    required this.restante,
    this.fin,
  });

  /// Identificador.
  final int id;

  /// Para qué es.
  final String nombre;

  /// Duración completa.
  final Duration total;

  /// Lo que falta.
  final Duration restante;

  /// Hora de fin si está contando; null si está en pausa o acabado.
  final DateTime? fin;

  /// Si está contando.
  bool get enMarcha => fin != null;

  /// Si ya ha llegado a cero.
  bool get cumplido => restante <= Duration.zero;

  /// Copia en marcha desde [ahora].
  Temporizador arrancar(DateTime ahora) => Temporizador(
    id: id,
    nombre: nombre,
    total: total,
    restante: restante,
    fin: ahora.add(restante),
  );

  /// Copia parada con lo que falta en [ahora].
  Temporizador parar(DateTime ahora) => Temporizador(
    id: id,
    nombre: nombre,
    total: total,
    restante: _queda(ahora),
  );

  Duration _queda(DateTime ahora) {
    final f = fin;
    if (f == null) return restante;
    final queda = f.difference(ahora);
    return queda.isNegative ? Duration.zero : queda;
  }

  /// Copia con lo que falta en [ahora], parada si ya acabó.
  Temporizador en(DateTime ahora) {
    if (!enMarcha) return this;
    final queda = _queda(ahora);
    return Temporizador(
      id: id,
      nombre: nombre,
      total: total,
      restante: queda,
      fin: queda == Duration.zero ? null : fin,
    );
  }
}

/// Varios temporizadores a la vez, que siguen contando al cambiar de paso.
///
/// La hora sale de `clock` (en las pruebas la controla el tiempo simulado).
class Temporizadores extends Notifier<List<Temporizador>> {
  @override
  List<Temporizador> build() => const [];

  /// Temporizadores actuales, para leerlos fuera de la interfaz.
  List<Temporizador> get lista => state;

  /// Pone en marcha, pausa o reanuda el temporizador de un id.
  ///
  /// Si no existe o ya terminó, empieza de nuevo con [total].
  ///
  /// Args:
  ///   id: identificador.
  ///   nombre: para qué es.
  ///   total: duración.
  ///
  /// Returns:
  ///   El temporizador tal como queda.
  Temporizador alternar(int id, String nombre, Duration total) {
    final ahora = clock.now();
    final actual = state.where((t) => t.id == id).firstOrNull?.en(ahora);
    final nuevo = actual == null || actual.cumplido
        ? Temporizador(
            id: id,
            nombre: nombre,
            total: total,
            restante: total,
          ).arrancar(ahora)
        : actual.enMarcha
        ? actual.parar(ahora)
        : actual.arrancar(ahora);
    state = [
      for (final t in state)
        if (t.id != id) t,
      nuevo,
    ];
    return nuevo;
  }

  /// Pausa todos los que cuentan o, si ninguno cuenta, reanuda los parados.
  void pausarTodos() {
    final ahora = clock.now();
    final actuales = [for (final t in state) t.en(ahora)];
    final alguno = actuales.any((t) => t.enMarcha);
    state = [
      for (final t in actuales)
        t.cumplido
            ? t
            : alguno
            ? t.parar(ahora)
            : t.arrancar(ahora),
    ];
  }

  /// Quita un temporizador.
  ///
  /// Args:
  ///   id: identificador.
  void quitar(int id) => state = [
    for (final t in state)
      if (t.id != id) t,
  ];

  /// Pone al día lo que falta a cada uno según la hora.
  ///
  /// Returns:
  ///   Los que han llegado a cero desde la última vez.
  List<Temporizador> tic() {
    final ahora = clock.now();
    final cumplidos = <Temporizador>[];
    state = [
      for (final t in state)
        () {
          final n = t.en(ahora);
          if (t.enMarcha && n.cumplido) cumplidos.add(n);
          return n;
        }(),
    ];
    return cumplidos;
  }
}

/// Temporizadores de la sesión de cocina en curso.
final temporizadoresProvider =
    NotifierProvider.autoDispose<Temporizadores, List<Temporizador>>(
      Temporizadores.new,
    );
