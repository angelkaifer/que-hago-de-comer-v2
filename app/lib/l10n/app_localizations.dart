import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Textos
/// returned by `Textos.of(context)`.
///
/// Applications need to include `Textos.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Textos.localizationsDelegates,
///   supportedLocales: Textos.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Textos.supportedLocales
/// property.
abstract class Textos {
  Textos(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Textos of(BuildContext context) {
    return Localizations.of<Textos>(context, Textos)!;
  }

  static const LocalizationsDelegate<Textos> delegate = _TextosDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('es')];

  /// No description provided for @appTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Qué hago de comer?'**
  String get appTitulo;

  /// No description provided for @navHoy.
  ///
  /// In es, this message translates to:
  /// **'Ideas de hoy'**
  String get navHoy;

  /// No description provided for @navRecetario.
  ///
  /// In es, this message translates to:
  /// **'Recetario'**
  String get navRecetario;

  /// No description provided for @navComensales.
  ///
  /// In es, this message translates to:
  /// **'Comensales'**
  String get navComensales;

  /// No description provided for @navHistorial.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get navHistorial;

  /// No description provided for @navCocina.
  ///
  /// In es, this message translates to:
  /// **'Cocina'**
  String get navCocina;

  /// No description provided for @navCasa.
  ///
  /// In es, this message translates to:
  /// **'Casa'**
  String get navCasa;

  /// No description provided for @cocinaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Elige un plato y te lo guío paso a paso, con temporizadores y con la voz si quieres.'**
  String get cocinaDetalle;

  /// No description provided for @cocinaElegir.
  ///
  /// In es, this message translates to:
  /// **'Elegir un plato del recetario'**
  String get cocinaElegir;

  /// No description provided for @cocinaUltimas.
  ///
  /// In es, this message translates to:
  /// **'Lo último que habéis comido'**
  String get cocinaUltimas;

  /// No description provided for @cocinaDespensaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Lo que hay en casa y lo que falta'**
  String get cocinaDespensaDetalle;

  /// No description provided for @casaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Tu familia, lo que habéis comido y lo que la app ha aprendido.'**
  String get casaDetalle;

  /// No description provided for @casaComensalesDetalle.
  ///
  /// In es, this message translates to:
  /// **'La familia entera, sus alergias y sus gustos'**
  String get casaComensalesDetalle;

  /// No description provided for @casaHistorialDetalle.
  ///
  /// In es, this message translates to:
  /// **'Lo que habéis comido, día a día'**
  String get casaHistorialDetalle;

  /// No description provided for @confianzaIdeas.
  ///
  /// In es, this message translates to:
  /// **'Todo queda en tu móvil. Sin cuentas y sin internet.'**
  String get confianzaIdeas;

  /// No description provided for @hechoSiguiente.
  ///
  /// In es, this message translates to:
  /// **'Hecho, siguiente paso'**
  String get hechoSiguiente;

  /// No description provided for @miFotoPaso.
  ///
  /// In es, this message translates to:
  /// **'Mi foto de este paso'**
  String get miFotoPaso;

  /// No description provided for @miFotoPasoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Tu foto manda: se enseña en este paso en vez de la de serie.'**
  String get miFotoPasoDetalle;

  /// No description provided for @enCasaGusta.
  ///
  /// In es, this message translates to:
  /// **'En casa gusta'**
  String get enCasaGusta;

  /// No description provided for @notaDeCasa.
  ///
  /// In es, this message translates to:
  /// **'Nota de casa: {nota}'**
  String notaDeCasa(String nota);

  /// No description provided for @fotoDelPaso.
  ///
  /// In es, this message translates to:
  /// **'Foto de lo que dice este paso'**
  String get fotoDelPaso;

  /// No description provided for @momentoComida.
  ///
  /// In es, this message translates to:
  /// **'Comida'**
  String get momentoComida;

  /// No description provided for @momentoCena.
  ///
  /// In es, this message translates to:
  /// **'Cena'**
  String get momentoCena;

  /// No description provided for @hoyVacio.
  ///
  /// In es, this message translates to:
  /// **'Cuando añadas a quienes comen en casa, aquí verás tres ideas para hoy, cada una con su motivo.'**
  String get hoyVacio;

  /// No description provided for @promesa.
  ///
  /// In es, this message translates to:
  /// **'Qué cocino hoy para que les guste a todos y nadie coma lo que no puede.'**
  String get promesa;

  /// No description provided for @comensalesVacio.
  ///
  /// In es, this message translates to:
  /// **'Añade a las personas para las que cocinas, con sus alergias, dietas y gustos.'**
  String get comensalesVacio;

  /// No description provided for @historialVacio.
  ///
  /// In es, this message translates to:
  /// **'Lo que vayáis comiendo aparecerá aquí, día a día.'**
  String get historialVacio;

  /// No description provided for @ajustes.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get ajustes;

  /// No description provided for @apariencia.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get apariencia;

  /// No description provided for @temaSistema.
  ///
  /// In es, this message translates to:
  /// **'Igual que el móvil'**
  String get temaSistema;

  /// No description provided for @temaSistemaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Cambia solo cuando cambias el tema del sistema'**
  String get temaSistemaDetalle;

  /// No description provided for @temaOscuro.
  ///
  /// In es, this message translates to:
  /// **'Noche en la cocina'**
  String get temaOscuro;

  /// No description provided for @temaClaro.
  ///
  /// In es, this message translates to:
  /// **'Clara y directa'**
  String get temaClaro;

  /// No description provided for @empezar.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get empezar;

  /// No description provided for @quienCome.
  ///
  /// In es, this message translates to:
  /// **'¿Quién come?'**
  String get quienCome;

  /// No description provided for @cuantoTiempo.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto tiempo tienes?'**
  String get cuantoTiempo;

  /// No description provided for @minutos.
  ///
  /// In es, this message translates to:
  /// **'{n} min'**
  String minutos(int n);

  /// No description provided for @sinLimite.
  ///
  /// In es, this message translates to:
  /// **'Sin límite'**
  String get sinLimite;

  /// No description provided for @dameTresIdeas.
  ///
  /// In es, this message translates to:
  /// **'Dame tres ideas'**
  String get dameTresIdeas;

  /// No description provided for @eligeAlguien.
  ///
  /// In es, this message translates to:
  /// **'Nadie marcado para hoy: elige para quién es en la ficha de una receta.'**
  String get eligeAlguien;

  /// No description provided for @estaSemana.
  ///
  /// In es, this message translates to:
  /// **'Esta semana'**
  String get estaSemana;

  /// No description provided for @alergicoA.
  ///
  /// In es, this message translates to:
  /// **'{nombre}: alergia a {alergenos}. Se tiene en cuenta siempre.'**
  String alergicoA(String nombre, String alergenos);

  /// No description provided for @huecoComida.
  ///
  /// In es, this message translates to:
  /// **'{dia}, comida'**
  String huecoComida(String dia);

  /// No description provided for @huecoCena.
  ///
  /// In es, this message translates to:
  /// **'{dia}, cena'**
  String huecoCena(String dia);

  /// No description provided for @hoyMinuscula.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get hoyMinuscula;

  /// No description provided for @ayer.
  ///
  /// In es, this message translates to:
  /// **'Ayer'**
  String get ayer;

  /// No description provided for @bienvenidaPaso.
  ///
  /// In es, this message translates to:
  /// **'Tu perfil, paso {paso} de 7'**
  String bienvenidaPaso(int paso);

  /// No description provided for @saltar.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get saltar;

  /// No description provided for @paraQuienCocinas.
  ///
  /// In es, this message translates to:
  /// **'¿Para quién cocinas?'**
  String get paraQuienCocinas;

  /// No description provided for @paraQuienCocinasDetalle.
  ///
  /// In es, this message translates to:
  /// **'Añade a cada persona que suele comer en casa. Solo hace falta el nombre; lo demás lo puedes completar después.'**
  String get paraQuienCocinasDetalle;

  /// No description provided for @nombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get nombre;

  /// No description provided for @anadir.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get anadir;

  /// No description provided for @quitarNombre.
  ///
  /// In es, this message translates to:
  /// **'Quitar a {nombre}'**
  String quitarNombre(String nombre);

  /// No description provided for @siguiente.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get siguiente;

  /// No description provided for @alergiasTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Alguna alergia?'**
  String get alergiasTitulo;

  /// No description provided for @alergiasDetalle.
  ///
  /// In es, this message translates to:
  /// **'Según lo que apuntes aquí, las ideas de cada día dejarán fuera los platos con esos alérgenos en sus ingredientes. Revisa siempre la etiqueta de cada producto. Las dietas y los gustos se añaden en Comensales.'**
  String get alergiasDetalle;

  /// No description provided for @listo.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get listo;

  /// No description provided for @paraLaComidaDeHoy.
  ///
  /// In es, this message translates to:
  /// **'Para la comida de hoy'**
  String get paraLaComidaDeHoy;

  /// No description provided for @paraLaCenaDeHoy.
  ///
  /// In es, this message translates to:
  /// **'Para la cena de hoy'**
  String get paraLaCenaDeHoy;

  /// No description provided for @hacemosEsta.
  ///
  /// In es, this message translates to:
  /// **'Hacemos esta'**
  String get hacemosEsta;

  /// No description provided for @verReceta.
  ///
  /// In es, this message translates to:
  /// **'Ver receta'**
  String get verReceta;

  /// No description provided for @otrasTres.
  ///
  /// In es, this message translates to:
  /// **'Otras tres'**
  String get otrasTres;

  /// No description provided for @prefieroRecetario.
  ///
  /// In es, this message translates to:
  /// **'Prefiero elegir del recetario'**
  String get prefieroRecetario;

  /// No description provided for @sinPropuestas.
  ///
  /// In es, this message translates to:
  /// **'No hay más platos que encajen. Prueba con más tiempo o revisa las dietas y alergias en Comensales.'**
  String get sinPropuestas;

  /// No description provided for @motivoLeGusta.
  ///
  /// In es, this message translates to:
  /// **'Gusta a {nombres}.'**
  String motivoLeGusta(String nombres);

  /// No description provided for @motivoHaceTiempo.
  ///
  /// In es, this message translates to:
  /// **'{dias, plural, =1{Hace 1 día que no lo coméis.} other{Hace {dias} días que no lo coméis.}}'**
  String motivoHaceTiempo(int dias);

  /// No description provided for @motivoNunca.
  ///
  /// In es, this message translates to:
  /// **'Aún no lo habéis probado.'**
  String get motivoNunca;

  /// No description provided for @motivoVaria.
  ///
  /// In es, this message translates to:
  /// **'Cambia respecto a los últimos días.'**
  String get motivoVaria;

  /// No description provided for @raciones.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 ración} other{{n} raciones}}'**
  String raciones(int n);

  /// No description provided for @alergenos.
  ///
  /// In es, this message translates to:
  /// **'Alérgenos: {lista}'**
  String alergenos(String lista);

  /// No description provided for @sinAlergenos.
  ///
  /// In es, this message translates to:
  /// **'Sin alérgenos apuntados en los ingredientes de esta receta'**
  String get sinAlergenos;

  /// No description provided for @alergenosSinRevisar.
  ///
  /// In es, this message translates to:
  /// **'Alérgenos sin revisar'**
  String get alergenosSinRevisar;

  /// No description provided for @ingredientes.
  ///
  /// In es, this message translates to:
  /// **'Ingredientes'**
  String get ingredientes;

  /// No description provided for @pasos.
  ///
  /// In es, this message translates to:
  /// **'Pasos'**
  String get pasos;

  /// No description provided for @apuntadaComida.
  ///
  /// In es, this message translates to:
  /// **'Apuntada como comida de hoy'**
  String get apuntadaComida;

  /// No description provided for @apuntadaCena.
  ///
  /// In es, this message translates to:
  /// **'Apuntada como cena de hoy'**
  String get apuntadaCena;

  /// No description provided for @deshacer.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get deshacer;

  /// No description provided for @recetaNoExiste.
  ///
  /// In es, this message translates to:
  /// **'Esta receta ya no existe.'**
  String get recetaNoExiste;

  /// No description provided for @y.
  ///
  /// In es, this message translates to:
  /// **'y'**
  String get y;

  /// No description provided for @todos.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get todos;

  /// No description provided for @nuevaReceta.
  ///
  /// In es, this message translates to:
  /// **'Nueva receta'**
  String get nuevaReceta;

  /// No description provided for @editarReceta.
  ///
  /// In es, this message translates to:
  /// **'Editar receta'**
  String get editarReceta;

  /// No description provided for @archivar.
  ///
  /// In es, this message translates to:
  /// **'Archivar'**
  String get archivar;

  /// No description provided for @recetaArchivada.
  ///
  /// In es, this message translates to:
  /// **'Receta archivada'**
  String get recetaArchivada;

  /// No description provided for @sinResultados.
  ///
  /// In es, this message translates to:
  /// **'No hay recetas que coincidan.'**
  String get sinResultados;

  /// No description provided for @titulo.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get titulo;

  /// No description provided for @grupo.
  ///
  /// In es, this message translates to:
  /// **'Ingrediente principal'**
  String get grupo;

  /// No description provided for @minutosCampo.
  ///
  /// In es, this message translates to:
  /// **'Minutos'**
  String get minutosCampo;

  /// No description provided for @racionesCampo.
  ///
  /// In es, this message translates to:
  /// **'Raciones'**
  String get racionesCampo;

  /// No description provided for @sirveParaComida.
  ///
  /// In es, this message translates to:
  /// **'Sirve para comida'**
  String get sirveParaComida;

  /// No description provided for @sirveParaCena.
  ///
  /// In es, this message translates to:
  /// **'Sirve para cena'**
  String get sirveParaCena;

  /// No description provided for @alergenosCampo.
  ///
  /// In es, this message translates to:
  /// **'Alérgenos'**
  String get alergenosCampo;

  /// No description provided for @dietasQueCumple.
  ///
  /// In es, this message translates to:
  /// **'Dietas que cumple'**
  String get dietasQueCumple;

  /// No description provided for @ingredientesCampo.
  ///
  /// In es, this message translates to:
  /// **'Ingredientes (uno por línea)'**
  String get ingredientesCampo;

  /// No description provided for @guardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get guardar;

  /// No description provided for @campoObligatorio.
  ///
  /// In es, this message translates to:
  /// **'Obligatorio'**
  String get campoObligatorio;

  /// No description provided for @numeroPositivo.
  ///
  /// In es, this message translates to:
  /// **'Escribe un número mayor que cero'**
  String get numeroPositivo;

  /// No description provided for @queOsParece.
  ///
  /// In es, this message translates to:
  /// **'¿Qué os parece?'**
  String get queOsParece;

  /// No description provided for @leGusta.
  ///
  /// In es, this message translates to:
  /// **'Le gusta'**
  String get leGusta;

  /// No description provided for @noLeGusta.
  ///
  /// In es, this message translates to:
  /// **'No le gusta'**
  String get noLeGusta;

  /// No description provided for @empezarCocinar.
  ///
  /// In es, this message translates to:
  /// **'Empezar a cocinar'**
  String get empezarCocinar;

  /// No description provided for @apuntarComidaHoy.
  ///
  /// In es, this message translates to:
  /// **'Apuntar como comida de hoy'**
  String get apuntarComidaHoy;

  /// No description provided for @apuntarCenaHoy.
  ///
  /// In es, this message translates to:
  /// **'Apuntar como cena de hoy'**
  String get apuntarCenaHoy;

  /// No description provided for @comidaOCena.
  ///
  /// In es, this message translates to:
  /// **'Comida o cena'**
  String get comidaOCena;

