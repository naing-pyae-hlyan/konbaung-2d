// Fallback stub for platforms that neither have dart:io nor dart:html
class LocalNotificationServiceImpl {
  LocalNotificationServiceImpl._();

  static Future<void> initialize({
    Function(String?)? onSelectNotification,
  }) async {}

  static Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
    int id = 0,
  }) async {}
}
