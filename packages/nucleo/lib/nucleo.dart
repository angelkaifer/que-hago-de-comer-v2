/// Núcleo de ¿Qué hago de comer?: entidades, reglas y puertos.
///
/// No depende de Flutter, de la base de datos ni de la red. Lo que necesita del
/// exterior (hora, persistencia, descargas) lo pide a través de los puertos.
library;

export 'src/aprendizaje/aprendizaje.dart';
export 'src/aprendizaje/armonia.dart';
export 'src/aprendizaje/descubrimiento.dart';
export 'src/aprendizaje/despensa_probable.dart';
export 'src/aprendizaje/modelo_gustos.dart';
export 'src/aprendizaje/senal.dart';
export 'src/aprendizaje/termometro.dart';
export 'src/asistente/ordenes_voz.dart';
export 'src/asistente/plan_cocina.dart';
export 'src/asistente/plan_combinado.dart';
export 'src/asistente/recordatorio.dart';
export 'src/asistente/seguridad_cocina.dart';
export 'src/casos_uso/despensa.dart';
export 'src/casos_uso/guardar.dart';
export 'src/casos_uso/importar_receta.dart';
export 'src/casos_uso/leer_documento.dart';
export 'src/casos_uso/pedir_propuestas.dart';
export 'src/casos_uso/registrar_comida.dart';
export 'src/dominio/alergeno.dart';
export 'src/dominio/cocina.dart';
export 'src/dominio/comensal.dart';
export 'src/dominio/comida.dart';
export 'src/dominio/compras.dart';
export 'src/dominio/despensa.dart';
export 'src/dominio/dia.dart';
export 'src/dominio/dieta.dart';
export 'src/dominio/error_dominio.dart';
export 'src/dominio/facetas.dart';
export 'src/dominio/glosario.dart';
export 'src/dominio/grupo_plato.dart';
export 'src/dominio/guion.dart';
export 'src/dominio/gusto.dart';
export 'src/dominio/ingrediente.dart';
export 'src/dominio/momento.dart';
export 'src/dominio/patron.dart';
export 'src/dominio/raciones.dart';
export 'src/dominio/receta.dart';
export 'src/dominio/restos.dart';
export 'src/dominio/resumen_mes.dart';
export 'src/importacion/documento.dart';
export 'src/importacion/html.dart';
export 'src/importacion/idiomas.dart';
export 'src/importacion/lector_recetas.dart';
export 'src/importacion/lector_schema_org.dart'
    show adivinarGrupo, fotoDePagina, leerRecetaSchemaOrg, minutosIso8601;
export 'src/importacion/lineas.dart'
    show LineaAnalizada, TipoLinea, empiezaConVerbo, minutosEn, racionesEn;
export 'src/importacion/sugerencias.dart';
export 'src/menu/menu.dart';
export 'src/motor/motor_propuestas.dart';
export 'src/motor/pesos.dart';
export 'src/motor/propuesta.dart';
export 'src/puertos/cliente_web.dart';
export 'src/puertos/reloj.dart';
export 'src/puertos/repositorios.dart';
export 'src/puertos/traductor.dart';
export 'src/recetario/recetario.dart';
