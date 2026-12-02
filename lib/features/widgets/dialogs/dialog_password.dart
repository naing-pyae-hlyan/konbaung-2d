import 'package:shwebo2d_v2/core_exp.dart';

class PasswordDialog {
  static void show(
    BuildContext context, {
    required String title,
    required Function(String) onEnteredPassword,
  }) {
    final pwdTxtCtrl = TextEditingController();
    final fn = FocusNode();
    final errCtrl = ValueNotifier<String>("");

    BaseInputDialog.show(
      context,
      title: title,
      onTapActionButtonNeedPop: false,
      child: Column(
        children: [
          CommonPasswordInputWidget(
            title: 'လျှို့ဝှက်နံပါတ်',
            hintText: '******',
            controller: pwdTxtCtrl,
            focusNode: fn,
            textInputAction: TextInputAction.done,
          ),
          ValueListenableBuilder<String>(
            valueListenable: errCtrl,
            builder: (_, value, _) {
              if (value.isEmpty) return emptyUI;
              return Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(top: AppSpacing.small),
                child: normalText(
                  value,
                  textColor: errorColor,
                  fontSize: AppFontSize.caption,
                  fontFamily: AppTheme.fontFamily,
                  maxLine: null,
                  textScaler: null,
                ),
              );
            },
          ),
        ],
      ),
      actionButtonLabel: "ဆက်လုပ်မည်",
      onTapActionButton: () async {
        errCtrl.value = "";
        final password = pwdTxtCtrl.text;
        if (password.length < 6) {
          errCtrl.value = "လျှို့ဝှက်နံပါတ် လိုအပ်ပါသည်။";
          fn.requestFocus();
          return;
        }
        final pwdConfirm = await SpServices.password;
        if (password != pwdConfirm) {
          errCtrl.value = "လျှို့ဝှက်နံပါတ် မှားယွင်းနေပါသည်။";
          fn.requestFocus();
          return;
        }
        if (context.mounted) context.pop();
        onEnteredPassword(password);
      },
    );
  }
}