  /// No description provided for @soloComida.
  ///
  /// In es, this message translates to:
  /// **'Comida'**
  String get soloComida;

  /// No description provided for @soloCena.
  ///
  /// In es, this message translates to:
  /// **'Cena'**
  String get soloCena;

  /// No description provided for @tiempo.
  ///
  /// In es, this message translates to:
  /// **'Tiempo'**
  String get tiempo;

  /// No description provided for @pasosCuenta.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Paso} other{Pasos}}'**
  String pasosCuenta(int n);

  /// No description provided for @alergenosCuenta.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Alérgeno} other{Alérgenos}}'**
  String alergenosCuenta(int n);

  /// No description provided for @contiene.
  ///
  /// In es, this message translates to:
  /// **'Contiene {lista}'**
  String contiene(String lista);

  /// No description provided for @noCome.
  ///
  /// In es, this message translates to:
  /// **'No come {lista}'**
  String noCome(String lista);

  /// No description provided for @tacharAyuda.
  ///
  /// In es, this message translates to:
  /// **'Toca un ingrediente para tacharlo cuando lo tengas preparado.'**
  String get tacharAyuda;

  /// No description provided for @temporizadorAyuda.
  ///
  /// In es, this message translates to:
  /// **'Los tiempos de los pasos se convierten en temporizadores en el modo cocina.'**
  String get temporizadorAyuda;

  /// No description provided for @sinPasos.
  ///
  /// In es, this message translates to:
  /// **'Esta receta no tiene pasos.'**
  String get sinPasos;

  /// No description provided for @salirCocina.
  ///
  /// In es, this message translates to:
  /// **'Salir del modo cocina'**
  String get salirCocina;

  /// No description provided for @pantallaEncendida.
  ///
  /// In es, this message translates to:
  /// **'Pantalla siempre encendida'**
  String get pantallaEncendida;

  /// No description provided for @pasoDe.
  ///
  /// In es, this message translates to:
  /// **'Paso {n} de {total}'**
  String pasoDe(int n, int total);

  /// No description provided for @enEstePaso.
  ///
  /// In es, this message translates to:
  /// **'Ingredientes en este paso:'**
  String get enEstePaso;

  /// No description provided for @iniciar.
  ///
  /// In es, this message translates to:
  /// **'Iniciar'**
  String get iniciar;

  /// No description provided for @pausar.
  ///
  /// In es, this message translates to:
  /// **'Pausar'**
  String get pausar;

  /// No description provided for @temporizadorDe.
  ///
  /// In es, this message translates to:
  /// **'Temporizador de {tiempo}'**
  String temporizadorDe(String tiempo);

  /// No description provided for @temporizadorOtroPaso.
  ///
  /// In es, this message translates to:
  /// **'Paso {n}: {tiempo}'**
  String temporizadorOtroPaso(int n, String tiempo);

  /// No description provided for @tiempoCumplido.
  ///
  /// In es, this message translates to:
  /// **'¡Tiempo! Paso {n}'**
  String tiempoCumplido(int n);

  /// No description provided for @leerPaso.
  ///
  /// In es, this message translates to:
  /// **'Leer el paso en voz alta'**
  String get leerPaso;

  /// No description provided for @anterior.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get anterior;

  /// No description provided for @terminar.
  ///
  /// In es, this message translates to:
  /// **'Terminar'**
  String get terminar;

  /// No description provided for @buenProvecho.
  ///
  /// In es, this message translates to:
  /// **'¡Listo! Buen provecho'**
  String get buenProvecho;

  /// No description provided for @queOsHaParecido.
  ///
  /// In es, this message translates to:
  /// **'¿Qué os ha parecido?'**
  String get queOsHaParecido;

  /// No description provided for @volverInicio.
  ///
  /// In es, this message translates to:
  /// **'Volver al inicio'**
  String get volverInicio;

  /// No description provided for @noLoCome.
  ///
  /// In es, this message translates to:
  /// **'No lo come'**
  String get noLoCome;

  /// No description provided for @nuevoComensal.
  ///
  /// In es, this message translates to:
  /// **'Nuevo comensal'**
  String get nuevoComensal;

  /// No description provided for @editarComensal.
  ///
  /// In es, this message translates to:
  /// **'Editar comensal'**
  String get editarComensal;

  /// No description provided for @activo.
  ///
  /// In es, this message translates to:
  /// **'Come en casa habitualmente'**
  String get activo;

  /// No description provided for @activoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Si lo desactivas, deja de salir en «Ideas de hoy», pero se conserva su historial.'**
  String get activoDetalle;

  /// No description provided for @alergias.
  ///
  /// In es, this message translates to:
  /// **'Alergias'**
  String get alergias;

  /// No description provided for @dietas.
  ///
  /// In es, this message translates to:
  /// **'Dietas'**
  String get dietas;

  /// No description provided for @estricta.
  ///
  /// In es, this message translates to:
  /// **'Estricta'**
  String get estricta;

  /// No description provided for @flexible.
  ///
  /// In es, this message translates to:
  /// **'Flexible'**
  String get flexible;

  /// No description provided for @libreFindes.
  ///
  /// In es, this message translates to:
  /// **'Libre los fines de semana'**
  String get libreFindes;

  /// No description provided for @gustosIngredientes.
  ///
  /// In es, this message translates to:
  /// **'Ingredientes (opcional)'**
  String get gustosIngredientes;

  /// No description provided for @gustosIngredientesDetalle.
  ///
  /// In es, this message translates to:
  /// **'Afinan las propuestas. «No lo come» descarta los platos que lo llevan.'**
  String get gustosIngredientesDetalle;

  /// No description provided for @anadirIngrediente.
  ///
  /// In es, this message translates to:
  /// **'Añadir ingrediente'**
  String get anadirIngrediente;

  /// No description provided for @quitar.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get quitar;

  /// No description provided for @sinAlergiasNiDietas.
  ///
  /// In es, this message translates to:
  /// **'Sin alergias ni dietas'**
  String get sinAlergiasNiDietas;

  /// No description provided for @inactivo.
  ///
  /// In es, this message translates to:
  /// **'No come en casa habitualmente'**
  String get inactivo;

  /// No description provided for @historialTitulo.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get historialTitulo;

  /// No description provided for @diaEspecial.
  ///
  /// In es, this message translates to:
  /// **'Hoy es un día especial'**
  String get diaEspecial;

  /// No description provided for @diaEspecialDetalle.
  ///
  /// In es, this message translates to:
  /// **'Las dietas flexibles se relajan en esta comida.'**
  String get diaEspecialDetalle;

  /// No description provided for @momentoDe.
  ///
  /// In es, this message translates to:
  /// **'{momento}: {titulo}'**
  String momentoDe(String momento, String titulo);

  /// No description provided for @importarTitulo.
  ///
  /// In es, this message translates to:
  /// **'Importar recetas'**
  String get importarTitulo;

  /// No description provided for @importarDetalle.
  ///
  /// In es, this message translates to:
  /// **'Pega un enlace o el texto de una o varias recetas, o elige un PDF, unas fotos o un fichero. Separo cada receta, la ordeno como las demás y te la enseño antes de guardarla.'**
  String get importarDetalle;

  /// No description provided for @importarAndroid.
  ///
  /// In es, this message translates to:
  /// **'En Android también puedes compartir con «¿Qué hago de comer?» un enlace, un PDF o una foto desde otra app.'**
  String get importarAndroid;

  /// No description provided for @enlace.
  ///
  /// In es, this message translates to:
  /// **'Enlace o texto'**
  String get enlace;

  /// No description provided for @importar.
  ///
  /// In es, this message translates to:
  /// **'Leer'**
  String get importar;

  /// No description provided for @yaImportada.
  ///
  /// In es, this message translates to:
  /// **'Ya tenías esta receta.'**
  String get yaImportada;

  /// No description provided for @revisaAlergenos.
  ///
  /// In es, this message translates to:
  /// **'Revisa los alérgenos: las webs no los indican de forma fiable.'**
  String get revisaAlergenos;

  /// No description provided for @avisos.
  ///
  /// In es, this message translates to:
  /// **'Avisos'**
  String get avisos;

  /// No description provided for @avisosAutomaticos.
  ///
  /// In es, this message translates to:
  /// **'Avisos de comida y cena'**
  String get avisosAutomaticos;

  /// No description provided for @avisosAutomaticosDetalle.
  ///
  /// In es, this message translates to:
  /// **'Te aviso para decidir qué cocinar.'**
  String get avisosAutomaticosDetalle;

  /// No description provided for @avisosApagados.
  ///
  /// In es, this message translates to:
  /// **'Desactivados'**
  String get avisosApagados;

  /// No description provided for @avisoHoraComida.
  ///
  /// In es, this message translates to:
  /// **'Aviso de la comida'**
  String get avisoHoraComida;

  /// No description provided for @avisoHoraCena.
  ///
  /// In es, this message translates to:
  /// **'Aviso de la cena'**
  String get avisoHoraCena;

  /// No description provided for @avisoComidaTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Qué hago de comer?'**
  String get avisoComidaTitulo;

  /// No description provided for @avisoComidaCuerpo.
  ///
  /// In es, this message translates to:
  /// **'Hora de pensar la comida. Toca para ver las ideas o añadir un plato.'**
  String get avisoComidaCuerpo;

  /// No description provided for @avisoCenaTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Qué hago de cenar?'**
  String get avisoCenaTitulo;

  /// No description provided for @avisoCenaCuerpo.
  ///
  /// In es, this message translates to:
  /// **'Hora de pensar la cena. Toca para ver las ideas o añadir un plato.'**
  String get avisoCenaCuerpo;

  /// No description provided for @avisosConNombre.
  ///
  /// In es, this message translates to:
  /// **'Avisos con nombre'**
  String get avisosConNombre;

  /// No description provided for @avisosConNombreDetalle.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios diarios que eliges tú, como «Merienda 18:00».'**
  String get avisosConNombreDetalle;

  /// No description provided for @avisoConNombreCuerpo.
  ///
  /// In es, this message translates to:
  /// **'Es la hora: {nombre}.'**
  String avisoConNombreCuerpo(String nombre);

  /// No description provided for @avisoAnadir.
  ///
  /// In es, this message translates to:
  /// **'Añadir aviso'**
  String get avisoAnadir;

  /// No description provided for @avisoNuevo.
  ///
  /// In es, this message translates to:
  /// **'Nuevo aviso'**
  String get avisoNuevo;

  /// No description provided for @avisoEditar.
  ///
  /// In es, this message translates to:
  /// **'Editar aviso'**
  String get avisoEditar;

  /// No description provided for @avisoNombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get avisoNombre;

  /// No description provided for @avisoNombreEjemplo.
  ///
  /// In es, this message translates to:
  /// **'Merienda'**
  String get avisoNombreEjemplo;

  /// No description provided for @avisoHora.
  ///
  /// In es, this message translates to:
  /// **'Hora'**
  String get avisoHora;

  /// No description provided for @avisoQuitar.
  ///
  /// In es, this message translates to:
  /// **'Quitar aviso'**
  String get avisoQuitar;

  /// No description provided for @avisosLimite.
  ///
  /// In es, this message translates to:
  /// **'Has llegado al máximo de avisos con nombre.'**
  String get avisosLimite;

  /// No description provided for @sinPermisoAvisos.
  ///
  /// In es, this message translates to:
  /// **'Sin permiso de notificaciones no puedo avisarte. Puedes darlo en los ajustes del móvil.'**
  String get sinPermisoAvisos;

  /// No description provided for @tusDatos.
  ///
  /// In es, this message translates to:
  /// **'Tus datos'**
  String get tusDatos;

  /// No description provided for @tusDatosDetalle.
  ///
  /// In es, this message translates to:
  /// **'Todo se guarda solo en este móvil. El sistema hace copia automática si la tienes activada; además puedes exportar una copia tú.'**
  String get tusDatosDetalle;

  /// No description provided for @exportarCopia.
  ///
  /// In es, this message translates to:
  /// **'Exportar copia'**
  String get exportarCopia;

  /// No description provided for @exportarCopiaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Un fichero que puedes guardar en Drive, iCloud o el correo.'**
  String get exportarCopiaDetalle;

  /// No description provided for @restaurarCopia.
  ///
  /// In es, this message translates to:
  /// **'Restaurar copia'**
  String get restaurarCopia;

  /// No description provided for @restaurarCopiaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Sustituye los datos de este móvil por los del fichero.'**
  String get restaurarCopiaDetalle;

  /// No description provided for @restaurarConfirmar.
  ///
  /// In es, this message translates to:
  /// **'¿Restaurar la copia? Se sustituirán todos los datos actuales.'**
  String get restaurarConfirmar;

  /// No description provided for @copiaRestaurada.
  ///
  /// In es, this message translates to:
  /// **'Copia restaurada.'**
  String get copiaRestaurada;

  /// No description provided for @borrarDatos.
  ///
  /// In es, this message translates to:
  /// **'Borrar todos los datos'**
  String get borrarDatos;

  /// No description provided for @borrarDatosDetalle.
  ///
  /// In es, this message translates to:
  /// **'Quita comensales, historial, gustos y tus recetas. El recetario inicial vuelve a estar.'**
  String get borrarDatosDetalle;

  /// No description provided for @borrarConfirmar.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar todos los datos? No se puede deshacer.'**
  String get borrarConfirmar;

  /// No description provided for @datosBorrados.
  ///
  /// In es, this message translates to:
  /// **'Datos borrados.'**
  String get datosBorrados;

  /// No description provided for @cancelar.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancelar;

  /// No description provided for @confirmar.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get confirmar;

  /// No description provided for @borrar.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get borrar;

  /// No description provided for @acercaDe.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get acercaDe;

  /// No description provided for @licencias.
  ///
  /// In es, this message translates to:
  /// **'Licencias'**
  String get licencias;

  /// No description provided for @licenciaApp.
  ///
  /// In es, this message translates to:
  /// **'Software libre con licencia EUPL-1.2.'**
  String get licenciaApp;

  /// No description provided for @variedad.
  ///
  /// In es, this message translates to:
  /// **'Variedad'**
  String get variedad;

  /// No description provided for @diasPlato.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Un plato se puede repetir al día siguiente} =1{No repetir un plato en 1 día} other{No repetir un plato en {n} días}}'**
  String diasPlato(int n);

  /// No description provided for @diasGrupo.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Sin pausa entre platos del mismo tipo} =1{Evitar el mismo tipo de plato 1 día} other{Evitar el mismo tipo de plato {n} días}}'**
  String diasGrupo(int n);

  /// No description provided for @variedadEjemplo.
  ///
  /// In es, this message translates to:
  /// **'Ejemplo: si hoy coméis lentejas, bajarán mucho en las propuestas durante {plato} días, y otras legumbres bajarán algo durante {grupo}.'**
  String variedadEjemplo(int plato, int grupo);

  /// No description provided for @descartes.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 plato descartado} other{{n} platos descartados}}'**
  String descartes(int n);

  /// No description provided for @filtroAlergeno.
  ///
  /// In es, this message translates to:
  /// **'Llevan un alérgeno de alguien'**
  String get filtroAlergeno;

  /// No description provided for @filtroDieta.
  ///
  /// In es, this message translates to:
  /// **'No cumplen una dieta'**
  String get filtroDieta;

  /// No description provided for @filtroIngrediente.
  ///
  /// In es, this message translates to:
  /// **'Llevan un ingrediente que alguien no come'**
  String get filtroIngrediente;

  /// No description provided for @filtroSinRevisar.
  ///
  /// In es, this message translates to:
  /// **'Tienen los alérgenos sin revisar'**
  String get filtroSinRevisar;

