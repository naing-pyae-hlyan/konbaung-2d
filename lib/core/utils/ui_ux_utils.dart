import 'package:shwebo2d_v2/core_exp.dart';

class UiUxUtils {
  static Future<void> logOut(
    BuildContext context, {
    bool keepLoginCredentials = false,
    bool savePhone = false,
  }) async {
    String? phone;
    if (keepLoginCredentials || savePhone) {
      phone = await SpServices.phone;
    }
    String? password = keepLoginCredentials ? await SpServices.password : null;

    await SpServices.clearSharePreferences();
    if (savePhone && phone?.isNotEmpty == true) {
      await SpServices.setString(PHONE, phone ?? "");
    }
    if (keepLoginCredentials && password?.isNotEmpty == true) {
      await SpServices.setString(PASSWORD, password ?? "");
    }
    printDebugLog(tag: 'Logout', log: 'Cleared Data!');
    if (context.mounted) {
      context.pushAndRemoveUntil(LoginScreen(phone: phone, password: password));
    }
  }

  static Future<void> restartApp(BuildContext context) async {
    String? phone = await SpServices.phone;
    String? password = await SpServices.password;
    await SpServices.clearSharePreferences();
    if (phone?.isNotEmpty == true) {
      await SpServices.setString(PHONE, phone ?? "");
    }
    if (password?.isNotEmpty == true) {
      await SpServices.setString(PASSWORD, password ?? "");
    }
    printDebugLog(
      tag: 'Restart App',
      log: 'Cleared Data! & Saved Phone & Password.',
    );
    if (context.mounted) {
      context.pushAndRemoveUntil(const SplashScreen());
    }
  }

  static bool checkIfIsMorning() => MyDateUtils.checkIfIsMorning();
}
