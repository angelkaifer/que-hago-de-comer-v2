# Cambios

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/); versiones con [SemVer](https://semver.org/lang/es/).

## [Sin publicar]

### Corregido (auditoría por familias, año simulado)

- Cuatro recetas con pan o masa no declaraban gluten según sus ingredientes apuntados (bocadillo de tortilla, bocadillo de hummus —también sésamo—, pizza margarita y huevos benedict): declarados y semilla 10 para que las bases ya creadas reciban los alérgenos. Test guardarraíl de la semilla.
- «Gasto en comida» ahora ordena de verdad las ideas y el menú: con presupuesto ajustado suben los platos de coste bajo y bajan los de coste alto, sin descartar ninguno.
- Menú con balance de grupos, temporada y restos: la semana ya no es solo los grupos frecuentes del patrón ni repite siempre los mismos platos; lo que espera en la nevera no se vuelve a proponer. Botón para añadir a la lista lo que falta para el menú, si el módulo despensa está activo.
- Sin horno en el perfil: los platos de horno no se proponen en ideas ni en menú.
- Dieta propia: evitar «cebolla» evita también cebolleta y chalota según lo apuntado; miel o gelatina rompen la dieta vegana deducida y un caldo de pollo, carne o pescado rompe la vegetariana.
- Despensa probable: el perejil, el ajo y demás frescos básicos ya no duran un año en el cálculo.

### Corregido (tercer testeo)

- Ingredientes por comensales del plato: el común escala por quienes lo comen y el aparte solo por quien lo tiene, en ficha, preparación y modo cocina con dos platos.
- Iconos centrados: pestañas sobre su etiqueta, botones, listas y el icono de plato sin foto.
- Aparte sin gluten para la comensal celíaca con sus 3 opciones; si alguna idea común sí le vale, se dice junto a la común («Para Celiaca: puede comer…») sin apartado duplicado.
- Sin selector comida/cena: manda el tramo fijo del día y «¿qué comisteis?» pregunta por el tramo ya pasado según las horas fijadas.

### Corregido (segundo testeo con la app en la mano)

- Nombre obligatorio en el perfil: «Siguiente» se puede pulsar, pero sin nombre salta «Nombre es un campo obligatorio» remarcando el cuadro y no avanza.
- «Tu cocina y tus horarios»: fuegos, horno, tiempos y hora de comida y cena en el mismo paso; la lista de la compra se explica con su tarjeta propia. En el paso de alérgenos se marca sin cerdo, vegetariano o vegano por persona sin ir a comensales.
- Común + aparte en grande: apartado «Para [nombre], un plato aparte» con sus 3 opciones con fotos, agrupando a quien puede compartir; idea que gusta y pueden comer todos destacada con borde dorado y «⭐ ¡Les gusta y podrían comerlo todos!»; el aparte se añade a la elección como segundo o tercer plato.
- Dietas por comensal en pestaña propia «Dietas»: decisiones alimenticias (vegetariana, vegana, sin cerdo), dieta que sigue cada persona y dieta propia creada por el usuario. El menú de día/semana/mes se fija y a la hora de cocinar la app enseña ese plato. «Otra cosa» ofrece crear la receta o tomarlo como comimos fuera. Recién creado el perfil no se pregunta qué cenó ayer; aviso permanente para alimentar el modelo.
- Fotos de pasos auditadas una a una: foto acorde al paso concreto o sin foto (297 de 1.850 pasos con foto verificada). Dos platos a la vez con banda de turno. Al terminar de cocinar: cantidad, dificultad y qué cambiar, sin preguntar si gustó.
- «¿Qué tal?» llega como notificación y vive también en Avisos; restos anotables sin notificación. «Lo que siempre hay» deslizando derecha sí, izquierda no. Ticket: pantalla «Leyendo el ticket…» y, si no se reconoce, pantalla con recomendación y reintento.
- Pestaña «Despensa» en vez de Cocina. Tema «Claro»/«Oscuro» sin florituras. «Gasto en comida» explicado en llano; el gasto es el control de la familia y apoya la despensa.
- Bandeja paisa normal además de la adaptada: 403 recetas, semilla 9. Revisión completa de los 1.850 pasos de las 403 recetas: 660 pasos reexpresados con acción, tiempo, temperatura y continuidad.

### Añadido (modelo de uso completo)

- La pestaña «Hoy» pasa a llamarse «Ideas de hoy» en la barra, los títulos y los textos que la nombran; las rutas no cambian.
- Recordatorio a la hora de cocinar: los avisos de comida y cena, configurables y solo con permiso explícito, dicen «Hora de pensar la comida. Toca para ver las ideas o añadir un plato» y al tocarlos se abre «Ideas de hoy» con la hoja de añadir un plato. En «Ideas de hoy» hay botón «Añadir un plato» para apuntar un plato del recetario sin pasar por las tres ideas.
- Recomendación común + plato aparte: si la recomendación común del resto de la familia no le encaja a alguien por su alergia o su restricción estricta, la común es la del resto y a esa persona se le propone un plato aparte, seguro según los ingredientes apuntados y lo marcado en su ficha. Al elegir la común no se apunta como comida de quien tiene plato aparte.
- «Ayer no apuntaste nada. ¿Qué comisteis?»: si ayer no se apuntó nada, la app pregunta una vez (receta de la app, otra cosa o fuera de casa, con «Ahora no» para aplazarlo). Lo apuntado alimenta la rotación sin suponer que se siguió la recomendación y sin preguntar si gustó antes de probarlo.
- Menú de día, semana o mes con patrones alimentarios respaldados por organismos oficiales, citados en la descripción y el aviso de cada patrón (el nombre del patrón no lleva el organismo): «Mediterráneo de cada día» (AESAN, 2022), «Atlántico de huerta y mar» (Ley 1/2024 de calidad alimentaria de Galicia), «Verdura, legumbre y poca sal» (NHLBI, plan DASH), «Nórdico de huerta y pescado» (Consejo Nórdico de Ministros, NNR 2023), «Vegetariano bien planificado» y «Vegano bien planificado» (MedlinePlus). Se puede ir a un día concreto, cambiar un plato y saltarse un plato o un día entero sin castigo ni rehacer el resto; al volver a proponer se conservan saltos y cambios. «Sin cerdo» y «sin gluten» no son patrones: son restricciones de una persona y se aplican como tales en filtros, ideas y menú, según los ingredientes apuntados en cada receta.
- Corregida la prueba del perfil en pasos que fallaba en CI: el módulo de compras del perfil es una tarjeta con interruptor, no un `SwitchListTile`, y la prueba buscaba el interruptor dentro del widget antiguo. También la de valorar por comensal (con 402 platos la tarjeta buscada no está construida en la rejilla perezosa: ahora se busca primero) y la del «Ahora no» del «¿qué tal?» (ahora hay dos «Ahora no» en «Ideas de hoy»).
- Alias locales: cada una de las 402 recetas lleva los nombres con los que se conoce el plato en cada sitio («papas» encuentra la tortilla de patatas, «frijoles» las alubias, «palta» el aguacate, «puchero andaluz» el puchero) y el buscador del recetario, el de añadir un plato y el de «¿qué comisteis?» encuentran la receta por cualquiera de sus nombres, también sin acentos ni ñ. La ficha dice «También se conoce como: …». Esquema de base de datos 10 (columna de alias) y semilla 8.
- Fotos de las 402 recetas fijadas en `tool/recetas_fijadas.json`: foto del plato acorde a sus ingredientes, elegida a ojo, con licencia libre revisada (CC0, dominio público, CC BY o CC BY-SA) y crédito visible en la ficha. `tool/fotos_recetas.py` las descarga y recomprime a WebP de 800 px (21,9 MB en total, 55 KB de media, medido en local); las binarias entran en el repositorio con `tool/fotos-recetas.workflow.yml`, igual que el banco de 40 acciones con `tool/fotos-acciones.workflow.yml`.

### Corregido (primer testeo con la app en la mano)

- Primera apertura: pantalla de bienvenida que explica qué hace la app y para qué es el perfil, con «Crear mi perfil» y «Saltar por ahora», antes de configurar nada. El nombre de quien cocina es opcional: «Siguiente» avanza sin nombre. Salir arriba a la izquierda pide confirmación en llano («Vas a salir sin guardar el perfil, ¿seguro? Puedes personalizarlo cuando quieras en Ajustes»).
- «Cómo compras y guardas» presenta Despensa y Restos como módulos con ejemplos concretos de lo que gana la familia, sin hacer sentir incompleta la app si no se activan.
- La etiqueta «Sin alérgenos apuntados en los ingredientes de esta receta» ya cabe entera en móviles estrechos (envuelve a dos líneas, sin perder letras por el borde).
- Recetario: filtros directos y combinables «Sin gluten», «Vegana», «Vegetariana» y «Sin cerdo», siempre visibles y con nota condicionada («según los ingredientes apuntados en cada receta»).
- Modo cocina: la lectura del paso se puede pausar y reanudar con el estado visible («Leyendo el paso…» / «Lectura en pausa»). «Cocinar dos platos a la vez» se encuentra en la ficha y en la preparación. La foto propia del paso se ofrece con su explicación en el propio paso; el banco de 40 fotos de acciones entra en el repositorio con el trabajo `tool/fotos-acciones.workflow.yml` (descarga las fuentes con licencia libre ya revisadas).
- Restos en Hoy: cada cosa en su línea («En la nevera: …», la seguridad condicionada aparte) y botones «Ya no están» / «Nos lo comemos».
- Despensa: botón «No tengo» junto a «Lo que siempre hay», con efecto real y reversible, y explicación en la propia pantalla de cómo la despensa ordena las ideas de cada día.
- Al preguntar si gustó hay botón «Aceptar»: tocar fuera no cierra ni manda ningún resultado, y cancelar no guarda nada.
- Ajustes: el tema oscuro se llama «Noche en la cocina» (y el claro, «Clara y directa»), con opción «Automático»: claro de día y oscuro de 20:00 a 07:00 según la hora del móvil, persistente.

### Cambiado

- La promesa manda: «qué cocino hoy para que les guste a todos y nadie coma lo que no puede». Hoy es la app; despensa, restos, gasto y tickets pasan a opcionales con interruptor en Ajustes (apagarlos no borra datos ni deja la app incompleta) y quedan congelados hasta validar con familias.
- Lenguaje de seguridad siempre condicionado («según lo que has apuntado», «sin alérgenos apuntados en los ingredientes de esta receta») con la fuente oficial (AESAN) junto al aviso.

### Añadido

- Recetario ampliado a 402 platos (278 nuevos: 62 de España diaria —incluidos «Puchero» y «Carne con tomate»—, 90 de Hispanoamérica —Colombia, Venezuela, Ecuador, Perú, Cuba, República Dominicana, México, Argentina, Chile y Bolivia—, 50 de Marruecos sin cerdo, 70 vegetales elaborados, 50 sin gluten natural, 40 rápidas de despensa, 30 de desayuno o merienda y 10 de celebración, con solapes entre bloques). Facetas nuevas de cultura y coste aproximado, desayuno/merienda como momento filtrable, filtros por cultura y coste en el recetario y notas condicionadas de halal y contaminación cruzada en la ficha. Ingredientes de supermercado español con sustituto señalado y alérgenos según los 14 de la UE (AESAN). Cada plato lleva foto acorde a sus ingredientes con licencia libre revisada y crédito visible en la ficha (las binarias entran en el repositorio con el trabajo de fotos, ver `tool/fotos-recetas.workflow.yml`).
- Sistema «Clara y directa» en claro (blanco, tinta casi negra verdosa, acento verde, esquinas de 12 px) y «Noche en la cocina» en oscuro (fondo oscuro cálido, acento ámbar, esquinas de 24 px), con selector claro/oscuro/igual que el móvil en Ajustes. Cuatro pestañas: Hoy, Recetario, Cocina y Casa, con los ajustes arriba.
- «Dame tres ideas» con foto del plato de fondo, velo inferior con contraste de sobra, nombre y porqué en una frase llana, contexto arriba con las alergias separadas de los gustos y «Otras tres» sin castigo. Recetario en rejilla de dos columnas con foto grande, tiempo y nota de casa.
- Modo cocina con foto acorde al paso concreto desde un banco de 40 acciones reutilizables con licencia verificada y crédito visible, elegida por acción e ingrediente; si ninguna encaja, el paso va sin foto. Tu foto de un paso manda sobre la de serie. Botón grande «Hecho, siguiente paso».
- Arranque en frío: tercer paso de bienvenida con doce tarjetas rápidas por familia («en casa sí / no gusta / ni probarlo») y aviso de primeras ideas de serie muy probadas.
- Pantalla «Lo que ha aprendido de tu familia»: gustos por plato e ingrediente, visibles y editables.
- Recordatorio amable de copia si pasa un mes sin exportar la copia completa (familia, recetas, historial y gustos en un fichero).
- Perfil de quien cocina en pasos sencillos al abrir por primera vez (quién cocina y cómo quiere que le hable la app, familia, alergias como seguridad con confirmación por persona, tarjetas de gustos con su consecuencia, su cocina y tiempo, compras y resumen editable), configurable después en Ajustes en «Tu perfil»; el presupuesto no se pregunta al abrir, vive en Ajustes con Normal por defecto. «Todo queda en tu móvil. Sin cuentas y sin internet.» Los comensales siguen siendo la familia entera, incluido quien cocina; Hoy saluda con el trato elegido y preselecciona el tiempo habitual.
- Integración continua en GitHub: formato, análisis y pruebas en cada push a main, con el APK de Android como artefacto descargable.

### Corregido

- La bienvenida se abre sola al arrancar en frío (antes había que tocar «Empezar» y crear comensales a mano la saltaba entera): sin comensales pide nombres y alergias, con comensales ya creados los precarga en el perfil sin duplicarlos, y saltarlo no vuelve a insistir.
- Alérgenos de serie: sulfitos en los platos con vinagre y pescado en los arroces y la fideuá con caldo de pescado. Una prueba comprueba ahora que los alérgenos declarados cubren los que delatan los ingredientes.

### Añadido

- Monorepo con workspace de Dart: paquete `nucleo` (Dart puro) y app Flutter para Android e iOS.
- Tema claro y oscuro con la paleta de la marca; por defecto sigue al sistema y se puede fijar en Ajustes.
- Navegación con barra inferior: Hoy, Recetario, Despensa, Comensales e Historial.
- Momento del día con corte a las 17:00 y reloj inyectable.
- Núcleo de dominio: comensales con alergias y dietas estrictas o flexibles, días especiales, recetas, ingredientes base con sinónimos, gustos por receta y por ingrediente, y registro de comidas.
- Motor de propuestas (R1–R5): filtros duros, puntuación con pesos configurables, tres propuestas de grupos distintos y sus motivos.
- Casos de uso `PedirPropuestas`, `RegistrarComida` (con dieta estricta solo se cambia por recetas que la cumplan), `GuardarReceta`, `GuardarComensal` y `Valorar`.
- Persistencia local SQLite con drift (paquete `datos`): 15 tablas con claves foráneas, restricciones e índices, repositorios que implementan los puertos del núcleo y volcado del esquema v1.
- Recetario inicial de 124 platos caseros (64 nuevos en la versión 2 de la semilla, con temporada sugerida) y catálogo de ingredientes base; las dietas de cada plato se deducen de sus alérgenos y de si lleva carne o cerdo.
- La app abre la base al arrancar, siembra el recetario la primera vez y recuerda el tema elegido.
- Primer uso: alta de quienes comen y sus alergias en dos pasos.
- Hoy: momento, quién come (con aviso de alergias), tiempo disponible y lo comido esta semana.
- Propuestas: tres platos con sus motivos, «Otras tres» sin repetir, «Hacemos esta» apunta la comida y abre la receta con opción de deshacer.
- Ficha de receta: cabecera con tiempo, número de pasos, alérgenos y dietas; opinión de quienes comen hoy; ingredientes con la cantidad destacada y tachables; pasos con temporizador e ingredientes deducidos del texto; apuntar la comida desde la ficha.
- Modo cocina: un paso por pantalla en tema oscuro, temporizador, lectura en voz alta con la voz del dispositivo, pantalla siempre encendida y cierre con valoración y apunte.
- Recetario con búsqueda sin tildes y filtro por tipo de plato; alta, edición y archivo de recetas propias.
- Valoración de cada receta por comensal («le gusta» / «no le gusta»).
- Comensales: alergias, dietas estrictas o flexibles (libres los fines de semana si se marca), gustos opcionales por ingrediente y baja sin perder el historial.
- Hoy permite marcar la comida como día especial cuando alguien sigue una dieta flexible.
- Historial de los últimos 60 días agrupado por día.
- Importar recetas por enlace (schema.org Recipe en JSON-LD): pegando el enlace o, en Android, compartiéndolo desde el navegador; se revisa en el formulario antes de guardar y no se duplican enlaces ya importados.
- Importador universal: lee recetas de un texto pegado, un enlace (con schema.org o sin él), un PDF (con capa de texto o escaneado), fotos de un libro o una libreta y ficheros de texto o HTML; en Android también desde «Compartir». Separa varias recetas de un mismo documento, descarta lo que no es receta (prólogos, cabeceras, pies de página), une líneas partidas, reconoce títulos por tamaño de letra y páginas a dos columnas, y sugiere tipo de plato, alérgenos y dietas.
- El importador reconoce también blogs (quita migas de pan, autor, botones de compartir, comentarios y recetas relacionadas, y recorta coletillas del título), fotos de libro con OCR (corrige «l cebolla» → «1 cebolla», ignora cabeceras con número de página y une títulos partidos en dos líneas), ingredientes escritos en una sola línea, apartados como «Para la masa:» y párrafos con varias instrucciones; los trucos pasan a la nota de la casa y se sugiere la temporada.
- Revisión en lote de lo importado: confianza y dudas de cada receta, aviso si ya existe una parecida, corrección en el formulario y guardado de varias a la vez.
- Lectura de texto en fotos y PDF escaneados con ML Kit en el propio móvil, sin conexión.
- Esquema v2 de la base (migración desde v1 probada con `SchemaVerifier`): foto, nota de la casa, temporada y versión de cada receta; etiquetas libres; despensa.
- Recetas con foto (cámara o galería), nota de la casa, temporada y etiquetas con sugerencias de las ya usadas; «Hacer una versión» crea una receta enlazada a la original.
- Las recetas importadas guardan la foto de la fuente (imagen de la web o foto del PDF) cuando se puede obtener; si no, se guardan sin foto.
- La copia en JSON incluye las fotos propias; al arrancar se recogen las fotos que ya no usa ninguna receta.
- Recetario con tarjetas: foto, última vez que se hizo, a quién gusta y a quién no, quién no puede comerla (alergia o dieta estricta) y qué falta en casa. Búsqueda por nombre o por varios ingredientes («calabacín, huevo»), filtros rápidos combinables (aptas para todos, gustan a todos, hace tiempo, rápidas, con lo que hay) y orden.
- Al actualizar la app, el recetario de serie se pone al día sin tocar lo del usuario: añade los platos e ingredientes nuevos y completa foto y temporada de los platos de serie.
- Herramienta y flujo manual de GitHub Actions para descargar fotos con licencia libre de Wikimedia Commons para el recetario inicial, con créditos (autor y licencia) visibles en la ficha y hoja de revisión.
- Despensa probable: se marca una vez lo que siempre hay; la compra se apunta escrita o dictada, o leyendo el ticket con la cámara; una pregunta al día sobre el ingrediente que más recetas desbloquea; lo cocinado pasa a «puede que quede» y cada ingrediente pierde certeza según lo que suele durar.
- Ajustes: avisos automáticos de comida y cena con hora configurable, avisos diarios con nombre (p. ej. «Merienda 18:00»), exportar y restaurar una copia en JSON, borrar todos los datos y licencias.
- Copia automática del sistema activada en Android (`allowBackup`).
- Recetario: filtros también por tiempo máximo y por momento (comida o cena).
- Ficha de receta: ingredientes ajustados a cuántos comen, con selector de raciones, y la pantalla no se apaga mientras está abierta.
- Propuestas: lista plegable con cuántos platos se descartaron y por qué.
- Ajustes: días antes de repetir un plato y un tipo de plato (0 a 30, por defecto 7 y 2), con ejemplo.
- Dietas programables con fecha de inicio y de fin; fuera de esas fechas no cuentan.
- Historial: borrar una comida con opción de deshacer.
- Hoy marca por defecto a quienes comieron la última vez en ese momento.
- CI con formato, análisis estricto, pruebas, cobertura mínima del núcleo y de datos, comprobación del código generado y compilación Android e iOS.
