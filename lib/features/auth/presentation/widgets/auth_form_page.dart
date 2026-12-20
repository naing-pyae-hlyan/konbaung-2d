import 'package:shwebo2d_v2/core_exp.dart';

/// Shared layout for the sign-in, registration, and recovery forms.
class AuthFormPage extends StatelessWidget {
  const AuthFormPage({
    super.key,
    required this.title,
    required this.form,
    this.leading,
    this.introduction,
    this.header,
    this.footer,
  });

  final String title;
  final Widget form;
  final Widget? leading;
  final String? introduction;
  final Widget? header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.mainTab;
    final scheme = theme.colorScheme;
    final fullAppBar = appPageBar(context, title: title, leading: leading);
    final media = MediaQuery.of(context);
    final visibleHeight =
        media.size.height - media.viewInsets.bottom - media.viewPadding.top;
    final scrollTitle = fullAppBar.preferredSize.height > visibleHeight / 3;
    final hasBack =
        leading != null ||
        (ModalRoute.of(context)?.impliesAppBarDismissal ?? false);
    final appBar = scrollTitle
        ? (hasBack ? appPageBar(context, title: '', leading: leading) : null)
        : fullAppBar;

    return Theme(
      data: theme,
      child: Scaffold(
        appBar: appBar,
        body: SafeArea(
          top: appBar == null,
          child: SingleChildScrollView(
            padding: appPagePadding,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: defaultMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.large,
                  children: [
                    if (header != null) header!,
                    if (scrollTitle)
                      Semantics(
                        header: true,
                        child: headerText(
                          title,
                          fontSize: AppFontSize.heading,
                          fontFamily: AppTheme.fontFamily,
                          textColor: scheme.onSurface,
                          maxLine: null,
                          textScaler: null,
                        ),
                      ),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(defaultPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.large,
                          children: [
                            if (introduction != null)
                              normalText(
                                introduction,
                                fontSize: AppFontSize.body,
                                fontFamily: AppTheme.fontFamily,
                                textColor: scheme.onSurfaceVariant,
                                maxLine: null,
                                textScaler: null,
                              ),
                            form,
                          ],
                        ),
                      ),
                    ),
                    if (footer != null) footer!,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
