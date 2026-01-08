import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/core/services/local_notification_service.dart';

class NotificationHelper {
  static void configure() {
    FCMUtils.listenFCMMessage(
      onInitialMessage: (m) => _handleNotification(
        remoteMessage: m,
        isLocalNotification: false,
        fromOnBackground: true,
      ),
      onMessage: (m) =>
          _handleNotification(remoteMessage: m, isLocalNotification: true),
      onMessageOpenedApp: (m) => _handleNotification(
        remoteMessage: m,
        isLocalNotification: false,
        fromOnBackground: true,
      ),
    );
  }
}

Future<void> _handleNotification({
  required RemoteMessage remoteMessage,
  required bool isLocalNotification,
  bool? fromOnBackground,
}) async {
  printDebugLog(
    tag: '_handleNotification',
    log:
        'isLocalNotification: $isLocalNotification'
        '\nfromOnBackground: $fromOnBackground'
        '\nremoteMessage: ${remoteMessage.toMap()}',
  );

  if (isLocalNotification) {
    await _showLocalNotification(remoteMessage);
  }

  handleNotificationData(remoteMessage, clicked: fromOnBackground ?? false);
}

Future<void> _showLocalNotification(RemoteMessage remoteMessage) async {
  printDebugLog(tag: '_showLocalNotification', log: 'called');

  var title =
      remoteMessage.notification == null ||
          remoteMessage.notification!.title == null
      ? ''
      : HtmlUtils.parseString(remoteMessage.notification!.title!);

  var body =
      remoteMessage.notification == null ||
          remoteMessage.notification!.body == null
      ? ''
      : HtmlUtils.parseString(remoteMessage.notification!.body!);

  // Fallback to data payload fields if notification fields are empty
  title = title.isNotEmpty ? title : (remoteMessage.data['title'] ?? '');
  body = body.isNotEmpty ? body : (remoteMessage.data['body'] ?? '');

  final payLoad = jsonEncode(remoteMessage.data);

  // Post an OS-level notification so it also appears in the phone's
  // notification center (Android notification shade / iOS notification center).
  try {
    await LocalNotificationService.showNotification(
      title: title.isNotEmpty ? title : 'Notification',
      body: body,
      payload: payLoad,
    );
  } catch (e) {
    printDebugLog(
      tag: '_showLocalNotification',
      log: 'Error showing OS notification: $e',
    );
    if (navigatorKey.currentContext == null) return;
    MyLocalNotificaton.show(
      navigatorKey.currentContext!,
      title: title,
      message: body,
      onTap: () => onSelectNotification(payLoad),
    );
  }
}

Future<void> onSelectNotification(String? payload) async {
  printDebugLog(tag: 'onSelectNotification', log: 'Payload: $payload');

  if (payload == null) return;

  handleNotificationData(
    RemoteMessage(data: jsonDecode(payload)),
    clicked: true,
  );
}

void handleNotificationData(
  final RemoteMessage remoteMessage, {
  required final bool clicked,
}) async {
  printDebugLog(
    tag: "handleNotificationData()",
    log:
        'remoteMessage: ${remoteMessage.data}'
        '\nclicked: $clicked',
  );

  if (navigatorKey.currentContext == null) return;
  await navigatorKey.currentContext?.read<AuthCubit>().profile();
}
