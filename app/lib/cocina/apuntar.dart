import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/reloj.dart';
import '../datos/consultas.dart';
import '../datos/proveedores.dart';
import '../hoy/apunte.dart';
import '../hoy/peticion.dart';

/// Apunta una receta como la comida o cena de ahora con quienes comen.
///
/// El momento es el de Hoy (o el de la hora); quienes comen, los elegidos
/// en «¿Para quién?» (o, por defecto, los habituales).
///
/// Args:
///   ref: acceso a los proveedores.
///   recetaId: receta a apuntar.
///   cocinado: se ha cocinado ahora; si es un resto, no toca la despensa.
///   presentes: quienes comen, si no son los de «¿Para quién?».
///
/// Returns:
///   El apunte, con lo necesario para deshacerlo.
///
/// Throws:
///   ErrorDominio: si no se puede registrar (p. ej. por una dieta estricta).
Future<Apunte> apuntarHoy(
  WidgetRef ref,
  int recetaId, {
  bool cocinado = true,
  Set<int>? presentes,
}) async {
  await ref.read(comensalesTodosProvider.future);
  final ahora = ref.read(relojProvider).ahora();
  final dia = Dia.delMomento(ahora);
  final momento = ref.read(peticionProvider).momentoEn(ahora);
  final previa = await ref
      .read(registrarComidaProvider)
      .call(
        dia: dia,
        momento: momento,
        recetaId: recetaId,
        presentes: presentes ?? ref.read(presentesProvider),
      );
  // Lo cocinado ya no está seguro en la despensa: «quizá queda algo».
  if (cocinado) {
    await ref.read(gestionarDespensaProvider).cocinada(recetaId, dia);
  }
  ref
    ..invalidate(historialProvider)
    ..invalidate(despensaProvider);
  return Apunte(dia: dia, momento: momento, previa: previa);
}