  /// No description provided for @filtroTiempo.
  ///
  /// In es, this message translates to:
  /// **'Tiempo'**
  String get filtroTiempo;

  /// No description provided for @filtroYaHoy.
  ///
  /// In es, this message translates to:
  /// **'Ya se comieron hoy'**
  String get filtroYaHoy;

  /// No description provided for @filtroMostrada.
  ///
  /// In es, this message translates to:
  /// **'Ya te los he propuesto'**
  String get filtroMostrada;

  /// No description provided for @cualquierTiempo.
  ///
  /// In es, this message translates to:
  /// **'Cualquier tiempo'**
  String get cualquierTiempo;

  /// No description provided for @hastaMinutos.
  ///
  /// In es, this message translates to:
  /// **'≤ {n} min'**
  String hastaMinutos(int n);

  /// No description provided for @cualquierMomento.
  ///
  /// In es, this message translates to:
  /// **'Comida o cena'**
  String get cualquierMomento;

  /// No description provided for @racionesPara.
  ///
  /// In es, this message translates to:
  /// **'Para cuántos'**
  String get racionesPara;

  /// No description provided for @menosRaciones.
  ///
  /// In es, this message translates to:
  /// **'Menos raciones'**
  String get menosRaciones;

  /// No description provided for @masRaciones.
  ///
  /// In es, this message translates to:
  /// **'Más raciones'**
  String get masRaciones;

  /// No description provided for @programar.
  ///
  /// In es, this message translates to:
  /// **'Programar fechas'**
  String get programar;

  /// No description provided for @desde.
  ///
  /// In es, this message translates to:
  /// **'Desde'**
  String get desde;

  /// No description provided for @hasta.
  ///
  /// In es, this message translates to:
  /// **'Hasta'**
  String get hasta;

  /// No description provided for @sinFecha.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha'**
  String get sinFecha;

  /// No description provided for @quitarFecha.
  ///
  /// In es, this message translates to:
  /// **'Quitar fecha'**
  String get quitarFecha;

  /// No description provided for @borrarEntrada.
  ///
  /// In es, this message translates to:
  /// **'Borrar del historial'**
  String get borrarEntrada;

  /// No description provided for @entradaBorrada.
  ///
  /// In es, this message translates to:
  /// **'Comida borrada del historial.'**
  String get entradaBorrada;

  /// No description provided for @importarFichero.
  ///
  /// In es, this message translates to:
  /// **'PDF o fichero'**
  String get importarFichero;

  /// No description provided for @importarCamara.
  ///
  /// In es, this message translates to:
  /// **'Hacer foto'**
  String get importarCamara;

  /// No description provided for @importarGaleria.
  ///
  /// In es, this message translates to:
  /// **'Fotos'**
  String get importarGaleria;

  /// No description provided for @importarLeyendo.
  ///
  /// In es, this message translates to:
  /// **'Leyendo…'**
  String get importarLeyendo;

  /// No description provided for @importarNada.
  ///
  /// In es, this message translates to:
  /// **'No encuentro ninguna receta. Prueba con otra foto más nítida o pega el texto.'**
  String get importarNada;

  /// No description provided for @importarVacio.
  ///
  /// In es, this message translates to:
  /// **'Pega un enlace o un texto, o elige un fichero.'**
  String get importarVacio;

  /// No description provided for @revisarTitulo.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 receta encontrada} other{{n} recetas encontradas}}'**
  String revisarTitulo(int n);

  /// No description provided for @revisarDetalle.
  ///
  /// In es, this message translates to:
  /// **'Marca las que quieras guardar. Toca una para corregirla. Los alérgenos son una sugerencia: revísalos.'**
  String get revisarDetalle;

  /// No description provided for @revisarResumen.
  ///
  /// In es, this message translates to:
  /// **'{ingredientes} ingredientes · {pasos} pasos · {minutos} min'**
  String revisarResumen(int ingredientes, int pasos, int minutos);

  /// No description provided for @revisarGuardar.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Elige alguna receta} =1{Guardar 1 receta} other{Guardar {n} recetas}}'**
  String revisarGuardar(int n);

  /// No description provided for @revisarGuardadas.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Receta guardada} other{{n} recetas guardadas}}'**
  String revisarGuardadas(int n);

  /// No description provided for @revisarDudosa.
  ///
  /// In es, this message translates to:
  /// **'Revisar'**
  String get revisarDudosa;

  /// No description provided for @revisarLista.
  ///
  /// In es, this message translates to:
  /// **'Lista'**
  String get revisarLista;

  /// No description provided for @revisarCorregida.
  ///
  /// In es, this message translates to:
  /// **'Corregida'**
  String get revisarCorregida;

  /// No description provided for @notaCampo.
  ///
  /// In es, this message translates to:
  /// **'Nota de la casa'**
  String get notaCampo;

  /// No description provided for @notaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Tus trucos: «a Lucía sin cebolla», «mejor con la olla grande»…'**
  String get notaAyuda;

  /// No description provided for @temporadaCampo.
  ///
  /// In es, this message translates to:
  /// **'Temporada'**
  String get temporadaCampo;

  /// No description provided for @etiquetasCampo.
  ///
  /// In es, this message translates to:
  /// **'Etiquetas'**
  String get etiquetasCampo;

  /// No description provided for @etiquetasAyuda.
  ///
  /// In es, this message translates to:
  /// **'Separadas por comas: táper, cumpleaños, rápida…'**
  String get etiquetasAyuda;

  /// No description provided for @fotoHacer.
  ///
  /// In es, this message translates to:
  /// **'Hacer foto'**
  String get fotoHacer;

  /// No description provided for @fotoElegir.
  ///
  /// In es, this message translates to:
  /// **'Añadir foto'**
  String get fotoElegir;

  /// No description provided for @fotoCambiar.
  ///
  /// In es, this message translates to:
  /// **'Cambiar foto'**
  String get fotoCambiar;

  /// No description provided for @fotoQuitar.
  ///
  /// In es, this message translates to:
  /// **'Quitar foto'**
  String get fotoQuitar;

  /// No description provided for @hacerVersion.
  ///
  /// In es, this message translates to:
  /// **'Hacer una versión'**
  String get hacerVersion;

  /// No description provided for @versionTitulo.
  ///
  /// In es, this message translates to:
  /// **'{titulo} (mi versión)'**
  String versionTitulo(String titulo);

  /// No description provided for @versionDe.
  ///
  /// In es, this message translates to:
  /// **'Versión de «{titulo}»'**
  String versionDe(String titulo);

  /// No description provided for @notaCasa.
  ///
  /// In es, this message translates to:
  /// **'Nota de la casa'**
  String get notaCasa;

  /// No description provided for @revisarConFoto.
  ///
  /// In es, this message translates to:
  /// **'Con foto'**
  String get revisarConFoto;

  /// No description provided for @navDespensa.
  ///
  /// In es, this message translates to:
  /// **'Despensa'**
  String get navDespensa;

  /// No description provided for @no.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @si.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get si;

  /// No description provided for @apuntar.
  ///
  /// In es, this message translates to:
  /// **'Apuntar'**
  String get apuntar;

  /// No description provided for @hay.
  ///
  /// In es, this message translates to:
  /// **'Hay'**
  String get hay;

  /// No description provided for @seAcabo.
  ///
  /// In es, this message translates to:
  /// **'Se acabó'**
  String get seAcabo;

  /// No description provided for @siempreHay.
  ///
  /// In es, this message translates to:
  /// **'Siempre hay'**
  String get siempreHay;

  /// No description provided for @olvidar.
  ///
  /// In es, this message translates to:
  /// **'No lo sé'**
  String get olvidar;

  /// No description provided for @buscarIngrediente.
  ///
  /// In es, this message translates to:
  /// **'Buscar ingrediente'**
  String get buscarIngrediente;

  /// No description provided for @apuntarCompra.
  ///
  /// In es, this message translates to:
  /// **'Apuntar compra'**
  String get apuntarCompra;

  /// No description provided for @leerTicket.
  ///
  /// In es, this message translates to:
  /// **'Leer ticket'**
  String get leerTicket;

  /// No description provided for @ticketLeyendo.
  ///
  /// In es, this message translates to:
  /// **'Leyendo el ticket…'**
  String get ticketLeyendo;

  /// No description provided for @compraEjemplo.
  ///
  /// In es, this message translates to:
  /// **'Pollo, tomates, huevos y leche'**
  String get compraEjemplo;

  /// No description provided for @compraDictar.
  ///
  /// In es, this message translates to:
  /// **'Puedes dictarlo con el micrófono del teclado.'**
  String get compraDictar;

  /// No description provided for @compraNada.
  ///
  /// In es, this message translates to:
  /// **'No he reconocido ningún ingrediente.'**
  String get compraNada;

  /// No description provided for @compraApuntada.
  ///
  /// In es, this message translates to:
  /// **'Apuntado: {lista}'**
  String compraApuntada(String lista);

  /// No description provided for @despensaEmpezarTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Qué hay siempre en tu cocina?'**
  String get despensaEmpezarTitulo;

  /// No description provided for @despensaEmpezarDetalle.
  ///
  /// In es, this message translates to:
  /// **'No hace falta contarlo todo. Marca lo que nunca falta en casa y, a partir de ahí, apunta la compra o lee el ticket. Lo que cocines se descuenta solo.'**
  String get despensaEmpezarDetalle;

  /// No description provided for @despensaSiempre.
  ///
  /// In es, this message translates to:
  /// **'Lo que siempre hay'**
  String get despensaSiempre;

  /// No description provided for @despensaSiempreEditar.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Marcar lo que siempre hay} =1{Lo que siempre hay (1)} other{Lo que siempre hay ({n})}}'**
  String despensaSiempreEditar(int n);

  /// No description provided for @despensaSiempreDetalle.
  ///
  /// In es, this message translates to:
  /// **'Cada casa es distinta: aquí no se da nada por supuesto. Marca lo que tienes casi siempre; los básicos salen primero.'**
  String get despensaSiempreDetalle;

  /// No description provided for @despensaMarcados.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Nada marcado} =1{1 marcado} other{{n} marcados}}'**
  String despensaMarcados(int n);

  /// No description provided for @despensaPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Te queda {ingrediente}?'**
  String despensaPregunta(String ingrediente);

  /// No description provided for @despensaPreguntaPorQue.
  ///
  /// In es, this message translates to:
  /// **'Es lo que más recetas desbloquea ahora mismo.'**
  String get despensaPreguntaPorQue;

  /// No description provided for @despensaHay.
  ///
  /// In es, this message translates to:
  /// **'Seguro que hay'**
  String get despensaHay;

  /// No description provided for @despensaQuiza.
  ///
  /// In es, this message translates to:
  /// **'Puede que quede'**
  String get despensaQuiza;

  /// No description provided for @despensaFalta.
  ///
  /// In es, this message translates to:
  /// **'Probablemente no hay'**
  String get despensaFalta;

  /// No description provided for @despensaComoFunciona.
  ///
  /// In es, this message translates to:
  /// **'La app no ve tu nevera: calcula lo que probablemente queda según lo que compras, lo que cocinas y lo que dura cada cosa. Toca un ingrediente para corregirlo.'**
  String get despensaComoFunciona;

  /// No description provided for @nuncaHecha.
  ///
  /// In es, this message translates to:
  /// **'Nunca hecha'**
  String get nuncaHecha;

  /// No description provided for @hoyHecha.
  ///
  /// In es, this message translates to:
  /// **'Hecha hoy'**
  String get hoyHecha;

  /// No description provided for @haceDias.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Hace 1 día} other{Hace {n} días}}'**
  String haceDias(int n);

  /// No description provided for @gustaA.
  ///
  /// In es, this message translates to:
  /// **'Gusta a {nombres}'**
  String gustaA(String nombres);

  /// No description provided for @noGustaA.
  ///
  /// In es, this message translates to:
  /// **'No gusta a {nombres}'**
  String noGustaA(String nombres);

  /// No description provided for @teFalta.
  ///
  /// In es, this message translates to:
  /// **'Te falta: {lista}'**
  String teFalta(String lista);

  /// No description provided for @tienesTodo.
  ///
  /// In es, this message translates to:
  /// **'Tienes todo'**
  String get tienesTodo;

  /// No description provided for @noApta.
  ///
  /// In es, this message translates to:
  /// **'{nombre}: {motivo}'**
  String noApta(String nombre, String motivo);

  /// No description provided for @dietaNoCumple.
  ///
  /// In es, this message translates to:
  /// **'dieta'**
  String get dietaNoCumple;

  /// No description provided for @buscarRecetaIngredientes.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre, alias o ingredientes (papas, frijoles, huevo)'**
  String get buscarRecetaIngredientes;

  /// No description provided for @avisoAlergenos.
  ///
  /// In es, this message translates to:
  /// **'Revisa la etiqueta de cada producto: caldos, embutidos, salsas o pan rallado pueden llevar alérgenos que la receta no declara. La app te ayuda a organizarte, pero no sustituye a la etiqueta ni al consejo médico. Ante una reacción grave, llama al 112.'**
  String get avisoAlergenos;

  /// No description provided for @importarNadaTexto.
  ///
  /// In es, this message translates to:
  /// **'No encuentro ninguna receta en el texto. Comprueba que tenga ingredientes y pasos de preparación.'**
  String get importarNadaTexto;

  /// No description provided for @ordenarPor.
  ///
  /// In es, this message translates to:
  /// **'Ordenar por'**
  String get ordenarPor;

  /// No description provided for @ordenAscendente.
  ///
  /// In es, this message translates to:
  /// **'Orden ascendente'**
  String get ordenAscendente;

  /// No description provided for @ordenDescendente.
  ///
  /// In es, this message translates to:
  /// **'Orden descendente'**
  String get ordenDescendente;

  /// No description provided for @escribirReceta.
  ///
  /// In es, this message translates to:
  /// **'Escribir receta'**
  String get escribirReceta;

  /// No description provided for @escribirRecetaDetalle.
  ///
  /// In es, this message translates to:
  /// **'La apuntas tú, paso a paso'**
  String get escribirRecetaDetalle;

  /// No description provided for @importarReceta.
  ///
  /// In es, this message translates to:
  /// **'Importar receta'**
  String get importarReceta;

  /// No description provided for @importarRecetaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Desde un enlace, una foto, un PDF o un texto'**
  String get importarRecetaDetalle;

  /// No description provided for @filtroIngredientes.
  ///
  /// In es, this message translates to:
  /// **'Ingredientes'**
  String get filtroIngredientes;

  /// No description provided for @filtroMomento.
  ///
  /// In es, this message translates to:
  /// **'Momento'**
  String get filtroMomento;

  /// No description provided for @pasosTitulo.
  ///
  /// In es, this message translates to:
  /// **'Pasos'**
  String get pasosTitulo;

  /// No description provided for @pasosAyuda.
  ///
  /// In es, this message translates to:
  /// **'Pulsa Intro para empezar el paso siguiente.'**
  String get pasosAyuda;

  /// No description provided for @pasoNumero.
  ///
  /// In es, this message translates to:
  /// **'Paso {n}:'**
  String pasoNumero(int n);

  /// No description provided for @pasoPista.
  ///
  /// In es, this message translates to:
  /// **'Empieza aquí a escribir'**
  String get pasoPista;

  /// No description provided for @anadirPaso.
  ///
  /// In es, this message translates to:
  /// **'Añadir paso'**
  String get anadirPaso;

  /// No description provided for @filtroEstilo.
  ///
  /// In es, this message translates to:
  /// **'Estilo'**
  String get filtroEstilo;

