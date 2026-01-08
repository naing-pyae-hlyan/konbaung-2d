// Public wrapper that delegates to a platform-specific implementation
// (mobile uses flutter_local_notifications; web uses the browser Notification API).

import 'local_notification_service_stub.dart'
    if (dart.library.io) 'local_notification_service_mobile.dart'
    as impl;

class LocalNotificationService {
  LocalNotificationService._();

  static Future<void> initialize({Function(String?)? onSelectNotification}) =>
      impl.LocalNotificationServiceImpl.initialize(
        onSelectNotification: onSelectNotification,
      );

  static Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
    int id = 0,
  }) => impl.LocalNotificationServiceImpl.showNotification(
    title: title,
    body: body,
    payload: payload,
    id: id,
  );
}
