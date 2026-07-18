import 'package:firebase_core/firebase_core.dart';
import 'package:shwebo2d_v2/core/services/local_notification_service.dart';
import 'package:shwebo2d_v2/core/services/log_services.dart';
import 'package:shwebo2d_v2/core/services/notification_services.dart';
import 'package:shwebo2d_v2/core/utils/fcm_utils.dart';
import 'package:shwebo2d_v2/firebase_options.dart';

/// Deferred startup work that used to block [runApp] (Firebase / FCM / local
/// notifications). Kept idempotent so Splash can await it safely.
class AppBootstrap {
  AppBootstrap._();

  static Future<void>? _future;
  static bool _completed = false;

  static bool get isCompleted => _completed;

  /// Runs once. Never throws to callers — offline / Firebase failures are logged.
  static Future<void> ensureInitialized() {
    return _future ??= _initialize();
  }

  static Future<void> _initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      ).timeout(const Duration(seconds: 8));
    } catch (e) {
      printDebugLog(tag: 'AppBootstrap', log: 'Firebase.initializeApp: $e');
    }

    try {
      await LocalNotificationService.initialize(
        onSelectNotification: onSelectNotification,
      ).timeout(const Duration(seconds: 5));
    } catch (e) {
      printDebugLog(tag: 'AppBootstrap', log: 'LocalNotificationService: $e');
    }

    try {
      await FCMUtils.configure().timeout(const Duration(seconds: 5));
    } catch (e) {
      printDebugLog(tag: 'AppBootstrap', log: 'FCMUtils.configure: $e');
    }

    _completed = true;
  }
}
