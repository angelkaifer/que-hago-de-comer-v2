import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/reloj.dart';
import '../datos/consultas.dart';

/// Lo que se elige antes de pedir propuestas o de cocinar.
///
/// El momento y el tiempo se eligen en Hoy; quién come se elige en la ficha
/// de cada receta («¿Para quién?») y vale para ese día y ese momento.
@immutable
class PeticionPropuestas {
  /// Crea una petición.
  ///
  /// Args:
  ///   momento: comida o cena; null sigue la hora (franjas 04:00-18:30 comida, 18:30-04:00 cena).
  ///   presentes: quienes comen; null significa los habituales.
  ///   presentesPara: día y momento para los que se eligieron los presentes.
  ///   minutos: tiempo disponible; null sin límite.
  const PeticionPropuestas({
    this.momento,
    this.presentes,
    this.presentesPara,
    this.minutos,
    this.minutosTocados = false,
  });

  /// Momento elegido a mano, o null.
  final Momento? momento;

  /// Comensales marcados, o null si no se ha tocado (los habituales).
  final Set<int>? presentes;

  /// Día y momento a los que se refiere [presentes].
  final (Dia, Momento)? presentesPara;

  /// Minutos disponibles, o null.
  final int? minutos;

  /// Si el tiempo se eligió a mano; si no, manda el tiempo habitual del
  /// perfil de quien cocina.
  final bool minutosTocados;

  /// Momento efectivo.
  ///
  /// Args:
  ///   ahora: hora local actual.
  ///
  /// Returns:
  ///   El elegido o el que toca por la hora.
  Momento momentoEn(DateTime ahora) => momento ?? Momento.para(ahora);

  /// Presentes efectivos.
  ///
  /// Args:
  ///   todos: todos los comensales registrados, habituales o no.
  ///   para: día y momento de ahora.
  ///
  /// Returns:
  ///   Los marcados para ese día y momento que sigan registrados; si no se
  ///   ha elegido nada para ellos, quienes comen en casa habitualmente.
  Set<int> presentesEntre(List<Comensal> todos, (Dia, Momento) para) {
    final ids = {for (final c in todos) c.id};
    if (presentes case final marcados? when presentesPara == para) {
      return marcados.intersection(ids);
    }
    return {
      for (final c in todos)
        if (c.activo) c.id,
    };
  }

  /// Copia con otros valores.
  PeticionPropuestas _con({
    Momento? momento,
    Set<int>? presentes,
    (Dia, Momento)? presentesPara,
    int? minutos,
    bool sinLimite = false,
    bool? minutosTocados,
  }) => PeticionPropuestas(
    momento: momento ?? this.momento,
    presentes: presentes ?? this.presentes,
    presentesPara: presentesPara ?? this.presentesPara,
    minutos: sinLimite ? null : (minutos ?? this.minutos),
    minutosTocados: minutosTocados ?? this.minutosTocados,
  );
}

/// Opciones de tiempo que ofrece Hoy; null es «sin límite».
const opcionesMinutos = <int?>[20, 40, 60, null];

/// Estado de la petición: momento, quién come y tiempo disponible.
class PeticionControlador extends Notifier<PeticionPropuestas> {
  @override
  PeticionPropuestas build() => const PeticionPropuestas();

  /// Fija el momento.
  ///
  /// Args:
  ///   momento: comida o cena.
  void elegirMomento(Momento momento) => state = state._con(momento: momento);

  /// Fija quién come en un día y momento.
  ///
  /// Args:
  ///   marcados: comensales que comen.
  ///   para: día y momento de la elección.
  void fijarPresentes(Set<int> marcados, (Dia, Momento) para) =>
      state = state._con(presentes: {...marcados}, presentesPara: para);

  /// Marca o desmarca a un comensal.
  ///
  /// Args:
  ///   id: comensal.
  ///   marcados: presentes que se ven ahora en pantalla.
  ///   para: día y momento de la elección.
  void alternar(int id, Set<int> marcados, (Dia, Momento) para) {
    final actuales = {...marcados};
    if (!actuales.remove(id)) actuales.add(id);
    fijarPresentes(actuales, para);
  }

  /// Fija el tiempo disponible.
  ///
  /// Args:
  ///   minutos: minutos, o null sin límite.
  void elegirMinutos(int? minutos) => state = state._con(
    minutos: minutos,
    sinLimite: minutos == null,
    minutosTocados: true,
  );
}

/// Proveedor de la petición en curso.
final peticionProvider =
    NotifierProvider<PeticionControlador, PeticionPropuestas>(
      PeticionControlador.new,
    );

/// Día y momento de ahora, según la hora y el momento elegido en Hoy.
final ahoraParaProvider = Provider<(Dia, Momento)>((ref) {
  final ahora = ref.watch(relojProvider).ahora();
  return (Dia.de(ahora), ref.watch(peticionProvider).momentoEn(ahora));
});

/// Quienes comen ahora: lo elegido en «¿Para quién?» para este día y
/// momento o, si no se ha elegido, quienes comen en casa habitualmente.
final presentesProvider = Provider<Set<int>>((ref) {
  final todos = ref.watch(comensalesTodosProvider).value ?? const <Comensal>[];
  return ref
      .watch(peticionProvider)
      .presentesEntre(todos, ref.watch(ahoraParaProvider));
});
