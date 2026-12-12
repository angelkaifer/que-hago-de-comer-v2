/// Avisos de seguridad alimentaria al cocinar, con su fuente oficial.
///
/// Solo se avisa de lo que lleva la receta: manipular ave cruda, carne
/// picada, otras carnes, pescado, marisco o huevo. Cada aviso cita su
/// fuente (AESAN, Comunidad de Madrid, Madrid Salud o el USDA para las temperaturas en el
/// centro de la pieza) para que quien cocina pueda comprobarlo.
library;

import 'package:meta/meta.dart';

import '../dominio/guion.dart';
import '../dominio/ingrediente.dart';
import '../dominio/receta.dart';

/// Fuente oficial de un aviso.
enum FuenteSeguridad {
  /// Agencia Española de Seguridad Alimentaria y Nutrición.
  aesan(
    'AESAN',
    'https://www.aesan.gob.es/es/actualidad/campanyas-seguridad-alimentaria/campania_verano',
  ),

  /// Consejería de Sanidad de la Comunidad de Madrid (campilobacteriosis).
  madrid(
    'Comunidad de Madrid',
    'https://www.comunidad.madrid/salud/campylobacter-responsable-zoonosis-alimentaria-frecuente',
  ),

  /// Madrid Salud, Ayuntamiento de Madrid (huevos frescos).
  madridSalud(
    'Madrid Salud',
    'https://madridsalud.es/pdf/publicaciones/saludpublica/HuevosFrescos.pdf',
  ),

  /// Departamento de Agricultura de EE. UU. (temperaturas mínimas).
  usda('USDA FSIS', 'https://www.fsis.usda.gov/es/node/3293');

  const FuenteSeguridad(this.nombre, this.url);

  /// Nombre visible.
  final String nombre;

  /// Página de la recomendación.
  final String url;
}

/// Cuándo conviene el aviso.
enum MomentoSeguridad {
  /// Antes de empezar, en la preparación.
  antes,

  /// En un paso concreto.
  enPaso,

  /// Al servir o guardar lo que sobra.
  despues,
}

/// Un aviso de seguridad.
@immutable
class AvisoSeguridad {
  /// Crea un aviso.
  ///
  /// Args:
  ///   texto: qué hacer, en una frase.
  ///   fuente: de dónde sale.
  ///   momento: cuándo mostrarlo.
  ///   paso: posición del paso, si es en un paso.
  const AvisoSeguridad({
    required this.texto,
    required this.fuente,
    required this.momento,
    this.paso,
  });

  /// Qué hacer.
  final String texto;

  /// Fuente oficial.
  final FuenteSeguridad fuente;

  /// Cuándo mostrarlo.
  final MomentoSeguridad momento;

  /// Paso al que acompaña.
  final int? paso;
}

/// Qué tipo de alimento crudo de origen animal lleva una receta.
enum CrudoAnimal {
  /// Pollo, pavo y otras aves: 74 °C en el centro.
  ave(r'\b(pollo|pavo|gallina|codorniz|pechuga|contramuslo|muslo)', 74),

  /// Carne picada: 71 °C.
  picada(r'\b(carne picada|picada|hamburgues|albondig)', 71),

  /// Piezas de ternera, cerdo, cordero o conejo: 63 °C y 3 minutos de
  /// reposo.
  carne(
    r'\b(ternera|cerdo|lomo|solomillo|cordero|conejo|chuleta|costill|'
    r'carrillada|aguja|presa|secreto|filete de)',
    63,
  ),

  /// Pescado: 63 °C.
  pescado(
    r'\b(pescado|merluza|bacalao|salmon|atun fresco|sardin|boqueron|dorada|'
    r'lubina|trucha|caballa|rape|lenguado|bonito)',
    63,
  ),

  /// Marisco y moluscos: 63 °C (las conchas, abiertas).
  marisco(
    r'\b(gamba|langostin|mejillon|almeja|calamar|sepia|pulpo|chipiron|'
    r'berberecho|navaja)',
    63,
  ),

  /// Huevo: clara y yema cuajadas.
  huevo(r'\bhuevos?\b', 71);

  const CrudoAnimal(this._patron, this.grados);

  final String _patron;

  /// Temperatura mínima en el centro, en grados Celsius.
  final int grados;

  /// Si un texto lo nombra.
  bool aparece(String textoNormalizado) =>
      RegExp(_patron).hasMatch(textoNormalizado);
}

/// Ingredientes que ya vienen cocinados o curados y no cuentan como crudos.
final _cocinado = RegExp(
  r'\b(cocid|asad|en conserva|de lata|de bote|enlatad|ahumad|curad|jamon|'
  r'chorizo|salchichon|fiambre|pavo en lonchas|cocido)',
);