  /// No description provided for @filtroTecnica.
  ///
  /// In es, this message translates to:
  /// **'Técnica'**
  String get filtroTecnica;

  /// No description provided for @filtroFormato.
  ///
  /// In es, this message translates to:
  /// **'Formato'**
  String get filtroFormato;

  /// No description provided for @filtroCultura.
  ///
  /// In es, this message translates to:
  /// **'Cultura'**
  String get filtroCultura;

  /// No description provided for @filtroCoste.
  ///
  /// In es, this message translates to:
  /// **'Coste aproximado'**
  String get filtroCoste;

  /// No description provided for @momentoDesayuno.
  ///
  /// In es, this message translates to:
  /// **'Desayuno o merienda'**
  String get momentoDesayuno;

  /// No description provided for @notaHalal.
  ///
  /// In es, this message translates to:
  /// **'Sin cerdo según sus ingredientes. Si buscas halal, compra la carne con certificación halal y revisa la etiqueta.'**
  String get notaHalal;

  /// No description provided for @notaSinGlutenCruzada.
  ///
  /// In es, this message translates to:
  /// **'Sin gluten según los ingredientes de esta receta. Para celiaquía, evita la contaminación cruzada: utensilios y superficies limpios y productos con etiqueta sin gluten cuando haga falta.'**
  String get notaSinGlutenCruzada;

  /// No description provided for @sinIndicar.
  ///
  /// In es, this message translates to:
  /// **'Sin indicar'**
  String get sinIndicar;

  /// No description provided for @masFiltros.
  ///
  /// In es, this message translates to:
  /// **'Más filtros'**
  String get masFiltros;

  /// No description provided for @masFiltrosActivos.
  ///
  /// In es, this message translates to:
  /// **'Más filtros ({n})'**
  String masFiltrosActivos(int n);

  /// No description provided for @listoCuando.
  ///
  /// In es, this message translates to:
  /// **'Listo cuando'**
  String get listoCuando;

  /// No description provided for @errorTipico.
  ///
  /// In es, this message translates to:
  /// **'Ojo:'**
  String get errorTipico;

  /// No description provided for @fuego.
  ///
  /// In es, this message translates to:
  /// **'Fuego:'**
  String get fuego;

  /// No description provided for @porQue.
  ///
  /// In es, this message translates to:
  /// **'Por qué:'**
  String get porQue;

  /// No description provided for @mientrasTanto.
  ///
  /// In es, this message translates to:
  /// **'Mientras:'**
  String get mientrasTanto;

  /// No description provided for @higiene.
  ///
  /// In es, this message translates to:
  /// **'Higiene:'**
  String get higiene;

  /// No description provided for @verTecnica.
  ///
  /// In es, this message translates to:
  /// **'Cómo se hace: {tecnica}'**
  String verTecnica(String tecnica);

  /// No description provided for @glosario.
  ///
  /// In es, this message translates to:
  /// **'Glosario de técnicas'**
  String get glosario;

  /// No description provided for @claveDelPlato.
  ///
  /// In es, this message translates to:
  /// **'La clave:'**
  String get claveDelPlato;

  /// No description provided for @utensilios.
  ///
  /// In es, this message translates to:
  /// **'Necesitas:'**
  String get utensilios;

  /// No description provided for @quienCocina.
  ///
  /// In es, this message translates to:
  /// **'¿Quién cocina?'**
  String get quienCocina;

  /// No description provided for @cocina.
  ///
  /// In es, this message translates to:
  /// **'Cocina {nombre}'**
  String cocina(String nombre);

  /// No description provided for @nivelCocina.
  ///
  /// In es, this message translates to:
  /// **'Cuando cocina, quiere las recetas en'**
  String get nivelCocina;

  /// No description provided for @noCocina.
  ///
  /// In es, this message translates to:
  /// **'No cocina'**
  String get noCocina;

  /// No description provided for @nivelCocinaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Cambia el detalle de los pasos: Recordatorio, Normal o Paso a paso.'**
  String get nivelCocinaAyuda;

  /// No description provided for @cambiar.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get cambiar;

  /// No description provided for @haSobrado.
  ///
  /// In es, this message translates to:
  /// **'¿Ha sobrado de la olla?'**
  String get haSobrado;

  /// No description provided for @haSobradoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Así sabremos qué guardar y si conviene cocinar menos la próxima vez.'**
  String get haSobradoAyuda;

  /// No description provided for @sobraNada.
  ///
  /// In es, this message translates to:
  /// **'Nada'**
  String get sobraNada;

  /// No description provided for @sobraPoco.
  ///
  /// In es, this message translates to:
  /// **'Un poco'**
  String get sobraPoco;

  /// No description provided for @sobraUnaODos.
  ///
  /// In es, this message translates to:
  /// **'1 o 2 raciones'**
  String get sobraUnaODos;

  /// No description provided for @sobraMas.
  ///
  /// In es, this message translates to:
  /// **'Más'**
  String get sobraMas;

  /// No description provided for @nevera.
  ///
  /// In es, this message translates to:
  /// **'Nevera'**
  String get nevera;

  /// No description provided for @congelador.
  ///
  /// In es, this message translates to:
  /// **'Congelador'**
  String get congelador;

  /// No description provided for @hechoAProposito.
  ///
  /// In es, this message translates to:
  /// **'Lo he hecho de más a propósito'**
  String get hechoAProposito;

  /// No description provided for @noCongelar.
  ///
  /// In es, this message translates to:
  /// **'Este plato no se congela bien.'**
  String get noCongelar;

  /// No description provided for @guardadoEn.
  ///
  /// In es, this message translates to:
  /// **'Guardado en {lugar}: {plazo}.'**
  String guardadoEn(String lugar, String plazo);

  /// No description provided for @enLaNevera.
  ///
  /// In es, this message translates to:
  /// **'la nevera'**
  String get enLaNevera;

  /// No description provided for @enElCongelador.
  ///
  /// In es, this message translates to:
  /// **'el congelador'**
  String get enElCongelador;

  /// No description provided for @sobrasAnotadas.
  ///
  /// In es, this message translates to:
  /// **'Anotado. Gracias.'**
  String get sobrasAnotadas;

  /// No description provided for @plazoHoy.
  ///
  /// In es, this message translates to:
  /// **'cómelo hoy'**
  String get plazoHoy;

  /// No description provided for @plazoManana.
  ///
  /// In es, this message translates to:
  /// **'hasta mañana'**
  String get plazoManana;

  /// No description provided for @plazoHasta.
  ///
  /// In es, this message translates to:
  /// **'hasta el {fecha}'**
  String plazoHasta(String fecha);

  /// No description provided for @restoNevera.
  ///
  /// In es, this message translates to:
  /// **'En la nevera: {titulo}'**
  String restoNevera(String titulo);

  /// No description provided for @restoCongelador.
  ///
  /// In es, this message translates to:
  /// **'En el congelador: {titulo}'**
  String restoCongelador(String titulo);

  /// No description provided for @restoPoco.
  ///
  /// In es, this message translates to:
  /// **'un poco'**
  String get restoPoco;

  /// No description provided for @restoUnaODos.
  ///
  /// In es, this message translates to:
  /// **'1-2 raciones'**
  String get restoUnaODos;

  /// No description provided for @restoMas.
  ///
  /// In es, this message translates to:
  /// **'3 o más raciones'**
  String get restoMas;

  /// No description provided for @ahorrasUnos.
  ///
  /// In es, this message translates to:
  /// **'ahorras aprox. {euros} €'**
  String ahorrasUnos(String euros);

  /// No description provided for @lasComemos.
  ///
  /// In es, this message translates to:
  /// **'Nos lo comemos'**
  String get lasComemos;

  /// No description provided for @yaNoEstan.
  ///
  /// In es, this message translates to:
  /// **'Ya no están'**
  String get yaNoEstan;

  /// No description provided for @nosLasComimos.
  ///
  /// In es, this message translates to:
  /// **'Nos las comimos'**
  String get nosLasComimos;

  /// No description provided for @lasTiramos.
  ///
  /// In es, this message translates to:
  /// **'Las tiramos'**
  String get lasTiramos;

  /// No description provided for @queFueDelResto.
  ///
  /// In es, this message translates to:
  /// **'¿Qué fue de este resto?'**
  String get queFueDelResto;

  /// No description provided for @restoApuntado.
  ///
  /// In es, this message translates to:
  /// **'Apuntado. Buen provecho.'**
  String get restoApuntado;

  /// No description provided for @queTalTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Qué tal {plato}?'**
  String queTalTitulo(String plato);

  /// No description provided for @queTalCuerpo.
  ///
  /// In es, this message translates to:
  /// **'Si te apetece, cuéntanos qué os ha parecido.'**
  String get queTalCuerpo;

  /// No description provided for @opinar.
  ///
  /// In es, this message translates to:
  /// **'Opinar'**
  String get opinar;

  /// No description provided for @ahoraNo.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get ahoraNo;

  /// No description provided for @restosPasados.
  ///
  /// In es, this message translates to:
  /// **'Restos que pasaron de plazo'**
  String get restosPasados;

  /// No description provided for @plazoAcabo.
  ///
  /// In es, this message translates to:
  /// **'El plazo acabó el {fecha}. No lo comáis ya.'**
  String plazoAcabo(String fecha);

  /// No description provided for @dadosPorTirados.
  ///
  /// In es, this message translates to:
  /// **'Dados por tirados'**
  String get dadosPorTirados;

  /// No description provided for @dadoPorTiradoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Como no supimos nada, lo dimos por tirado. Si os lo comisteis antes del plazo, dínoslo.'**
  String get dadoPorTiradoAyuda;

  /// No description provided for @sinAvisos.
  ///
  /// In es, this message translates to:
  /// **'Nada pendiente. Aquí verás los restos y su plazo.'**
  String get sinAvisos;

  /// No description provided for @suelesSobrar.
  ///
  /// In es, this message translates to:
  /// **'Últimamente sobra. ¿Cocinar para {n}?'**
  String suelesSobrar(int n);

  /// No description provided for @cocinarPara.
  ///
  /// In es, this message translates to:
  /// **'Para {n}'**
  String cocinarPara(int n);

  /// No description provided for @catFrutaVerdura.
  ///
  /// In es, this message translates to:
  /// **'Fruta y verdura'**
  String get catFrutaVerdura;

  /// No description provided for @catPan.
  ///
  /// In es, this message translates to:
  /// **'Pan y bollería'**
  String get catPan;

  /// No description provided for @catCarne.
  ///
  /// In es, this message translates to:
  /// **'Carne y charcutería'**
  String get catCarne;

  /// No description provided for @catPescado.
  ///
  /// In es, this message translates to:
  /// **'Pescado'**
  String get catPescado;

  /// No description provided for @catLacteosHuevos.
  ///
  /// In es, this message translates to:
  /// **'Lácteos y huevos'**
  String get catLacteosHuevos;

  /// No description provided for @catDespensa.
  ///
  /// In es, this message translates to:
  /// **'Despensa'**
  String get catDespensa;

  /// No description provided for @catCongelados.
  ///
  /// In es, this message translates to:
  /// **'Congelados'**
  String get catCongelados;

  /// No description provided for @catBebidas.
  ///
  /// In es, this message translates to:
  /// **'Bebidas'**
  String get catBebidas;

  /// No description provided for @catMenaje.
  ///
  /// In es, this message translates to:
  /// **'Menaje de cocina'**
  String get catMenaje;

  /// No description provided for @catOtros.
  ///
  /// In es, this message translates to:
  /// **'Otros'**
  String get catOtros;

  /// No description provided for @drogueriaNoCuenta.
  ///
  /// In es, this message translates to:
  /// **'Droguería (no cuenta)'**
  String get drogueriaNoCuenta;

  /// No description provided for @noEsProducto.
  ///
  /// In es, this message translates to:
  /// **'No es un producto'**
  String get noEsProducto;

  /// No description provided for @revisarTicket.
  ///
  /// In es, this message translates to:
  /// **'Revisar ticket'**
  String get revisarTicket;

  /// No description provided for @revisarTicketAyuda.
  ///
  /// In es, this message translates to:
  /// **'Revisa el precio y la sección de cada línea. Lo que corrijas lo recordaremos en el próximo ticket. La droguería no cuenta como gasto.'**
  String get revisarTicketAyuda;

  /// No description provided for @ticketVacio.
  ///
  /// In es, this message translates to:
  /// **'No hemos encontrado productos en el ticket.'**
  String get ticketVacio;

  /// No description provided for @totalGasto.
  ///
  /// In es, this message translates to:
  /// **'Gasto de comida: {total}'**
  String totalGasto(String total);

  /// No description provided for @guardarCompra.
  ///
  /// In es, this message translates to:
  /// **'Guardar compra'**
  String get guardarCompra;

  /// No description provided for @ticketGuardado.
  ///
  /// In es, this message translates to:
  /// **'Compra guardada: {total}.'**
  String ticketGuardado(String total);

  /// No description provided for @precio.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get precio;

  /// No description provided for @gastoTitulo.
  ///
  /// In es, this message translates to:
  /// **'Gasto'**
  String get gastoTitulo;

  /// No description provided for @mesAnterior.
  ///
  /// In es, this message translates to:
  /// **'Mes anterior'**
  String get mesAnterior;

  /// No description provided for @mesSiguiente.
  ///
  /// In es, this message translates to:
  /// **'Mes siguiente'**
  String get mesSiguiente;

  /// No description provided for @gastoMas.
  ///
  /// In es, this message translates to:
  /// **'{porcentaje} % más que el mes anterior'**
  String gastoMas(int porcentaje);

  /// No description provided for @gastoMenos.
  ///
  /// In es, this message translates to:
  /// **'{porcentaje} % menos que el mes anterior'**
  String gastoMenos(int porcentaje);

  /// No description provided for @gastoVacio.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay tickets este mes. Al leer uno, verás aquí cuánto gastáis en comer y en qué.'**
  String get gastoVacio;

  /// No description provided for @mermasMes.
  ///
  /// In es, this message translates to:
  /// **'Se estropeó comida por unos {total}.'**
  String mermasMes(String total);

  /// No description provided for @gastoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Sale de los tickets: comida y menaje de cocina, sin droguería. Estos datos no salen de tu móvil.'**
  String get gastoAyuda;

  /// No description provided for @listaCompra.
  ///
  /// In es, this message translates to:
  /// **'Lista de la compra'**
  String get listaCompra;

  /// No description provided for @listaAnadirAyuda.
  ///
  /// In es, this message translates to:
  /// **'Añadir: leche, tomates…'**
  String get listaAnadirAyuda;

  /// No description provided for @anadirLoQueSeAcabo.
  ///
  /// In es, this message translates to:
  /// **'Añadir lo que se acabó'**
  String get anadirLoQueSeAcabo;

  /// No description provided for @anadidosALista.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{No había nada nuevo que añadir.} =1{Añadido 1 artículo a la lista.} other{Añadidos {n} artículos a la lista.}}'**
  String anadidosALista(int n);

  /// No description provided for @listaVacia.
  ///
  /// In es, this message translates to:
  /// **'La lista está vacía.'**
  String get listaVacia;

  /// No description provided for @compraTerminada.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 artículo apuntado en la despensa.} other{{n} artículos apuntados en la despensa.}}'**
  String compraTerminada(int n);

  /// No description provided for @terminarCompra.
  ///
  /// In es, this message translates to:
  /// **'Terminar compra'**
  String get terminarCompra;

  /// No description provided for @seEstropeo.
  ///
  /// In es, this message translates to:
  /// **'Se estropeó'**
  String get seEstropeo;

