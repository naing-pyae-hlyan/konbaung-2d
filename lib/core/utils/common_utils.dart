import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_api_availability/google_api_availability.dart';

void doAfterBuild(Function() callback) async {
  await Future.delayed(Duration.zero, callback);
}

class CommonUtils {
  static bool? _cachedAndroidGmsSupport;

  static bool get isAndroid => defaultTargetPlatform == TargetPlatform.android;

  static bool get isNativeAndroid => !kIsWeb && isAndroid;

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

  static String starWithLast7String(String? str) {
    if (str == null || str.length < 5) return '';
    return '*******${str.substring(str.length - 4)}';
  }

  static String parsePhone(String phone) {
    if (phone.startsWith('0')) {
      if (phone[1] == '9') {
        return phone;
      } else {
        return phone.replaceRange(0, 1, '09');
      }
    } else if (phone.startsWith('9') && phone.length > 9) {
      return "0$phone";
    } else {
      return "09$phone";
    }
  }
}

bool searchContainName(String? name, String? query) {
  if (name == null || query == null) return true;

  return name.toUpperCase().replaceAll(' ', '').contains(query.toUpperCase());
}

bool containSameValueAtString(String str) {
  final seen = <String>{};
  for (final char in str.characters) {
    if (!seen.add(char)) {
      // .add(char) က value ရှိပြီးသားဆိုရင် false ပြန်တယ်
      return true;
    }
  }
  return false;

  List temp = [];
  for (String char in str.characters) {
    if (temp.contains(char)) {
      return true;
    } else {
      temp.add(char);
    }
  }
  return false;
}

String parseString(dynamic str) {
  if (str == null) return '';

  return str.toString();
}

int parseInt(dynamic str) {
  if (str == null) return 0;

  if (str is double) return str.toInt();

  if (str is int) return str;

  return int.tryParse(str.toString()) == null ? 0 : int.parse(str.toString());
}

Color parseHexToColor(dynamic hex) {
  if (hex == null) return Colors.white;

  return int.tryParse('$hex') == null ? Colors.white : Color(int.parse('$hex'));
}
