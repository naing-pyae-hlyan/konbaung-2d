import 'package:shwebo2d_v2/core_exp.dart';

class DialogCloseDay {
  static void show(BuildContext context, {required String? message}) {
    BaseDialog.show(
      context,
      barrierDismissible: true,
      child: Container(
        width: double.maxFinite,
        margin: const EdgeInsets.only(left: 4, top: 4, right: 4),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            headerText("ပိတ်ရက်/ကြေညာချက်", textColor: importantColor),
            verticalHeight16,
            normalText(
              message,
              textAlign: TextAlign.left,
              maxLine: 20,
              fontFamily: "Pyidaungsu",
            ),
            verticalHeight16,
          ],
        ),
      ),
    );
  }
}
