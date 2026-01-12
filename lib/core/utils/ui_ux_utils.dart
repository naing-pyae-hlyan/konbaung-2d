import 'package:shwebo2d_v2/core_exp.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:version/version.dart';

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
      context.pushAndRemoveUntil(
        LoginScreen(phone: phone, password: password),
        rootNavigator: true,
      );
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
  static bool checkIfIsEvening() => MyDateUtils.checkIfIsEvening();

  static bool liveIsAlive() =>
      MyDateUtils.checkTime(
        start: (9 * 3600) + (1 * 60) + 0,
        end: (12 * 3600) + (1 * 60) + 1,
      ) ||
      MyDateUtils.checkTime(
        start: (14 * 3600) + (1 * 60) + 0,
        end: (16 * 3600) + (30 * 60) + 1,
      );

  static Future<void> openPhone(
    BuildContext context, {
    required String? phone,
  }) async {
    if (phone?.isEmpty == true) return;
    if (await canLaunchUrlString("tel:$phone")) {
      await launchUrlString("tel:$phone");
    } else {
      if (context.mounted) {
        MyAlertDialog.showErrorDialog(context, err: "ခေါ်ဆို၍ မရနိုင်ပါ။");
      }
    }
  }

  static Future<void> openViber(
    BuildContext context, {
    required String? viber,
  }) async {
    if (viber?.isEmpty == true) return;

    if (await canLaunchUrlString('viber://chat?number=$viber')) {
      await launchUrlString(
        'viber://chat?number=$viber',
        mode: LaunchMode.externalApplication,
      );
    } else {
      if (context.mounted) {
        MyAlertDialog.showErrorDialog(context, err: "Viber ဖွင့်၍မရပါ။");
      }
    }
  }

  static Future<void> openMessenger(
    BuildContext context, {
    required String? messenger,
  }) async {
    if (messenger?.isEmpty == true) return;

    if (await canLaunchUrlString("$messenger")) {
      await launchUrlString(
        '$messenger',
        mode: LaunchMode.externalNonBrowserApplication,
      );
    } else {
      if (context.mounted) {
        MyAlertDialog.showErrorDialog(context, err: "Messenger ဖွင့်၍မရပါ။");
      }
    }
  }


  static Future<void> openTelegram(
    BuildContext context, {
    required String? messenger,
  }) async {
    if (messenger?.isEmpty == true) return;

    if (await canLaunchUrlString("$messenger")) {
      await launchUrlString(
        '$messenger',
        mode: LaunchMode.externalNonBrowserApplication,
      );
    } else {
      if (context.mounted) {
        MyAlertDialog.showErrorDialog(context, err: "Telegram ဖွင့်၍မရပါ။");
      }
    }
  }

  static Future<void> updatePlayStore(BuildContext context) async {
    final url =
        "https://play.google.com/store/apps/details?id=site.ibetmm.shwebo2d";

    if (await canLaunchUrlString(url)) {
      await launchUrlString(url, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        MyAlertDialog.showErrorDialog(context, err: "Can not update");
      }
    }
  }

  static Future<void> checkAndVersionUpdate(
    BuildContext context, {
    required String? latestVersion,
    bool showToast = true,
  }) async {
    if (!CommonUtils.isNativeAndroid) return;

    String v = await PackageInfoUtils.appVersion;
    if (v.isEmpty) v = "10.0.0";
    Version current = Version.parse(v);
    Version latest = Version.parse(latestVersion ?? ("0.0.0"));
    if (context.mounted && latest > current) {
      VersionUpdateDialog.show(context, version: latestVersion);
    } else if (showToast) {
      ToastServices.show(
        "No need to update, you are using latest version $current",
        backgroundColor: blueBackgroundColor,
        textColor: Colors.black87,
      );
    }
  }
}
