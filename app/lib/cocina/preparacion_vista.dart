import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nucleo/nucleo.dart';

import '../comun/reloj.dart';
import '../comun/textos_dominio.dart';
import '../datos/consultas.dart';
import '../hoy/peticion.dart';
import '../l10n/app_localizations.dart';
import '../recetas/nivel.dart';
import '../tema/paleta.dart';
import 'asistente.dart';

/// Antes de empezar: tiempo real, hora de empezar, lo que hay que tener a
/// mano, lo que falta, la víspera y la seguridad. Se lee en 20 segundos.
class PreparacionVista extends ConsumerWidget {
  /// Crea la vista.
  ///
  /// Args:
  ///   receta: receta a cocinar.
  ///   raciones: raciones elegidas.
  ///   plan: plan de tiempos, o null si la receta no tiene guion.
  ///   seguridad: avisos de seguridad de la receta.
  ///   alEmpezar: pasa al primer paso.
  const PreparacionVista({
    required this.receta,
    required this.raciones,
    this.racionesOtra,
    required this.plan,
    required this.seguridad,
    required this.alEmpezar,
    this.otra,
    this.combinado,
    this.despues = false,
    this.alCambiarDespues,
    this.alAnadirOtro,
    super.key,
  });

  /// Receta a cocinar.
  final Receta receta;

  /// Raciones elegidas del primer plato.
  final int raciones;

  /// Raciones del segundo plato, si lo hay: cuántos comen ese plato.
  final int? racionesOtra;

  /// Plan de tiempos.
  final PlanCocina? plan;

  /// Avisos de seguridad.
  final List<AvisoSeguridad> seguridad;

  /// Pasa al primer paso.
  final VoidCallback alEmpezar;

  /// Segundo plato que se cocina a la vez, si lo hay.
  final Receta? otra;

  /// Plan de los dos platos, si hay segundo plato.
  final PlanCombinado? combinado;

  /// El segundo plato se sirve 15 minutos después del primero.
  final bool despues;

  /// Cambia si el segundo plato se sirve después.
  final ValueChanged<bool>? alCambiarDespues;

  /// Añade un segundo plato para cocinar los dos a la vez; null si ya
  /// hay dos o la receta no admite plan combinado.
  final VoidCallback? alAnadirOtro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Textos.of(context);
    final tema = Theme.of(context);
    final c = Paleta.de(context);
    final ahora = ref.watch(relojProvider).ahora();
    final momento = ref.watch(peticionProvider).momentoEn(ahora);
    final hora = ref.watch(horaObjetivoProvider(momento)).value;
    final total = plan?.total ?? receta.minutos;
    final despensa = ref.watch(despensaProvider).value;
    final probable = despensa?.probable;
    final faltan = probable == null || probable.conocidos.isEmpty
        ? const <String>[]
        : [
            for (final r in [receta, ?otra])
              for (final b in probable.faltan(r))
                ?despensa!.catalogo[b]?.nombre,
          ];
    final antes = [
      for (final a in seguridad)
        if (a.momento == MomentoSeguridad.antes) a,
    ];
    final secundario = tema.textTheme.bodyMedium?.copyWith(
      color: c.textoSecundario,
    );

