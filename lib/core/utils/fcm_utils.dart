import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shwebo2d_v2/core_exp.dart';

bool _listenedFCMMessage = false;

class FCMUtils {
  static bool _cachedMessagingAvailableChecked = false;
  static bool _cachedMessagingAvailable = false;

  /// Scoped FCM SW path — must match `web/index.html` registration (C-WEB-002).
  /// Resolved against [Uri.base] so subdirectory deploys (e.g. `--base-href /web/`)
  /// register `/web/firebase-cloud-messaging-push-scope/...` instead of domain-root
  /// paths that redirect and fail SW registration with SecurityError.
  static String get _webFcmServiceWorkerScriptPath => Uri.base
      .resolve('firebase-cloud-messaging-push-scope/firebase-messaging-sw.js')
      .path;

  static const String _webVapidKey =
      'BMKXsb3w6gOqrefYgs9gGVjIQWZp3G-PrndcL85aHGjlAouIK1EFrTwSjU_ITbb0SFvpAm3yLxIk3Iu5tQRzGXE';

  static Future<String?> _getToken() {
    return FirebaseMessaging.instance.getToken(
      vapidKey: kIsWeb ? _webVapidKey : null,
      serviceWorkerScriptPath: kIsWeb ? _webFcmServiceWorkerScriptPath : null,
    );
  }

  static Future<bool> isMessagingAvailable() async {
    if (_cachedMessagingAvailableChecked) return _cachedMessagingAvailable;
    _cachedMessagingAvailableChecked = true;

    if (await CommonUtils.isAndroidAndDoesNotSupportGMS) {
      _cachedMessagingAvailable = false;
      return _cachedMessagingAvailable;
    }

    try {
      final token = await _getToken().timeout(const Duration(seconds: 3));
      _cachedMessagingAvailable = token != null;
    } catch (_) {
      _cachedMessagingAvailable = false;
    }

    return _cachedMessagingAvailable;
  }

  static Future<bool> checkNotificationPermission() async {
    try {
      // If device cannot support FCM (e.g., Android without Google Play
      // Services), treat messaging as unavailable and return false so callers
      // know not to attempt to configure/listen for messages.
      if (!await isMessagingAvailable()) return true;

      final settings = await FirebaseMessaging.instance
          .getNotificationSettings();

      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } catch (e) {
      printDebugLog(tag: 'checkNotificationPermission', log: 'Error: $e');

      return false;
    }
  }

  static Future<bool> requestNotificationPermission() async {
    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        sound: true,
        badge: true,
      );

      return settings.authorizationStatus == AuthorizationStatus.authorized;
    } catch (e) {
      printDebugLog(tag: 'requestNotificationPermission', log: 'Error: $e');

      return false;
    }
  }

  static Future<void> configure() async {
    /// Update the iOS foreground notification presentation options to allow heads up notifications.
    try {
      if (!kIsWeb) {
        try {
          await FirebaseMessaging.instance.subscribeToTopic("all");
        } catch (e) {
          printDebugLog(tag: 'subscribeToTopic("All")', log: 'Error: $e');
        }
      }
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
            alert: true,
            sound: true,
            badge: true,
          );
    } catch (e) {
      printDebugLog(tag: 'configure', log: 'Error: $e');
    }
  }

  static Future<bool> listenFCMMessage({
    required final Function(RemoteMessage) onInitialMessage,
    required final Function(RemoteMessage) onMessage,
    required final Function(RemoteMessage) onMessageOpenedApp,
  }) async {
    if (_listenedFCMMessage) return true;

    if (await checkNotificationPermission() == false) {
      return false;
    }

    /// Set the background messaging handler early on, as a named top-level function
    // FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    FirebaseMessaging.instance.getInitialMessage().then((
      RemoteMessage? remoteMessage,
    ) {
      printDebugLog(tag: 'listenFCMMessage', log: 'getInitialMessage()');

      if (remoteMessage == null) return;

      onInitialMessage(remoteMessage);
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage remoteMessage) {
      printDebugLog(tag: 'listenFCMMessage', log: 'onMessage()');

      onMessage(remoteMessage);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage remoteMessage) {
      printDebugLog(tag: 'listenFCMMessage', log: 'onMessageOpenedApp()');

      onMessageOpenedApp(remoteMessage);
    });

    _listenedFCMMessage = true;

    return _listenedFCMMessage;
  }

  static Future<String?> getFcmToken() async {
    if (!await isMessagingAvailable()) return null;

    return _getToken();
  }
}

/// Define a top-level named handler which background/terminated messages will call.
/// To verify things are working, check out the native platform logs.
// Future<void> firebaseMessagingBackgroundHandler(RemoteMessage remoteMessage) async {
//   await Firebase.initializeApp();
//   TODO:
// }
