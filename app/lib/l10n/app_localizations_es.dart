// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class TextosEs extends Textos {
  TextosEs([String locale = 'es']) : super(locale);

  @override
  String get appTitulo => '¿Qué hago de comer?';

  @override
  String get navHoy => 'Ideas de hoy';

  @override
  String get navRecetario => 'Recetario';

  @override
  String get navComensales => 'Comensales';

  @override
  String get navHistorial => 'Historial';

  @override
  String get navCocina => 'Cocina';

  @override
  String get navCasa => 'Casa';

  @override
  String get cocinaDetalle =>
      'Elige un plato y te lo guío paso a paso, con temporizadores y con la voz si quieres.';

  @override
  String get cocinaElegir => 'Elegir un plato del recetario';

  @override
  String get cocinaUltimas => 'Lo último que habéis comido';

  @override
  String get cocinaDespensaDetalle => 'Lo que hay en casa y lo que falta';

  @override
  String get casaDetalle =>
      'Tu familia, lo que habéis comido y lo que la app ha aprendido.';

  @override
  String get casaComensalesDetalle =>
      'La familia entera, sus alergias y sus gustos';

  @override
  String get casaHistorialDetalle => 'Lo que habéis comido, día a día';

  @override
  String get confianzaIdeas =>
      'Todo queda en tu móvil. Sin cuentas y sin internet.';

  @override
  String get hechoSiguiente => 'Hecho, siguiente paso';

  @override
  String get miFotoPaso => 'Mi foto de este paso';

  @override
  String get miFotoPasoDetalle =>
      'Tu foto manda: se enseña en este paso en vez de la de serie.';

  @override
  String get enCasaGusta => 'En casa gusta';

  @override
  String notaDeCasa(String nota) {
    return 'Nota de casa: $nota';
  }

  @override
  String get fotoDelPaso => 'Foto de lo que dice este paso';

  @override
  String get momentoComida => 'Comida';

  @override
  String get momentoCena => 'Cena';

  @override
  String get hoyVacio =>
      'Cuando añadas a quienes comen en casa, aquí verás tres ideas para hoy, cada una con su motivo.';

  @override
  String get promesa =>
      'Qué cocino hoy para que les guste a todos y nadie coma lo que no puede.';

  @override
  String get comensalesVacio =>
      'Añade a las personas para las que cocinas, con sus alergias, dietas y gustos.';

  @override
  String get historialVacio =>
      'Lo que vayáis comiendo aparecerá aquí, día a día.';

  @override
  String get ajustes => 'Ajustes';

  @override
  String get apariencia => 'Apariencia';

  @override
  String get temaSistema => 'Igual que el móvil';

  @override
  String get temaSistemaDetalle =>
      'Cambia solo cuando cambias el tema del sistema';

  @override
  String get temaOscuro => 'Noche en la cocina';

  @override
  String get temaClaro => 'Clara y directa';

  @override
  String get empezar => 'Empezar';

  @override
  String get quienCome => '¿Quién come?';

  @override
  String get cuantoTiempo => '¿Cuánto tiempo tienes?';

  @override
  String minutos(int n) {
    return '$n min';
  }

  @override
  String get sinLimite => 'Sin límite';

  @override
  String get dameTresIdeas => 'Dame tres ideas';

  @override
  String get eligeAlguien =>
      'Nadie marcado para hoy: elige para quién es en la ficha de una receta.';

  @override
  String get estaSemana => 'Esta semana';

  @override
  String alergicoA(String nombre, String alergenos) {
    return '$nombre: alergia a $alergenos. Se tiene en cuenta siempre.';
  }

  @override
  String huecoComida(String dia) {
    return '$dia, comida';
  }

  @override
  String huecoCena(String dia) {
    return '$dia, cena';
  }

  @override
  String get hoyMinuscula => 'Hoy';

  @override
  String get ayer => 'Ayer';

  @override
  String bienvenidaPaso(int paso) {
    return 'Tu perfil, paso $paso de 7';
  }

  @override
  String get saltar => 'Saltar';

  @override
  String get paraQuienCocinas => '¿Para quién cocinas?';

  @override
  String get paraQuienCocinasDetalle =>
      'Añade a cada persona que suele comer en casa. Solo hace falta el nombre; lo demás lo puedes completar después.';

  @override
  String get nombre => 'Nombre';

  @override
  String get anadir => 'Añadir';

  @override
  String quitarNombre(String nombre) {
    return 'Quitar a $nombre';
  }

  @override
  String get siguiente => 'Siguiente';

  @override
  String get alergiasTitulo => '¿Alguna alergia?';

  @override
  String get alergiasDetalle =>
      'Según lo que apuntes aquí, las ideas de cada día dejarán fuera los platos con esos alérgenos en sus ingredientes. Revisa siempre la etiqueta de cada producto. Las dietas y los gustos se añaden en Comensales.';

  @override
  String get listo => 'Listo';

  @override
  String get paraLaComidaDeHoy => 'Para la comida de hoy';

  @override
  String get paraLaCenaDeHoy => 'Para la cena de hoy';

  @override
  String get hacemosEsta => 'Hacemos esta';

  @override
  String get verReceta => 'Ver receta';

  @override
  String get otrasTres => 'Otras tres';

  @override
  String get prefieroRecetario => 'Prefiero elegir del recetario';

  @override
  String get sinPropuestas =>
      'No hay más platos que encajen. Prueba con más tiempo o revisa las dietas y alergias en Comensales.';

  @override
  String motivoLeGusta(String nombres) {
    return 'Gusta a $nombres.';
  }

  @override
  String motivoHaceTiempo(int dias) {
    String _temp0 = intl.Intl.pluralLogic(
      dias,
      locale: localeName,
      other: 'Hace $dias días que no lo coméis.',
      one: 'Hace 1 día que no lo coméis.',
    );
    return '$_temp0';
  }

  @override
  String get motivoNunca => 'Aún no lo habéis probado.';

  @override
  String get motivoVaria => 'Cambia respecto a los últimos días.';

  @override
  String raciones(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n raciones',
      one: '1 ración',
    );
    return '$_temp0';
  }

  @override
  String alergenos(String lista) {
    return 'Alérgenos: $lista';
  }

  @override
  String get sinAlergenos =>
      'Sin alérgenos apuntados en los ingredientes de esta receta';

  @override
  String get alergenosSinRevisar => 'Alérgenos sin revisar';

  @override
  String get ingredientes => 'Ingredientes';

  @override
  String get pasos => 'Pasos';

  @override
  String get apuntadaComida => 'Apuntada como comida de hoy';

  @override
  String get apuntadaCena => 'Apuntada como cena de hoy';

  @override
  String get deshacer => 'Deshacer';

  @override
  String get recetaNoExiste => 'Esta receta ya no existe.';

  @override
  String get y => 'y';

  @override
  String get todos => 'Todas';

  @override
  String get nuevaReceta => 'Nueva receta';

  @override
  String get editarReceta => 'Editar receta';

  @override
  String get archivar => 'Archivar';

  @override
  String get recetaArchivada => 'Receta archivada';

  @override
  String get sinResultados => 'No hay recetas que coincidan.';

  @override
  String get titulo => 'Título';

  @override
  String get grupo => 'Ingrediente principal';

  @override
  String get minutosCampo => 'Minutos';

  @override
  String get racionesCampo => 'Raciones';

  @override
  String get sirveParaComida => 'Sirve para comida';

  @override
  String get sirveParaCena => 'Sirve para cena';

  @override
  String get alergenosCampo => 'Alérgenos';

  @override
  String get dietasQueCumple => 'Dietas que cumple';

  @override
  String get ingredientesCampo => 'Ingredientes (uno por línea)';

  @override
  String get guardar => 'Guardar';

  @override
  String get campoObligatorio => 'Obligatorio';

  @override
  String get numeroPositivo => 'Escribe un número mayor que cero';

  @override
  String get queOsParece => '¿Qué os parece?';

  @override
  String get leGusta => 'Le gusta';

  @override
  String get noLeGusta => 'No le gusta';

  @override
  String get empezarCocinar => 'Empezar a cocinar';

  @override
  String get apuntarComidaHoy => 'Apuntar como comida de hoy';

  @override
  String get apuntarCenaHoy => 'Apuntar como cena de hoy';

  @override
  String get comidaOCena => 'Comida o cena';

  @override
  String get soloComida => 'Comida';

  @override
  String get soloCena => 'Cena';

  @override
  String get tiempo => 'Tiempo';

  @override
  String pasosCuenta(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Pasos',
      one: 'Paso',
    );
    return '$_temp0';
  }

  @override
  String alergenosCuenta(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Alérgenos',
      one: 'Alérgeno',
    );
    return '$_temp0';
  }

  @override
  String contiene(String lista) {
    return 'Contiene $lista';
  }

  @override
  String noCome(String lista) {
    return 'No come $lista';
  }

  @override
  String get tacharAyuda =>
      'Toca un ingrediente para tacharlo cuando lo tengas preparado.';

  @override
  String get temporizadorAyuda =>
      'Los tiempos de los pasos se convierten en temporizadores en el modo cocina.';

  @override
  String get sinPasos => 'Esta receta no tiene pasos.';

  @override
  String get salirCocina => 'Salir del modo cocina';

  @override
  String get pantallaEncendida => 'Pantalla siempre encendida';

  @override
  String pasoDe(int n, int total) {
    return 'Paso $n de $total';
  }

  @override
  String get enEstePaso => 'Ingredientes en este paso:';

  @override
  String get iniciar => 'Iniciar';

  @override
  String get pausar => 'Pausar';

  @override
  String temporizadorDe(String tiempo) {
    return 'Temporizador de $tiempo';
  }

  @override
  String temporizadorOtroPaso(int n, String tiempo) {
    return 'Paso $n: $tiempo';
  }

  @override
  String tiempoCumplido(int n) {
    return '¡Tiempo! Paso $n';
  }

  @override
  String get leerPaso => 'Leer el paso en voz alta';

  @override
  String get anterior => 'Anterior';

  @override
  String get terminar => 'Terminar';

  @override
  String get buenProvecho => '¡Listo! Buen provecho';

  @override
  String get queOsHaParecido => '¿Qué os ha parecido?';

  @override
  String get volverInicio => 'Volver al inicio';

  @override
  String get noLoCome => 'No lo come';

  @override
  String get nuevoComensal => 'Nuevo comensal';

  @override
  String get editarComensal => 'Editar comensal';

  @override
  String get activo => 'Come en casa habitualmente';

  @override
  String get activoDetalle =>
      'Si lo desactivas, deja de salir en «Ideas de hoy», pero se conserva su historial.';

  @override
  String get alergias => 'Alergias';

  @override
  String get dietas => 'Dietas';

  @override
  String get estricta => 'Estricta';

  @override
  String get flexible => 'Flexible';

  @override
  String get libreFindes => 'Libre los fines de semana';

  @override
  String get gustosIngredientes => 'Ingredientes (opcional)';

  @override
  String get gustosIngredientesDetalle =>
      'Afinan las propuestas. «No lo come» descarta los platos que lo llevan.';

  @override
  String get anadirIngrediente => 'Añadir ingrediente';

  @override
  String get quitar => 'Quitar';

  @override
  String get sinAlergiasNiDietas => 'Sin alergias ni dietas';

  @override
  String get inactivo => 'No come en casa habitualmente';

  @override
  String get historialTitulo => 'Historial';

  @override
  String get diaEspecial => 'Hoy es un día especial';

  @override
  String get diaEspecialDetalle =>
      'Las dietas flexibles se relajan en esta comida.';

  @override
  String momentoDe(String momento, String titulo) {
    return '$momento: $titulo';
  }

  @override
  String get importarTitulo => 'Importar recetas';

  @override
  String get importarDetalle =>
      'Pega un enlace o el texto de una o varias recetas, o elige un PDF, unas fotos o un fichero. Separo cada receta, la ordeno como las demás y te la enseño antes de guardarla.';

  @override
  String get importarAndroid =>
      'En Android también puedes compartir con «¿Qué hago de comer?» un enlace, un PDF o una foto desde otra app.';

  @override
  String get enlace => 'Enlace o texto';

  @override
  String get importar => 'Leer';

  @override
  String get yaImportada => 'Ya tenías esta receta.';

  @override
  String get revisaAlergenos =>
      'Revisa los alérgenos: las webs no los indican de forma fiable.';

  @override
  String get avisos => 'Avisos';

  @override
  String get avisosAutomaticos => 'Avisos de comida y cena';

  @override
  String get avisosAutomaticosDetalle => 'Te aviso para decidir qué cocinar.';

  @override
  String get avisosApagados => 'Desactivados';

  @override
  String get avisoHoraComida => 'Aviso de la comida';

  @override
  String get avisoHoraCena => 'Aviso de la cena';

  @override
  String get avisoComidaTitulo => '¿Qué hago de comer?';

  @override
  String get avisoComidaCuerpo =>
      'Hora de pensar la comida. Toca para ver las ideas o añadir un plato.';

  @override
  String get avisoCenaTitulo => '¿Qué hago de cenar?';

  @override
  String get avisoCenaCuerpo =>
      'Hora de pensar la cena. Toca para ver las ideas o añadir un plato.';

  @override
  String get avisosConNombre => 'Avisos con nombre';

  @override
  String get avisosConNombreDetalle =>
      'Recordatorios diarios que eliges tú, como «Merienda 18:00».';

  @override
  String avisoConNombreCuerpo(String nombre) {
    return 'Es la hora: $nombre.';
  }

  @override
  String get avisoAnadir => 'Añadir aviso';

  @override
  String get avisoNuevo => 'Nuevo aviso';

  @override
  String get avisoEditar => 'Editar aviso';

  @override
  String get avisoNombre => 'Nombre';

  @override
  String get avisoNombreEjemplo => 'Merienda';

  @override
  String get avisoHora => 'Hora';

  @override
  String get avisoQuitar => 'Quitar aviso';

  @override
  String get avisosLimite => 'Has llegado al máximo de avisos con nombre.';

  @override
  String get sinPermisoAvisos =>
      'Sin permiso de notificaciones no puedo avisarte. Puedes darlo en los ajustes del móvil.';

  @override
  String get tusDatos => 'Tus datos';

  @override
  String get tusDatosDetalle =>
      'Todo se guarda solo en este móvil. El sistema hace copia automática si la tienes activada; además puedes exportar una copia tú.';

  @override
  String get exportarCopia => 'Exportar copia';

  @override
  String get exportarCopiaDetalle =>
      'Un fichero que puedes guardar en Drive, iCloud o el correo.';

  @override
  String get restaurarCopia => 'Restaurar copia';

  @override
  String get restaurarCopiaDetalle =>
      'Sustituye los datos de este móvil por los del fichero.';

  @override
  String get restaurarConfirmar =>
      '¿Restaurar la copia? Se sustituirán todos los datos actuales.';

  @override
  String get copiaRestaurada => 'Copia restaurada.';

  @override
  String get borrarDatos => 'Borrar todos los datos';

  @override
  String get borrarDatosDetalle =>
      'Quita comensales, historial, gustos y tus recetas. El recetario inicial vuelve a estar.';

  @override
  String get borrarConfirmar =>
      '¿Borrar todos los datos? No se puede deshacer.';

  @override
  String get datosBorrados => 'Datos borrados.';

  @override
  String get cancelar => 'Cancelar';

  @override
  String get confirmar => 'Confirmar';

  @override
  String get borrar => 'Borrar';

  @override
  String get acercaDe => 'Acerca de';

  @override
  String get licencias => 'Licencias';

  @override
  String get licenciaApp => 'Software libre con licencia EUPL-1.2.';

  @override
  String get variedad => 'Variedad';

  @override
  String diasPlato(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'No repetir un plato en $n días',
      one: 'No repetir un plato en 1 día',
      zero: 'Un plato se puede repetir al día siguiente',
    );
    return '$_temp0';
  }

  @override
  String diasGrupo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Evitar el mismo tipo de plato $n días',
      one: 'Evitar el mismo tipo de plato 1 día',
      zero: 'Sin pausa entre platos del mismo tipo',
    );
    return '$_temp0';
  }

  @override
  String variedadEjemplo(int plato, int grupo) {
    return 'Ejemplo: si hoy coméis lentejas, bajarán mucho en las propuestas durante $plato días, y otras legumbres bajarán algo durante $grupo.';
  }

  @override
  String descartes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n platos descartados',
      one: '1 plato descartado',
    );
    return '$_temp0';
  }

  @override
  String get filtroAlergeno => 'Llevan un alérgeno de alguien';

  @override
  String get filtroDieta => 'No cumplen una dieta';

  @override
  String get filtroIngrediente => 'Llevan un ingrediente que alguien no come';

  @override
  String get filtroSinRevisar => 'Tienen los alérgenos sin revisar';

  @override
  String get filtroTiempo => 'Tiempo';

  @override
  String get filtroYaHoy => 'Ya se comieron hoy';

  @override
  String get filtroMostrada => 'Ya te los he propuesto';

  @override
  String get cualquierTiempo => 'Cualquier tiempo';

  @override
  String hastaMinutos(int n) {
    return '≤ $n min';
  }

  @override
  String get cualquierMomento => 'Comida o cena';

  @override
  String get racionesPara => 'Para cuántos';

  @override
  String get menosRaciones => 'Menos raciones';

  @override
  String get masRaciones => 'Más raciones';

  @override
  String get programar => 'Programar fechas';

  @override
  String get desde => 'Desde';

  @override
  String get hasta => 'Hasta';

  @override
  String get sinFecha => 'Sin fecha';

  @override
  String get quitarFecha => 'Quitar fecha';

  @override
  String get borrarEntrada => 'Borrar del historial';

  @override
  String get entradaBorrada => 'Comida borrada del historial.';

  @override
  String get importarFichero => 'PDF o fichero';

  @override
  String get importarCamara => 'Hacer foto';

  @override
  String get importarGaleria => 'Fotos';

  @override
  String get importarLeyendo => 'Leyendo…';

  @override
  String get importarNada =>
      'No encuentro ninguna receta. Prueba con otra foto más nítida o pega el texto.';

  @override
  String get importarVacio => 'Pega un enlace o un texto, o elige un fichero.';

  @override
  String revisarTitulo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n recetas encontradas',
      one: '1 receta encontrada',
    );
    return '$_temp0';
  }

  @override
  String get revisarDetalle =>
      'Marca las que quieras guardar. Toca una para corregirla. Los alérgenos son una sugerencia: revísalos.';

  @override
  String revisarResumen(int ingredientes, int pasos, int minutos) {
    return '$ingredientes ingredientes · $pasos pasos · $minutos min';
  }

  @override
  String revisarGuardar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Guardar $n recetas',
      one: 'Guardar 1 receta',
      zero: 'Elige alguna receta',
    );
    return '$_temp0';
  }

  @override
  String revisarGuardadas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n recetas guardadas',
      one: 'Receta guardada',
    );
    return '$_temp0';
  }

  @override
  String get revisarDudosa => 'Revisar';

  @override
  String get revisarLista => 'Lista';

  @override
  String get revisarCorregida => 'Corregida';

  @override
  String get notaCampo => 'Nota de la casa';

  @override
  String get notaAyuda =>
      'Tus trucos: «a Lucía sin cebolla», «mejor con la olla grande»…';

  @override
  String get temporadaCampo => 'Temporada';

  @override
  String get etiquetasCampo => 'Etiquetas';

  @override
  String get etiquetasAyuda =>
      'Separadas por comas: táper, cumpleaños, rápida…';

  @override
  String get fotoHacer => 'Hacer foto';

  @override
  String get fotoElegir => 'Añadir foto';

  @override
  String get fotoCambiar => 'Cambiar foto';

  @override
  String get fotoQuitar => 'Quitar foto';

  @override
  String get hacerVersion => 'Hacer una versión';

  @override
  String versionTitulo(String titulo) {
    return '$titulo (mi versión)';
  }

  @override
  String versionDe(String titulo) {
    return 'Versión de «$titulo»';
  }

  @override
  String get notaCasa => 'Nota de la casa';

  @override
  String get revisarConFoto => 'Con foto';

  @override
  String get navDespensa => 'Despensa';

  @override
  String get no => 'No';

  @override
  String get si => 'Sí';

  @override
  String get apuntar => 'Apuntar';

  @override
  String get hay => 'Hay';

  @override
  String get seAcabo => 'Se acabó';

  @override
  String get siempreHay => 'Siempre hay';

  @override
  String get olvidar => 'No lo sé';

  @override
  String get buscarIngrediente => 'Buscar ingrediente';

  @override
  String get apuntarCompra => 'Apuntar compra';

  @override
  String get leerTicket => 'Leer ticket';

  @override
  String get ticketLeyendo => 'Leyendo el ticket…';

  @override
  String get compraEjemplo => 'Pollo, tomates, huevos y leche';

  @override
  String get compraDictar => 'Puedes dictarlo con el micrófono del teclado.';

  @override
  String get compraNada => 'No he reconocido ningún ingrediente.';

  @override
  String compraApuntada(String lista) {
    return 'Apuntado: $lista';
  }

  @override
  String get despensaEmpezarTitulo => '¿Qué hay siempre en tu cocina?';

  @override
  String get despensaEmpezarDetalle =>
      'No hace falta contarlo todo. Marca lo que nunca falta en casa y, a partir de ahí, apunta la compra o lee el ticket. Lo que cocines se descuenta solo.';

  @override
  String get despensaSiempre => 'Lo que siempre hay';

  @override
  String despensaSiempreEditar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Lo que siempre hay ($n)',
      one: 'Lo que siempre hay (1)',
      zero: 'Marcar lo que siempre hay',
    );
    return '$_temp0';
  }

  @override
  String get despensaSiempreDetalle =>
      'Cada casa es distinta: aquí no se da nada por supuesto. Marca lo que tienes casi siempre; los básicos salen primero.';

  @override
  String despensaMarcados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n marcados',
      one: '1 marcado',
      zero: 'Nada marcado',
    );
    return '$_temp0';
  }

  @override
  String despensaPregunta(String ingrediente) {
    return '¿Te queda $ingrediente?';
  }

  @override
  String get despensaPreguntaPorQue =>
      'Es lo que más recetas desbloquea ahora mismo.';

  @override
  String get despensaHay => 'Seguro que hay';

  @override
  String get despensaQuiza => 'Puede que quede';

  @override
  String get despensaFalta => 'Probablemente no hay';

  @override
  String get despensaComoFunciona =>
      'La app no ve tu nevera: calcula lo que probablemente queda según lo que compras, lo que cocinas y lo que dura cada cosa. Toca un ingrediente para corregirlo.';

  @override
  String get nuncaHecha => 'Nunca hecha';

  @override
  String get hoyHecha => 'Hecha hoy';

  @override
  String haceDias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Hace $n días',
      one: 'Hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String gustaA(String nombres) {
    return 'Gusta a $nombres';
  }

  @override
  String noGustaA(String nombres) {
    return 'No gusta a $nombres';
  }

  @override
  String teFalta(String lista) {
    return 'Te falta: $lista';
  }

  @override
  String get tienesTodo => 'Tienes todo';

  @override
  String noApta(String nombre, String motivo) {
    return '$nombre: $motivo';
  }

  @override
  String get dietaNoCumple => 'dieta';

  @override
  String get buscarRecetaIngredientes =>
      'Buscar por nombre, alias o ingredientes (papas, frijoles, huevo)';

  @override
  String get avisoAlergenos =>
      'Revisa la etiqueta de cada producto: caldos, embutidos, salsas o pan rallado pueden llevar alérgenos que la receta no declara. La app te ayuda a organizarte, pero no sustituye a la etiqueta ni al consejo médico. Ante una reacción grave, llama al 112.';

  @override
  String get importarNadaTexto =>
      'No encuentro ninguna receta en el texto. Comprueba que tenga ingredientes y pasos de preparación.';

  @override
  String get ordenarPor => 'Ordenar por';

  @override
  String get ordenAscendente => 'Orden ascendente';

  @override
  String get ordenDescendente => 'Orden descendente';

  @override
  String get escribirReceta => 'Escribir receta';

  @override
  String get escribirRecetaDetalle => 'La apuntas tú, paso a paso';

  @override
  String get importarReceta => 'Importar receta';

  @override
  String get importarRecetaDetalle =>
      'Desde un enlace, una foto, un PDF o un texto';

  @override
  String get filtroIngredientes => 'Ingredientes';

  @override
  String get filtroMomento => 'Momento';

  @override
  String get pasosTitulo => 'Pasos';

  @override
  String get pasosAyuda => 'Pulsa Intro para empezar el paso siguiente.';

  @override
  String pasoNumero(int n) {
    return 'Paso $n:';
  }

  @override
  String get pasoPista => 'Empieza aquí a escribir';

  @override
  String get anadirPaso => 'Añadir paso';

  @override
  String get filtroEstilo => 'Estilo';

  @override
  String get filtroTecnica => 'Técnica';

  @override
  String get filtroFormato => 'Formato';

  @override
  String get filtroCultura => 'Cultura';

  @override
  String get filtroCoste => 'Coste aproximado';

  @override
  String get momentoDesayuno => 'Desayuno o merienda';

  @override
  String get notaHalal =>
      'Sin cerdo según sus ingredientes. Si buscas halal, compra la carne con certificación halal y revisa la etiqueta.';

  @override
  String get notaSinGlutenCruzada =>
      'Sin gluten según los ingredientes de esta receta. Para celiaquía, evita la contaminación cruzada: utensilios y superficies limpios y productos con etiqueta sin gluten cuando haga falta.';

  @override
  String get sinIndicar => 'Sin indicar';

  @override
  String get masFiltros => 'Más filtros';

  @override
  String masFiltrosActivos(int n) {
    return 'Más filtros ($n)';
  }

  @override
  String get listoCuando => 'Listo cuando';

  @override
  String get errorTipico => 'Ojo:';

  @override
  String get fuego => 'Fuego:';

  @override
  String get porQue => 'Por qué:';

  @override
  String get mientrasTanto => 'Mientras:';

  @override
  String get higiene => 'Higiene:';

  @override
  String verTecnica(String tecnica) {
    return 'Cómo se hace: $tecnica';
  }

  @override
  String get glosario => 'Glosario de técnicas';

  @override
  String get claveDelPlato => 'La clave:';

  @override
  String get utensilios => 'Necesitas:';

  @override
  String get quienCocina => '¿Quién cocina?';

  @override
  String cocina(String nombre) {
    return 'Cocina $nombre';
  }

  @override
  String get nivelCocina => 'Cuando cocina, quiere las recetas en';

  @override
  String get noCocina => 'No cocina';

  @override
  String get nivelCocinaAyuda =>
      'Cambia el detalle de los pasos: Recordatorio, Normal o Paso a paso.';

  @override
  String get cambiar => 'Cambiar';

  @override
  String get haSobrado => '¿Ha sobrado de la olla?';

  @override
  String get haSobradoAyuda =>
      'Así sabremos qué guardar y si conviene cocinar menos la próxima vez.';

  @override
  String get sobraNada => 'Nada';

  @override
  String get sobraPoco => 'Un poco';

  @override
  String get sobraUnaODos => '1 o 2 raciones';

  @override
  String get sobraMas => 'Más';

  @override
  String get nevera => 'Nevera';

  @override
  String get congelador => 'Congelador';

  @override
  String get hechoAProposito => 'Lo he hecho de más a propósito';

  @override
  String get noCongelar => 'Este plato no se congela bien.';

  @override
  String guardadoEn(String lugar, String plazo) {
    return 'Guardado en $lugar: $plazo.';
  }

  @override
  String get enLaNevera => 'la nevera';

  @override
  String get enElCongelador => 'el congelador';

  @override
  String get sobrasAnotadas => 'Anotado. Gracias.';

  @override
  String get plazoHoy => 'cómelo hoy';

  @override
  String get plazoManana => 'hasta mañana';

  @override
  String plazoHasta(String fecha) {
    return 'hasta el $fecha';
  }

  @override
  String restoNevera(String titulo) {
    return 'En la nevera: $titulo';
  }

  @override
  String restoCongelador(String titulo) {
    return 'En el congelador: $titulo';
  }

  @override
  String get restoPoco => 'un poco';

  @override
  String get restoUnaODos => '1-2 raciones';

  @override
  String get restoMas => '3 o más raciones';

  @override
  String ahorrasUnos(String euros) {
    return 'ahorras aprox. $euros €';
  }

  @override
  String get lasComemos => 'Nos lo comemos';

  @override
  String get yaNoEstan => 'Ya no están';

  @override
  String get nosLasComimos => 'Nos las comimos';

  @override
  String get lasTiramos => 'Las tiramos';

  @override
  String get queFueDelResto => '¿Qué fue de este resto?';

  @override
  String get restoApuntado => 'Apuntado. Buen provecho.';

  @override
  String queTalTitulo(String plato) {
    return '¿Qué tal $plato?';
  }

  @override
  String get queTalCuerpo => 'Si te apetece, cuéntanos qué os ha parecido.';

  @override
  String get opinar => 'Opinar';

  @override
  String get ahoraNo => 'Ahora no';

  @override
  String get restosPasados => 'Restos que pasaron de plazo';

  @override
  String plazoAcabo(String fecha) {
    return 'El plazo acabó el $fecha. No lo comáis ya.';
  }

  @override
  String get dadosPorTirados => 'Dados por tirados';

  @override
  String get dadoPorTiradoAyuda =>
      'Como no supimos nada, lo dimos por tirado. Si os lo comisteis antes del plazo, dínoslo.';

  @override
  String get sinAvisos => 'Nada pendiente. Aquí verás los restos y su plazo.';

  @override
  String suelesSobrar(int n) {
    return 'Últimamente sobra. ¿Cocinar para $n?';
  }

  @override
  String cocinarPara(int n) {
    return 'Para $n';
  }

  @override
  String get catFrutaVerdura => 'Fruta y verdura';

  @override
  String get catPan => 'Pan y bollería';

  @override
  String get catCarne => 'Carne y charcutería';

  @override
  String get catPescado => 'Pescado';

  @override
  String get catLacteosHuevos => 'Lácteos y huevos';

  @override
  String get catDespensa => 'Despensa';

  @override
  String get catCongelados => 'Congelados';

  @override
  String get catBebidas => 'Bebidas';

  @override
  String get catMenaje => 'Menaje de cocina';

  @override
  String get catOtros => 'Otros';

  @override
  String get drogueriaNoCuenta => 'Droguería (no cuenta)';

  @override
  String get noEsProducto => 'No es un producto';

  @override
  String get revisarTicket => 'Revisar ticket';

  @override
  String get revisarTicketAyuda =>
      'Revisa el precio y la sección de cada línea. Lo que corrijas lo recordaremos en el próximo ticket. La droguería no cuenta como gasto.';

  @override
  String get ticketVacio => 'No hemos encontrado productos en el ticket.';

  @override
  String totalGasto(String total) {
    return 'Gasto de comida: $total';
  }

  @override
  String get guardarCompra => 'Guardar compra';

  @override
  String ticketGuardado(String total) {
    return 'Compra guardada: $total.';
  }

  @override
  String get precio => 'Precio';

  @override
  String get gastoTitulo => 'Gasto';

  @override
  String get mesAnterior => 'Mes anterior';

  @override
  String get mesSiguiente => 'Mes siguiente';

  @override
  String gastoMas(int porcentaje) {
    return '$porcentaje % más que el mes anterior';
  }

  @override
  String gastoMenos(int porcentaje) {
    return '$porcentaje % menos que el mes anterior';
  }

  @override
  String get gastoVacio =>
      'Aún no hay tickets este mes. Al leer uno, verás aquí cuánto gastáis en comer y en qué.';

  @override
  String mermasMes(String total) {
    return 'Se estropeó comida por unos $total.';
  }

  @override
  String get gastoAyuda =>
      'Sale de los tickets: comida y menaje de cocina, sin droguería. Estos datos no salen de tu móvil.';

  @override
  String get listaCompra => 'Lista de la compra';

  @override
  String get listaAnadirAyuda => 'Añadir: leche, tomates…';

  @override
  String get anadirLoQueSeAcabo => 'Añadir lo que se acabó';

  @override
  String anadidosALista(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Añadidos $n artículos a la lista.',
      one: 'Añadido 1 artículo a la lista.',
      zero: 'No había nada nuevo que añadir.',
    );
    return '$_temp0';
  }

  @override
  String get listaVacia => 'La lista está vacía.';

  @override
  String compraTerminada(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n artículos apuntados en la despensa.',
      one: '1 artículo apuntado en la despensa.',
    );
    return '$_temp0';
  }

  @override
  String get terminarCompra => 'Terminar compra';

  @override
  String get seEstropeo => 'Se estropeó';

  @override
  String estropeado(String nombre, String total) {
    return '$nombre: apuntado como estropeado ($total).';
  }

  @override
  String estropeadoSinPrecio(String nombre) {
    return '$nombre: apuntado como estropeado.';
  }

  @override
  String get anadirFaltaALista => 'Añadir lo que falta a la lista';

  @override
  String get modoSencillo => 'Modo sencillo';

  @override
  String get modoSencilloDetalle =>
      'Letra más grande y menos opciones en «Ideas de hoy».';

  @override
  String get invitacionDespensa => '¿Te ayudo con la despensa?';

  @override
  String get invitacionDespensaDetalle =>
      'Sabré qué tienes en casa, qué falta comprar y cuánto gastáis. Sin contar nada: se aprende al comprar y cocinar.';

  @override
  String get vamos => 'Vamos';

  @override
  String get leEncanta => 'Le encanta';

  @override
  String motivoLeToca(String nombre) {
    return 'Esta vez le toca a $nombre.';
  }

  @override
  String get motivoEnCasa => 'Tienes casi todo en casa.';

  @override
  String get motivoTemporada => 'Es de temporada.';

  @override
  String get motivoFacil => 'Sencilla para quien cocina.';

  @override
  String get motivoFaltaTipo => 'Últimamente coméis poco de esto.';

  @override
  String get motivoBarato => 'Sale barato, como pedisteis.';

  @override
  String get filtroConResto => 'Tenéis un resto en la nevera';

  @override
  String get paraProbar => 'Para probar';

  @override
  String get paraProbarAyuda => 'Algo nuevo que encaja con vuestros gustos.';

  @override
  String get hoyNo => 'Hoy no';

  @override
  String get hoyNoHecho => 'Apartada unos días.';

  @override
  String get sorprendeme => 'Sorpréndeme';

  @override
  String teQueda(String ingrediente) {
    return '¿Te queda $ingrediente?';
  }

  @override
  String get antesDeEmpezar => 'Antes de empezar';

  @override
  String tiempoTotal(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Unos $n minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String tiempoConPlan(int total, int activo) {
    return 'Unos $total min; $activo con las manos ocupadas';
  }

  @override
  String ahorroPlan(int n) {
    return 'Con el plan ahorras $n min: te diré qué adelantar en las esperas.';
  }

  @override
  String empiezaALas(String objetivo, String empezar) {
    return 'Para comer a las $objetivo, empieza a las $empezar.';
  }

  @override
  String siEmpiezasAhora(String hora) {
    return 'Si empiezas ahora, estará hacia las $hora.';
  }

  @override
  String get cambiarHora => 'Cambiar hora';

  @override
  String get antesDeHoy => 'Antes de hoy';

  @override
  String get teAvisare => 'Te avisaré';

  @override
  String avisoEnMinuto(String texto, int minuto) {
    return '$texto (minuto $minuto)';
  }

  @override
  String get tenAMano => 'Ten a mano';

  @override
  String ingredientesPara(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ingredientes para $n raciones',
      one: 'Ingredientes para 1 ración',
    );
    return '$_temp0';
  }

  @override
  String get seguridad => 'Seguridad';

  @override
  String pasoN(int n) {
    return 'Paso $n';
  }

  @override
  String temporizadorListo(String nombre) {
    return '¡Listo: $nombre!';
  }

  @override
  String get temporizadorListoCuerpo =>
      'Ha terminado un temporizador del modo cocina.';

  @override
  String get quitarTemporizador => 'Quitar temporizador';

  @override
  String get tareaActiva => 'Manos a la obra';

  @override
  String get tareaVigilada => 'Junto al fuego: no te alejes';

  @override
  String tareaEspera(int n) {
    return 'Espera: $n min libres';
  }

  @override
  String aprovechaEspera(String texto) {
    return 'Aprovecha la espera: $texto';
  }

  @override
  String get recogeMientras => 'Recoge y friega lo que has usado.';

  @override
  String despues(String texto) {
    return 'Después: $texto';
  }

  @override
  String get ordenVoz => 'Dar una orden con la voz';

  @override
  String get escuchando => 'Escuchando…';

  @override
  String get vozSinPermiso => 'Sin permiso de micrófono no puedo escucharte.';

  @override
  String get vozNoDisponible =>
      'Tu móvil no reconoce voz en español sin conexión. Descarga el idioma en los ajustes de voz del sistema.';

  @override
  String get vozSilencio =>
      'No te he oído. Pulsa el micrófono y di, por ejemplo, «siguiente».';

  @override
  String vozNoEntendida(String frase) {
    return 'No he entendido «$frase». Di «ayuda» para oír las órdenes.';
  }

  @override
  String get vozAyuda =>
      'Puedes decir: siguiente, atrás, repite, cuánto queda, pon diez minutos, pausa, cuánto aceite, o qué hago mientras.';

  @override
  String quedaReloj(String nombre, String tiempo) {
    return '$nombre: quedan $tiempo';
  }

  @override
  String get sinTemporizadores => 'No hay temporizadores en marcha.';

  @override
  String temporizadorPuesto(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Temporizador de $n minutos en marcha.',
      one: 'Temporizador de 1 minuto en marcha.',
    );
    return '$_temp0';
  }

  @override
  String noLoVeo(String ingrediente) {
    return 'No veo $ingrediente en esta receta.';
  }

  @override
  String get nadaMientras => 'Ahora no hay nada que adelantar.';

  @override
  String get comoHaSalido => '¿Algo que cambiar la próxima vez?';

  @override
  String get notaMenosSal => 'Menos sal';

  @override
  String get notaMasSal => 'Más sal';

  @override
  String get notaMasTiempo => 'Necesita más tiempo';

  @override
  String get notaMenosTiempo => 'Necesita menos tiempo';

  @override
  String puedeFaltar(String lista) {
    return 'Puede que te falte: $lista.';
  }

  @override
  String mientrasEspera(String texto) {
    return 'Mientras tanto: $texto';
  }

  @override
  String yRestoDe(String platos) {
    return 'y el resto de $platos';
  }

  @override
  String noEsParaLleva(String nombre, String alergenos) {
    return 'No es para $nombre: lleva $alergenos.';
  }

  @override
  String aptoPara(String nombre, String alergenos) {
    return 'Según lo que has apuntado, sin $alergenos para $nombre.';
  }

  @override
  String alergenosSinRevisarResto(String nombres) {
    return 'Alérgenos sin revisar: compruébalos antes de dárselo a $nombres.';
  }

  @override
  String get avisoSensible =>
      'Pescado, marisco cocinados y alimentos con huevo son alimentos más sensibles. Te recomendamos cocinar la medida justa y no guardar sobras. Si las guardas, que sea cuanto antes y respetando el plazo.';

  @override
  String get consejoNevera =>
      'A la nevera (5 °C o menos) antes de 2 horas, tapado y en un recipiente poco hondo para que se enfríe rápido. Al recalentar, que quede muy caliente por dentro (70 °C) y solo una vez.';

  @override
  String get consejoNeveraArroz =>
      'El arroz, a la nevera en menos de 1 hora, extendido en un recipiente plano y tapado. Recaliéntalo una sola vez y hasta que humee: recalentar no elimina las toxinas si se dejó fuera.';

  @override
  String get consejoCongelador =>
      'Congélalo antes de 2 horas, en raciones y en recipientes o bolsas bien cerradas. Descongélalo en la nevera, nunca en la encimera, y cómelo en 24 horas sin volver a congelarlo.';

  @override
  String get fuenteAesan =>
      'Fuente: AESAN (Agencia Española de Seguridad Alimentaria y Nutrición).';

  @override
  String mesTitulo(String mes) {
    return 'Tu $mes en la cocina';
  }

  @override
  String mesComidas(int comidas, int platos) {
    String _temp0 = intl.Intl.pluralLogic(
      comidas,
      locale: localeName,
      other: '$comidas comidas apuntadas',
      one: '1 comida apuntada',
    );
    String _temp1 = intl.Intl.pluralLogic(
      platos,
      locale: localeName,
      other: '$platos platos distintos',
      one: '1 plato',
    );
    return '$_temp0 con $_temp1.';
  }

  @override
  String mesRacha(int dias) {
    return '$dias días seguidos apuntando. ¡Sigue así!';
  }

  @override
  String mesEstrella(String plato, int veces) {
    return 'El favorito del mes: $plato ($veces veces).';
  }

  @override
  String mesAprovechado(String raciones, String euros, String kilos) {
    return 'Aprovechasteis $raciones raciones de restos: aprox. $euros € y $kilos kg de comida que no acabaron en la basura.';
  }

  @override
  String mesMejora(String raciones) {
    return '$raciones raciones más que el mes pasado.';
  }

  @override
  String mesTiradas(String raciones) {
    return 'Se tiraron $raciones raciones: lo tendremos en cuenta para proponeros cocinar un poco menos.';
  }

  @override
  String get mesVariado => '¡Buena variedad este mes!';

  @override
  String get anotadoComido =>
      'Anotado. ¡Gracias! Así sabemos cuánto aprovecháis.';

  @override
  String get anotadoTirado =>
      'Anotado, gracias. Nos ayuda a ajustar las cantidades.';

  @override
  String get graciasOpinion =>
      '¡Gracias! Así acertamos más con lo que os gusta.';

  @override
  String get avisoSensibleCorto =>
      'Alimento sensible: mejor comerlo cuanto antes y recalentarlo bien.';

  @override
  String get sinComensalesRegistrados =>
      'No hay comensales registrados por el momento. Añade a quien come en casa para poder apuntar comidas.';

  @override
  String get anadirComensal => 'Añadir comensal';

  @override
  String get noRegistradoDespensa => 'no registrado en despensa';

  @override
  String get sueleHaber => '¿Suele haber en casa…';

  @override
  String get siSiempreHay => 'Sí, casi siempre';

  @override
  String get terminarPorAhora => 'Terminar por ahora';

  @override
  String get verListaCompleta => 'Ver la lista completa';

  @override
  String get repasoUnaAUna => 'Ir de una en una, como la primera vez';

  @override
  String repasoProgreso(int n, int total) {
    return '$n de $total';
  }

  @override
  String repasoTerminado(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '¡Listo! $n cosas que siempre hay',
      one: '¡Listo! 1 cosa que siempre hay',
      zero: 'Listo',
    );
    return '$_temp0';
  }

  @override
  String get repasoTerminadoAyuda =>
      'Gracias: con esto las propuestas ya saben qué tienes a mano. Puedes cambiarlo cuando quieras.';

  @override
  String get despensaFaltaAyuda =>
      'Se acabó o hace tiempo que no se compra. Toca uno si lo tienes.';

  @override
  String get despensaQuizaAyuda =>
      'Lo compraste hace un tiempo o se usó en una receta.';

  @override
  String get ticketDeDonde => '¿De dónde sacamos el ticket?';

  @override
  String get ticketGaleria => 'Elegir de la galería';

  @override
  String get descartar => 'Descartar';

  @override
  String get borrarDeLaLista => 'Borrar de la lista';

  @override
  String elegidosN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n elegidos',
      one: '1 elegido',
    );
    return '$_temp0';
  }

  @override
  String borradosDeLista(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n artículos borrados de la lista.',
      one: 'Artículo borrado de la lista.',
    );
    return '$_temp0';
  }

  @override
  String confirmarBorrarLista(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '¿Borrar estos $n artículos de la lista?',
      one: '¿Borrar este artículo de la lista?',
    );
    return '$_temp0';
  }

  @override
  String confirmarTerminarLista(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '¿Terminar la compra con estos $n artículos? Entrarán en la despensa.',
      one: '¿Terminar la compra con este artículo? Entrará en la despensa.',
    );
    return '$_temp0';
  }

  @override
  String get listaAyudaGestos =>
      'Desliza a la derecha lo que ya tienes: entra en la despensa. A la izquierda, para descartar. Marca varios para terminar la compra o borrarlos de una vez.';

  @override
  String get guardarEnDespensa => 'A la despensa';

  @override
  String get recuerda => 'Recuerda';

  @override
  String get recuerdaIntro =>
      'Si ya has servido y ha sobrado comida, no la desperdicies: guárdala siguiendo estos consejos.';

  @override
  String get consejoEnsalada =>
      'La ensalada aliñada, mejor comerla hoy: ni aguanta en la nevera ni se congela.';

  @override
  String get entendido => 'Entendido';

  @override
  String get noVolverAMostrar => 'No volver a mostrarlo nunca';

  @override
  String get cuantaComida => '¿Cuánta comida has hecho?';

  @override
  String get cantidadJusta => 'La justa';

  @override
  String get cantidadSobra => 'Ha sobrado';

  @override
  String get cantidadCorta => 'Se ha quedado corta';

  @override
  String get queTalDificultad => '¿Qué tal de dificultad?';

  @override
  String get dificultadFacil => 'Fácil';

  @override
  String get dificultadNormal => 'Normal';

  @override
  String get dificultadDificil => 'Difícil';

  @override
  String get graciasRespuesta =>
      '¡Gracias! Nos ayuda a acertar la próxima vez.';

  @override
  String get notaMasCantidad => 'hizo falta más cantidad';

  @override
  String get guardeSobras => 'Guardé sobras';

  @override
  String get tocaParaSeguir => 'Toca la pantalla para seguir';

  @override
  String listoALas(String hora) {
    return 'Listo a las $hora';
  }

  @override
  String estaraListoCuando(String senal) {
    return 'Estará listo cuando: $senal';
  }

  @override
  String tiempoDe(String nombre) {
    return '¡Tiempo! $nombre';
  }

  @override
  String alergiasEnLaMesa(String alergenos) {
    return 'Hoy come alguien con alergia a $alergenos. Te lo recordaré en el primer paso: limpieza y nada de compartir utensilios.';
  }

  @override
  String get paraQuien => '¿Para quién?';

  @override
  String get paraQuienError => 'Para empezar, elige para quién es.';

  @override
  String llevaAlergeno(String alergenos) {
    return 'Lleva $alergenos: cocina su ración aparte';
  }

  @override
  String noPuedeComer(String nombre, String alergenos) {
    return '$nombre no puede: lleva $alergenos';
  }

  @override
  String get noSueleComer => 'No suele comer en casa';

  @override
  String nComensales(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n comensales',
      one: '1 comensal',
      zero: 'Nadie marcado',
    );
    return '$_temp0';
  }

  @override
  String ideasPara(String nombres) {
    return 'Ideas para $nombres';
  }

  @override
  String get quienSeLoCome => '¿Quién se lo come?';

  @override
  String get siTodo => 'Sí, todo';

  @override
  String get quedaAlgo => 'Queda algo';

  @override
  String get seAcaboPregunta => '¿Se acabó?';

  @override
  String get notaOtro => 'Otro…';

  @override
  String get notaOtroTitulo => '¿Qué cambiarías la próxima vez?';

  @override
  String get notaOtroAyuda => 'Se guarda en la nota de la casa de esta receta.';

  @override
  String anotadoEnNota(String nota) {
    return 'Anotado en la nota: «$nota»';
  }

  @override
  String ultimaVezAnotaste(String nota) {
    return 'La última vez anotaste: $nota';
  }

  @override
  String borrarElegidos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Borrar seleccionados',
      one: 'Borrar seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get sinSeccion => 'Sin sección';

  @override
  String get dondeVa => '¿En qué sección va? Toca la carpeta';

  @override
  String get elegirSeccion => 'Elegir sección';

  @override
  String dondeVaArticulo(String texto) {
    return '¿Dónde va «$texto»? La app lo recordará.';
  }

  @override
  String get siempreAyudaGestos =>
      'Desliza a la derecha si siempre hay; a la izquierda si no.';

  @override
  String get verFotoTicket => 'Ver la foto del ticket';

  @override
  String get ticketRevisar =>
      'Revisar: no parecen productos y no cuentan si no los cambias';

  @override
  String puedeQueQueden(int n, String plato) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n raciones',
      one: '1 ración',
    );
    return 'Hiciste $_temp0 de más de $plato. ¿Sobró?';
  }

  @override
  String get noSobro => 'No sobró';

  @override
  String get siSobro => 'Sí, lo guardé';

  @override
  String harasDeMas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n raciones',
      one: '1 ración',
    );
    return 'Harás $_temp0 de más: luego te pregunto si las guardaste para otro día.';
  }

  @override
  String get deQueSobro => '¿De qué ha sobrado?';

  @override
  String get anadirALaNevera => 'Añadir a la nevera';

  @override
  String get teHaSobradoApuntalo => '¿Te ha sobrado? Apúntalo';

  @override
  String avisoUltimoDia(String cuerpo, String platos, String dia) {
    return '$cuerpo Último día para $platos ($dia).';
  }

  @override
  String ticketTraducido(String idioma) {
    return 'Ticket en $idioma: los productos se han pasado al español. Debajo de cada uno verás lo que ponía.';
  }

  @override
  String ticketOtraMoneda(String moneda) {
    return 'Importes en $moneda: la compra entra en la despensa, pero no se suma a tu gasto en euros.';
  }

  @override
  String ticketCuadra(String total) {
    return 'La suma cuadra con el total del ticket ($total).';
  }

  @override
  String ticketFaltan(String diferencia, String total) {
    return 'La suma no cuadra con el total del ticket ($total): faltan $diferencia. Mira si se ha saltado algún producto.';
  }

  @override
  String ticketSobran(String diferencia, String total) {
    return 'La suma no cuadra con el total del ticket ($total): sobran $diferencia. Mira si hay algún producto repetido.';
  }

  @override
  String ticketFecha(int dia, int mes, int anio) {
    return 'Compra del $dia/$mes/$anio: el gasto se apunta ese día.';
  }

  @override
  String ticketFechaAntigua(int dia, int mes, int anio) {
    return 'El ticket es del $dia/$mes/$anio: como es antiguo, el gasto se apunta hoy.';
  }

  @override
  String ticketDatos(int n) {
    return 'Datos del ticket que no son compras ($n)';
  }

  @override
  String get ticketDatosAyuda =>
      'Tienda, pago, IVA… No se guardan; están aquí por si falta algo.';

  @override
  String enElTicket(String texto) {
    return 'En el ticket: $texto';
  }

  @override
  String get pareceTicket => 'Esto parece un ticket de compra, no una receta.';

  @override
  String get leerComoTicket => 'Leerlo como ticket';

  @override
  String pareceLista(int n) {
    return 'Esto parece una lista de la compra ($n artículos), no una receta.';
  }

  @override
  String get anadirALaLista => 'Añadir a la lista de la compra';

  @override
  String fotoCredito(String autor, String licencia) {
    return 'Foto: $autor · $licencia';
  }

  @override
  String get fotoTicket => 'Foto del ticket';

  @override
  String get tuCocina => 'Tu cocina';

  @override
  String tuCocinaDetalle(int fuegos, String horno) {
    String _temp0 = intl.Intl.pluralLogic(
      fuegos,
      locale: localeName,
      other: '$fuegos fuegos',
      one: '1 fuego',
    );
    String _temp1 = intl.Intl.selectLogic(horno, {
      'si': 'con horno',
      'other': 'sin horno',
    });
    return '$_temp0 · $_temp1';
  }

  @override
  String get tuCocinaAyuda =>
      'El asistente reparte los pasos entre tus fuegos y el horno para que tardes menos.';

  @override
  String get fuegos => 'Fuegos';

  @override
  String get hayHorno => 'Tengo horno';

  @override
  String get otroPlato => 'Otro plato';

  @override
  String get cocinarConOtro => 'Cocinar a la vez con otro plato';

  @override
  String get buscarPlato => 'Buscar plato';

  @override
  String dosPlatos(String a, String b) {
    return '$a y $b a la vez';
  }

  @override
  String usasFuegos(int fuegos, String horno) {
    String _temp0 = intl.Intl.pluralLogic(
      fuegos,
      locale: localeName,
      other: '$fuegos fuegos',
      one: '1 fuego',
      zero: 'solo el horno',
    );
    String _temp1 = intl.Intl.selectLogic(horno, {
      'si': ' y el horno',
      'other': '',
    });
    return 'Usas $_temp0$_temp1.';
  }

  @override
  String get faltaHorno =>
      'Uno de los platos necesita horno y en «Tu cocina» dice que no tienes.';

  @override
  String get segundoDespues => 'Servir el segundo 15 min después';

  @override
  String segundoDespuesDetalle(String a, String b) {
    return 'Para comer primero $a y luego $b, recién hecho.';
  }

  @override
  String get bienvenidaTarjetas => 'Esto en casa…';

  @override
  String get bienvenidaTarjetasDetalle =>
      'Doce tarjetas rápidas para que las primeras ideas ya sepan algo de tu familia. Puedes saltarlo y corregirlo cuando quieras en «Lo que ha aprendido».';

  @override
  String get tarjetaSi => 'En casa gusta';

  @override
  String get tarjetaNo => 'No gusta';

  @override
  String get tarjetaNiProbarlo => 'Ni probarlo: fuera de las ideas';

  @override
  String get primerasIdeas =>
      'Primeras ideas: recetas de serie muy probadas. Con lo que cocinéis, la app irá aprendiendo los gustos de tu familia.';

  @override
  String get modulosOpcionales => 'Y además, si quieres';

  @override
  String get modulosOpcionalesDetalle =>
      'Despensa, restos, gasto y tickets acompañan a «Ideas de hoy», pero no hacen falta. Apagarlos no borra sus datos y la app sigue completa sin ellos.';

  @override
  String get moduloDespensa => 'Despensa y lista de la compra';

  @override
  String get moduloRestos => 'Restos que sobran';

  @override
  String get moduloGasto => 'Gasto de la compra';

  @override
  String get moduloTickets => 'Leer tickets de compra';

  @override
  String get loAprendido => 'Lo que ha aprendido de tu familia';

  @override
  String get loAprendidoDetalle =>
      'Esto es lo que la app sabe de vuestros gustos. Puedes corregirlo aquí: manda lo que digas tú.';

  @override
  String get loAprendidoVacio =>
      'Todavía no ha aprendido nada: cocina algo de las ideas de hoy o marca gustos en una receta y aparecerá aquí.';

  @override
  String get aprendidoRecetas => 'Platos';

  @override
  String get aprendidoIngredientes => 'Ingredientes';

  @override
  String get quitarAprendido => 'Quitar';

  @override
  String get copiaRecordatorio =>
      'Hace más de un mes de tu última copia. Exporta una y guárdala fuera del móvil: lleva tu familia, tus recetas, el historial y los gustos.';

  @override
  String get copiaCompletaDetalle =>
      'Un solo fichero con tu familia, tus recetas, el historial y los gustos. Guárdalo en Drive, iCloud o el correo.';

  @override
  String get quienCocinaCasa => '¿Quién cocina en casa?';

  @override
  String get quienCocinaCasaDetalle =>
      'La app habla contigo, que eres quien suele cocinar. Tu familia entera, tú incluido, queda en Comensales: de sus gustos y alergias aprenden las ideas de cada día.';

  @override
  String get tuNombre => 'Tu nombre';

  @override
  String get tratoTitulo => '¿Cómo quieres que te hable?';

  @override
  String get tratoDirecto => 'Directo';

  @override
  String get tratoDirectoDetalle => 'Al grano, sin rodeos';

  @override
  String get tratoCercano => 'Cercano';

  @override
  String get tratoCercanoDetalle => 'Como de la familia';

  @override
  String get tratoHumor => 'Con humor';

  @override
  String get tratoHumorDetalle => 'Un toque de guasa';

  @override
  String get familiaTitulo => '¿Para quién cocinas?';

  @override
  String get familiaDetalle =>
      'Añade a cada persona que suele comer en casa, tú incluido. Solo hace falta el nombre; lo demás lo puedes completar después en Comensales.';

  @override
  String get gustosTitulo => 'Gustos y vetos';

  @override
  String get gustosDetalle =>
      'Primero las alergias de cada comensal y después doce tarjetas rápidas de la familia.';

  @override
  String get tiempoSemana => 'Entre semana suelo tener';

  @override
  String get tiempoFinde => 'El fin de semana suelo tener';

  @override
  String get comprasTitulo => 'Cómo compras y guardas';

  @override
  String get comprasDetalle =>
      'Despensa y restos acompañan a «Ideas de hoy», pero no hacen falta: apagarlos no borra sus datos y la app sigue completa sin ellos.';

  @override
  String get presupuestoTitulo => 'Presupuesto de la compra';

  @override
  String get presupuestoSinFijar => 'Sin fijar';

  @override
  String get presupuestoAjustado => 'Ajustado';

  @override
  String get presupuestoNormal => 'Normal';

  @override
  String get presupuestoHolgado => 'Holgado';

  @override
  String get resumenTitulo => 'Así te conoce la app';

  @override
  String get resumenDetalle =>
      'Esto es lo que has elegido. Puedes cambiar cualquier paso ahora o cuando quieras en Ajustes, en «Tu perfil».';

  @override
  String get atras => 'Atrás';

  @override
  String get guardarPerfil => 'Guardar mi perfil';

  @override
  String tarjetasMarcadas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tarjetas marcadas',
      one: '1 tarjeta marcada',
      zero: 'Ninguna tarjeta marcada',
    );
    return '$_temp0';
  }

  @override
  String saludoDirecto(String nombre) {
    return 'Hola, $nombre.';
  }

  @override
  String saludoCercano(String nombre) {
    return 'Hola, $nombre. ¿Qué cocinamos hoy?';
  }

  @override
  String saludoHumor(String nombre) {
    return 'Hola, $nombre. A ver qué sale hoy de esa cocina.';
  }

  @override
  String get tuPerfil => 'Tu perfil';

  @override
  String get tuPerfilDetalle =>
      'Quién cocina, cómo te habla la app, tu cocina, tu tiempo y cómo compras. Cámbialo cuando quieras.';

  @override
  String get confianzaMovil =>
      'Todo queda en tu móvil. Sin cuentas y sin internet.';

  @override
  String get nombreAyuda =>
      'Si lo dejas en blanco no pasa nada: pulsa Siguiente y seguimos sin nombre. Puedes ponerlo cuando quieras en Ajustes.';

  @override
  String get quienMasCome => '¿Quién más come en casa?';

  @override
  String get quienMasComeDetalle =>
      'Tu familia entera, tú incluido. Solo hace falta el nombre; lo demás lo puedes completar después en Comensales.';

  @override
  String get alergiasSeguridadTitulo => 'Alergias: esto es seguridad';

  @override
  String get alergiasSeguridadDetalle =>
      'Según lo que apuntes aquí, la app no propondrá platos con eso. Revisa siempre la etiqueta.';

  @override
  String ningunaAlergiaPregunta(String nombre) {
    return '¿$nombre no tiene ninguna alergia?';
  }

  @override
  String get ninguna => 'Ninguna';

  @override
  String get volverAMirar => 'Volver a mirar';

  @override
  String get gustosTarjetasTitulo => 'Y de gustos, ¿qué tal?';

  @override
  String get gustosTarjetasDetalle =>
      'Esto es solo gusto: se puede cambiar cuando quieras.';

  @override
  String get resumenAprendidoLinea =>
      'Si algo no encaja, se corrige en Lo que ha aprendido: manda lo que digas tú.';

  @override
  String get presupuestoAyuda =>
      'Solo sirve para ajustar las ideas de platos. Puedes cambiarlo cuando quieras.';

  @override
  String get fuenteOficialAlergenos =>
      'Los 14 alérgenos de declaración obligatoria en la UE, según la AESAN.';

  @override
  String get bienvenidaTitulo => '¡Hola! Esto es «¿Qué hago de comer?»';

  @override
  String get bienvenidaQueHace =>
      'Cada día te propone tres ideas de comida o cena pensadas para tu familia: lo que les gusta, lo que no pueden comer y el tiempo que tienes. Tú eliges una y la app te guía paso a paso mientras cocinas.';

  @override
  String get bienvenidaParaQuePerfil =>
      'Para que las ideas acierten desde el primer día, te hacemos unas preguntas cortas: quién cocina, quién come en casa, alergias, gustos y tu cocina. Son dos minutos y puedes cambiarlo todo cuando quieras en Ajustes.';

  @override
  String get bienvenidaPrivacidad =>
      'Todo queda en tu móvil. Sin cuentas y sin internet: la app funciona igual en modo avión.';

  @override
  String get crearMiPerfil => 'Crear mi perfil';

  @override
  String get saltarPorAhora => 'Saltar por ahora';

  @override
  String get salirSinGuardarPregunta =>
      'Vas a salir sin guardar el perfil, ¿seguro? Puedes personalizarlo cuando quieras en Ajustes.';

  @override
  String get seguirConPerfil => 'Seguir con el perfil';

  @override
  String get salirSinGuardar => 'Salir sin guardar';

  @override
  String get comprasDespensaTitulo => 'Despensa y lista de la compra';

  @override
  String get comprasDespensaDetalle =>
      'La app aprende lo que suele haber en casa sin que escanees nada: marcas una vez lo que siempre hay, apuntas la compra en un gesto (o le haces una foto al ticket) y lo cocinado se descuenta solo. Con eso, las ideas de cada día aprovechan lo que ya tienes —si hay huevos y patatas, la tortilla sube en la lista— y la lista de la compra sale casi sola. Ejemplo: se acaba el arroz, lo marcas y aparece en la lista antes de que te falte cocinando.';

  @override
  String get comprasRestosTitulo => 'Restos que sobran';

  @override
  String get comprasRestosDetalle =>
      'Cuando sobra comida, la app lo apunta con su plazo: «En la nevera: lentejas, cómelo hoy». Al día siguiente te lo recuerda en «Ideas de hoy» antes de proponerte cocinar otra cosa, te dice según lo apuntado para quién es apto y lleva la cuenta de lo que ahorras comiéndolo en vez de tirarlo. Ejemplo: sobran dos raciones de pollo al horno el domingo y el lunes cenáis sin cocinar.';

  @override
  String get comprasSinActivar =>
      'Puedes dejarlos apagados: la app sigue completa sin ellos y encenderlos luego no borra nada. Son una ayuda, no un requisito.';

  @override
  String get filtrosDietaNota =>
      'Según los ingredientes apuntados en cada receta. Revisa siempre la etiqueta de cada producto: un ingrediente puede cambiar según la marca.';

  @override
  String get nosLoComemos => 'Nos lo comemos';

  @override
  String get noTengo => 'No tengo';

  @override
  String noTengoEditar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'No tengo ($n)',
      one: 'No tengo (1)',
      zero: 'Marcar lo que no tengo',
    );
    return '$_temp0';
  }

  @override
  String get noTengoDetalle =>
      'Marca lo que se ha acabado en casa. La app dejará de darlo por hecho en las ideas y podrá ponerlo en la lista de la compra. Si te equivocas, desmárcalo y vuelve a contar como que hay.';

  @override
  String noTengoMarcados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cosas marcadas como que no tienes',
      one: '1 cosa marcada como que no tienes',
      zero: 'Nada marcado como que no tienes',
    );
    return '$_temp0';
  }

  @override
  String get despensaIdeaTitulo =>
      '¿Y esto para qué sirve? Para las ideas de cada día';

  @override
  String get despensaIdeaDetalle =>
      'Con lo que hay en casa, las tres ideas de «Ideas de hoy» se ordenan mejor: suben los platos que puedes hacer sin comprar nada y bajan los que piden ingredientes que no tienes. En el recetario, el filtro «Con lo que hay en casa» enseña solo esos platos, y cada tarjeta dice «Tienes todo» o qué te falta. Ejemplo: si apuntas que hay huevos, patatas y cebolla, la tortilla de patatas te saldrá entre las ideas; si marcas que no tienes huevos, dejará de salir hasta que compres.';

  @override
  String get verIdeasConLoQueHay => 'Ver las ideas de hoy';

  @override
  String get aceptar => 'Aceptar';

  @override
  String get opinionSinAceptar =>
      'Marca lo que os ha parecido y pulsa Aceptar. Si cierras sin aceptar, no se guarda nada nuevo.';

  @override
  String get temaAutomatico => 'Automático';

  @override
  String get temaAutomaticoDetalle =>
      'Claro de día y «Noche en la cocina» de 20:00 a 07:00, según la hora de tu móvil';

  @override
  String get temaOscuroDetalle =>
      'Oscuro, pensado para cocinar por la tarde y de noche';

  @override
  String get temaClaroDetalle => 'Claro, para el día a día';

  @override
  String get cocinarDosPlatos => 'Cocinar dos platos a la vez';

  @override
  String get cocinarDosPlatosDetalle =>
      'Elige otro plato y la app mezcla los pasos de los dos por horas, para que terminen a la vez.';

  @override
  String get anadirOtroPlato => 'Añadir otro plato a la vez';

  @override
  String get leyendoPaso => 'Leyendo el paso…';

  @override
  String get lecturaPausada => 'Lectura en pausa';

  @override
  String get pausarLectura => 'Pausar la lectura';

  @override
  String get seguirLeyendo => 'Seguir leyendo';

  @override
  String get miFotoPasoAyuda =>
      '¿Quieres ver cómo te queda a ti? Pon tu foto de este paso: la próxima vez se enseñará aquí, en vez de la de serie.';

  @override
  String get sinFotoPasoAyuda =>
      'Este paso no tiene foto de serie acorde. Si quieres, pon la tuya y la verás aquí la próxima vez.';

  @override
  String get anadirPlato => 'Añadir un plato';

  @override
  String get anadirPlatoDetalle =>
      'Elige un plato del recetario y apúntalo para ahora, sin pasar por las tres ideas.';

  @override
  String get menuTitulo => 'Menú de la semana';

  @override
  String get menuDetalle =>
      'La app propone el menú con el patrón que elijas. Puedes ir a un día concreto, cambiar un plato o saltarte un día o un plato sin castigo: el resto del menú no se rompe.';

  @override
  String get menuPatron => 'Patrón del menú';

  @override
  String menuPatronFuente(String fuente) {
    return 'Respaldo: $fuente';
  }

  @override
  String get menuSemana => 'Semana';

  @override
  String get menuMes => 'Mes';

  @override
  String get menuDia => 'Día';

  @override
  String get menuProponer => 'Proponer menú';

  @override
  String get menuRegenerar => 'Volver a proponer';

  @override
  String get menuSaltarDia => 'Saltarme este día';

  @override
  String get menuSaltarPlato => 'Saltarme este plato';

  @override
  String get menuSaltado =>
      'Saltado, sin castigo. El resto del menú sigue igual.';

  @override
  String get menuDeshacerSalto => 'Ya no me lo salto';

  @override
  String get menuSinPlato =>
      'Sin plato que encaje según lo apuntado. Prueba otro patrón o revisa alergias y restricciones.';

  @override
  String get menuCambiarPlato => 'Cambiar este plato';

  @override
  String get menuIrAlDia => 'Ir a este día';

  @override
  String get menuHoy => 'Hoy en el menú';

  @override
  String get menuRestriccionesTitulo => 'Restricciones, aparte del patrón';

  @override
  String get menuRestriccionesDetalle =>
      '«Sin cerdo» y «sin gluten» no son patrones: son restricciones de una persona. Se marcan en su ficha y la app las aplica en los filtros, en las ideas y en el menú, según los ingredientes apuntados en cada receta. Revisa siempre la etiqueta de cada producto.';

  @override
  String get menuSeguridad =>
      'Según los ingredientes apuntados en cada receta y las alergias y restricciones de tu familia. Revisa siempre la etiqueta de cada producto: un ingrediente puede cambiar según la marca.';

  @override
  String aparteTitulo(String nombre) {
    return 'Y para $nombre, un plato aparte';
  }

  @override
  String aparteDetalle(String nombre) {
    return 'La recomendación de arriba es la común para el resto de la familia. A $nombre no le encaja según lo apuntado, así que este plato es solo para $nombre, seguro según los ingredientes apuntados y lo que tienes marcado de $nombre.';
  }

  @override
  String get aparteCocinar => 'Cocinar el aparte';

  @override
  String get queComisteisTitulo => 'Ayer no apuntaste nada. ¿Qué comisteis?';

  @override
  String get queComisteisDetalle =>
      'Cuéntalo y la app aprende la rotación sin suponer que seguiste su recomendación. No te pregunta si gustó antes de probarlo: solo qué fue.';

  @override
  String get queComisteisReceta => 'Una receta de la app';

  @override
  String get queComisteisOtra => 'Otra cosa';

  @override
  String get queComisteisFuera => 'Fuera de casa';

  @override
  String get queComisteisOtraHint => 'Qué fue, en pocas palabras';

  @override
  String get queComisteisGuardar => 'Apuntarlo';

  @override
  String get queComisteisAhoraNo => 'Ahora no';

  @override
  String get queComisteisGracias =>
      'Apuntado. La rotación lo tendrá en cuenta.';

  @override
  String get recordatorioCocinarDetalle =>
      'A la hora de cocinar te avisa y, al tocar el aviso, puedes añadir un plato en ese momento. Solo suena si lo activas aquí y das permiso; ningún aviso más.';

  @override
  String aliasTambien(String alias) {
    return 'También se conoce como: $alias';
  }
}
