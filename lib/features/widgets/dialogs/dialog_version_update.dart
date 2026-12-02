import 'package:shwebo2d_v2/core_exp.dart';

class VersionUpdateDialog {
  static void show(BuildContext context, {required String? version}) {
    BaseDialog.show(
      context,
      title: 'App ဗားရှင်း',
      addCloseButton: false,
      onTapActionButtonNeedPop: true,
      actionButtonLabel2: "နောက်မှလုပ်မည်",
      actionButtonLabel: "Update လုပ်မည်",
      onTapActionButton2: () {},
      onTapActionButton: () {
        UiUxUtils.updatePlayStore(context);
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.small,
            children: [
              const Icon(Icons.system_update, color: primaryColor),
              headerText(
                'ဗားရှင်းအသစ် ရနိုင်ပါပြီ။',
                fontSize: AppFontSize.heading,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
              normalText(
                "ပိုမိုကောင်းမွန်စွာ အသုံးပြုရန် ခုပဲ ဗားရှင်းမြှင့်လိုက်ပါ။",
                fontSize: AppFontSize.body,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
              if (version?.isNotEmpty == true)
                normalText(
                  'Version $version (Latest)',
                  fontSize: AppFontSize.caption,
                  fontFamily: AppTheme.fontFamily,
                  maxLine: null,
                  textScaler: null,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
