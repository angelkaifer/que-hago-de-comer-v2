import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

/// Reloj real del dispositivo, en hora local.
class RelojSistema implements Reloj {
  /// Crea el reloj del sistema.
  const RelojSistema();

  @override
  DateTime ahora() => DateTime.now();
}

/// Minutos que se adelanta el reloj en una compilación de prueba
/// (`--dart-define=ADELANTO_MINUTOS=…`); 0 en la app publicada.
const adelantoMinutos = int.fromEnvironment('ADELANTO_MINUTOS');

/// Cuenta las veces que la app vuelve a primer plano.
///
/// Al volver, todo lo que depende de «hoy» se recalcula: si la app se
/// quedó abierta de un día para otro, no se sigue mostrando el de ayer.
class Despertares extends Notifier<int> {
  @override
  int build() => 0;

  /// Anota que la app ha vuelto a primer plano.
  void despertar() => state++;
}

/// Veces que la app ha vuelto a primer plano.
final despertaresProvider = NotifierProvider<Despertares, int>(Despertares.new);

/// Proveedor del reloj; las pruebas lo sustituyen por uno fijo.
///
/// Se recrea cada vez que la app vuelve a primer plano, para que quien
/// dependa de él vuelva a leer la hora.
final relojProvider = Provider<Reloj>(
  (ref) => RelojDeLaApp(ref.watch(despertaresProvider)),
);

/// Reloj de la app: la hora del sistema más [adelantoMinutos].
///
/// Cada vuelta a primer plano crea uno nuevo (distinto del anterior), para
/// que quien dependa de la hora vuelva a calcular.
class RelojDeLaApp implements Reloj {
  /// Crea el reloj.
  ///
  /// Args:
  ///   despertar: número de vuelta a primer plano en que se creó.
  const RelojDeLaApp(this.despertar);

  /// Número de vuelta a primer plano en que se creó.
  final int despertar;

  @override
  DateTime ahora() =>
      DateTime.now().add(const Duration(minutes: adelantoMinutos));
}
