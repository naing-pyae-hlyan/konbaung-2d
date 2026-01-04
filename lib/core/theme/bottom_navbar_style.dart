import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:shwebo2d_v2/core_exp.dart';

class BottomNavBarStyle extends StyleHook {
  @override
  TextStyle textStyle(Color color, String? fontFamily) {
    return TextStyle(
      fontSize: 10,
      color: color,
      fontWeight: FontWeight.bold,
      fontFamily: 'Pyidaungsu',
    );
  }

  @override
  double get activeIconMargin => 10;

  @override
  double get activeIconSize => 32;

  @override
  double get iconSize => 24;
}