  /// No description provided for @estropeado.
  ///
  /// In es, this message translates to:
  /// **'{nombre}: apuntado como estropeado ({total}).'**
  String estropeado(String nombre, String total);

  /// No description provided for @estropeadoSinPrecio.
  ///
  /// In es, this message translates to:
  /// **'{nombre}: apuntado como estropeado.'**
  String estropeadoSinPrecio(String nombre);

  /// No description provided for @anadirFaltaALista.
  ///
  /// In es, this message translates to:
  /// **'Añadir lo que falta a la lista'**
  String get anadirFaltaALista;

  /// No description provided for @modoSencillo.
  ///
  /// In es, this message translates to:
  /// **'Modo sencillo'**
  String get modoSencillo;

  /// No description provided for @modoSencilloDetalle.
  ///
  /// In es, this message translates to:
  /// **'Letra más grande y menos opciones en «Ideas de hoy».'**
  String get modoSencilloDetalle;

  /// No description provided for @invitacionDespensa.
  ///
  /// In es, this message translates to:
  /// **'¿Te ayudo con la despensa?'**
  String get invitacionDespensa;

  /// No description provided for @invitacionDespensaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Sabré qué tienes en casa, qué falta comprar y cuánto gastáis. Sin contar nada: se aprende al comprar y cocinar.'**
  String get invitacionDespensaDetalle;

  /// No description provided for @vamos.
  ///
  /// In es, this message translates to:
  /// **'Vamos'**
  String get vamos;

  /// No description provided for @leEncanta.
  ///
  /// In es, this message translates to:
  /// **'Le encanta'**
  String get leEncanta;

  /// No description provided for @motivoLeToca.
  ///
  /// In es, this message translates to:
  /// **'Esta vez le toca a {nombre}.'**
  String motivoLeToca(String nombre);

  /// No description provided for @motivoEnCasa.
  ///
  /// In es, this message translates to:
  /// **'Tienes casi todo en casa.'**
  String get motivoEnCasa;

  /// No description provided for @motivoTemporada.
  ///
  /// In es, this message translates to:
  /// **'Es de temporada.'**
  String get motivoTemporada;

  /// No description provided for @motivoFacil.
  ///
  /// In es, this message translates to:
  /// **'Sencilla para quien cocina.'**
  String get motivoFacil;

  /// No description provided for @motivoFaltaTipo.
  ///
  /// In es, this message translates to:
  /// **'Últimamente coméis poco de esto.'**
  String get motivoFaltaTipo;

  /// No description provided for @motivoBarato.
  ///
  /// In es, this message translates to:
  /// **'Sale barato, como pedisteis.'**
  String get motivoBarato;

  /// No description provided for @filtroConResto.
  ///
  /// In es, this message translates to:
  /// **'Tenéis un resto en la nevera'**
  String get filtroConResto;

  /// No description provided for @paraProbar.
  ///
  /// In es, this message translates to:
  /// **'Para probar'**
  String get paraProbar;

  /// No description provided for @paraProbarAyuda.
  ///
  /// In es, this message translates to:
  /// **'Algo nuevo que encaja con vuestros gustos.'**
  String get paraProbarAyuda;

  /// No description provided for @hoyNo.
  ///
  /// In es, this message translates to:
  /// **'Hoy no'**
  String get hoyNo;

  /// No description provided for @hoyNoHecho.
  ///
  /// In es, this message translates to:
  /// **'Apartada unos días.'**
  String get hoyNoHecho;

  /// No description provided for @sorprendeme.
  ///
  /// In es, this message translates to:
  /// **'Sorpréndeme'**
  String get sorprendeme;

  /// No description provided for @teQueda.
  ///
  /// In es, this message translates to:
  /// **'¿Te queda {ingrediente}?'**
  String teQueda(String ingrediente);

  /// No description provided for @antesDeEmpezar.
  ///
  /// In es, this message translates to:
  /// **'Antes de empezar'**
  String get antesDeEmpezar;

  /// No description provided for @tiempoTotal.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 minuto} other{Unos {n} minutos}}'**
  String tiempoTotal(int n);

  /// No description provided for @tiempoConPlan.
  ///
  /// In es, this message translates to:
  /// **'Unos {total} min; {activo} con las manos ocupadas'**
  String tiempoConPlan(int total, int activo);

  /// No description provided for @ahorroPlan.
  ///
  /// In es, this message translates to:
  /// **'Con el plan ahorras {n} min: te diré qué adelantar en las esperas.'**
  String ahorroPlan(int n);

  /// No description provided for @empiezaALas.
  ///
  /// In es, this message translates to:
  /// **'Para comer a las {objetivo}, empieza a las {empezar}.'**
  String empiezaALas(String objetivo, String empezar);

  /// No description provided for @siEmpiezasAhora.
  ///
  /// In es, this message translates to:
  /// **'Si empiezas ahora, estará hacia las {hora}.'**
  String siEmpiezasAhora(String hora);

  /// No description provided for @cambiarHora.
  ///
  /// In es, this message translates to:
  /// **'Cambiar hora'**
  String get cambiarHora;

  /// No description provided for @antesDeHoy.
  ///
  /// In es, this message translates to:
  /// **'Antes de hoy'**
  String get antesDeHoy;

  /// No description provided for @teAvisare.
  ///
  /// In es, this message translates to:
  /// **'Te avisaré'**
  String get teAvisare;

  /// No description provided for @avisoEnMinuto.
  ///
  /// In es, this message translates to:
  /// **'{texto} (minuto {minuto})'**
  String avisoEnMinuto(String texto, int minuto);

  /// No description provided for @tenAMano.
  ///
  /// In es, this message translates to:
  /// **'Ten a mano'**
  String get tenAMano;

  /// No description provided for @ingredientesPara.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Ingredientes para 1 ración} other{Ingredientes para {n} raciones}}'**
  String ingredientesPara(int n);

  /// No description provided for @seguridad.
  ///
  /// In es, this message translates to:
  /// **'Seguridad'**
  String get seguridad;

  /// No description provided for @pasoN.
  ///
  /// In es, this message translates to:
  /// **'Paso {n}'**
  String pasoN(int n);

  /// No description provided for @temporizadorListo.
  ///
  /// In es, this message translates to:
  /// **'¡Listo: {nombre}!'**
  String temporizadorListo(String nombre);

  /// No description provided for @temporizadorListoCuerpo.
  ///
  /// In es, this message translates to:
  /// **'Ha terminado un temporizador del modo cocina.'**
  String get temporizadorListoCuerpo;

  /// No description provided for @quitarTemporizador.
  ///
  /// In es, this message translates to:
  /// **'Quitar temporizador'**
  String get quitarTemporizador;

  /// No description provided for @tareaActiva.
  ///
  /// In es, this message translates to:
  /// **'Manos a la obra'**
  String get tareaActiva;

  /// No description provided for @tareaVigilada.
  ///
  /// In es, this message translates to:
  /// **'Junto al fuego: no te alejes'**
  String get tareaVigilada;

  /// No description provided for @tareaEspera.
  ///
  /// In es, this message translates to:
  /// **'Espera: {n} min libres'**
  String tareaEspera(int n);

  /// No description provided for @aprovechaEspera.
  ///
  /// In es, this message translates to:
  /// **'Aprovecha la espera: {texto}'**
  String aprovechaEspera(String texto);

  /// No description provided for @recogeMientras.
  ///
  /// In es, this message translates to:
  /// **'Recoge y friega lo que has usado.'**
  String get recogeMientras;

  /// No description provided for @despues.
  ///
  /// In es, this message translates to:
  /// **'Después: {texto}'**
  String despues(String texto);

  /// No description provided for @ordenVoz.
  ///
  /// In es, this message translates to:
  /// **'Dar una orden con la voz'**
  String get ordenVoz;

  /// No description provided for @escuchando.
  ///
  /// In es, this message translates to:
  /// **'Escuchando…'**
  String get escuchando;

  /// No description provided for @vozSinPermiso.
  ///
  /// In es, this message translates to:
  /// **'Sin permiso de micrófono no puedo escucharte.'**
  String get vozSinPermiso;

  /// No description provided for @vozNoDisponible.
  ///
  /// In es, this message translates to:
  /// **'Tu móvil no reconoce voz en español sin conexión. Descarga el idioma en los ajustes de voz del sistema.'**
  String get vozNoDisponible;

  /// No description provided for @vozSilencio.
  ///
  /// In es, this message translates to:
  /// **'No te he oído. Pulsa el micrófono y di, por ejemplo, «siguiente».'**
  String get vozSilencio;

  /// No description provided for @vozNoEntendida.
  ///
  /// In es, this message translates to:
  /// **'No he entendido «{frase}». Di «ayuda» para oír las órdenes.'**
  String vozNoEntendida(String frase);

  /// No description provided for @vozAyuda.
  ///
  /// In es, this message translates to:
  /// **'Puedes decir: siguiente, atrás, repite, cuánto queda, pon diez minutos, pausa, cuánto aceite, o qué hago mientras.'**
  String get vozAyuda;

  /// No description provided for @quedaReloj.
  ///
  /// In es, this message translates to:
  /// **'{nombre}: quedan {tiempo}'**
  String quedaReloj(String nombre, String tiempo);

  /// No description provided for @sinTemporizadores.
  ///
  /// In es, this message translates to:
  /// **'No hay temporizadores en marcha.'**
  String get sinTemporizadores;

  /// No description provided for @temporizadorPuesto.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Temporizador de 1 minuto en marcha.} other{Temporizador de {n} minutos en marcha.}}'**
  String temporizadorPuesto(int n);

  /// No description provided for @noLoVeo.
  ///
  /// In es, this message translates to:
  /// **'No veo {ingrediente} en esta receta.'**
  String noLoVeo(String ingrediente);

  /// No description provided for @nadaMientras.
  ///
  /// In es, this message translates to:
  /// **'Ahora no hay nada que adelantar.'**
  String get nadaMientras;

  /// No description provided for @comoHaSalido.
  ///
  /// In es, this message translates to:
  /// **'¿Algo que cambiar la próxima vez?'**
  String get comoHaSalido;

  /// No description provided for @notaMenosSal.
  ///
  /// In es, this message translates to:
  /// **'Menos sal'**
  String get notaMenosSal;

  /// No description provided for @notaMasSal.
  ///
  /// In es, this message translates to:
  /// **'Más sal'**
  String get notaMasSal;

  /// No description provided for @notaMasTiempo.
  ///
  /// In es, this message translates to:
  /// **'Necesita más tiempo'**
  String get notaMasTiempo;

  /// No description provided for @notaMenosTiempo.
  ///
  /// In es, this message translates to:
  /// **'Necesita menos tiempo'**
  String get notaMenosTiempo;

  /// No description provided for @puedeFaltar.
  ///
  /// In es, this message translates to:
  /// **'Puede que te falte: {lista}.'**
  String puedeFaltar(String lista);

  /// No description provided for @mientrasEspera.
  ///
  /// In es, this message translates to:
  /// **'Mientras tanto: {texto}'**
  String mientrasEspera(String texto);

  /// No description provided for @yRestoDe.
  ///
  /// In es, this message translates to:
  /// **'y el resto de {platos}'**
  String yRestoDe(String platos);

  /// No description provided for @noEsParaLleva.
  ///
  /// In es, this message translates to:
  /// **'No es para {nombre}: lleva {alergenos}.'**
  String noEsParaLleva(String nombre, String alergenos);

  /// No description provided for @aptoPara.
  ///
  /// In es, this message translates to:
  /// **'Según lo que has apuntado, sin {alergenos} para {nombre}.'**
  String aptoPara(String nombre, String alergenos);

  /// No description provided for @alergenosSinRevisarResto.
  ///
  /// In es, this message translates to:
  /// **'Alérgenos sin revisar: compruébalos antes de dárselo a {nombres}.'**
  String alergenosSinRevisarResto(String nombres);

  /// No description provided for @avisoSensible.
  ///
  /// In es, this message translates to:
  /// **'Pescado, marisco cocinados y alimentos con huevo son alimentos más sensibles. Te recomendamos cocinar la medida justa y no guardar sobras. Si las guardas, que sea cuanto antes y respetando el plazo.'**
  String get avisoSensible;

  /// No description provided for @consejoNevera.
  ///
  /// In es, this message translates to:
  /// **'A la nevera (5 °C o menos) antes de 2 horas, tapado y en un recipiente poco hondo para que se enfríe rápido. Al recalentar, que quede muy caliente por dentro (70 °C) y solo una vez.'**
  String get consejoNevera;

  /// No description provided for @consejoNeveraArroz.
  ///
  /// In es, this message translates to:
  /// **'El arroz, a la nevera en menos de 1 hora, extendido en un recipiente plano y tapado. Recaliéntalo una sola vez y hasta que humee: recalentar no elimina las toxinas si se dejó fuera.'**
  String get consejoNeveraArroz;

  /// No description provided for @consejoCongelador.
  ///
  /// In es, this message translates to:
  /// **'Congélalo antes de 2 horas, en raciones y en recipientes o bolsas bien cerradas. Descongélalo en la nevera, nunca en la encimera, y cómelo en 24 horas sin volver a congelarlo.'**
  String get consejoCongelador;

  /// No description provided for @fuenteAesan.
  ///
  /// In es, this message translates to:
  /// **'Fuente: AESAN (Agencia Española de Seguridad Alimentaria y Nutrición).'**
  String get fuenteAesan;

  /// No description provided for @mesTitulo.
  ///
  /// In es, this message translates to:
  /// **'Tu {mes} en la cocina'**
  String mesTitulo(String mes);

  /// No description provided for @mesComidas.
  ///
  /// In es, this message translates to:
  /// **'{comidas, plural, =1{1 comida apuntada} other{{comidas} comidas apuntadas}} con {platos, plural, =1{1 plato} other{{platos} platos distintos}}.'**
  String mesComidas(int comidas, int platos);

  /// No description provided for @mesRacha.
  ///
  /// In es, this message translates to:
  /// **'{dias} días seguidos apuntando. ¡Sigue así!'**
  String mesRacha(int dias);

  /// No description provided for @mesEstrella.
  ///
  /// In es, this message translates to:
  /// **'El favorito del mes: {plato} ({veces} veces).'**
  String mesEstrella(String plato, int veces);

  /// No description provided for @mesAprovechado.
  ///
  /// In es, this message translates to:
  /// **'Aprovechasteis {raciones} raciones de restos: aprox. {euros} € y {kilos} kg de comida que no acabaron en la basura.'**
  String mesAprovechado(String raciones, String euros, String kilos);

  /// No description provided for @mesMejora.
  ///
  /// In es, this message translates to:
  /// **'{raciones} raciones más que el mes pasado.'**
  String mesMejora(String raciones);

  /// No description provided for @mesTiradas.
  ///
  /// In es, this message translates to:
  /// **'Se tiraron {raciones} raciones: lo tendremos en cuenta para proponeros cocinar un poco menos.'**
  String mesTiradas(String raciones);

  /// No description provided for @mesVariado.
  ///
  /// In es, this message translates to:
  /// **'¡Buena variedad este mes!'**
  String get mesVariado;

  /// No description provided for @anotadoComido.
  ///
  /// In es, this message translates to:
  /// **'Anotado. ¡Gracias! Así sabemos cuánto aprovecháis.'**
  String get anotadoComido;

  /// No description provided for @anotadoTirado.
  ///
  /// In es, this message translates to:
  /// **'Anotado, gracias. Nos ayuda a ajustar las cantidades.'**
  String get anotadoTirado;

  /// No description provided for @graciasOpinion.
  ///
  /// In es, this message translates to:
  /// **'¡Gracias! Así acertamos más con lo que os gusta.'**
  String get graciasOpinion;

