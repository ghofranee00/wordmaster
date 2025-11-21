import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:html' as html; // uniquement pour Web

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // 🔹 Initialisation Android
  static Future<void> init() async {
    if (!kIsWeb) {
      const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

      const InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);

      await _notificationsPlugin.initialize(initializationSettings);
    }
  }

  // 🔹 Afficher une notification
  static Future<void> showNotification(String title, String body) async {
    if (kIsWeb) {
      // Notifications Web
      if (html.Notification.supported) {
        html.Notification.requestPermission().then((permission) {
          if (permission == "granted") {
            html.Notification(title, body: body);
          }
        });
      }
    } else {
      // Notifications Android/iOS
      await _notificationsPlugin.show(
        0,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'flashcards_channel',
            'Flashcards Notifications',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
      );
    }
  }
}
