import 'package:another_flushbar/flushbar.dart';
import 'package:shwebo2d_v2/core_exp.dart';

class MyLocalNotificaton {
  static void show(
    BuildContext context, {
    required String? title,
    required String? message,
    int notiDurationSecond = 3,
    int awaitSecondBeforeShowNoti = 0,
    Function()? onTap,
  }) async {
    await Future.delayed(Duration(seconds: awaitSecondBeforeShowNoti), () {
      if (!context.mounted) return;
      Flushbar(
        onTap: (flushbar) => onTap?.call(),
        flushbarPosition: FlushbarPosition.TOP,
        title: title,
        message: message,
        flushbarStyle: FlushbarStyle.GROUNDED,
        margin: EdgeInsets.all(8),
        borderRadius: BorderRadius.circular(defaultRadius),
        icon: Padding(
          padding: const EdgeInsets.all(4.0),
          child: AppLogo(),
        ),
        titleColor: primaryColor,
        messageColor: Colors.black87,
        backgroundColor: Colors.white,
        duration: Duration(seconds: notiDurationSecond),
      ).show(context);
    });
  }
}
