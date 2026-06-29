import 'package:shwebo2d_v2/core_exp.dart';

class DialogTerms {
  static void show(BuildContext context, {required VoidCallback onAccepted}) {
    BaseDialog.show(
      context,
      addCloseButton: true,
      onTapCloseButton: () {
        SpServices.setTermsAccepted(false);
      },
      child: Container(
        width: double.maxFinite,
        margin: const EdgeInsets.only(left: 4, top: 4, right: 4),
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            headerText(
              "စည်းကမ်းနှင့်သတ်မှတ်ချက်များ",
              textColor: importantColor,
            ),
            verticalHeight16,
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
              fontSize: 13,
              textAlign: TextAlign.left,
              maxLine: 20,
              fontFamily: "Pyidaungsu",
            ),
            verticalHeight8,
            normalText(
              "အထက်ပါအချက်အလက်များအား\nသိရှိကြောင်း သဘောတူပါသည်",
              fontSize: 13,
              textAlign: TextAlign.center,
              fontFamily: "Pyidaungsu",
            ),
          ],
        ),
      ),
      actionButtonLabel: "သဘောတူပါသည်",
      onTapActionButton: onAccepted,
    );
  }
}
