import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../cocina/asistente.dart'
    show
        claveHoraCena,
        claveHoraComida,
        horaCenaPorDefecto,
        horaComidaPorDefecto;
import '../datos/proveedores.dart';
import 'tu_cocina.dart';

/// Claves del perfil de quien cocina habitualmente.
const clavePerfilNombre = 'perfil_nombre';
const clavePerfilTrato = 'perfil_trato';
const clavePerfilFuegos = 'perfil_fuegos';
const clavePerfilHorno = 'perfil_horno';
const clavePerfilTiempoSemana = 'perfil_tiempo_semana';
const clavePerfilTiempoFinde = 'perfil_tiempo_finde';
const clavePerfilPresupuesto = 'perfil_presupuesto';

/// Nombre visible del presupuesto, en llano: «presupuesto de la compra»
/// sonaba a contabilidad y no se entendía qué hacía.
const tituloGastoComida = 'Gasto en comida';

/// Qué hace el gasto en comida, explicado sin rodeos.
const explicacionGastoComida =
    'No es un límite ni tienes que decir cuánto gastas. Solo le dice a '
    'la app si prefieres ideas de platos más baratas o si puede proponer '
    'también ingredientes más caros. Es opcional: si no tocas nada, se '
    'queda en Normal.';

/// Hora guardada como `HH:MM`, o la habitual si falta o no se entiende.
///
/// Args:
///   texto: valor guardado, o null.
///   porDefecto: hora habitual de ese momento.
///
/// Returns:
///   Hora y minuto.
(int, int) horaDesdeTexto(String? texto, (int, int) porDefecto) {
  final partes = (texto ?? '').split(':');
  if (partes.length != 2) return porDefecto;
  final hora = int.tryParse(partes[0]);
  final minuto = int.tryParse(partes[1]);
  if (hora == null || minuto == null) return porDefecto;
  if (hora < 0 || hora > 23 || minuto < 0 || minuto > 59) return porDefecto;
  return (hora, minuto);
}

/// Hora como `HH:MM` para guardar y para enseñar.
///
/// Args:
///   hora: hora y minuto.
///
/// Returns:
///   El texto, p. ej. `14:00`.
String textoHora((int, int) hora) =>
    '${hora.$1.toString().padLeft(2, '0')}:'
    '${hora.$2.toString().padLeft(2, '0')}';

/// Clave del perfil ya hecho o saltado (`1` sí): no se insiste al arrancar.
const clavePerfilHecho = 'perfil_hecho';

/// Cómo quiere quien cocina que le hable el asistente.
enum Trato {
  /// Al grano, sin rodeos.
  directo('directo'),

  /// Cercano, como de la familia.
  cercano('cercano'),

  /// Con un toque de humor.
  conHumor('humor');

  const Trato(this.clave);

  /// Valor guardado en ajustes.
  final String clave;

  /// Trato desde el valor guardado; cercano si no hay o no se reconoce.
  static Trato desde(String? clave) =>
      values.firstWhere((t) => t.clave == clave, orElse: () => Trato.cercano);
}

/// Presupuesto orientativo de la compra, sin cifras obligatorias.
enum Presupuesto {
  /// Sin fijar.
  sinFijar('sin_fijar'),

  /// Ajustado: conviene mirar el gasto.
  ajustado('ajustado'),

  /// Normal.
  normal('normal'),

  /// Holgado.
  holgado('holgado');

  const Presupuesto(this.clave);

  /// Valor guardado en ajustes.
  final String clave;

  /// Presupuesto desde el valor guardado; sin fijar si no se eligió
  /// en Ajustes: no se guarda «normal» como elección de nadie.
  static Presupuesto desde(String? clave) => switch (clave) {
    'ajustado' => Presupuesto.ajustado,
    'normal' => Presupuesto.normal,
    'holgado' => Presupuesto.holgado,
    _ => Presupuesto.sinFijar,
  };

  /// Presupuesto del núcleo, para que el motor y el menú ordenen las
  /// ideas según el gasto declarado.
  PresupuestoCompra get paraPropuestas => switch (this) {
    Presupuesto.ajustado => PresupuestoCompra.ajustado,
    Presupuesto.holgado => PresupuestoCompra.holgado,
    _ => PresupuestoCompra.normal,
  };
}

/// Perfil de la persona que suele cocinar: con quien habla la app.
///
/// Los comensales siguen siendo la familia entera, incluido quien cocina;
/// de sus gustos y alergias aprende la recomendación. Este perfil adapta
/// al asistente a esa persona: cómo le habla, su cocina y su tiempo.
class PerfilCocinero {
  /// Crea el perfil.
  const PerfilCocinero({
    this.nombre = '',
    this.trato = Trato.cercano,
    this.fuegos = 4,
    this.horno = true,
    this.tiempoSemana = 40,
    this.tiempoFinde = 60,
    this.horaComida = horaComidaPorDefecto,
    this.horaCena = horaCenaPorDefecto,
    this.presupuesto = Presupuesto.sinFijar,
  });

  /// Nombre de quien cocina habitualmente.
  final String nombre;

  /// Cómo quiere que le hable el asistente.
  final Trato trato;

  /// Fuegos de su cocina (1 a 6).
  final int fuegos;

  /// Si tiene horno.
  final bool horno;

