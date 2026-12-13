import 'dieta.dart';
import 'grupo_plato.dart';
import 'receta.dart';

/// Patrón alimentario con respaldo de un organismo oficial.
///
/// El nombre del patrón no lleva el nombre del organismo: el organismo se
/// cita en la descripción, el aviso y la fuente, para que se pueda
/// comprobar de dónde sale sin convertirlo en una marca.
///
/// «Sin cerdo» y «sin gluten» no son patrones: son restricciones de una
/// persona (ver [TipoDieta]) y se aplican aparte, en el perfil, en los
/// filtros y en la recomendación. Un patrón ordena el menú; una
/// restricción descarta platos para quien la tiene.
enum PatronAlimentario {
  /// Verdura, legumbre, pescado y aceite de oliva; carne con moderación.
  mediterraneo(
    nombre: 'Mediterráneo de cada día',
    descripcion:
        'Más hortalizas, frutas, legumbres y cereales integrales, pescado '
        'varias veces por semana, aceite de oliva como grasa principal y '
        'carne con moderación, mejor blanca. Es el marco de las '
        'recomendaciones dietéticas saludables y sostenibles de la AESAN '
        '(2022) para la población española.',
    aviso:
        'Según las recomendaciones de la AESAN (2022): al menos 3 raciones '
        'de hortalizas y 2-3 de frutas al día, legumbres al menos 4 veces '
        'por semana y carne como máximo 3 veces por semana. Es una guía '
        'general, no una pauta médica para una persona concreta.',
    fuente:
        'AESAN, Recomendaciones dietéticas saludables y sostenibles '
        '(diciembre de 2022)',
    fuenteUrl: 'https://www.aesan.gob.es/dam/jcr:303bc425-0df3-4124-abe9-75499ce573fa/RECOMENDACIONES_DIETETICAS.pdf',
    frecuentes: {
      GrupoPlato.legumbre,
      GrupoPlato.pescado,
      GrupoPlato.verdura,
      GrupoPlato.sopa,
    },
    limitados: {GrupoPlato.carne},
  ),

  /// Pescado y marisco, huerta, patata y lácteos; carne moderada.
  atlantico(
    nombre: 'Atlántico de huerta y mar',
    descripcion:
        'Pescados y mariscos con papel principal, verduras y hortalizas '
        'de huerta, patata y pan de grano entero, lácteos y aceite de '
        'oliva, con carne en cantidad moderada. Así lo describe la Ley '
        '1/2024, de calidad alimentaria de Galicia, para la dieta '
        'atlántica tradicional del noroeste peninsular.',
    aviso:
        'La Ley 1/2024 de Galicia lo presenta como patrimonio '
        'gastronómico con ingredientes de una alimentación saludable; no '
        'es una pauta médica. El marisco y el pescado siguen sujetos a '
        'las alergias apuntadas de cada comensal.',
    fuente: 'Ley 1/2024, de 11 de enero, de la calidad alimentaria de Galicia',
    fuenteUrl: 'https://www.boe.es/diario_boe/txt.php?id=BOE-A-2024-2778',
    frecuentes: {GrupoPlato.pescado, GrupoPlato.verdura, GrupoPlato.sopa},
    limitados: {},
  ),

  /// Mucha verdura y legumbre, lácteos bajos en grasa y poca sal.
  pocaSal(
    nombre: 'Verdura, legumbre y poca sal',
    descripcion:
        'Hortalizas, frutas y cereales integrales cada día, lácteos '
        'desnatados o bajos en grasa, pescado, aves, legumbres y frutos '
        'secos, y límites claros a la sal, las grasas saturadas y los '
        'dulces. Es el plan de alimentación DASH publicado por el '
        'National Heart, Lung, and Blood Institute (NHLBI), de los '
        'National Institutes of Health de Estados Unidos.',
    aviso:
        'Según el NHLBI, el objetivo de sodio es de 2.300 mg al día o '
        'menos (unas 1 cucharadita de sal en total, contando la de los '
        'alimentos). Si hay hipertensión o medicación, la pauta la marca '
        'un profesional sanitario, no esta app.',
    fuente: 'NHLBI (NIH), DASH Eating Plan',
    fuenteUrl: 'https://www.nhlbi.nih.gov/health/dash-eating-plan',
    frecuentes: {
      GrupoPlato.legumbre,
      GrupoPlato.verdura,
      GrupoPlato.pescado,
      GrupoPlato.sopa,
    },
    limitados: {GrupoPlato.carne},
  ),

  /// Huerta, cereales integrales, pescado y frutos secos; poca carne.
  nordico(
    nombre: 'Nórdico de huerta y pescado',
    descripcion:
        'Alimentación sobre todo vegetal: verduras, frutas y bayas, '
        'legumbres, patatas y cereales integrales, con pescado y frutos '
        'secos en cantidad, lácteos bajos en grasa con moderación y poca '
        'carne roja, procesada o de ave. Es lo que recomiendan las '
        'Nordic Nutrition Recommendations 2023 del Consejo Nórdico de '
        'Ministros.',
    aviso:
        'Según las Nordic Nutrition Recommendations 2023 (Consejo '
        'Nórdico de Ministros): 500-800 g diarios de verduras, frutas y '
        'bayas y al menos 90 g de cereales integrales al día. Adaptado '
        'aquí a ingredientes de supermercado español.',
    fuente:
        'Consejo Nórdico de Ministros, Nordic Nutrition Recommendations '
        '2023',
    fuenteUrl: 'https://norden.lt/en/news/less-meat-more-plant-based-here-are-the-nordic-nutrition-recommendations-2023/',
    frecuentes: {
      GrupoPlato.legumbre,
      GrupoPlato.pescado,
      GrupoPlato.verdura,
      GrupoPlato.sopa,
    },
    limitados: {GrupoPlato.carne},
  ),

