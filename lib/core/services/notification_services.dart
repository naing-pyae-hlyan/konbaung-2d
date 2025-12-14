import 'dart:convert';

import 'package:another_flushbar/flushbar.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shwebo2d_v2/core_exp.dart';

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

  final title =
      remoteMessage.notification == null ||
          remoteMessage.notification!.title == null
      ? ''
      : HtmlUtils.parseString(remoteMessage.notification!.title!);

  final body =
      remoteMessage.notification == null ||
          remoteMessage.notification!.body == null
      ? ''
      : HtmlUtils.parseString(remoteMessage.notification!.body!);

  final payLoad = jsonEncode(remoteMessage.data);

  if (navigatorKey.currentContext == null) return;

  Flushbar(
    onTap: (flushbar) => onSelectNotification(payLoad),
    flushbarPosition: FlushbarPosition.TOP,
    title: title,
    message: body,
    duration: const Duration(seconds: 3),
  ).show(navigatorKey.currentContext!);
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
  // TODO call profile api from AuthCubit
  // await navigatorKey.currentContext?.read<AuthCtrl>().getProfile();
}
