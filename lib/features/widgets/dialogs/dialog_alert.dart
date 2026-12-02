import 'package:shwebo2d_v2/core_exp.dart';

enum AlertType { success, fail, warning, info, disable }

IconData _getIcon(AlertType type) {
  switch (type) {
    case AlertType.success:
      return Icons.check_circle_outline;
    case AlertType.fail:
      return Icons.error_outline;
    case AlertType.warning:
      return Icons.warning_amber_rounded;
    case AlertType.info:
      return Icons.info_outline;
    case AlertType.disable:
      return Icons.block;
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
    required VoidCallback onTapActionButton,
    bool onTapActionButtonNeedPop = true,
  }) {
    BaseDialog.show(
      context,
      title: 'အသိပေးချက်',
      onTapActionButton: onTapActionButton,
      actionButtonLabel: actionButtonLabel,
      onTapActionButton2: onTapActionButton2,
      actionButtonLabel2: actionButtonLabel2,
      addCloseButton: addCloseButton,
      onTapActionButtonNeedPop: onTapActionButtonNeedPop,
      child: Builder(
        builder: (context) {
          final scheme = Theme.of(context).colorScheme;
          final color = _getColor(type);
          return Card(
            key: key,
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: CircleAvatar(
                      radius: kMinInteractiveDimension / 2,
                      backgroundColor: color.withValues(alpha: 0.10),
                      foregroundColor: color,
                      child: Icon(_getIcon(type)),
                    ),
                  ),
                  verticalHeight12,
                  headerText(
                    title,
                    fontSize: titleStyle?.fontSize ?? AppFontSize.heading,
                    fontFamily: AppTheme.fontFamily,
                    textColor: titleStyle?.color ?? scheme.onSurface,
                    maxLine: null,
                    textScaler: null,
                  ),
                  if (subDescription?.isNotEmpty == true) ...[
                    verticalHeight8,
                    normalText(
                      subDescription,
                      fontSize: AppFontSize.body,
                      fontFamily: AppTheme.fontFamily,
                      textColor: scheme.error,
                      maxLine: null,
                      textScaler: null,
                    ),
                  ],
                  if (description?.isNotEmpty == true) ...[
                    verticalHeight8,
                    normalText(
                      description,
                      fontSize: AppFontSize.body,
                      fontFamily: AppTheme.fontFamily,
                      textAlign: descTextAlign ?? TextAlign.start,
                      textColor: scheme.onSurfaceVariant,
                      maxLine: null,
                      textScaler: null,
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
