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

  static String takeFirstName(String? name) {
    if (name == null || name.trim().isEmpty) return "";

    final trimmedName = name.trim();
    final originalLength = trimmedName.length;

    // RegExp ရှင်းလင်းချက်:
    // ^              -> စာကြောင်းရဲ့ အစ
    // (u|daw|mg|ma|ko)? -> u, daw, mg, ko တစ်ခုခု ပါရင် ဖမ်းမယ် (မပါလည်း ရတယ်)
    // \s* -> Space ပါရင်လည်း ဖမ်းမယ်၊ မပါလည်း ရတယ်
    // (.*)$          -> ကျန်တဲ့ နာမည်စာလုံးတွေ အကုန်လုံးကို ဖမ်းမယ်
    final regex = RegExp(r'^(u|daw|mg|ko)?\s*(.*)$', caseSensitive: false);
    final match = regex.firstMatch(trimmedName);

    if (match == null) return "".padRight(originalLength, '*');

    final title = match.group(1); // Title (Eg. ko, U, Daw)
    final restOfName =
        match.group(2) ??
        ""; // ကျန်တဲ့ နာမည် (Eg. naing pyae hlyan သို့ naingpyaehlyan)

    // ကျန်တဲ့ နာမည်ထဲကမှ ပထမဆုံး စကားလုံးကို ယူမယ်
    final firstName = restOfName.split(" ").first;

    //
    final limitedFirstName = firstName.length > 6
        ? firstName.substring(0, 6)
        : firstName;

    String resultText;

    if (title != null && title.isNotEmpty) {
      // Title ရော နာမည်ကိုပါ အစစာလုံး အကြီးပြောင်းချင်ရင် (Optional)
      final formattedTitle =
          title[0].toUpperCase() + title.substring(1).toLowerCase();
      final formattedName =
          limitedFirstName[0].toUpperCase() +
          limitedFirstName.substring(1).toLowerCase();

      resultText = "$formattedTitle $formattedName";
    } else {
      resultText = limitedFirstName;
    }

    // မူလ Name ရဲ့ အရှည်အတိုင်း * တွေနဲ့ ဖြည့်မယ်
    // (ဥပမာ - Original က ၁၆ လုံး၊ Result က ၈ လုံးဆိုရင် နောက်ကနေ * ၈ လုံး ထပ်ဖြည့်ပေးပါလိမ့်မယ်)
    return resultText.padRight(originalLength, '*');
  }

  // static String takeFirstName(String? name) {
  //   if (name == null || name.isEmpty) return "";
  //   final trimmedName = name.trim();
  //   final firstName = trimmedName.split(" ").first;
  //   if (firstName.length > 5) {
  //     final first5Chars = firstName.substring(0, 5);
  //     return first5Chars.padRight(trimmedName.length, "*");
  //   }
  //   return firstName.padRight(trimmedName.length, '*');
  // }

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
      return true;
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

int sumInt(dynamic val1, dynamic val2) {
  return parseInt(val1) + parseInt(val2);
}

Color parseHexToColor(dynamic hex) {
  if (hex == null) return Colors.white;

  return int.tryParse('$hex') == null ? Colors.white : Color(int.parse('$hex'));
}
