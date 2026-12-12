import 'package:nucleo/nucleo.dart';

import '../l10n/app_localizations.dart';

/// Nombre de una partida de gasto (y sección del súper).
///
/// Args:
///   textos: textos de la app.
///   categoria: partida.
///
/// Returns:
///   El nombre para mostrar.
String nombreCategoria(Textos textos, CategoriaGasto categoria) =>
    switch (categoria) {
      CategoriaGasto.frutaVerdura => textos.catFrutaVerdura,
      CategoriaGasto.pan => textos.catPan,
      CategoriaGasto.carne => textos.catCarne,
      CategoriaGasto.pescado => textos.catPescado,
      CategoriaGasto.lacteosHuevos => textos.catLacteosHuevos,
      CategoriaGasto.despensa => textos.catDespensa,
      CategoriaGasto.congelados => textos.catCongelados,
      CategoriaGasto.bebidas => textos.catBebidas,
      CategoriaGasto.menaje => textos.catMenaje,
      CategoriaGasto.otros => textos.catOtros,
    };

/// Euros con dos decimales y coma: «12,40 €».
///
/// Args:
///   euros: importe.
///
/// Returns:
///   El texto.
String euros(double euros) => importeEn(euros, 'EUR');

/// Símbolo de una moneda («€», «£», «$») o su código si no tiene.
///
/// Args:
///   moneda: código ISO 4217.
///
/// Returns:
///   El símbolo.
String simboloMoneda(String moneda) =>
    const {'EUR': '€', 'GBP': '£', 'USD': r'$'}[moneda] ?? moneda;

/// Importe con dos decimales y el símbolo de su moneda.
///
/// Args:
///   importe: cantidad.
///   moneda: código ISO 4217.
///
/// Returns:
///   El texto, p. ej. «3,20 £».
String importeEn(double importe, String moneda) =>
    '${importe.toStringAsFixed(2).replaceAll('.', ',')}\u00a0'
    '${simboloMoneda(moneda)}';
