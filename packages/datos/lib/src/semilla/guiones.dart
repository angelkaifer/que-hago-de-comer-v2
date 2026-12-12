// Recetas de serie escritas por fases y pasos, para leerlas por nivel.
//
// Cada guion trae sus propias cantidades (para 4 raciones) y su tiempo; al
// sembrar sustituyen a la versión corta de la receta. Formato compacto:
// G(título, minutos, ingredientes, fases, u: utensilios, o: clave),
// F(fase, tiempo, resumen, pasos) y P(acción, i: ingredientes, f: fuego,
// m: minutos, c: cuándo está, w: por qué, e: error típico, p: mientras,
// t: técnica, h: higiene, hc: aviso de seguridad que sale siempre).

import 'package:nucleo/nucleo.dart';

import 'guiones_carne_huevo.dart';
import 'guiones_legumbre_pasta.dart';
import 'guiones_muestra.dart';
import 'guiones_otros.dart';
import 'guiones_pescado_arroz.dart';
import 'guiones_verdura_sopa.dart';

/// Guiones de serie, por título de receta.
final Map<String, G> guionesSemilla = {
  for (final g in [
    ...guionesMuestra,
    ...guionesLegumbrePasta,
    ...guionesPescadoArroz,
    ...guionesCarneHuevo,
    ...guionesVerduraSopa,
    ...guionesOtros,
  ])
    g.titulo: g,
};

/// Guion de serie de una receta.
class G {
  /// Crea el guion.
  const G(
    this.titulo,
    this.minutos,
    this.ingredientes,
    this.fases, {
    this.u,
    this.o,
  });

  /// Título exacto de la receta de la semilla.
  final String titulo;

  /// Tiempo total.
  final int minutos;

  /// Ingredientes con cantidades para 4 raciones.
  final List<String> ingredientes;

  /// Fases.
  final List<F> fases;

  /// Utensilios.
  final String? u;

  /// Clave del plato.
  final String? o;

  /// Convierte el guion al dominio.
  GuionReceta aGuion() => GuionReceta(
    utensilios: u,
    clave: o,
    fases: [
      for (final f in fases)
        FaseGuion(
          titulo: f.n,
          tiempo: f.d,
          resumen: f.r,
          pasos: [
            for (final p in f.p)
              PasoGuiado(
                accion: p.a,
                ingredientes: p.i,
                fuego: p.f,
                minutos: p.m,
                listoCuando: p.c,
                porque: p.w,
                error: p.e,
                mientras: p.p,
                tecnica: p.t,
                higiene: p.h,
                higieneCritica: p.hc,
              ),
          ],
        ),
    ],
  );
}

/// Fase de un guion de serie.
class F {
  /// Crea la fase.
  const F(this.n, this.d, this.r, this.p);

  /// Nombre.
  final String n;

  /// Tiempo orientativo.
  final String d;

  /// Resumen para el recordatorio.
  final String r;

  /// Pasos.
  final List<P> p;
}

/// Paso de un guion de serie.
class P {
  /// Crea el paso.
  const P(
    this.a, {
    this.i = const [],
    this.f,
    this.m,
    this.c,
    this.w,
    this.e,
    this.p,
    this.t,
    this.h,
    this.hc,
  });

  /// Acción.
  final String a;

  /// Ingredientes del paso.
  final List<String> i;

  /// Fuego.
  final String? f;

  /// Minutos.
  final int? m;

  /// Cuándo está.
  final String? c;

  /// Por qué.
  final String? w;

  /// Error típico.
  final String? e;

  /// Mientras tanto.
  final String? p;

  /// Técnica.
  final String? t;

  /// Higiene.
  final String? h;

  /// Aviso de seguridad.
  final String? hc;
}
