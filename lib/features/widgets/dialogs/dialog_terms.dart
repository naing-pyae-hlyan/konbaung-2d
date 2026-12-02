import 'package:shwebo2d_v2/core_exp.dart';

class DialogTerms {
  static void show(BuildContext context, {required VoidCallback onAccepted}) {
    BaseDialog.show(
      context,
      title: 'စည်းကမ်းနှင့် သတ်မှတ်ချက်များ',
      addCloseButton: true,
      onTapCloseButton: () {
        SpServices.setTermsAccepted(false);
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              normalText(
                ""
                "1.Myanmar2D ဝါစိမ်းနီ Application​ ၏ထွက်ဂဏန်းများနှင့်သာ အလျော်အစား ပြုလုပ်ပါသည်။"
                "\n"
                "2.မနက်ပိုင်း ထိပ်စီး 3လုံးထွက်လျှင် ထိပ်စီးအကွက် 30 အားပိတ်ပါသည်။ ကျန်အကွက် 70 အားထိုးသားစိတ်ကြိုက် ထိုးနိုင်ပါသည်။"
                "\n"
                "3.မနက်ပိုင်း 10:30 မတိုင်ခင် ထိုးလျှင် အကွက်စုံရပါသည်။ ညနေပိုင်းထိပ်စီး မပိတ်ပါ။"
                "\n"
                "4.2D၊3Dထိုးပြီးတိုင်း စာရင်းများကို မိမိကိုယ်တိုင်ပြန်လည်စစ်ဆေးရပါမည်။"
                "",
                textAlign: TextAlign.left,
                fontSize: AppFontSize.body,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
              verticalHeight8,
              normalText(
                "အထက်ပါအချက်အလက်များအား\nသိရှိကြောင်း သဘောတူပါသည်",
                textAlign: TextAlign.center,
                fontSize: AppFontSize.body,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
            ],
          ),
        ),
      ),
      actionButtonLabel: "သဘောတူပါသည်",
      onTapActionButton: onAccepted,
    );
  }
}