  /// No description provided for @avisoSensibleCorto.
  ///
  /// In es, this message translates to:
  /// **'Alimento sensible: mejor comerlo cuanto antes y recalentarlo bien.'**
  String get avisoSensibleCorto;

  /// No description provided for @sinComensalesRegistrados.
  ///
  /// In es, this message translates to:
  /// **'No hay comensales registrados por el momento. Añade a quien come en casa para poder apuntar comidas.'**
  String get sinComensalesRegistrados;

  /// No description provided for @anadirComensal.
  ///
  /// In es, this message translates to:
  /// **'Añadir comensal'**
  String get anadirComensal;

  /// No description provided for @noRegistradoDespensa.
  ///
  /// In es, this message translates to:
  /// **'no registrado en despensa'**
  String get noRegistradoDespensa;

  /// No description provided for @sueleHaber.
  ///
  /// In es, this message translates to:
  /// **'¿Suele haber en casa…'**
  String get sueleHaber;

  /// No description provided for @siSiempreHay.
  ///
  /// In es, this message translates to:
  /// **'Sí, casi siempre'**
  String get siSiempreHay;

  /// No description provided for @terminarPorAhora.
  ///
  /// In es, this message translates to:
  /// **'Terminar por ahora'**
  String get terminarPorAhora;

  /// No description provided for @verListaCompleta.
  ///
  /// In es, this message translates to:
  /// **'Ver la lista completa'**
  String get verListaCompleta;

  /// No description provided for @repasoUnaAUna.
  ///
  /// In es, this message translates to:
  /// **'Ir de una en una, como la primera vez'**
  String get repasoUnaAUna;

  /// No description provided for @repasoProgreso.
  ///
  /// In es, this message translates to:
  /// **'{n} de {total}'**
  String repasoProgreso(int n, int total);

  /// No description provided for @repasoTerminado.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Listo} =1{¡Listo! 1 cosa que siempre hay} other{¡Listo! {n} cosas que siempre hay}}'**
  String repasoTerminado(int n);

  /// No description provided for @repasoTerminadoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Gracias: con esto las propuestas ya saben qué tienes a mano. Puedes cambiarlo cuando quieras.'**
  String get repasoTerminadoAyuda;

  /// No description provided for @despensaFaltaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Se acabó o hace tiempo que no se compra. Toca uno si lo tienes.'**
  String get despensaFaltaAyuda;

  /// No description provided for @despensaQuizaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Lo compraste hace un tiempo o se usó en una receta.'**
  String get despensaQuizaAyuda;

  /// No description provided for @ticketDeDonde.
  ///
  /// In es, this message translates to:
  /// **'¿De dónde sacamos el ticket?'**
  String get ticketDeDonde;

  /// No description provided for @ticketGaleria.
  ///
  /// In es, this message translates to:
  /// **'Elegir de la galería'**
  String get ticketGaleria;

  /// No description provided for @descartar.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get descartar;

  /// No description provided for @borrarDeLaLista.
  ///
  /// In es, this message translates to:
  /// **'Borrar de la lista'**
  String get borrarDeLaLista;

  /// No description provided for @elegidosN.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 elegido} other{{n} elegidos}}'**
  String elegidosN(int n);

  /// No description provided for @borradosDeLista.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Artículo borrado de la lista.} other{{n} artículos borrados de la lista.}}'**
  String borradosDeLista(int n);

  /// No description provided for @confirmarBorrarLista.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{¿Borrar este artículo de la lista?} other{¿Borrar estos {n} artículos de la lista?}}'**
  String confirmarBorrarLista(int n);

  /// No description provided for @confirmarTerminarLista.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{¿Terminar la compra con este artículo? Entrará en la despensa.} other{¿Terminar la compra con estos {n} artículos? Entrarán en la despensa.}}'**
  String confirmarTerminarLista(int n);

  /// No description provided for @listaAyudaGestos.
  ///
  /// In es, this message translates to:
  /// **'Desliza a la derecha lo que ya tienes: entra en la despensa. A la izquierda, para descartar. Marca varios para terminar la compra o borrarlos de una vez.'**
  String get listaAyudaGestos;

  /// No description provided for @guardarEnDespensa.
  ///
  /// In es, this message translates to:
  /// **'A la despensa'**
  String get guardarEnDespensa;

  /// No description provided for @recuerda.
  ///
  /// In es, this message translates to:
  /// **'Recuerda'**
  String get recuerda;

  /// No description provided for @recuerdaIntro.
  ///
  /// In es, this message translates to:
  /// **'Si ya has servido y ha sobrado comida, no la desperdicies: guárdala siguiendo estos consejos.'**
  String get recuerdaIntro;

  /// No description provided for @consejoEnsalada.
  ///
  /// In es, this message translates to:
  /// **'La ensalada aliñada, mejor comerla hoy: ni aguanta en la nevera ni se congela.'**
  String get consejoEnsalada;

  /// No description provided for @entendido.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get entendido;

  /// No description provided for @noVolverAMostrar.
  ///
  /// In es, this message translates to:
  /// **'No volver a mostrarlo nunca'**
  String get noVolverAMostrar;

  /// No description provided for @cuantaComida.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánta comida has hecho?'**
  String get cuantaComida;

  /// No description provided for @cantidadJusta.
  ///
  /// In es, this message translates to:
  /// **'La justa'**
  String get cantidadJusta;

  /// No description provided for @cantidadSobra.
  ///
  /// In es, this message translates to:
  /// **'Ha sobrado'**
  String get cantidadSobra;

  /// No description provided for @cantidadCorta.
  ///
  /// In es, this message translates to:
  /// **'Se ha quedado corta'**
  String get cantidadCorta;

  /// No description provided for @queTalDificultad.
  ///
  /// In es, this message translates to:
  /// **'¿Qué tal de dificultad?'**
  String get queTalDificultad;

  /// No description provided for @dificultadFacil.
  ///
  /// In es, this message translates to:
  /// **'Fácil'**
  String get dificultadFacil;

  /// No description provided for @dificultadNormal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get dificultadNormal;

  /// No description provided for @dificultadDificil.
  ///
  /// In es, this message translates to:
  /// **'Difícil'**
  String get dificultadDificil;

  /// No description provided for @graciasRespuesta.
  ///
  /// In es, this message translates to:
  /// **'¡Gracias! Nos ayuda a acertar la próxima vez.'**
  String get graciasRespuesta;

  /// No description provided for @notaMasCantidad.
  ///
  /// In es, this message translates to:
  /// **'hizo falta más cantidad'**
  String get notaMasCantidad;

  /// No description provided for @guardeSobras.
  ///
  /// In es, this message translates to:
  /// **'Guardé sobras'**
  String get guardeSobras;

  /// No description provided for @tocaParaSeguir.
  ///
  /// In es, this message translates to:
  /// **'Toca la pantalla para seguir'**
  String get tocaParaSeguir;

  /// No description provided for @listoALas.
  ///
  /// In es, this message translates to:
  /// **'Listo a las {hora}'**
  String listoALas(String hora);

  /// No description provided for @estaraListoCuando.
  ///
  /// In es, this message translates to:
  /// **'Estará listo cuando: {senal}'**
  String estaraListoCuando(String senal);

  /// No description provided for @tiempoDe.
  ///
  /// In es, this message translates to:
  /// **'¡Tiempo! {nombre}'**
  String tiempoDe(String nombre);

  /// No description provided for @alergiasEnLaMesa.
  ///
  /// In es, this message translates to:
  /// **'Hoy come alguien con alergia a {alergenos}. Te lo recordaré en el primer paso: limpieza y nada de compartir utensilios.'**
  String alergiasEnLaMesa(String alergenos);

  /// No description provided for @paraQuien.
  ///
  /// In es, this message translates to:
  /// **'¿Para quién?'**
  String get paraQuien;

  /// No description provided for @paraQuienError.
  ///
  /// In es, this message translates to:
  /// **'Para empezar, elige para quién es.'**
  String get paraQuienError;

  /// No description provided for @llevaAlergeno.
  ///
  /// In es, this message translates to:
  /// **'Lleva {alergenos}: cocina su ración aparte'**
  String llevaAlergeno(String alergenos);

  /// No description provided for @noPuedeComer.
  ///
  /// In es, this message translates to:
  /// **'{nombre} no puede: lleva {alergenos}'**
  String noPuedeComer(String nombre, String alergenos);

  /// No description provided for @noSueleComer.
  ///
  /// In es, this message translates to:
  /// **'No suele comer en casa'**
  String get noSueleComer;

  /// No description provided for @nComensales.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Nadie marcado} =1{1 comensal} other{{n} comensales}}'**
  String nComensales(int n);

  /// No description provided for @ideasPara.
  ///
  /// In es, this message translates to:
  /// **'Ideas para {nombres}'**
  String ideasPara(String nombres);

  /// No description provided for @quienSeLoCome.
  ///
  /// In es, this message translates to:
  /// **'¿Quién se lo come?'**
  String get quienSeLoCome;

  /// No description provided for @siTodo.
  ///
  /// In es, this message translates to:
  /// **'Sí, todo'**
  String get siTodo;

  /// No description provided for @quedaAlgo.
  ///
  /// In es, this message translates to:
  /// **'Queda algo'**
  String get quedaAlgo;

  /// No description provided for @seAcaboPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Se acabó?'**
  String get seAcaboPregunta;

  /// No description provided for @notaOtro.
  ///
  /// In es, this message translates to:
  /// **'Otro…'**
  String get notaOtro;

  /// No description provided for @notaOtroTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Qué cambiarías la próxima vez?'**
  String get notaOtroTitulo;

  /// No description provided for @notaOtroAyuda.
  ///
  /// In es, this message translates to:
  /// **'Se guarda en la nota de la casa de esta receta.'**
  String get notaOtroAyuda;

  /// No description provided for @anotadoEnNota.
  ///
  /// In es, this message translates to:
  /// **'Anotado en la nota: «{nota}»'**
  String anotadoEnNota(String nota);

  /// No description provided for @ultimaVezAnotaste.
  ///
  /// In es, this message translates to:
  /// **'La última vez anotaste: {nota}'**
  String ultimaVezAnotaste(String nota);

  /// No description provided for @borrarElegidos.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Borrar seleccionado} other{Borrar seleccionados}}'**
  String borrarElegidos(int n);

  /// No description provided for @sinSeccion.
  ///
  /// In es, this message translates to:
  /// **'Sin sección'**
  String get sinSeccion;

  /// No description provided for @dondeVa.
  ///
  /// In es, this message translates to:
  /// **'¿En qué sección va? Toca la carpeta'**
  String get dondeVa;

  /// No description provided for @elegirSeccion.
  ///
  /// In es, this message translates to:
  /// **'Elegir sección'**
  String get elegirSeccion;

  /// No description provided for @dondeVaArticulo.
  ///
  /// In es, this message translates to:
  /// **'¿Dónde va «{texto}»? La app lo recordará.'**
  String dondeVaArticulo(String texto);

  /// No description provided for @siempreAyudaGestos.
  ///
  /// In es, this message translates to:
  /// **'Desliza a la derecha si siempre hay; a la izquierda si no.'**
  String get siempreAyudaGestos;

  /// No description provided for @verFotoTicket.
  ///
  /// In es, this message translates to:
  /// **'Ver la foto del ticket'**
  String get verFotoTicket;

  /// No description provided for @ticketRevisar.
  ///
  /// In es, this message translates to:
  /// **'Revisar: no parecen productos y no cuentan si no los cambias'**
  String get ticketRevisar;

  /// No description provided for @puedeQueQueden.
  ///
  /// In es, this message translates to:
  /// **'Hiciste {n, plural, =1{1 ración} other{{n} raciones}} de más de {plato}. ¿Sobró?'**
  String puedeQueQueden(int n, String plato);

  /// No description provided for @noSobro.
  ///
  /// In es, this message translates to:
  /// **'No sobró'**
  String get noSobro;

  /// No description provided for @siSobro.
  ///
  /// In es, this message translates to:
  /// **'Sí, lo guardé'**
  String get siSobro;

  /// No description provided for @harasDeMas.
  ///
  /// In es, this message translates to:
  /// **'Harás {n, plural, =1{1 ración} other{{n} raciones}} de más: luego te pregunto si las guardaste para otro día.'**
  String harasDeMas(int n);

  /// No description provided for @deQueSobro.
  ///
  /// In es, this message translates to:
  /// **'¿De qué ha sobrado?'**
  String get deQueSobro;

  /// No description provided for @anadirALaNevera.
  ///
  /// In es, this message translates to:
  /// **'Añadir a la nevera'**
  String get anadirALaNevera;

  /// No description provided for @teHaSobradoApuntalo.
  ///
  /// In es, this message translates to:
  /// **'¿Te ha sobrado? Apúntalo'**
  String get teHaSobradoApuntalo;

  /// No description provided for @avisoUltimoDia.
  ///
  /// In es, this message translates to:
  /// **'{cuerpo} Último día para {platos} ({dia}).'**
  String avisoUltimoDia(String cuerpo, String platos, String dia);

  /// No description provided for @ticketTraducido.
  ///
  /// In es, this message translates to:
  /// **'Ticket en {idioma}: los productos se han pasado al español. Debajo de cada uno verás lo que ponía.'**
  String ticketTraducido(String idioma);

  /// No description provided for @ticketOtraMoneda.
  ///
  /// In es, this message translates to:
  /// **'Importes en {moneda}: la compra entra en la despensa, pero no se suma a tu gasto en euros.'**
  String ticketOtraMoneda(String moneda);

  /// No description provided for @ticketCuadra.
  ///
  /// In es, this message translates to:
  /// **'La suma cuadra con el total del ticket ({total}).'**
  String ticketCuadra(String total);

  /// No description provided for @ticketFaltan.
  ///
  /// In es, this message translates to:
  /// **'La suma no cuadra con el total del ticket ({total}): faltan {diferencia}. Mira si se ha saltado algún producto.'**
  String ticketFaltan(String diferencia, String total);

  /// No description provided for @ticketSobran.
  ///
  /// In es, this message translates to:
  /// **'La suma no cuadra con el total del ticket ({total}): sobran {diferencia}. Mira si hay algún producto repetido.'**
  String ticketSobran(String diferencia, String total);

  /// No description provided for @ticketFecha.
  ///
  /// In es, this message translates to:
  /// **'Compra del {dia}/{mes}/{anio}: el gasto se apunta ese día.'**
  String ticketFecha(int dia, int mes, int anio);

  /// No description provided for @ticketFechaAntigua.
  ///
  /// In es, this message translates to:
  /// **'El ticket es del {dia}/{mes}/{anio}: como es antiguo, el gasto se apunta hoy.'**
  String ticketFechaAntigua(int dia, int mes, int anio);

  /// No description provided for @ticketDatos.
  ///
  /// In es, this message translates to:
  /// **'Datos del ticket que no son compras ({n})'**
  String ticketDatos(int n);

  /// No description provided for @ticketDatosAyuda.
  ///
  /// In es, this message translates to:
  /// **'Tienda, pago, IVA… No se guardan; están aquí por si falta algo.'**
  String get ticketDatosAyuda;

  /// No description provided for @enElTicket.
  ///
  /// In es, this message translates to:
  /// **'En el ticket: {texto}'**
  String enElTicket(String texto);

  /// No description provided for @pareceTicket.
  ///
  /// In es, this message translates to:
  /// **'Esto parece un ticket de compra, no una receta.'**
  String get pareceTicket;

  /// No description provided for @leerComoTicket.
  ///
  /// In es, this message translates to:
  /// **'Leerlo como ticket'**
  String get leerComoTicket;

