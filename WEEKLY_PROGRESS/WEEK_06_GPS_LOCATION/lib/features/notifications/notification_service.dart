import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static const _channelId = 'campus_event_alerts';
  static const _channelName = 'Campus Event Alerts';
  static const _channelDescription =
      'Notifications created from the CampusEvent Finance app.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  int _nextNotificationId = 1;

  String get deliveryTargetLabel =>
      kIsWeb ? 'Chrome browser notifications' : 'Android system notifications';

  Future<void> initialize() async {
    if (_initialized) return;
    if (kIsWeb && !WebFlutterLocalNotificationsPlugin.isSupported) {
      throw Exception('This browser does not support web notifications.');
    }

    final initialized = await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    if (initialized != true) {
      throw Exception('The notification plugin could not be initialized.');
    }

    if (!kIsWeb) {
      if (defaultTargetPlatform != TargetPlatform.android) {
        throw Exception('Notifications are configured for Chrome and Android.');
      }
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidPlugin == null) {
        throw Exception('The Android notification service is unavailable.');
      }
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.high,
        ),
      );
    }

    _initialized = true;
  }

  Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    if (!_initialized) {
      throw Exception('The notification service is not ready yet.');
    }

    if (kIsWeb) {
      final webPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            WebFlutterLocalNotificationsPlugin
          >();
      if (webPlugin == null) {
        throw Exception('The browser notification service is unavailable.');
      }
      if (webPlugin.permissionStatus != WebNotificationPermission.granted) {
        await webPlugin.requestNotificationsPermission();
      }
      if (webPlugin.permissionStatus != WebNotificationPermission.granted) {
        throw Exception(
          'Browser notification permission was not granted. '
          'Check this site’s notification settings in Chrome.',
        );
      }
    } else {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidPlugin == null) {
        throw Exception('The Android notification service is unavailable.');
      }
      final granted = await androidPlugin.requestNotificationsPermission();
      if (granted == false) {
        throw Exception(
          'Android notification permission was not granted. '
          'Enable notifications in system settings to continue.',
        );
      }
    }

    await _plugin.show(
      id: _nextNotificationId++,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        web: WebNotificationDetails(requireInteraction: true),
      ),
    );
  }
}
