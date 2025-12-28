import 'package:shwebo2d_v2/core_exp.dart';

class VersionUpdateDialog {
  static void show(BuildContext context, {required String? version}) {
    BaseDialog.show(
      context,
      addCloseButton: false,
      onTapActionButtonNeedPop: true,
      actionButtonLabel2: "နောက်မှလုပ်မည်",
      actionButtonLabel: "Update လုပ်မည်",
      onTapActionButton2: () {},
      onTapActionButton: () {
        UiUxUtils.updatePlayStore(context);
      },
      child: Container(
        width: double.maxFinite,
        margin: const EdgeInsets.only(left: 4, top: 4, right: 4),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(defaultRadius - 3),
            topRight: Radius.circular(defaultRadius - 3),
          ),
          color: darkBlue,
        ),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              padding: const EdgeInsets.all(8),
              child: const Icon(
                Bootstrap.rocket_takeoff,
                color: darkBlue,
                size: defaultHeaderIconSize * 0.5,
              ),
            ),
            verticalHeight16,
            headerText("ဗားရှင်းအသစ် ရနိုင်ပါပြီ။", textColor: Colors.white),
            verticalHeight8,
            normalText(
              "ပိုမိုကောင်းမွန်စွာ အသုံးပြုရန် ခုပဲ ဗားရှင်းမြှင့်လိုက်ပါ။",
              textColor: Colors.white,
              fontSize: 13,
              textAlign: TextAlign.center,
            ),
            normalText(
              "Version $version (Latest)",
              textColor: Colors.white,
              fontSize: 10,
            ),
          ],
        ),
      ),
    );
  }
}
