import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Mobile implementation (Android / iOS) using flutter_local_notifications
class LocalNotificationServiceImpl {
  LocalNotificationServiceImpl._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _defaultChannel =
      AndroidNotificationChannel(
        'default_channel',
        'Default Notifications',
        description: 'General app notifications',
        importance: Importance.max,
      );

  static Future<void> initialize({
    Function(String?)? onSelectNotification,
  }) async {
    const androidSettings = AndroidInitializationSettings('@mipmap/launcher_icon');

    final settings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        onSelectNotification?.call(response.payload);
      },
    );

    if (Platform.isAndroid) {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(_defaultChannel);
    }
  }

  static Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
    int id = 0,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _defaultChannel.id,
      _defaultChannel.name,
      channelDescription: _defaultChannel.description,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      // Use the launcher icon resource (drawable wrapper pointing to mipmap)
   //   icon: 'launcher_icon',
      // Optionally keep a large icon if present in mipmap
   //   largeIcon: DrawableResourceAndroidBitmap('launcher_icon'),
    );

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.show(id, title, body, details, payload: payload);
  }
}