    Widget bloque(String titulo, List<Widget> hijos) => Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              titulo.toUpperCase(),
              style: tema.textTheme.labelLarge?.copyWith(
                color: c.acento,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 8),
          ...hijos,
        ],
      ),
    );

    String hhmm(DateTime d) =>
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

    final objetivo = hora == null
        ? null
        : DateTime(ahora.year, ahora.month, ahora.day, hora.$1, hora.$2);
    final empezar = objetivo == null
        ? null
        : (plan?.empezarPara(objetivo) ??
              objetivo.subtract(Duration(minutes: total + margenServir)));
    final tarde = empezar != null && empezar.isBefore(ahora);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              Semantics(
                header: true,
                child: Text(
                  textos.antesDeEmpezar,
                  style: tema.textTheme.headlineMedium,
                ),
              ),
              if ((otra, combinado) case (final o?, final dos?)) ...[
                const SizedBox(height: 12),
                Text(
                  textos.dosPlatos(receta.titulo, o.titulo),
                  style: tema.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  textos.usasFuegos(dos.fuegos, dos.horno ? 'si' : 'no'),
                  style: secundario,
                ),
                if (dos.faltaHorno)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      textos.faltaHorno,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: c.aviso,
                      ),
                    ),
                  ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(textos.segundoDespues),
                  subtitle: Text(
                    textos.segundoDespuesDetalle(receta.titulo, o.titulo),
                  ),
                  value: despues,
                  onChanged: alCambiarDespues,
                ),
              ],
              if (otra == null && alAnadirOtro != null) ...[
                const SizedBox(height: 16),
                // Dos platos a la vez, encontrable también desde aquí:
                // quien entra directo a cocinar no tiene que volver a
                // la ficha a buscar la opción.
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          textos.cocinarDosPlatos,
                          style: tema.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(textos.cocinarDosPlatosDetalle, style: secundario),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: alAnadirOtro,
                          icon: const Icon(Icons.add),
                          label: Text(textos.anadirOtroPlato),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (ultimaAnotacion(receta.nota) case final nota?) ...[
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.edit_note, color: c.acento),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        textos.ultimaVezAnotaste(nota),
                        style: tema.textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ],
              if (ref.watch(alergiasMesaProvider) case final alergias
                  when alergias.isNotEmpty) ...[
                const SizedBox(height: 12),
                AvisoAlergiasMesa(
                  texto: textos.alergiasEnLaMesa(
                    listaAlergenos(textos, alergias),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                plan == null
                    ? textos.tiempoTotal(total)
                    : textos.tiempoConPlan(total, plan!.activo),
                style: tema.textTheme.titleMedium,
              ),
              if (plan case final p? when p.ahorro > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(textos.ahorroPlan(p.ahorro), style: secundario),
                ),
              if (empezar != null && objetivo != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      Icon(Icons.schedule, color: c.acento),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          tarde
                              ? textos.siEmpiezasAhora(
                                  hhmm(
                                    ahora.add(
                                      Duration(minutes: total + margenServir),
                                    ),
                                  ),
                                )
                              : textos.empiezaALas(
                                  hhmm(objetivo),
                                  hhmm(empezar),
                                ),
                          style: tema.textTheme.bodyLarge,
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          final elegida = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay(
                              hour: objetivo.hour,
                              minute: objetivo.minute,
                            ),
                          );
                          if (elegida == null) return;
                          await guardarHoraObjetivo(ref, momento, (
                            elegida.hour,
                            elegida.minute,
                          ));
                        },
                        child: Text(textos.cambiarHora),
                      ),
                    ],
                  ),
                ),
              if (plan case final p? when p.previas.isNotEmpty)
                bloque(textos.antesDeHoy, [
                  for (final t in p.previas)
                    _Aviso(
                      icono: Icons.event_note_outlined,
                      texto: '${t.titulo}: ${t.texto}',
                      color: c.aviso,
                    ),
                ]),
              if (plan case final p? when p.avisos.isNotEmpty)
                bloque(textos.teAvisare, [
                  for (final a in p.avisos)
                    _Aviso(
                      icono: Icons.local_fire_department_outlined,
                      texto: textos.avisoEnMinuto(a.texto, a.minuto),
                      color: c.textoSecundario,
                    ),
                ]),
              if ([
                    for (final r in [receta, ?otra]) ?r.guion?.utensilios,
                  ]
                  case final u when u.isNotEmpty)
                bloque(textos.tenAMano, [
                  for (final x in u) Text(x, style: tema.textTheme.bodyLarge),
                ]),
              bloque(textos.ingredientesPara(raciones), [
                for (final r in [receta, ?otra]) ...[
                  if (otra != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 2),
                      child: Text(
                        '${r.titulo} · '
                        '${textos.raciones(r.id == receta.id ? raciones : (racionesOtra ?? raciones))}',
                        style: tema.textTheme.titleSmall,
                      ),
                    ),
                  for (final l in r.ingredientes)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        '· ${escalarIngrediente(l.texto, (r.id == receta.id ? raciones : (racionesOtra ?? raciones)) / r.raciones)}',
                        style: tema.textTheme.bodyLarge,
                      ),
                    ),
                ],
                if (faltan.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _Aviso(
                      icono: Icons.shopping_basket_outlined,
                      texto: textos.puedeFaltar(faltan.join(', ')),
                      color: c.aviso,
                    ),
                  ),
              ]),
              if (antes.isNotEmpty)
                bloque(textos.seguridad, [
                  for (final a in antes)
                    _Aviso(
                      icono: Icons.health_and_safety_outlined,
                      texto: '${a.texto} (${a.fuente.nombre})',
                      color: c.positivo,
                    ),
                ]),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
          onPressed: alEmpezar,
          child: Text(textos.empezar),
        ),
      ],
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({required this.icono, required this.texto, required this.color});

  final IconData icono;
  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, size: 20, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Text(texto, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    ),
  );
}

/// Aviso destacado de alergias en la mesa, antes de empezar a cocinar.
class AvisoAlergiasMesa extends StatelessWidget {
  /// Crea el aviso.
  ///
  /// Args:
  ///   texto: qué alergias hay y qué hacer.
  const AvisoAlergiasMesa({required this.texto, super.key});

  /// Qué alergias hay y qué hacer.
  final String texto;

  @override
  Widget build(BuildContext context) {
    final c = Paleta.de(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.aviso.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.aviso),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.warning_amber_rounded, color: c.aviso),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                texto,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