  /// Minutos habituales entre semana; 0 es sin límite.
  final int tiempoSemana;

  /// Minutos habituales el fin de semana; 0 es sin límite.
  final int tiempoFinde;

  /// Hora a la que se suele comer (hora y minuto).
  final (int, int) horaComida;

  /// Hora a la que se suele cenar (hora y minuto).
  final (int, int) horaCena;

  /// Presupuesto orientativo de la compra.
  final Presupuesto presupuesto;

  /// Tiempo habitual para un día: finde sábado y domingo.
  ///
  /// Args:
  ///   dia: día consultado.
  ///
  /// Returns:
  ///   Minutos, o null si es sin límite.
  int? tiempoPara(DateTime dia) {
    final minutos = dia.weekday >= DateTime.saturday
        ? tiempoFinde
        : tiempoSemana;
    return minutos == 0 ? null : minutos;
  }

  /// Copia con cambios.
  PerfilCocinero copiar({
    String? nombre,
    Trato? trato,
    int? fuegos,
    bool? horno,
    int? tiempoSemana,
    int? tiempoFinde,
    (int, int)? horaComida,
    (int, int)? horaCena,
    Presupuesto? presupuesto,
  }) => PerfilCocinero(
    nombre: nombre ?? this.nombre,
    trato: trato ?? this.trato,
    fuegos: fuegos ?? this.fuegos,
    horno: horno ?? this.horno,
    tiempoSemana: tiempoSemana ?? this.tiempoSemana,
    tiempoFinde: tiempoFinde ?? this.tiempoFinde,
    horaComida: horaComida ?? this.horaComida,
    horaCena: horaCena ?? this.horaCena,
    presupuesto: presupuesto ?? this.presupuesto,
  );
}

/// Lee y guarda el perfil en los ajustes.
class PerfilControlador extends AsyncNotifier<PerfilCocinero> {
  @override
  Future<PerfilCocinero> build() async {
    final ajustes = ref.read(repositorioAjustesProvider);
    // Fuegos y horno se precargan de «Tu cocina y tus horarios» si el perfil aún no los
    // fijó: una sola verdad visible en Ajustes.
    final cocina = leerCocina(await ajustes.leer(claveCocina));
    int minutos(String? valor, int porDefecto) =>
        int.tryParse(valor ?? '') ?? porDefecto;
    return PerfilCocinero(
      nombre: await ajustes.leer(clavePerfilNombre) ?? '',
      trato: Trato.desde(await ajustes.leer(clavePerfilTrato)),
      fuegos: minutos(
        await ajustes.leer(clavePerfilFuegos),
        cocina.fuegos,
      ).clamp(1, 6),
      horno: switch (await ajustes.leer(clavePerfilHorno)) {
        '1' => true,
        '0' => false,
        _ => cocina.horno,
      },
      tiempoSemana: minutos(await ajustes.leer(clavePerfilTiempoSemana), 40),
      tiempoFinde: minutos(await ajustes.leer(clavePerfilTiempoFinde), 60),
      // Las horas viven en las claves que ya lee el asistente para saber
      // a qué hora se come y se cena: una sola verdad.
      horaComida: horaDesdeTexto(
        await ajustes.leer(claveHoraComida),
        horaComidaPorDefecto,
      ),
      horaCena: horaDesdeTexto(
        await ajustes.leer(claveHoraCena),
        horaCenaPorDefecto,
      ),
      presupuesto: Presupuesto.desde(
        await ajustes.leer(clavePerfilPresupuesto),
      ),
    );
  }

  /// Guarda el perfil entero y sincroniza fuegos y horno con «Tu cocina y tus horarios»,
  /// que es lo que usa el asistente para repartir los pasos.
  ///
  /// Args:
  ///   perfil: perfil a guardar.
  Future<void> guardar(PerfilCocinero perfil) async {
    final ajustes = ref.read(repositorioAjustesProvider);
    await ajustes.escribir(clavePerfilNombre, perfil.nombre);
    await ajustes.escribir(clavePerfilTrato, perfil.trato.clave);
    await ajustes.escribir(clavePerfilFuegos, '${perfil.fuegos}');
    await ajustes.escribir(clavePerfilHorno, perfil.horno ? '1' : '0');
    await ajustes.escribir(clavePerfilTiempoSemana, '${perfil.tiempoSemana}');
    await ajustes.escribir(clavePerfilTiempoFinde, '${perfil.tiempoFinde}');
    await ajustes.escribir(claveHoraComida, textoHora(perfil.horaComida));
    await ajustes.escribir(claveHoraCena, textoHora(perfil.horaCena));
    await ajustes.escribir(clavePerfilPresupuesto, perfil.presupuesto.clave);
    await ajustes.escribir(clavePerfilHecho, '1');
    await ref.read(cocinaProvider.notifier).fijar(cocinaDesdePerfil(perfil));
    state = AsyncData(perfil);
  }
}

/// Cocina equivalente al perfil, para el asistente.
Cocina cocinaDesdePerfil(PerfilCocinero perfil) =>
    Cocina(fuegos: perfil.fuegos, horno: perfil.horno);

/// Proveedor del perfil de quien cocina.
final perfilProvider = AsyncNotifierProvider<PerfilControlador, PerfilCocinero>(
  PerfilControlador.new,
);
