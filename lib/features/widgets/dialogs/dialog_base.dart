import 'package:shwebo2d_v2/core_exp.dart';

class BaseDialog extends StatelessWidget {
  final Widget child;
  final Function()? onTapCloseButton;
  final Function()? onTapActionButton;
  final String? actionButtonLabel;
  final Function()? onTapActionButton2;
  final String? actionButtonLabel2;
  final bool? addCloseButton;
  final bool onTapActionButtonNeedPop;
  final Color? closeButtonColor;
  const BaseDialog({
    super.key,
    required this.child,
    this.onTapCloseButton,
    this.onTapActionButton,
    required this.actionButtonLabel,
    this.onTapActionButton2,
    this.actionButtonLabel2,
    this.addCloseButton,
    this.onTapActionButtonNeedPop = true,
    this.closeButtonColor = Colors.black87,
  });

  static void show(
    BuildContext context, {
    required Widget child,
    Function()? onTapCloseButton,
    Function()? onTapActionButton,
    String? actionButtonLabel = 'OK',
    Function()? onTapActionButton2,
    String? actionButtonLabel2,
    bool? addCloseButton = true,
    bool onTapActionButtonNeedPop = true,
    Color? closeButtonColor,
  }) {
    showDialog(
      context: context,
      builder: (context) => PopScope(
        canPop: false,
        child: BaseDialog(
          onTapCloseButton: onTapCloseButton,
          onTapActionButton: onTapActionButton,
          actionButtonLabel: actionButtonLabel,
          onTapActionButton2: onTapActionButton2,
          actionButtonLabel2: actionButtonLabel2,
          addCloseButton: addCloseButton,
          onTapActionButtonNeedPop: onTapActionButtonNeedPop,
          closeButtonColor: closeButtonColor ?? Colors.black87,
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showOkCancelBtns =
        onTapActionButton2 != null &&
        actionButtonLabel2 != null &&
        onTapActionButton != null &&
        actionButtonLabel != null;
    final showOkBtnOnly =
        onTapActionButton != null && onTapActionButton != null;
    final width = context.width;
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: context.fivePercentOfWidth,
      ),
      child: Stack(
        children: [
          SizedBox(
            width: context.width - (context.fivePercentOfWidth * 2),
            child: Card(
              elevation: 4,
              color: Colors.white,
              surfaceTintColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(defaultRadius),
              ),
              shadowColor: purpleBackgroundColor,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    child,
                    if (showOkCancelBtns) ...[
                      verticalHeight16,
                      ActionButton(
                        label: actionButtonLabel,
                        width: width * 0.5,
                        radius: 64,
                        backgroundColor: darkBlue,
                        onPressed: () {
                          if (onTapActionButtonNeedPop) context.pop();
                          onTapActionButton!();
                        },
                      ),
                      verticalHeight12,
                      ActionButton(
                        label: actionButtonLabel2!,
                        width: width * 0.5,
                        radius: 64,
                        backgroundColor: disableColor,
                        labelColor: descriptionColor,
                        onPressed: () {
                          if (onTapActionButtonNeedPop) context.pop();
                          onTapActionButton2!();
                        },
                      ),
                      verticalHeight16,
                    ] else if (showOkBtnOnly) ...[
                      verticalHeight16,
                      ActionButton(
                        label: actionButtonLabel,
                        width: width * 0.5,
                        radius: 64,
                        onPressed: () {
                          if (onTapActionButtonNeedPop) context.pop();
                          onTapActionButton!();
                        },
                      ),
                      verticalHeight16,
                    ],
                  ],
                ),
              ),
            ),
          ),
          addCloseButton == true
              ? _closeButton(context, closeButtonColor: closeButtonColor)
              : SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _buttons(BuildContext context) {
    if (onTapActionButton2 != null &&
        actionButtonLabel2 != null &&
        onTapActionButton != null &&
        actionButtonLabel != null) {
      return _okCancelButton(
        context,
        label1: actionButtonLabel ?? '',
        label2: actionButtonLabel2 ?? '',
        callback1: onTapActionButton!,
        callback2: onTapActionButton2!,
      );
    } else if (onTapActionButton != null && onTapActionButton != null) {
      return _actionButton(context, actionButtonLabel ?? "", () {
        if (onTapActionButtonNeedPop) context.pop();

        onTapActionButton!();
      });
    } else {
      return emptyUI;
    }
  }

  Widget _okCancelButton(
    BuildContext context, {
    required String label1,
    required String label2,
    required VoidCallback callback1,
    required VoidCallback callback2,
  }) => Container(
    margin: EdgeInsets.symmetric(vertical: 12),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          ActionButton(
            onPressed: callback2,
            label: label2,
            backgroundColor: kPayColor,
            labelColor: Colors.white,
            width: 120,
          ),
          horizontalWidth8,
          ActionButton(onPressed: callback1, label: label1, width: 120),
        ],
      ),
    ),
  );

  Widget _actionButton(
    BuildContext context,
    String label,
    Function() callback,
  ) => Container(
    padding: EdgeInsets.symmetric(
      vertical: 12,
      horizontal: context.tenPercentOfWidth + 8,
    ),
    child: ActionButton(onPressed: callback, label: label),
  );

  Widget _closeButton(
    BuildContext context, {
    required Color? closeButtonColor,
  }) {
    return Positioned(
      right: 0,
      top: 0,
      child: IconButton(
        onPressed: () {
          context.pop();

          if (onTapCloseButton != null) {
            onTapCloseButton!();
          }
        },
        icon: Icon(Bootstrap.x_circle, color: closeButtonColor),
      ),
    );
  }
}

class BaseInputDialog {
  static void show(
    BuildContext context, {
    Key? key,
    Function()? onTapCloseButton,
    required String title,
    String? description,
    ValueNotifier<String?>? descriptionNotifier,
    bool onTapActionButtonNeedPop = true,
    required String? actionButtonLabel,
    required Function()? onTapActionButton,
    bool addCloseButton = true,
    Widget? headerLogo,
    required Widget child,
  }) {
    BaseDialog.show(
      context,
      onTapCloseButton: onTapCloseButton,
      onTapActionButton: onTapActionButton,
      actionButtonLabel: actionButtonLabel,
      addCloseButton: onTapCloseButton != null || addCloseButton,
      onTapActionButtonNeedPop: onTapActionButtonNeedPop,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            verticalHeight8,
            if (headerLogo != null) ...[headerLogo, verticalHeight16],
            headerText(title, textAlign: TextAlign.center),
            if (description?.isNotEmpty == true &&
                descriptionNotifier == null) ...[
              verticalHeight6,
              normalText(
                description,
                fontSize: 13,
                textColor: descriptionColor,
                textAlign: TextAlign.center,
                maxLine: 10,
              ),
            ],
            if (descriptionNotifier != null &&
                descriptionNotifier.value?.isNotEmpty == true) ...[
              verticalHeight6,
              ValueListenableBuilder(
                valueListenable: descriptionNotifier,
                builder: (_, desc, _) =>
                    normalText(desc, fontSize: 13, textAlign: TextAlign.center),
              ),
            ],

            verticalHeight32,
            child,
          ],
        ),
      ),
    );
  }
}
