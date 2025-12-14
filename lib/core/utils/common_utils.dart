import 'package:flutter/foundation.dart';
import 'package:google_api_availability/google_api_availability.dart';

void doAfterBuild(Function() callback) async {
  await Future.delayed(Duration.zero, callback);
}

class CommonUtils {
  static bool? _cachedAndroidGmsSupport;

  /// Returns true if running on Android and the device does NOT support
  /// Google Mobile Services (i.e., Google Play Services unavailable).
  ///
  /// This is useful to skip Firebase Messaging checks on devices (e.g., some
  /// Huawei phones) that don't support GMS.
  static Future<bool> get isAndroidAndDoesNotSupportGMS async {
    if (kIsWeb) return false;
    if (!defaultTargetPlatform.toString().toLowerCase().contains('android')) {
      return false;
    }

    if (_cachedAndroidGmsSupport != null) return _cachedAndroidGmsSupport!;

    try {
      final availability = await GoogleApiAvailability.instance
          .checkGooglePlayServicesAvailability();
      final supports = availability == GooglePlayServicesAvailability.success;
      _cachedAndroidGmsSupport = !supports;
      return _cachedAndroidGmsSupport!;
    } catch (_) {
      // On error, assume GMS unavailable to be safe.
      _cachedAndroidGmsSupport = true;
      return true;
    }
  }
}
