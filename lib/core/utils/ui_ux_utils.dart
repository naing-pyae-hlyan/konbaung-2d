import 'package:shwebo2d_v2/core/utils/contact_link_utils.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:url_launcher/url_launcher.dart';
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

    await SpServices.setTermsAccepted(false);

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
      context.pushAndRemoveUntil(const SplashScreen(requiredBootstrap: false));
    }
  }

  static bool liveIsAlive() =>
      MyDateUtils.checkTime(
        start: (9 * 3600) + (1 * 60) + 0,
        end: (12 * 3600) + (1 * 60) + 1,
      ) ||
      MyDateUtils.checkTime(
        start: (14 * 3600) + (1 * 60) + 0,
        end: (16 * 3600) + (30 * 60) + 1,
      );

  static bool _isWebLaunchable(Uri uri) {
    return uri.scheme == 'http' ||
        uri.scheme == 'https' ||
        uri.scheme == 'tel' ||
        uri.scheme == 'mailto';
  }

  static Future<bool> _tryLaunchUri(Uri uri) async {
    if (kIsWeb && !_isWebLaunchable(uri)) {
      return false;
    }

    try {
      return await launchUrl(
        uri,
        mode: kIsWeb
            ? LaunchMode.platformDefault
            : LaunchMode.externalApplication,
        webOnlyWindowName: kIsWeb ? '_blank' : null,
      );
    } catch (e) {
      printDebugLog(tag: 'launchUrl', log: 'Failed to open $uri: $e');
      return false;
    }
  }

  static Future<void> launchWithFallbacks(
    BuildContext context, {
    required List<Uri> uris,
    required String errorMessage,
  }) async {
    for (final uri in uris) {
      if (await _tryLaunchUri(uri)) {
        return;
      }
    }

    if (context.mounted) {
      MyAlertDialog.showErrorDialog(context, err: errorMessage);
    }
  }

  static Future<void> openPhone(
    BuildContext context, {
    required String? phone,
  }) async {
    if (ContactLinkUtils.normalizePhone(phone).isEmpty) return;

    await launchWithFallbacks(
      context,
      uris: [ContactLinkUtils.phoneDialUri(phone)],
      errorMessage: 'ခေါ်ဆို၍ မရနိုင်ပါ။',
    );
  }

  static Future<void> openViber(
    BuildContext context, {
    required String? viber,
  }) async {
    final uris = ContactLinkUtils.viberUris(viber);
    if (uris.isEmpty) return;

    await launchWithFallbacks(
      context,
      uris: uris,
      errorMessage: 'Viber ဖွင့်ရန် မရနိုင်ပါ။',
    );
  }

  static Future<void> openMessenger(
    BuildContext context, {
    required String? messenger,
  }) async {
    if (messenger?.trim().isEmpty != false) return;

    await launchWithFallbacks(
      context,
      uris: [ContactLinkUtils.messengerUri(messenger)],
      errorMessage: 'Messenger ဖွင့်ရန် မရနိုင်ပါ။',
    );
  }

  static Future<void> openTelegram(
    BuildContext context, {
    required String? telegram,
  }) async {
    if (telegram?.trim().isEmpty != false) return;

    await launchWithFallbacks(
      context,
      uris: ContactLinkUtils.telegramUris(telegram, includeAppScheme: !kIsWeb),
      errorMessage: 'Telegram ဖွင့်ရန် မရနိုင်ပါ။',
    );
  }

  static Future<void> updatePlayStore(BuildContext context) async {
    final uri = Uri.parse(
      'https://play.google.com/store/apps/details?id=com.konbaung.app2d',
    );

    if (!await _tryLaunchUri(uri) && context.mounted) {
      MyAlertDialog.showErrorDialog(context, err: 'Can not update');
    }
  }

  static Future<void> checkAndVersionUpdate(
    BuildContext context, {
    required String? latestVersion,
    bool showToast = true,
    bool showResultDialog = false,
  }) async {
    if (!CommonUtils.isNativeAndroid) {
      if (showResultDialog) {
        _showVersionResult(
          context,
          'App ဗားရှင်း စစ်ဆေးခြင်း',
          'ဗားရှင်းအသစ်ကို Android ဖုန်းတွင် စစ်ဆေးနိုင်ပါသည်။',
        );
      }
      return;
    }

    final installed = await PackageInfoUtils.appVersion;
    if (!context.mounted) return;
    Version current;
    Version latest;
    try {
      if (showResultDialog &&
          (installed.isEmpty || latestVersion?.trim().isNotEmpty != true)) {
        throw const FormatException();
      }
      current = Version.parse(installed.isEmpty ? '10.0.0' : installed);
      latest = Version.parse(latestVersion ?? '0.0.0');
    } on FormatException {
      if (showResultDialog) {
        _showVersionResult(
          context,
          'ဗားရှင်း စစ်ဆေး၍မရပါ',
          'ဗားရှင်းအချက်အလက် မရရှိသေးပါ။ နောက်မှ ပြန်စမ်းကြည့်ပါ။',
        );
      }
      return;
    }

    if (!context.mounted) return;
    if (latest > current) {
      VersionUpdateDialog.show(context, version: latestVersion);
    } else if (showResultDialog) {
      _showVersionResult(
        context,
        'နောက်ဆုံးဗားရှင်း သုံးနေပါသည်',
        'လက်ရှိ ဗားရှင်း v$installed ကို အသုံးပြုနေပါသည်။',
      );
    } else if (showToast) {
      ToastServices.show(
        "No need to update, you are using latest version $current",
        backgroundColor: blueBackgroundColor,
        textColor: Colors.white,
      );
    }
  }

  static void _showVersionResult(
    BuildContext context,
    String title,
    String message,
  ) {
    showDialog<void>(
      context: context,
      builder: (context) => Theme(
        data: AppTheme.mainTab,
        child: AlertDialog(
          scrollable: true,
          title: headerText(
            title,
            fontSize: AppFontSize.heading,
            fontFamily: AppTheme.fontFamily,
            maxLine: null,
            textScaler: null,
          ),
          content: normalText(
            message,
            fontSize: AppFontSize.body,
            fontFamily: AppTheme.fontFamily,
            maxLine: null,
            textScaler: null,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: normalText(
                'ပိတ်မည်',
                fontSize: AppFontSize.label,
                textColor: primaryColor,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
