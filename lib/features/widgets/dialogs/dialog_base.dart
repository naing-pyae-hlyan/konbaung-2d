import 'package:shwebo2d_v2/core_exp.dart';

/// A centered modal with scrollable content and a persistent close action.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    required this.child,
    this.showCloseButton = true,
    this.onClosed,
  });

  final String title;
  final Widget child;
  final bool showCloseButton;
  final VoidCallback? onClosed;

  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool barrierDismissible = true,
  }) => showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (_) => Theme(
      data: AppTheme.mainTab,
      child: Builder(builder: builder),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Dialog(
      shape: theme.cardTheme.shape,
      clipBehavior: Clip.antiAlias,
      // Resize before EditableText scrolls the caret above the keyboard.
      insetAnimationDuration: Duration.zero,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: defaultPadding,
        vertical: 24,
      ),
      constraints: const BoxConstraints(maxWidth: defaultMaxWidth),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.large,
                  children: [
                    Semantics(
                      header: true,
                      namesRoute: true,
                      child: headerText(
                        title,
                        fontSize: AppFontSize.heading,
                        fontFamily: AppTheme.fontFamily,
                        textColor: scheme.onSurface,
                        maxLine: null,
                        textScaler: null,
                      ),
                    ),
                    child,
                  ],
                ),
              ),
            ),
            if (showCloseButton) ...[
              Divider(height: 1, color: scheme.outlineVariant),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: defaultPadding,
                  vertical: AppSpacing.xSmall,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    style: appActionButtonStyle,
                    onPressed: () {
                      Navigator.of(context).pop();
                      onClosed?.call();
                    },
                    child: headerText(
                      'ပိတ်မည်',
                      fontSize: AppFontSize.label,
                      fontFamily: AppTheme.fontFamily,
                      textColor: scheme.primary,
                      maxLine: null,
                      textScaler: null,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class BaseDialog extends StatelessWidget {
  const BaseDialog({
    super.key,
    required this.title,
    required this.child,
    this.onTapCloseButton,
    this.onTapActionButton,
    required this.actionButtonLabel,
    this.onTapActionButton2,
    this.actionButtonLabel2,
    this.addCloseButton,
    this.onTapActionButtonNeedPop = true,
  });

  final String title;
  final Widget child;
  final VoidCallback? onTapCloseButton;
  final VoidCallback? onTapActionButton;
  final String? actionButtonLabel;
  final VoidCallback? onTapActionButton2;
  final String? actionButtonLabel2;
  final bool? addCloseButton;
  final bool onTapActionButtonNeedPop;

  static void show(
    BuildContext context, {
    required String title,
    required Widget child,
    VoidCallback? onTapCloseButton,
    VoidCallback? onTapActionButton,
    String? actionButtonLabel = 'OK',
    VoidCallback? onTapActionButton2,
    String? actionButtonLabel2,
    bool? addCloseButton = true,
    bool onTapActionButtonNeedPop = true,
    bool? barrierDismissible,
  }) {
    AppDialog.show<void>(
      context,
      barrierDismissible: barrierDismissible ?? true,
      builder: (_) => PopScope(
        canPop: barrierDismissible ?? false,
        child: BaseDialog(
          title: title,
          onTapCloseButton: onTapCloseButton,
          onTapActionButton: onTapActionButton,
          actionButtonLabel: actionButtonLabel,
          onTapActionButton2: onTapActionButton2,
          actionButtonLabel2: actionButtonLabel2,
          addCloseButton: addCloseButton,
          onTapActionButtonNeedPop: onTapActionButtonNeedPop,
          child: child,
        ),
      ),
    );
  }

  void _runAction(BuildContext context, VoidCallback onAction) {
    if (onTapActionButtonNeedPop) Navigator.of(context).pop();
    onAction();
  }

  @override
  Widget build(BuildContext context) {
    final primaryAction = onTapActionButton;
    final secondaryAction = onTapActionButton2;
    final secondaryLabel = actionButtonLabel2;
    final primaryLabel = actionButtonLabel ?? 'OK';

    return AppDialog(
      title: title,
      showCloseButton: addCloseButton == true,
      onClosed: onTapCloseButton,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          child,
          if (primaryAction != null) ...[
            verticalHeight16,
            AppFormSubmitButton(
              label: primaryLabel,
              onPressed: () => _runAction(context, primaryAction),
            ),
            if (secondaryAction != null && secondaryLabel != null) ...[
              verticalHeight12,
              OutlinedButton(
                style: appActionButtonStyle,
                onPressed: () => _runAction(context, secondaryAction),
                child: headerText(
                  secondaryLabel,
                  fontSize: AppFontSize.label,
                  fontFamily: AppTheme.fontFamily,
                  textColor: Theme.of(context).colorScheme.primary,
                  maxLine: null,
                  textScaler: null,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class BaseInputDialog {
  static void show(
    BuildContext context, {
    Key? key,
    VoidCallback? onTapCloseButton,
    required String title,
    String? description,
    ValueNotifier<String?>? descriptionNotifier,
    bool onTapActionButtonNeedPop = true,
    required String? actionButtonLabel,
    required VoidCallback? onTapActionButton,
    bool addCloseButton = true,
    Widget? headerLogo,
    required Widget child,
  }) {
    BaseDialog.show(
      context,
      title: title,
      onTapCloseButton: onTapCloseButton,
      onTapActionButton: onTapActionButton,
      actionButtonLabel: actionButtonLabel,
      addCloseButton: onTapCloseButton != null || addCloseButton,
      onTapActionButtonNeedPop: onTapActionButtonNeedPop,
      child: Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (headerLogo != null) ...[
            Center(child: headerLogo),
            verticalHeight16,
          ],
          if (descriptionNotifier != null)
            ValueListenableBuilder<String?>(
              valueListenable: descriptionNotifier,
              builder: (context, desc, _) =>
                  _description(context, desc ?? description),
            )
          else
            Builder(builder: (context) => _description(context, description)),
          child,
        ],
      ),
    );
  }

  static Widget _description(BuildContext context, String? description) {
    if (description == null || description.isEmpty) return emptyUI;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.large),
      child: normalText(
        description,
        fontSize: AppFontSize.body,
        fontFamily: AppTheme.fontFamily,
        textColor: Theme.of(context).colorScheme.onSurfaceVariant,
        maxLine: null,
        textScaler: null,
      ),
    );
  }
}