  /// No description provided for @pareceLista.
  ///
  /// In es, this message translates to:
  /// **'Esto parece una lista de la compra ({n} artículos), no una receta.'**
  String pareceLista(int n);

  /// No description provided for @anadirALaLista.
  ///
  /// In es, this message translates to:
  /// **'Añadir a la lista de la compra'**
  String get anadirALaLista;

  /// No description provided for @fotoCredito.
  ///
  /// In es, this message translates to:
  /// **'Foto: {autor} · {licencia}'**
  String fotoCredito(String autor, String licencia);

  /// No description provided for @fotoTicket.
  ///
  /// In es, this message translates to:
  /// **'Foto del ticket'**
  String get fotoTicket;

  /// No description provided for @tuCocina.
  ///
  /// In es, this message translates to:
  /// **'Tu cocina'**
  String get tuCocina;

  /// No description provided for @tuCocinaDetalle.
  ///
  /// In es, this message translates to:
  /// **'{fuegos, plural, =1{1 fuego} other{{fuegos} fuegos}} · {horno, select, si{con horno} other{sin horno}}'**
  String tuCocinaDetalle(int fuegos, String horno);

  /// No description provided for @tuCocinaAyuda.
  ///
  /// In es, this message translates to:
  /// **'El asistente reparte los pasos entre tus fuegos y el horno para que tardes menos.'**
  String get tuCocinaAyuda;

  /// No description provided for @fuegos.
  ///
  /// In es, this message translates to:
  /// **'Fuegos'**
  String get fuegos;

  /// No description provided for @hayHorno.
  ///
  /// In es, this message translates to:
  /// **'Tengo horno'**
  String get hayHorno;

  /// No description provided for @otroPlato.
  ///
  /// In es, this message translates to:
  /// **'Otro plato'**
  String get otroPlato;

  /// No description provided for @cocinarConOtro.
  ///
  /// In es, this message translates to:
  /// **'Cocinar a la vez con otro plato'**
  String get cocinarConOtro;

  /// No description provided for @buscarPlato.
  ///
  /// In es, this message translates to:
  /// **'Buscar plato'**
  String get buscarPlato;

  /// No description provided for @dosPlatos.
  ///
  /// In es, this message translates to:
  /// **'{a} y {b} a la vez'**
  String dosPlatos(String a, String b);

  /// No description provided for @usasFuegos.
  ///
  /// In es, this message translates to:
  /// **'Usas {fuegos, plural, =0{solo el horno} =1{1 fuego} other{{fuegos} fuegos}}{horno, select, si{ y el horno} other{}}.'**
  String usasFuegos(int fuegos, String horno);

  /// No description provided for @faltaHorno.
  ///
  /// In es, this message translates to:
  /// **'Uno de los platos necesita horno y en «Tu cocina» dice que no tienes.'**
  String get faltaHorno;

  /// No description provided for @segundoDespues.
  ///
  /// In es, this message translates to:
  /// **'Servir el segundo 15 min después'**
  String get segundoDespues;

  /// No description provided for @segundoDespuesDetalle.
  ///
  /// In es, this message translates to:
  /// **'Para comer primero {a} y luego {b}, recién hecho.'**
  String segundoDespuesDetalle(String a, String b);

  /// No description provided for @bienvenidaTarjetas.
  ///
  /// In es, this message translates to:
  /// **'Esto en casa…'**
  String get bienvenidaTarjetas;

  /// No description provided for @bienvenidaTarjetasDetalle.
  ///
  /// In es, this message translates to:
  /// **'Doce tarjetas rápidas para que las primeras ideas ya sepan algo de tu familia. Puedes saltarlo y corregirlo cuando quieras en «Lo que ha aprendido».'**
  String get bienvenidaTarjetasDetalle;

  /// No description provided for @tarjetaSi.
  ///
  /// In es, this message translates to:
  /// **'En casa gusta'**
  String get tarjetaSi;

  /// No description provided for @tarjetaNo.
  ///
  /// In es, this message translates to:
  /// **'No gusta'**
  String get tarjetaNo;

  /// No description provided for @tarjetaNiProbarlo.
  ///
  /// In es, this message translates to:
  /// **'Ni probarlo: fuera de las ideas'**
  String get tarjetaNiProbarlo;

  /// No description provided for @primerasIdeas.
  ///
  /// In es, this message translates to:
  /// **'Primeras ideas: recetas de serie muy probadas. Con lo que cocinéis, la app irá aprendiendo los gustos de tu familia.'**
  String get primerasIdeas;

  /// No description provided for @modulosOpcionales.
  ///
  /// In es, this message translates to:
  /// **'Y además, si quieres'**
  String get modulosOpcionales;

  /// No description provided for @modulosOpcionalesDetalle.
  ///
  /// In es, this message translates to:
  /// **'Despensa, restos, gasto y tickets acompañan a «Ideas de hoy», pero no hacen falta. Apagarlos no borra sus datos y la app sigue completa sin ellos.'**
  String get modulosOpcionalesDetalle;

  /// No description provided for @moduloDespensa.
  ///
  /// In es, this message translates to:
  /// **'Despensa y lista de la compra'**
  String get moduloDespensa;

  /// No description provided for @moduloRestos.
  ///
  /// In es, this message translates to:
  /// **'Restos que sobran'**
  String get moduloRestos;

  /// No description provided for @moduloGasto.
  ///
  /// In es, this message translates to:
  /// **'Gasto de la compra'**
  String get moduloGasto;

  /// No description provided for @moduloTickets.
  ///
  /// In es, this message translates to:
  /// **'Leer tickets de compra'**
  String get moduloTickets;

  /// No description provided for @loAprendido.
  ///
  /// In es, this message translates to:
  /// **'Lo que ha aprendido de tu familia'**
  String get loAprendido;

  /// No description provided for @loAprendidoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Esto es lo que la app sabe de vuestros gustos. Puedes corregirlo aquí: manda lo que digas tú.'**
  String get loAprendidoDetalle;

  /// No description provided for @loAprendidoVacio.
  ///
  /// In es, this message translates to:
  /// **'Todavía no ha aprendido nada: cocina algo de las ideas de hoy o marca gustos en una receta y aparecerá aquí.'**
  String get loAprendidoVacio;

  /// No description provided for @aprendidoRecetas.
  ///
  /// In es, this message translates to:
  /// **'Platos'**
  String get aprendidoRecetas;

  /// No description provided for @aprendidoIngredientes.
  ///
  /// In es, this message translates to:
  /// **'Ingredientes'**
  String get aprendidoIngredientes;

  /// No description provided for @quitarAprendido.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get quitarAprendido;

  /// No description provided for @copiaRecordatorio.
  ///
  /// In es, this message translates to:
  /// **'Hace más de un mes de tu última copia. Exporta una y guárdala fuera del móvil: lleva tu familia, tus recetas, el historial y los gustos.'**
  String get copiaRecordatorio;

  /// No description provided for @copiaCompletaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Un solo fichero con tu familia, tus recetas, el historial y los gustos. Guárdalo en Drive, iCloud o el correo.'**
  String get copiaCompletaDetalle;

  /// No description provided for @quienCocinaCasa.
  ///
  /// In es, this message translates to:
  /// **'¿Quién cocina en casa?'**
  String get quienCocinaCasa;

  /// No description provided for @quienCocinaCasaDetalle.
  ///
  /// In es, this message translates to:
  /// **'La app habla contigo, que eres quien suele cocinar. Tu familia entera, tú incluido, queda en Comensales: de sus gustos y alergias aprenden las ideas de cada día.'**
  String get quienCocinaCasaDetalle;

  /// No description provided for @tuNombre.
  ///
  /// In es, this message translates to:
  /// **'Tu nombre'**
  String get tuNombre;

  /// No description provided for @tratoTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo quieres que te hable?'**
  String get tratoTitulo;

  /// No description provided for @tratoDirecto.
  ///
  /// In es, this message translates to:
  /// **'Directo'**
  String get tratoDirecto;

  /// No description provided for @tratoDirectoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Al grano, sin rodeos'**
  String get tratoDirectoDetalle;

  /// No description provided for @tratoCercano.
  ///
  /// In es, this message translates to:
  /// **'Cercano'**
  String get tratoCercano;

  /// No description provided for @tratoCercanoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Como de la familia'**
  String get tratoCercanoDetalle;

  /// No description provided for @tratoHumor.
  ///
  /// In es, this message translates to:
  /// **'Con humor'**
  String get tratoHumor;

  /// No description provided for @tratoHumorDetalle.
  ///
  /// In es, this message translates to:
  /// **'Un toque de guasa'**
  String get tratoHumorDetalle;

  /// No description provided for @familiaTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Para quién cocinas?'**
  String get familiaTitulo;

  /// No description provided for @familiaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Añade a cada persona que suele comer en casa, tú incluido. Solo hace falta el nombre; lo demás lo puedes completar después en Comensales.'**
  String get familiaDetalle;

  /// No description provided for @gustosTitulo.
  ///
  /// In es, this message translates to:
  /// **'Gustos y vetos'**
  String get gustosTitulo;

  /// No description provided for @gustosDetalle.
  ///
  /// In es, this message translates to:
  /// **'Primero las alergias de cada comensal y después doce tarjetas rápidas de la familia.'**
  String get gustosDetalle;

  /// No description provided for @tiempoSemana.
  ///
  /// In es, this message translates to:
  /// **'Entre semana suelo tener'**
  String get tiempoSemana;

  /// No description provided for @tiempoFinde.
  ///
  /// In es, this message translates to:
  /// **'El fin de semana suelo tener'**
  String get tiempoFinde;

  /// No description provided for @comprasTitulo.
  ///
  /// In es, this message translates to:
  /// **'Cómo compras y guardas'**
  String get comprasTitulo;

  /// No description provided for @comprasDetalle.
  ///
  /// In es, this message translates to:
  /// **'Despensa y restos acompañan a «Ideas de hoy», pero no hacen falta: apagarlos no borra sus datos y la app sigue completa sin ellos.'**
  String get comprasDetalle;

  /// No description provided for @presupuestoTitulo.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto de la compra'**
  String get presupuestoTitulo;

  /// No description provided for @presupuestoSinFijar.
  ///
  /// In es, this message translates to:
  /// **'Sin fijar'**
  String get presupuestoSinFijar;

  /// No description provided for @presupuestoAjustado.
  ///
  /// In es, this message translates to:
  /// **'Ajustado'**
  String get presupuestoAjustado;

  /// No description provided for @presupuestoNormal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get presupuestoNormal;

  /// No description provided for @presupuestoHolgado.
  ///
  /// In es, this message translates to:
  /// **'Holgado'**
  String get presupuestoHolgado;

  /// No description provided for @resumenTitulo.
  ///
  /// In es, this message translates to:
  /// **'Así te conoce la app'**
  String get resumenTitulo;

  /// No description provided for @resumenDetalle.
  ///
  /// In es, this message translates to:
  /// **'Esto es lo que has elegido. Puedes cambiar cualquier paso ahora o cuando quieras en Ajustes, en «Tu perfil».'**
  String get resumenDetalle;

  /// No description provided for @atras.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get atras;

  /// No description provided for @guardarPerfil.
  ///
  /// In es, this message translates to:
  /// **'Guardar mi perfil'**
  String get guardarPerfil;

  /// No description provided for @tarjetasMarcadas.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Ninguna tarjeta marcada} =1{1 tarjeta marcada} other{{n} tarjetas marcadas}}'**
  String tarjetasMarcadas(int n);

  /// No description provided for @saludoDirecto.
  ///
  /// In es, this message translates to:
  /// **'Hola, {nombre}.'**
  String saludoDirecto(String nombre);

  /// No description provided for @saludoCercano.
  ///
  /// In es, this message translates to:
  /// **'Hola, {nombre}. ¿Qué cocinamos hoy?'**
  String saludoCercano(String nombre);

  /// No description provided for @saludoHumor.
  ///
  /// In es, this message translates to:
  /// **'Hola, {nombre}. A ver qué sale hoy de esa cocina.'**
  String saludoHumor(String nombre);

  /// No description provided for @tuPerfil.
  ///
  /// In es, this message translates to:
  /// **'Tu perfil'**
  String get tuPerfil;

  /// No description provided for @tuPerfilDetalle.
  ///
  /// In es, this message translates to:
  /// **'Quién cocina, cómo te habla la app, tu cocina, tu tiempo y cómo compras. Cámbialo cuando quieras.'**
  String get tuPerfilDetalle;

  /// No description provided for @confianzaMovil.
  ///
  /// In es, this message translates to:
  /// **'Todo queda en tu móvil. Sin cuentas y sin internet.'**
  String get confianzaMovil;

  /// No description provided for @nombreAyuda.
  ///
  /// In es, this message translates to:
  /// **'Si lo dejas en blanco no pasa nada: pulsa Siguiente y seguimos sin nombre. Puedes ponerlo cuando quieras en Ajustes.'**
  String get nombreAyuda;

  /// No description provided for @quienMasCome.
  ///
  /// In es, this message translates to:
  /// **'¿Quién más come en casa?'**
  String get quienMasCome;

  /// No description provided for @quienMasComeDetalle.
  ///
  /// In es, this message translates to:
  /// **'Tu familia entera, tú incluido. Solo hace falta el nombre; lo demás lo puedes completar después en Comensales.'**
  String get quienMasComeDetalle;

  /// No description provided for @alergiasSeguridadTitulo.
  ///
  /// In es, this message translates to:
  /// **'Alergias: esto es seguridad'**
  String get alergiasSeguridadTitulo;

  /// No description provided for @alergiasSeguridadDetalle.
  ///
  /// In es, this message translates to:
  /// **'Según lo que apuntes aquí, la app no propondrá platos con eso. Revisa siempre la etiqueta.'**
  String get alergiasSeguridadDetalle;

  /// No description provided for @ningunaAlergiaPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿{nombre} no tiene ninguna alergia?'**
  String ningunaAlergiaPregunta(String nombre);

  /// No description provided for @ninguna.
  ///
  /// In es, this message translates to:
  /// **'Ninguna'**
  String get ninguna;

  /// No description provided for @volverAMirar.
  ///
  /// In es, this message translates to:
  /// **'Volver a mirar'**
  String get volverAMirar;

  /// No description provided for @gustosTarjetasTitulo.
  ///
  /// In es, this message translates to:
  /// **'Y de gustos, ¿qué tal?'**
  String get gustosTarjetasTitulo;

  /// No description provided for @gustosTarjetasDetalle.
  ///
  /// In es, this message translates to:
  /// **'Esto es solo gusto: se puede cambiar cuando quieras.'**
  String get gustosTarjetasDetalle;

  /// No description provided for @resumenAprendidoLinea.
  ///
  /// In es, this message translates to:
  /// **'Si algo no encaja, se corrige en Lo que ha aprendido: manda lo que digas tú.'**
  String get resumenAprendidoLinea;

  /// No description provided for @presupuestoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Solo sirve para ajustar las ideas de platos. Puedes cambiarlo cuando quieras.'**
  String get presupuestoAyuda;

  /// No description provided for @fuenteOficialAlergenos.
  ///
  /// In es, this message translates to:
  /// **'Los 14 alérgenos de declaración obligatoria en la UE, según la AESAN.'**
  String get fuenteOficialAlergenos;

  /// No description provided for @bienvenidaTitulo.
  ///
  /// In es, this message translates to:
  /// **'¡Hola! Esto es «¿Qué hago de comer?»'**
  String get bienvenidaTitulo;

