import 'package:shared_preferences/shared_preferences.dart';
import 'package:shwebo2d_v2/core_exp.dart';

const PHONE = 'phone';
const PASSWORD = 'password';
const ACCESS_TOKEN = 'access_token';
const FCM_TOKEN = 'fcm_token';
const LOCALE = 'locale';
const MAIN_LAYOUT_ONBOARDING_COMPLETED = 'main_layout_onboarding_completed';
const TERMS_ACCEPTED = 'terms_accepted';

class SpServices {
  static Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  static Future setString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  static Future<int?> getInt(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(key);
  }

  static Future setInt(String key, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, value);
  }

  static Future<bool> getBool(String key, {bool defaultValue = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final res = prefs.getBool(key);

    if (res != null) {
      return res;
    }
    return defaultValue;
  }

  static Future setBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  static Future<void> removeKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  static Future setUserCredentials({
    required String phone,
    required String password,
    required String token,
  }) async {
    await setString(PHONE, phone);
    await setString(PASSWORD, password);
    await setString(ACCESS_TOKEN, token);
    printDebugLog(tag: 'User Credentials', log: 'Saved');
  }

  static Future<void> setFCMToken(String? fcmToken) async {
    await setString(FCM_TOKEN, fcmToken ?? '');
  }

  static Future<void> setLocale(String locale) async {
    await setString(LOCALE, locale);
  }

  static Future<String?> get token async => await getString(ACCESS_TOKEN);

  static Future<String?> get fcmToken async => await getString(FCM_TOKEN);

  static Future<String?> get phone async => await getString(PHONE);

  static Future<String?> get password async => await getString(PASSWORD);

  static Future<String?> get locale async => await getString(LOCALE);

  static Future<bool> isMainLayoutOnboardingCompleted() async {
    return await getBool(MAIN_LAYOUT_ONBOARDING_COMPLETED);
  }

  static Future<void> setMainLayoutOnboardingCompleted(bool value) async {
    await setBool(MAIN_LAYOUT_ONBOARDING_COMPLETED, value);
  }

  static Future<bool> isTermsAccepted() async {
    return await getBool(TERMS_ACCEPTED);
  }

  static Future<void> setTermsAccepted(bool value) async {
    await setBool(TERMS_ACCEPTED, value);
  }

  static Future clearSharePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    printDebugLog(tag: 'User Credentials', log: 'Cleared');
  }
}
