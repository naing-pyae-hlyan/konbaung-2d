import 'dart:math';
import 'package:shwebo2d_v2/core_exp.dart';

extension ContextExtensions on BuildContext {
  void pop({dynamic result}) => Navigator.of(this).pop(result);

  Future<dynamic> push(Widget page) => Navigator.of(this).push(
    CustomPageRoute(page),
    // MaterialPageRoute(builder: (_) => page),
  );
  
  Future<dynamic> pushReplacement(Widget page) =>
      Navigator.of(this).pushReplacement(CustomPageRoute(page));

  Future<dynamic> pushAndRemoveUntil(Widget page) => Navigator.of(
    this,
  ).pushAndRemoveUntil(CustomPageRoute(page), (route) => false);

  MediaQueryData get queryData => MediaQuery.of(this);
  double get width => queryData.size.width > defaultMaxWidth
      ? defaultMaxWidth
      : queryData.size.width;
  double get height => queryData.size.height;
  double get minSize => min(width, height);
  double get fivePercentOfWidth {
    return width * 0.05;
  }

  double get tenPercentOfWidth {
    return width * 0.1;
  }

  void hideKeyboard() {
    FocusScopeNode currentFocus = FocusScope.of(this);
    if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }
}

class CustomPageRoute<T> extends PageRoute<T> {
  CustomPageRoute(this.child);
  final Widget child;

  @override
  Color? get barrierColor => primaryColor;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => FadeTransition(opacity: animation, child: child);

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 500);
}