  /// No description provided for @bienvenidaQueHace.
  ///
  /// In es, this message translates to:
  /// **'Cada día te propone tres ideas de comida o cena pensadas para tu familia: lo que les gusta, lo que no pueden comer y el tiempo que tienes. Tú eliges una y la app te guía paso a paso mientras cocinas.'**
  String get bienvenidaQueHace;

  /// No description provided for @bienvenidaParaQuePerfil.
  ///
  /// In es, this message translates to:
  /// **'Para que las ideas acierten desde el primer día, te hacemos unas preguntas cortas: quién cocina, quién come en casa, alergias, gustos y tu cocina. Son dos minutos y puedes cambiarlo todo cuando quieras en Ajustes.'**
  String get bienvenidaParaQuePerfil;

  /// No description provided for @bienvenidaPrivacidad.
  ///
  /// In es, this message translates to:
  /// **'Todo queda en tu móvil. Sin cuentas y sin internet: la app funciona igual en modo avión.'**
  String get bienvenidaPrivacidad;

  /// No description provided for @crearMiPerfil.
  ///
  /// In es, this message translates to:
  /// **'Crear mi perfil'**
  String get crearMiPerfil;

  /// No description provided for @saltarPorAhora.
  ///
  /// In es, this message translates to:
  /// **'Saltar por ahora'**
  String get saltarPorAhora;

  /// No description provided for @salirSinGuardarPregunta.
  ///
  /// In es, this message translates to:
  /// **'Vas a salir sin guardar el perfil, ¿seguro? Puedes personalizarlo cuando quieras en Ajustes.'**
  String get salirSinGuardarPregunta;

  /// No description provided for @seguirConPerfil.
  ///
  /// In es, this message translates to:
  /// **'Seguir con el perfil'**
  String get seguirConPerfil;

  /// No description provided for @salirSinGuardar.
  ///
  /// In es, this message translates to:
  /// **'Salir sin guardar'**
  String get salirSinGuardar;

  /// No description provided for @comprasDespensaTitulo.
  ///
  /// In es, this message translates to:
  /// **'Despensa y lista de la compra'**
  String get comprasDespensaTitulo;

  /// No description provided for @comprasDespensaDetalle.
  ///
  /// In es, this message translates to:
  /// **'La app aprende lo que suele haber en casa sin que escanees nada: marcas una vez lo que siempre hay, apuntas la compra en un gesto (o le haces una foto al ticket) y lo cocinado se descuenta solo. Con eso, las ideas de cada día aprovechan lo que ya tienes —si hay huevos y patatas, la tortilla sube en la lista— y la lista de la compra sale casi sola. Ejemplo: se acaba el arroz, lo marcas y aparece en la lista antes de que te falte cocinando.'**
  String get comprasDespensaDetalle;

  /// No description provided for @comprasRestosTitulo.
  ///
  /// In es, this message translates to:
  /// **'Restos que sobran'**
  String get comprasRestosTitulo;

  /// No description provided for @comprasRestosDetalle.
  ///
  /// In es, this message translates to:
  /// **'Cuando sobra comida, la app lo apunta con su plazo: «En la nevera: lentejas, cómelo hoy». Al día siguiente te lo recuerda en «Ideas de hoy» antes de proponerte cocinar otra cosa, te dice según lo apuntado para quién es apto y lleva la cuenta de lo que ahorras comiéndolo en vez de tirarlo. Ejemplo: sobran dos raciones de pollo al horno el domingo y el lunes cenáis sin cocinar.'**
  String get comprasRestosDetalle;

  /// No description provided for @comprasSinActivar.
  ///
  /// In es, this message translates to:
  /// **'Puedes dejarlos apagados: la app sigue completa sin ellos y encenderlos luego no borra nada. Son una ayuda, no un requisito.'**
  String get comprasSinActivar;

  /// No description provided for @filtrosDietaNota.
  ///
  /// In es, this message translates to:
  /// **'Según los ingredientes apuntados en cada receta. Revisa siempre la etiqueta de cada producto: un ingrediente puede cambiar según la marca.'**
  String get filtrosDietaNota;

  /// No description provided for @nosLoComemos.
  ///
  /// In es, this message translates to:
  /// **'Nos lo comemos'**
  String get nosLoComemos;

  /// No description provided for @noTengo.
  ///
  /// In es, this message translates to:
  /// **'No tengo'**
  String get noTengo;

  /// No description provided for @noTengoEditar.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Marcar lo que no tengo} =1{No tengo (1)} other{No tengo ({n})}}'**
  String noTengoEditar(int n);

  /// No description provided for @noTengoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Marca lo que se ha acabado en casa. La app dejará de darlo por hecho en las ideas y podrá ponerlo en la lista de la compra. Si te equivocas, desmárcalo y vuelve a contar como que hay.'**
  String get noTengoDetalle;

  /// No description provided for @noTengoMarcados.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Nada marcado como que no tienes} =1{1 cosa marcada como que no tienes} other{{n} cosas marcadas como que no tienes}}'**
  String noTengoMarcados(int n);

  /// No description provided for @despensaIdeaTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Y esto para qué sirve? Para las ideas de cada día'**
  String get despensaIdeaTitulo;

  /// No description provided for @despensaIdeaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Con lo que hay en casa, las tres ideas de «Ideas de hoy» se ordenan mejor: suben los platos que puedes hacer sin comprar nada y bajan los que piden ingredientes que no tienes. En el recetario, el filtro «Con lo que hay en casa» enseña solo esos platos, y cada tarjeta dice «Tienes todo» o qué te falta. Ejemplo: si apuntas que hay huevos, patatas y cebolla, la tortilla de patatas te saldrá entre las ideas; si marcas que no tienes huevos, dejará de salir hasta que compres.'**
  String get despensaIdeaDetalle;

  /// No description provided for @verIdeasConLoQueHay.
  ///
  /// In es, this message translates to:
  /// **'Ver las ideas de hoy'**
  String get verIdeasConLoQueHay;

  /// No description provided for @aceptar.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get aceptar;

  /// No description provided for @opinionSinAceptar.
  ///
  /// In es, this message translates to:
  /// **'Marca lo que os ha parecido y pulsa Aceptar. Si cierras sin aceptar, no se guarda nada nuevo.'**
  String get opinionSinAceptar;

  /// No description provided for @temaAutomatico.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get temaAutomatico;

  /// No description provided for @temaAutomaticoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Claro de día y «Noche en la cocina» de 20:00 a 07:00, según la hora de tu móvil'**
  String get temaAutomaticoDetalle;

  /// No description provided for @temaOscuroDetalle.
  ///
  /// In es, this message translates to:
  /// **'Oscuro, pensado para cocinar por la tarde y de noche'**
  String get temaOscuroDetalle;

  /// No description provided for @temaClaroDetalle.
  ///
  /// In es, this message translates to:
  /// **'Claro, para el día a día'**
  String get temaClaroDetalle;

  /// No description provided for @cocinarDosPlatos.
  ///
  /// In es, this message translates to:
  /// **'Cocinar dos platos a la vez'**
  String get cocinarDosPlatos;

  /// No description provided for @cocinarDosPlatosDetalle.
  ///
  /// In es, this message translates to:
  /// **'Elige otro plato y la app mezcla los pasos de los dos por horas, para que terminen a la vez.'**
  String get cocinarDosPlatosDetalle;

  /// No description provided for @anadirOtroPlato.
  ///
  /// In es, this message translates to:
  /// **'Añadir otro plato a la vez'**
  String get anadirOtroPlato;

  /// No description provided for @leyendoPaso.
  ///
  /// In es, this message translates to:
  /// **'Leyendo el paso…'**
  String get leyendoPaso;

  /// No description provided for @lecturaPausada.
  ///
  /// In es, this message translates to:
  /// **'Lectura en pausa'**
  String get lecturaPausada;

  /// No description provided for @pausarLectura.
  ///
  /// In es, this message translates to:
  /// **'Pausar la lectura'**
  String get pausarLectura;

  /// No description provided for @seguirLeyendo.
  ///
  /// In es, this message translates to:
  /// **'Seguir leyendo'**
  String get seguirLeyendo;

  /// No description provided for @miFotoPasoAyuda.
  ///
  /// In es, this message translates to:
  /// **'¿Quieres ver cómo te queda a ti? Pon tu foto de este paso: la próxima vez se enseñará aquí, en vez de la de serie.'**
  String get miFotoPasoAyuda;

  /// No description provided for @sinFotoPasoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Este paso no tiene foto de serie acorde. Si quieres, pon la tuya y la verás aquí la próxima vez.'**
  String get sinFotoPasoAyuda;

  /// No description provided for @anadirPlato.
  ///
  /// In es, this message translates to:
  /// **'Añadir un plato'**
  String get anadirPlato;

  /// No description provided for @anadirPlatoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Elige un plato del recetario y apúntalo para ahora, sin pasar por las tres ideas.'**
  String get anadirPlatoDetalle;

  /// No description provided for @menuTitulo.
  ///
  /// In es, this message translates to:
  /// **'Menú de la semana'**
  String get menuTitulo;

  /// No description provided for @menuDetalle.
  ///
  /// In es, this message translates to:
  /// **'La app propone el menú con el patrón que elijas. Puedes ir a un día concreto, cambiar un plato o saltarte un día o un plato sin castigo: el resto del menú no se rompe.'**
  String get menuDetalle;

  /// No description provided for @menuPatron.
  ///
  /// In es, this message translates to:
  /// **'Patrón del menú'**
  String get menuPatron;

  /// No description provided for @menuPatronFuente.
  ///
  /// In es, this message translates to:
  /// **'Respaldo: {fuente}'**
  String menuPatronFuente(String fuente);

  /// No description provided for @menuSemana.
  ///
  /// In es, this message translates to:
  /// **'Semana'**
  String get menuSemana;

  /// No description provided for @menuMes.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get menuMes;

  /// No description provided for @menuDia.
  ///
  /// In es, this message translates to:
  /// **'Día'**
  String get menuDia;

  /// No description provided for @menuProponer.
  ///
  /// In es, this message translates to:
  /// **'Proponer menú'**
  String get menuProponer;

  /// No description provided for @menuRegenerar.
  ///
  /// In es, this message translates to:
  /// **'Volver a proponer'**
  String get menuRegenerar;

  /// No description provided for @menuSaltarDia.
  ///
  /// In es, this message translates to:
  /// **'Saltarme este día'**
  String get menuSaltarDia;

  /// No description provided for @menuSaltarPlato.
  ///
  /// In es, this message translates to:
  /// **'Saltarme este plato'**
  String get menuSaltarPlato;

  /// No description provided for @menuSaltado.
  ///
  /// In es, this message translates to:
  /// **'Saltado, sin castigo. El resto del menú sigue igual.'**
  String get menuSaltado;

  /// No description provided for @menuDeshacerSalto.
  ///
  /// In es, this message translates to:
  /// **'Ya no me lo salto'**
  String get menuDeshacerSalto;

  /// No description provided for @menuSinPlato.
  ///
  /// In es, this message translates to:
  /// **'Sin plato que encaje según lo apuntado. Prueba otro patrón o revisa alergias y restricciones.'**
  String get menuSinPlato;

  /// No description provided for @menuCambiarPlato.
  ///
  /// In es, this message translates to:
  /// **'Cambiar este plato'**
  String get menuCambiarPlato;

  /// No description provided for @menuIrAlDia.
  ///
  /// In es, this message translates to:
  /// **'Ir a este día'**
  String get menuIrAlDia;

  /// No description provided for @menuHoy.
  ///
  /// In es, this message translates to:
  /// **'Hoy en el menú'**
  String get menuHoy;

  /// No description provided for @menuRestriccionesTitulo.
  ///
  /// In es, this message translates to:
  /// **'Restricciones, aparte del patrón'**
  String get menuRestriccionesTitulo;

  /// No description provided for @menuRestriccionesDetalle.
  ///
  /// In es, this message translates to:
  /// **'«Sin cerdo» y «sin gluten» no son patrones: son restricciones de una persona. Se marcan en su ficha y la app las aplica en los filtros, en las ideas y en el menú, según los ingredientes apuntados en cada receta. Revisa siempre la etiqueta de cada producto.'**
  String get menuRestriccionesDetalle;

  /// No description provided for @menuSeguridad.
  ///
  /// In es, this message translates to:
  /// **'Según los ingredientes apuntados en cada receta y las alergias y restricciones de tu familia. Revisa siempre la etiqueta de cada producto: un ingrediente puede cambiar según la marca.'**
  String get menuSeguridad;

  /// No description provided for @aparteTitulo.
  ///
  /// In es, this message translates to:
  /// **'Y para {nombre}, un plato aparte'**
  String aparteTitulo(String nombre);

  /// No description provided for @aparteDetalle.
  ///
  /// In es, this message translates to:
  /// **'La recomendación de arriba es la común para el resto de la familia. A {nombre} no le encaja según lo apuntado, así que este plato es solo para {nombre}, seguro según los ingredientes apuntados y lo que tienes marcado de {nombre}.'**
  String aparteDetalle(String nombre);

  /// No description provided for @aparteCocinar.
  ///
  /// In es, this message translates to:
  /// **'Cocinar el aparte'**
  String get aparteCocinar;

  /// No description provided for @queComisteisTitulo.
  ///
  /// In es, this message translates to:
  /// **'Ayer no apuntaste nada. ¿Qué comisteis?'**
  String get queComisteisTitulo;

  /// No description provided for @queComisteisDetalle.
  ///
  /// In es, this message translates to:
  /// **'Cuéntalo y la app aprende la rotación sin suponer que seguiste su recomendación. No te pregunta si gustó antes de probarlo: solo qué fue.'**
  String get queComisteisDetalle;

  /// No description provided for @queComisteisReceta.
  ///
  /// In es, this message translates to:
  /// **'Una receta de la app'**
  String get queComisteisReceta;

  /// No description provided for @queComisteisOtra.
  ///
  /// In es, this message translates to:
  /// **'Otra cosa'**
  String get queComisteisOtra;

  /// No description provided for @queComisteisFuera.
  ///
  /// In es, this message translates to:
  /// **'Fuera de casa'**
  String get queComisteisFuera;

  /// No description provided for @queComisteisOtraHint.
  ///
  /// In es, this message translates to:
  /// **'Qué fue, en pocas palabras'**
  String get queComisteisOtraHint;

  /// No description provided for @queComisteisGuardar.
  ///
  /// In es, this message translates to:
  /// **'Apuntarlo'**
  String get queComisteisGuardar;

  /// No description provided for @queComisteisAhoraNo.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get queComisteisAhoraNo;

  /// No description provided for @queComisteisGracias.
  ///
  /// In es, this message translates to:
  /// **'Apuntado. La rotación lo tendrá en cuenta.'**
  String get queComisteisGracias;

  /// No description provided for @recordatorioCocinarDetalle.
  ///
  /// In es, this message translates to:
  /// **'A la hora de cocinar te avisa y, al tocar el aviso, puedes añadir un plato en ese momento. Solo suena si lo activas aquí y das permiso; ningún aviso más.'**
  String get recordatorioCocinarDetalle;

  /// No description provided for @aliasTambien.
  ///
  /// In es, this message translates to:
  /// **'También se conoce como: {alias}'**
  String aliasTambien(String alias);
}

class _TextosDelegate extends LocalizationsDelegate<Textos> {
  const _TextosDelegate();

  @override
  Future<Textos> load(Locale locale) {
    return SynchronousFuture<Textos>(lookupTextos(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es'].contains(locale.languageCode);

  @override
  bool shouldReload(_TextosDelegate old) => false;
}

Textos lookupTextos(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return TextosEs();
  }

  throw FlutterError(
    'Textos.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
