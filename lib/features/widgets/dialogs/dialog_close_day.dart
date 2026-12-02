import 'package:shwebo2d_v2/core_exp.dart';

class DialogCloseDay {
  static void show(BuildContext context, {required String? message}) {
    BaseDialog.show(
      context,
      barrierDismissible: true,
      title: 'ပိတ်ရက်/ကြေညာချက်',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: normalText(
            message,
            fontSize: AppFontSize.body,
            fontFamily: AppTheme.fontFamily,
            maxLine: null,
            textScaler: null,
          ),
        ),
      ),
    );
  }
}
