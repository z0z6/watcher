import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'platform.dart';

/// Powiadomienia systemowe. Android: kanał "alerts". Linux: powiadomienia przez D-Bus (libnotify).
/// Windows: wtyczka w tej wersji nie obsługuje Windows - zostają banery w aplikacji.
class Notifier {
  static final _p = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static Future<void> init({bool askPermission = false}) async {
    try {
      if (!_ready) {
        // Bez ustawień dla Linuksa wtyczka rzuca ArgumentError już przy starcie - aplikacja desktopowa by nie ruszyła.
        await _p.initialize(const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          linux: LinuxInitializationSettings(defaultActionName: 'Otwórz'),
        ));
        _ready = true;
      }
      if (askPermission && isAndroid) {
        await _p
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      }
    } catch (_) {
      // brak usługi powiadomień (np. Linux bez demona powiadomień) nie może zatrzymać aplikacji
    }
  }

  static Future<void> show(int id, String title, String body) async {
    if (!_ready) return;
    try {
      await _p.show(
        id, title, body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'alerts', 'Alerty',
            channelDescription: 'Zdarzenia spełniające Twoje kryteria',
            importance: Importance.high, priority: Priority.high,
          ),
          linux: LinuxNotificationDetails(urgency: LinuxNotificationUrgency.critical),
        ),
      );
    } catch (_) {}
  }
}
