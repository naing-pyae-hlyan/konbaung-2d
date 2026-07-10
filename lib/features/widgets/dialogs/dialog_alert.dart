import 'package:shwebo2d_v2/core_exp.dart';

enum AlertType { success, fail, warning, info, disable }

Icon _getIcon(AlertType type) {
  switch (type) {
    case AlertType.success:
      return Icon(Bootstrap.check2_circle, color: successColor, size: 80);
    case AlertType.fail:
      return Icon(Bootstrap.x_circle, color: errorColor, size: 80);
    case AlertType.warning:
      return Icon(Bootstrap.exclamation_circle, color: warningColor, size: 80);
    case AlertType.info:
      return Icon(Bootstrap.shield_exclamation, color: infoColor, size: 80);
    case AlertType.disable:
      return Icon(Bootstrap.ban, color: infoColor, size: 80);
  }
}

Color _getColor(AlertType type) {
  switch (type) {
    case AlertType.success:
      return successColor;
    case AlertType.fail:
      return errorColor;
    case AlertType.warning:
      return warningColor;
    default:
      return infoColor;
  }
}

class MyAlertDialog {
  static void showErrorDialog(
    BuildContext context, {
    required dynamic err,
    int? code,
    bool needToLogoutOn401 = true,
    Function()? onTapActionButton,
  }) {
    String msg = '';
    int? statusCode = code;

    if (err is String) {
      msg = err;
    } else if (err is ErrorResp) {
      statusCode = err.code ?? 0;
      msg = err.message ?? '';
    }
    doAfterBuild(
      () => MyAlertDialog.show(
        context,
        type: AlertType.fail,
        title: 'Oops, Sorry!  ',
        description: msg,
        descMaxLine: 200,
        onTapActionButton: () async {
          if (needToLogoutOn401 && statusCode == 401) {
            await UiUxUtils.logOut(context, savePhone: true);
          } else if (onTapActionButton != null) {
            onTapActionButton();
          }
        },
        actionButtonLabel: 'OK',
      ),
    );
  }

  static void showRquireLoginDialog(BuildContext context) {
    show(
      context,
      type: AlertType.info,
      title: "အကောင့်ဖွင့်ရန် လိုအပ်ပါသည်။",
      description: "အကောင့်ရှိပြီးဖြစ်ပါက Login ဝင်ရောက်နိုင်ပါသည်။",
      addCloseButton: true,
      actionButtonLabel: "Login သို့သွားရန်",
      onTapActionButton: () {
        context.pushAndRemoveUntil(const LoginScreen(), rootNavigator: true);
      },
    );
  }

  static void show(
    BuildContext context, {
    Key? key,
    required AlertType type,
    required String title,
    required String? description,
    String? subDescription,
    String actionButtonLabel = 'OK',
    TextStyle? titleStyle,
    VoidCallback? onTapActionButton2,
    String? actionButtonLabel2,
    bool? addCloseButton,
    TextAlign? descTextAlign,
    int descMaxLine = 20,
    required VoidCallback onTapActionButton,
    bool onTapActionButtonNeedPop = true,
  }) {
    BaseDialog.show(
      context,
      onTapActionButton: onTapActionButton,
      actionButtonLabel: actionButtonLabel,
      onTapActionButton2: onTapActionButton2,
      actionButtonLabel2: actionButtonLabel2,
      addCloseButton: addCloseButton,
      onTapActionButtonNeedPop: onTapActionButtonNeedPop,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(left: 8, top: 8, right: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _getIcon(type),
            verticalHeight8,
            headerText(
              title,
              fontSize: 14,
              textAlign: TextAlign.center,
              textColor: _getColor(type),
            ),

            verticalHeight16,
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: context.height - 300),
              child: ListView(
                shrinkWrap: true,
                children: [
                  if (subDescription?.isNotEmpty == true) ...[
                    normalText(
                      subDescription,
                      textAlign: TextAlign.start,
                      textColor: errorColor,
                      maxLine: 20,
                    ),
                    verticalHeight2,
                  ],
                  normalText(
                    description ?? '',
                    textAlign: descTextAlign ?? TextAlign.center,
                    textColor: infoColor,
                    maxLine: descMaxLine,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
