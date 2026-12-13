import 'package:nucleo/nucleo.dart';

import '../l10n/app_localizations.dart';

/// Título de la explicación de la lista de la compra.
const tituloListaCompra = 'La lista de la compra, sin apuntarla a mano';

/// La lista de la compra explicada con ejemplos, para la presentación
/// de compras y guardado del perfil.
const explicacionListaCompra =
    'Cuando eliges un plato, lo que falta para hacerlo pasa solo a la '
    'lista de la compra: si la tortilla necesita huevos y no quedan, '
    'los huevos aparecen en la lista. También puedes apuntar tú '
    'cualquier cosa en un momento, o marcar en la despensa lo que se '
    'ha acabado, y aparecerá igual. La lista va ordenada por las '
    'secciones del súper (fruta y verdura, carne, pan…) para no dar '
    'vueltas, y al volver de comprar marcas lo comprado y entra solo '
    'en la despensa. Así no tienes que acordarte de apuntar nada ni '
    'de tacharlo al llegar a casa.';

/// La misma idea en corto, para la invitación a la despensa.
const explicacionListaCompraCorta =
    'Y la lista de la compra sale casi sola: lo que falta para el plato '
    'que elijas y lo que marques que se ha acabado aparece en la lista, '
    'ordenado por las secciones del súper. Al comprar, marcas lo '
    'comprado y entra solo en la despensa.';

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
