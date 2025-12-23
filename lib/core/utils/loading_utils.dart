import 'package:loader_overlay/loader_overlay.dart';
import 'package:shwebo2d_v2/core_exp.dart';

class Loading {
  static void show() {
    if (navigatorKey.currentContext != null) {
      navigatorKey.currentContext?.loaderOverlay.show();
    }
  }

  static void hide() {
    if (navigatorKey.currentContext != null) {
      navigatorKey.currentContext?.loaderOverlay.hide();
    }
  }
}
