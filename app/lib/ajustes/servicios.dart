import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timezone/data/latest.dart' as tz_datos;
import 'package:timezone/timezone.dart' as tz;

import 'plan_avisos.dart';

/// Ficheros de copia: compartir y elegir (Drive, correo, Archivos…).
abstract interface class Archivos {
  /// Ofrece el fichero de copia con la hoja de compartir del sistema.
  ///
  /// Args:
  ///   nombre: nombre del fichero (`.json`).
  ///   contenido: JSON de la copia.
  Future<void> compartir(String nombre, String contenido);

  /// Pide al usuario un fichero de copia.
  ///
  /// Returns:
  ///   Su contenido, o null si cancela.
  Future<String?> elegir();
}

/// Implementación con share_plus y file_picker.
class ArchivosPlataforma implements Archivos {
  /// Crea el servicio.
  const ArchivosPlataforma();

  @override
  Future<void> compartir(String nombre, String contenido) async {
    final carpeta = await getTemporaryDirectory();
    final fichero = File('${carpeta.path}/$nombre');
    await fichero.writeAsString(contenido, flush: true);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(fichero.path, mimeType: 'application/json')]),
    );
  }

  @override
  Future<String?> elegir() async {
    final elegidos = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (elegidos.isEmpty) return null;
    return elegidos.single.xFile.readAsString();
  }
}

/// Avisos diarios locales, sin servidor.
abstract interface class Avisos {
  /// Pide permiso de notificaciones si aún no lo hay.
  ///
  /// Returns:
  ///   false si el usuario no da permiso.
  Future<bool> pedirPermiso();

  /// Programa un aviso que suena cada día a la misma hora.
  ///
  /// Si ya había uno con el mismo id, lo sustituye.
  ///
  /// Args:
  ///   aviso: id, hora y textos del aviso.
  Future<void> programar(AvisoDiario aviso);

  /// Programa un aviso que suena una sola vez.
  ///
  /// Si ya había uno con el mismo id, lo sustituye. Sin permiso de
  /// notificaciones no hace nada.
  ///
  /// Args:
  ///   id: identificador del aviso.
  ///   cuando: fecha y hora locales.
  ///   titulo: título.
  ///   cuerpo: texto.
  Future<void> programarUnaVez(
    int id,
    DateTime cuando,
    String titulo,
    String cuerpo,
  );

  /// Quita un aviso programado.
  ///
  /// Args:
  ///   id: identificador del aviso.
  Future<void> cancelar(int id);

  /// Quita todos los avisos programados por la app.
  Future<void> cancelarTodos();
}

/// Carga que llevan los avisos de comida y cena: al tocarlos se abre
/// «Ideas de hoy» para ver las ideas o añadir un plato en ese momento.
const cargaAnadirPlato = 'anadir-plato';

/// Qué hacer cuando se toca un aviso; lo fija la raíz de la app.
void Function(String carga)? alTocarAviso;

/// Implementación con flutter_local_notifications y la zona del móvil.
class AvisosLocales implements Avisos {
  /// Crea el servicio.
  AvisosLocales();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _listo = false;

  Future<void> _preparar() async {
    if (_listo) return;
    tz_datos.initializeTimeZones();
    final zona = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zona.identifier));
    await _plugin.initialize(
      onDidReceiveNotificationResponse: (respuesta) {
        final carga = respuesta.payload;
        if (carga != null) alTocarAviso?.call(carga);
      },
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _listo = true;
    // Si la app se abrió tocando el aviso, se entrega esa carga ahora.
    final arranque = await _plugin.getNotificationAppLaunchDetails();
    final carga = arranque?.notificationResponse?.payload;
    if ((arranque?.didNotificationLaunchApp ?? false) && carga != null) {
      alTocarAviso?.call(carga);
    }
  }

  @override
  Future<bool> pedirPermiso() async {
    await _preparar();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    if (ios != null) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    return false;
  }

  @override
  Future<void> programar(AvisoDiario aviso) async {
    await _preparar();
    final ahora = tz.TZDateTime.now(tz.local);
    var cuando = tz.TZDateTime(
      tz.local,
      ahora.year,
      ahora.month,
      ahora.day,
      aviso.hora.hora,
      aviso.hora.minuto,
    );
    if (!cuando.isAfter(ahora)) cuando = cuando.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id: aviso.id,
      title: aviso.titulo,
      body: aviso.cuerpo,
      scheduledDate: cuando,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'avisos_diarios',
          'Avisos diarios',
          channelDescription: 'Avisos de comida, cena y los que programes',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      // Solo los avisos de comida (1) y cena (2) abren «añadir un plato»;
      // los avisos con nombre no llevan a ningún sitio.
      payload: aviso.id <= 2 ? cargaAnadirPlato : null,
    );
  }

  @override
  Future<void> programarUnaVez(
    int id,
    DateTime cuando,
    String titulo,
    String cuerpo,
  ) async {
    await _preparar();
    await _plugin.zonedSchedule(
      id: id,
      title: titulo,
      body: cuerpo,
      scheduledDate: tz.TZDateTime.from(cuando, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'avisos_puntuales',
          'Después de cocinar',
          channelDescription: 'Pregunta qué tal salió un plato',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancelar(int id) async {
    await _preparar();
    await _plugin.cancel(id: id);
  }

  @override
  Future<void> cancelarTodos() async {
    await _preparar();
    await _plugin.cancelAll();
  }
}

/// Ficheros de copia; las pruebas lo sustituyen.
final archivosProvider = Provider<Archivos>(
  (ref) => const ArchivosPlataforma(),
);

/// Avisos locales; las pruebas lo sustituyen.
final avisosProvider = Provider<Avisos>((ref) => AvisosLocales());
