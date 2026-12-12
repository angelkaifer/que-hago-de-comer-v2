import 'dart:math' as math;

import '../dominio/dia.dart';
import '../dominio/facetas.dart';
import '../dominio/grupo_plato.dart';
import '../dominio/receta.dart';
import 'senal.dart';

/// Lo que la app ha aprendido de los gustos de cada comensal.
///
/// Combina las señales (con olvido) con una previa deducida de ingredientes,
/// tipo de plato, estilo y comensales que suelen coincidir, al estilo de un
/// promedio bayesiano: con pocas señales manda la previa y con muchas, los
/// datos propios.
class ModeloGustos {
  ModeloGustos._(
    this._evidencia,
    this._peso,
    this._contexto,
    this._previas,
    this._similitud,
    this.k,
  );

  /// Calcula el modelo a partir de las señales.
  ///
  /// Args:
  ///   senales: todas las señales registradas.
  ///   recetas: recetas del recetario (para ingredientes y tipo de plato).
  ///   comensales: ids de los comensales a modelar.
  ///   hoy: día de referencia para el olvido.
  ///   popularidad: previa por receta cuando no se sabe nada (−1 a +1).
  ///   k: fuerza de la previa, en «señales equivalentes».
  ///
  /// Returns:
  ///   El modelo listo para consultar.
  factory ModeloGustos.calcular({
    required List<Senal> senales,
    required List<Receta> recetas,
    required List<int> comensales,
    required Dia hoy,
    Map<int, double> popularidad = const {},
    double k = 2,
  }) {
    final evidencia = <(int, int), double>{};
    final peso = <(int, int), double>{};
    final contexto = <(int, int), double>{};
    for (final s in senales) {
      final clave = (s.comensalId, s.recetaId);
      final o = s.olvido(hoy);
      if (s.tipo.esContexto) {
        contexto[clave] = (contexto[clave] ?? 0) + s.tipo.valor * o;
        continue;
      }
      evidencia[clave] =
          (evidencia[clave] ?? 0) + s.tipo.valor * s.tipo.peso * o;
      peso[clave] = (peso[clave] ?? 0) + s.tipo.peso * o;
    }
    double? bruta(int c, int r) {
      final n = peso[(c, r)];
      return n == null || n == 0 ? null : evidencia[(c, r)]! / n;
    }

    final similitud = <(int, int), double>{};
    for (final a in comensales) {
      for (final b in comensales) {
        if (a < b) {
          final s = _pearson([
            for (final r in recetas)
              if ((bruta(a, r.id), bruta(b, r.id)) case (final x?, final y?))
                (x, y),
          ]);
          similitud[(a, b)] = s;
          similitud[(b, a)] = s;
        }
      }
    }

    final previas = <(int, int), double>{};
    for (final c in comensales) {
      final porBase = <int, _Media>{};
      final porGrupo = <GrupoPlato, _Media>{};
      final porEstilo = <Estilo, _Media>{};
      for (final r in recetas) {
        final a = bruta(c, r.id);
        if (a == null) continue;
        // Lo negativo se propaga con el doble de fuerza (cf. YouTube).
        final w = peso[(c, r.id)]! * (a < 0 ? 2 : 1);
        for (final l in r.ingredientes) {
          if (l.baseId case final b?) (porBase[b] ??= _Media()).sumar(a, w);
        }
        (porGrupo[r.grupo] ??= _Media()).sumar(a, w);
        if (r.estilo case final e?) (porEstilo[e] ??= _Media()).sumar(a, w);
      }
      for (final r in recetas) {
        final partes = <(double, double)>[];
        final ingredientes = [
          for (final l in r.ingredientes) ?porBase[l.baseId]?.valor,
        ];
        if (ingredientes.isNotEmpty) {
          partes.add((
            pesoIngredientes,
            ingredientes.reduce((x, y) => x + y) / ingredientes.length,
          ));
        }
        if (porGrupo[r.grupo]?.valor case final g?) partes.add((pesoGrupo, g));
        if (porEstilo[r.estilo]?.valor case final e?) {
          partes.add((pesoEstilo, e));
        }
        final coinciden = _Media();
        for (final d in comensales) {
          final s = similitud[(c, d)] ?? 0;
          if (d != c && s > 0) {
            if (bruta(d, r.id) case final a?) coinciden.sumar(a, s);
          }
        }
        if (coinciden.valor case final v?) partes.add((pesoCoinciden, v));
        final total = partes.fold(0.0, (t, p) => t + p.$1);
        previas[(c, r.id)] = total == 0
            ? (popularidad[r.id] ?? 0)
            : partes.fold(0.0, (t, p) => t + p.$1 * p.$2) / total;
      }
    }
    return ModeloGustos._(evidencia, peso, contexto, previas, similitud, k);
  }