  /// Sin carne ni pescado, con huevo y lácteos, bien planificado.
  vegetariano(
    nombre: 'Vegetariano bien planificado',
    descripcion:
        'Sin carne ni pescado; la proteína viene de legumbres, huevos, '
        'lácteos, frutos secos y cereales. MedlinePlus, el servicio de '
        'información de la National Library of Medicine de Estados '
        'Unidos, describe este patrón y los nutrientes a cuidar: '
        'proteína, hierro, calcio, zinc y vitamina B12.',
    aviso:
        'Según MedlinePlus, cuanto más se evitan los alimentos de origen '
        'animal, más hay que cuidar la vitamina B12, el hierro, el calcio '
        'y el zinc. En embarazo, lactancia e infancia conviene '
        'supervisión profesional.',
    fuente: 'MedlinePlus (National Library of Medicine), Vegetarian diet',
    fuenteUrl: 'https://medlineplus.gov/vegetariandiet.html',
    frecuentes: {
      GrupoPlato.legumbre,
      GrupoPlato.verdura,
      GrupoPlato.huevo,
      GrupoPlato.sopa,
    },
    limitados: {},
    dieta: TipoDieta.vegetariana,
  ),

  /// Solo alimentos vegetales, bien planificado y con B12 asegurada.
  vegano(
    nombre: 'Vegano bien planificado',
    descripcion:
        'Solo alimentos de origen vegetal: legumbres, cereales '
        'integrales, verduras, frutas, frutos secos y semillas, sin '
        'carne, pescado, huevos, lácteos ni miel. MedlinePlus, de la '
        'National Library of Medicine de Estados Unidos, lo incluye '
        'entre los patrones vegetarianos y señala los nutrientes a '
        'asegurar.',
    aviso:
        'Según MedlinePlus, la vitamina B12 no está en los vegetales '
        'salvo que estén enriquecidos: hace falta una fuente fiable de '
        'B12 (alimento enriquecido o suplemento) y valorar hierro, '
        'calcio, zinc y vitamina D con un profesional sanitario, sobre '
        'todo en infancia, embarazo y lactancia.',
    fuente: 'MedlinePlus (National Library of Medicine), Vegetarian diet',
    fuenteUrl: 'https://medlineplus.gov/vegetariandiet.html',
    frecuentes: {
      GrupoPlato.legumbre,
      GrupoPlato.verdura,
      GrupoPlato.sopa,
      GrupoPlato.arroz,
    },
    limitados: {},
    dieta: TipoDieta.vegana,
  );

  const PatronAlimentario({
    required this.nombre,
    required this.descripcion,
    required this.aviso,
    required this.fuente,
    required this.fuenteUrl,
    required this.frecuentes,
    required this.limitados,
    this.dieta,
  });

  /// Nombre visible; nunca lleva el nombre del organismo.
  final String nombre;

  /// Qué es, con el organismo citado.
  final String descripcion;

  /// Aviso llano, con el organismo citado.
  final String aviso;

  /// Organismo y documento que lo respalda.
  final String fuente;

  /// Enlace al documento oficial.
  final String fuenteUrl;

  /// Grupos de plato que el patrón pone a menudo.
  final Set<GrupoPlato> frecuentes;

  /// Grupos de plato que el patrón limita (no prohíbe).
  final Set<GrupoPlato> limitados;

  /// Restricción que el patrón exige a todo plato, si la hay.
  ///
  /// Solo vegetariano y vegano la tienen; el resto ordena sin prohibir.
  final TipoDieta? dieta;

  /// Indica si un plato puede entrar en un menú de este patrón.
  ///
  /// Args:
  ///   receta: plato candidato.
  ///
  /// Returns:
  ///   false solo si el patrón exige una dieta que el plato no cumple
  ///   según sus ingredientes apuntados.
  bool admite(Receta receta) =>
      dieta == null || receta.dietasQueCumple.contains(dieta);

  /// Ajuste de puntuación de un plato en este patrón.
  ///
  /// Args:
  ///   receta: plato candidato.
  ///
  /// Returns:
  ///   Positivo si es de un grupo frecuente, negativo si es de uno
  ///   limitado y cero en otro caso.
  double ajuste(Receta receta) {
    if (frecuentes.contains(receta.grupo)) return 2;
    if (limitados.contains(receta.grupo)) return -2;
    return 0;
  }

  /// Lee un patrón guardado por su nombre interno.
  ///
  /// Args:
  ///   nombre: nombre del valor, o null.
  ///
  /// Returns:
  ///   El patrón, o el mediterráneo si no se reconoce.
  static PatronAlimentario desde(String? nombre) =>
      PatronAlimentario.values.firstWhere(
        (p) => p.name == nombre,
        orElse: () => PatronAlimentario.mediterraneo,
      );
}
