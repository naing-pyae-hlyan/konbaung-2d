import 'package:package_info_plus/package_info_plus.dart';

import '../services/log_services.dart';

const _tag = 'PackageInfoUtils';

class PackageInfoUtils {
  static PackageInfo? _packageInfo;

  static Future<String> get appVersion async {
    String v = "";
    final pkInfo = await packageInfo;
    v += pkInfo.version;
    return v;
  }

  static Future<PackageInfo> get packageInfo async {
    if (_packageInfo != null) {
      return _packageInfo!;
    }

    try {
      _packageInfo = await PackageInfo.fromPlatform();
    } catch (e) {
      printDebugLog(
        tag: _tag,
        log: 'packageInfo(): getting package info error!',
      );

      _packageInfo = PackageInfo(
        version: '',
        buildNumber: '',
        packageName: '',
        appName: '',
      );
    }

    return _packageInfo!;
  }
}
