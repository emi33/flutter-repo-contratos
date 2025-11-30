import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Clase utilitaria Singleton para manejar las notificaciones locales del dispositivo.
class LocalNotificationsUtils {
  static final LocalNotificationsUtils _instance = LocalNotificationsUtils._internal();
  factory LocalNotificationsUtils() => _instance;

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  LocalNotificationsUtils._internal();

  /// Inicializa el plugin de notificaciones. Debe llamarse al inicio de la app.
  Future<void> init() async {
    print("[LocalNotificationsUtils] Inicializando...");
    // Configuración para Android
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher'); // Usa el ícono de la app

    // Configuración para iOS (básica)
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _flutterLocalNotificationsPlugin.initialize(initializationSettings);
    print("[LocalNotificationsUtils] Inicialización completa.");
  }

  /// Muestra una notificación local simple.
  Future<void> showNotification(String title, String body) async {
    print("[LocalNotificationsUtils] Mostrando notificación: '$title'");
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'one_internet_channel_id', // ID único del canal
      'Notificaciones Generales', // Nombre del canal para el usuario
      channelDescription: 'Notificaciones importantes sobre tu cuenta y servicios.',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
    await _flutterLocalNotificationsPlugin.show(0, title, body, platformChannelSpecifics);
  }
}