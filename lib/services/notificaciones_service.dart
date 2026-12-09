import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificacionesService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> iniciar() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);
    await _plugin.initialize(settings: settings);

    // Solicitar permiso en Android 13+
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> mostrarAlertaRegistro(String codigo, String nombre) async {
    const detallesAndroid = AndroidNotificationDetails(
      'canal_inventario_ti',
      'Inventario TI',
      channelDescription: 'Notificaciones de registro en inventario local',
      importance: Importance.high,
      priority: Priority.high,
    );
    const detalles = NotificationDetails(android: detallesAndroid);

    await _plugin.show(
      id: DateTime.now().millisecond,
      title: 'Equipo registrado en inventario',
      body: '$codigo - $nombre guardado correctamente en dispositivo.',
      notificationDetails: detalles,
    );
  }
}