import 'package:meta/meta.dart';

/// Día del calendario, sin hora, en la zona horaria del dispositivo.
@immutable
class Dia implements Comparable<Dia> {
  /// Crea un día a partir de año, mes y día.
  Dia(int anio, int mes, int dia) : _fecha = DateTime.utc(anio, mes, dia);

  /// Toma el día local de una fecha y hora.
  ///
  /// Args:
  ///   momento: fecha y hora local.
  ///
  /// Returns:
  ///   El día de esa fecha.
  factory Dia.de(DateTime momento) =>
      Dia(momento.year, momento.month, momento.day);

  /// Día al que pertenece el momento de una hora: la cena va de 18:30
  /// a 04:00, así que de madrugada sigue siendo la cena del día
  /// anterior, no una cena nueva.
  ///
  /// Args:
  ///   ahora: fecha y hora local.
  ///
  /// Returns:
  ///   El día de la comida o la cena en curso.
  factory Dia.delMomento(DateTime ahora) {
    final dia = Dia.de(ahora);
    return ahora.hour * 60 + ahora.minute < 4 * 60 ? dia.sumar(-1) : dia;
  }

  /// Lee un día en formato `YYYY-MM-DD`.
  ///
  /// Args:
  ///   iso: texto como `2026-12-11`.
  ///
  /// Returns:
  ///   El día.
  ///
  /// Throws:
  ///   FormatException: si el texto no es una fecha válida.
  factory Dia.parse(String iso) {
    final partes = iso.split('-');
    if (partes.length != 3) throw FormatException('Fecha no válida', iso);
    final dia = Dia(
      int.parse(partes[0]),
      int.parse(partes[1]),
      int.parse(partes[2]),
    );
    if (dia.iso != iso) throw FormatException('Fecha no válida', iso);
    return dia;
  }

  Dia._(this._fecha);

  final DateTime _fecha;

  /// Año.
  int get anio => _fecha.year;

  /// Mes (1-12).
  int get mes => _fecha.month;

  /// Día del mes.
  int get dia => _fecha.day;

  /// Día de la semana: 1 lunes a 7 domingo.
  int get diaSemana => _fecha.weekday;

  /// Sábado o domingo.
  bool get esFinDeSemana =>
      _fecha.weekday == DateTime.saturday || _fecha.weekday == DateTime.sunday;

  /// Texto `YYYY-MM-DD`, el formato en que se guarda.
  String get iso =>
      '${anio.toString().padLeft(4, '0')}-${mes.toString().padLeft(2, '0')}-'
      '${dia.toString().padLeft(2, '0')}';

  /// Día desplazado [dias] días (negativo hacia atrás).
  Dia sumar(int dias) => Dia._(_fecha.add(Duration(days: dias)));

  /// Días que van de [otro] a este día (positivo si [otro] es anterior).
  int diasDesde(Dia otro) => _fecha.difference(otro._fecha).inDays;

  @override
  int compareTo(Dia otro) => _fecha.compareTo(otro._fecha);

  @override
  bool operator ==(Object other) => other is Dia && other._fecha == _fecha;

  @override
  int get hashCode => _fecha.hashCode;

  @override
  String toString() => iso;
}