/// Tipos de crudo de origen animal que lleva una receta.
///
/// Args:
///   receta: la receta.
///
/// Returns:
///   Los tipos, en el orden de [CrudoAnimal].
Set<CrudoAnimal> crudosDe(Receta receta) {
  final lineas = [
    for (final l in receta.ingredientes)
      if (!_cocinado.hasMatch(normalizar(l.texto))) normalizar(l.texto),
  ];
  return {
    for (final c in CrudoAnimal.values)
      if (lineas.any((l) => c.aparece(l) && !_soloPicadaDeOtro(c, l))) c,
  };
}

// «Carne picada de cerdo» es picada, no pieza de cerdo.
bool _soloPicadaDeOtro(CrudoAnimal c, String linea) =>
    c == CrudoAnimal.carne && CrudoAnimal.picada.aparece(linea);

/// Avisos de seguridad de una receta, con su fuente.
///
/// Args:
///   receta: la receta.
///
/// Returns:
///   Avisos de antes de empezar, de pasos concretos y de después.
List<AvisoSeguridad> seguridadDe(Receta receta) {
  final crudos = crudosDe(receta);
  final pasos = receta.guion?.pasos.toList() ?? const <PasoGuiado>[];
  final avisos = <AvisoSeguridad>[];
  final carnes = crudos.difference({CrudoAnimal.huevo});
  if (carnes.isNotEmpty) {
    avisos.add(
      const AvisoSeguridad(
        texto:
            'Prepara primero la verdura y después lo crudo de origen animal. '
            'Tras tocarlo, lávate las manos y lava la tabla y el cuchillo '
            'antes de usarlos con otra cosa.',
        fuente: FuenteSeguridad.aesan,
        momento: MomentoSeguridad.antes,
      ),
    );
  }
  if (crudos.contains(CrudoAnimal.ave)) {
    avisos.add(
      const AvisoSeguridad(
        texto:
            'No laves el pollo crudo: el agua salpica y lleva las bacterias '
            'a todo lo que tienes alrededor.',
        fuente: FuenteSeguridad.madrid,
        momento: MomentoSeguridad.antes,
      ),
    );
  }
  if (crudos.contains(CrudoAnimal.huevo)) {
    avisos.add(
      const AvisoSeguridad(
        texto:
            'No laves los huevos: el agua ayuda a que los microbios de la '
            'cáscara pasen dentro. Usa huevos con la cáscara limpia y entera, '
            'y no los casques en el borde del bol donde los vas a batir.',
        fuente: FuenteSeguridad.madridSalud,
        momento: MomentoSeguridad.antes,
      ),
    );
  }
  for (final c in crudos) {
    final paso = _ultimoPasoDeFuego(pasos, c);
    avisos.add(
      AvisoSeguridad(
        texto: _comprobacion(c),
        fuente: FuenteSeguridad.usda,
        momento: paso == null
            ? MomentoSeguridad.despues
            : MomentoSeguridad.enPaso,
        paso: paso,
      ),
    );
  }
  avisos.add(
    const AvisoSeguridad(
      texto:
          'Si sobra, a la nevera en menos de 2 horas. Al recalentar, que '
          'llegue a 70 °C en el centro durante 2 minutos.',
      fuente: FuenteSeguridad.aesan,
      momento: MomentoSeguridad.despues,
    ),
  );
  return avisos;
}

String _comprobacion(CrudoAnimal c) => switch (c) {
  CrudoAnimal.ave =>
    'El pollo o el pavo está hecho a 74 °C en el centro: sin partes rosadas '
        'y con el jugo transparente.',
  CrudoAnimal.picada =>
    'La carne picada tiene que llegar a 71 °C en el centro: sin rosa por '
        'dentro.',
  CrudoAnimal.carne =>
    'Las piezas de ternera, cerdo o cordero, a 63 °C en el centro y 3 '
        'minutos de reposo antes de cortar.',
  CrudoAnimal.pescado =>
    'El pescado está hecho a 63 °C: opaco y se separa en lascas.',
  CrudoAnimal.marisco =>
    'El marisco, a 63 °C; descarta los mejillones o almejas que no se '
        'abran.',
  CrudoAnimal.huevo =>
    'Cuaja bien la clara y la yema; es imprescindible si come alguien '
        'embarazada, mayor, un bebé o con las defensas bajas.',
};

/// Último paso con fuego u horno que nombra el alimento: ahí se comprueba
/// el punto.
int? _ultimoPasoDeFuego(List<PasoGuiado> pasos, CrudoAnimal c) {
  int? ultimo;
  for (final (i, p) in pasos.indexed) {
    final texto = normalizar('${p.accion} ${p.ingredientes.join(' ')}');
    if (p.minutos != null && c.aparece(texto)) ultimo = i;
  }
  return ultimo;
}
