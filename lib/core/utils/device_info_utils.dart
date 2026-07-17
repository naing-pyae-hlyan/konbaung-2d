import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:shwebo2d_v2/core_exp.dart';

class DeviceInfoUtils {
  static DeviceInfo? _deviceInfo;

  static Future<DeviceInfo> getDeviceInfo() async {
    if (_deviceInfo != null) return _deviceInfo!;

    final DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();

    try {
      if (kIsWeb) {
        WebBrowserInfo info = await deviceInfoPlugin.webBrowserInfo;
        _deviceInfo = DeviceInfo(
          udid: info.vendor ?? "",
          model: info.browserName.name,
          osPlatform: info.platform ?? "Web",
          osVersion: info.vendor ?? "",
          userAgent: info.userAgent ?? "",
        );
      }
      if (Platform.isAndroid) {
        AndroidDeviceInfo build = await deviceInfoPlugin.androidInfo;

        _deviceInfo = DeviceInfo(
          udid: build.id,
          model: build.model,
          osPlatform: 'Android',
          osVersion: build.version.release,
          userAgent: build.brand,
        );
      } else if (Platform.isIOS) {
        IosDeviceInfo build = await deviceInfoPlugin.iosInfo;

        _deviceInfo = DeviceInfo(
          udid: build.identifierForVendor ?? '',
          model: build.name,
          osPlatform: 'iOS',
          osVersion: build.systemVersion,
          userAgent: build.systemName,
        );
      }
    } catch (e) {
      _deviceInfo = DeviceInfo(
        udid: '',
        model: '',
        osPlatform: '',
        osVersion: '',
        userAgent: '',
      );
    }

    return _deviceInfo!;
  }
}

class DeviceInfo {
  final String udid;
  final String model;
  final String osPlatform;
  final String osVersion;
  final String userAgent;

  DeviceInfo({
    required this.udid,
    required this.model,
    required this.osPlatform,
    required this.osVersion,
    required this.userAgent,
  });
}