  final Map<(int, int), double> _evidencia;
  final Map<(int, int), double> _peso;
  final Map<(int, int), double> _contexto;
  final Map<(int, int), double> _previas;
  final Map<(int, int), double> _similitud;

  /// Fuerza de la previa.
  final double k;

  /// Afinidad de un comensal con una receta, de −1 a +1.
  ///
  /// Args:
  ///   comensalId: comensal.
  ///   recetaId: receta.
  ///
  /// Returns:
  ///   (señales + k × previa) ÷ (peso + k).
  double afinidad(int comensalId, int recetaId) {
    final clave = (comensalId, recetaId);
    final previa = _previas[clave] ?? 0;
    return ((_evidencia[clave] ?? 0) + k * previa) / ((_peso[clave] ?? 0) + k);
  }

  /// Previa: lo que se deduce sin señales propias sobre esa receta.
  ///
  /// Args:
  ///   comensalId: comensal.
  ///   recetaId: receta.
  ///
  /// Returns:
  ///   Valor de −1 a +1.
  double previa(int comensalId, int recetaId) =>
      _previas[(comensalId, recetaId)] ?? 0;

  /// Confianza: peso efectivo de las señales propias (0 si no hay).
  ///
  /// Args:
  ///   comensalId: comensal.
  ///   recetaId: receta.
  ///
  /// Returns:
  ///   Peso acumulado con olvido.
  double confianza(int comensalId, int recetaId) =>
      _peso[(comensalId, recetaId)] ?? 0;

  /// Penalización de contexto («Hoy no») que aún dura.
  ///
  /// Args:
  ///   comensalId: comensal.
  ///   recetaId: receta.
  ///
  /// Returns:
  ///   Valor negativo o 0; no forma parte de la afinidad de fondo.
  double contexto(int comensalId, int recetaId) =>
      _contexto[(comensalId, recetaId)] ?? 0;

  /// Cuánto coinciden dos comensales (correlación de −1 a +1).
  ///
  /// Args:
  ///   a: un comensal.
  ///   b: otro comensal.
  ///
  /// Returns:
  ///   0 si comparten menos de [minimoEnComun] recetas valoradas.
  double coincidencia(int a, int b) => _similitud[(a, b)] ?? 0;

  /// Recetas valoradas por ambos que hacen falta para calcular coincidencia.
  static const minimoEnComun = 5;

  /// Peso de los ingredientes en la previa.
  static const pesoIngredientes = 0.4;

  /// Peso del tipo de plato en la previa.
  static const pesoGrupo = 0.2;

  /// Peso del estilo (cuchara, horno…) en la previa.
  static const pesoEstilo = 0.2;

  /// Peso de los comensales que suelen coincidir en la previa.
  static const pesoCoinciden = 0.2;
}

class _Media {
  double _suma = 0;
  double _peso = 0;

  void sumar(double valor, double peso) {
    _suma += valor * peso;
    _peso += peso;
  }

  double? get valor => _peso == 0 ? null : _suma / _peso;
}

double _pearson(List<(double, double)> pares) {
  if (pares.length < ModeloGustos.minimoEnComun) return 0;
  final n = pares.length;
  final mx = pares.fold(0.0, (t, p) => t + p.$1) / n;
  final my = pares.fold(0.0, (t, p) => t + p.$2) / n;
  var sxy = 0.0, sxx = 0.0, syy = 0.0;
  for (final (x, y) in pares) {
    sxy += (x - mx) * (y - my);
    sxx += (x - mx) * (x - mx);
    syy += (y - my) * (y - my);
  }
  if (sxx == 0 || syy == 0) return 0;
  return sxy / math.sqrt(sxx * syy);
}
