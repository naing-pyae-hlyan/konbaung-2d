import "package:shwebo2d_v2/core_exp.dart";

final appPageActionStyle = IconButton.styleFrom(
  backgroundColor: Colors.white.withValues(alpha: 0.19),
  foregroundColor: Colors.white,
  overlayColor: Colors.white,
  fixedSize: const Size.square(48),
  visualDensity: VisualDensity.standard,
  tapTargetSize: MaterialTapTargetSize.padded,
  shape: const CircleBorder(),
);

/// Material 3 app bar for the main tabs and migrated pages.
AppBar appPageBar(
  BuildContext context, {
  required String title,
  String? subtitle,
  Widget? leading,
  List<Widget> actions = const [],
  double actionWidth = 48,
  bool automaticallyImplyLeading = true,
}) {
  const titleSpacing = 16.0;
  const actionPadding = 8.0;
  const actionSpacing = 4.0;
  final titleWidget = headerText(
    title,
    textColor: Colors.white,
    fontFamily: AppTheme.fontFamily,
    fontSize: AppFontSize.appBarTitle,
    height: 1.2,
    maxLine: null,
    textScaler: null,
  );
  final subtitleWidget = subtitle == null
      ? null
      : normalText(
          subtitle,
          textColor: Colors.white,
          fontFamily: AppTheme.fontFamily,
          fontSize: AppFontSize.body,
          height: 1.3,
          maxLine: null,
          textScaler: null,
        );
  final hasLeading =
      leading != null ||
      (automaticallyImplyLeading &&
          (ModalRoute.of(context)?.impliesAppBarDismissal ?? false));
  final actionsWidth = actions.isEmpty
      ? 0.0
      : actions.length * actionWidth +
            (actions.length - 1) * actionSpacing +
            actionPadding;
  final titleWidth =
      context.width -
      2 * titleSpacing -
      (hasLeading ? kToolbarHeight : 0) -
      actionsWidth;
  const subtitleSpacing = 2.0;
  double textHeight(Text widget) {
    final painter = TextPainter(
      text: TextSpan(text: widget.data, style: widget.style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: titleWidth.clamp(0.0, double.infinity));
    final height = painter.height;
    painter.dispose();
    return height;
  }

  final contentHeight =
      textHeight(titleWidget) +
      (subtitleWidget == null
          ? 0
          : subtitleSpacing + textHeight(subtitleWidget));
  final toolbarHeight = (contentHeight + 16)
      .clamp(kToolbarHeight, double.infinity)
      .ceilToDouble();

  return AppBar(
    leading: leading,
    automaticallyImplyLeading: automaticallyImplyLeading,
    centerTitle: false,
    backgroundColor: primaryColor,
    foregroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    titleSpacing: titleSpacing,
    toolbarHeight: toolbarHeight,
    title: subtitleWidget == null
        ? titleWidget
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: subtitleSpacing,
            children: [titleWidget, subtitleWidget],
          ),
    actionsPadding: const EdgeInsets.only(right: actionPadding),
    actions: [
      if (actions.isNotEmpty)
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: actionSpacing,
          children: actions,
        ),
    ],
  );
}

/// Material 3 app bar for betting pages that show an account and its balance.
AppBar appBalancePageBar(
  BuildContext context, {
  required String fallbackTitle,
  String? pageTitle,
  String? accountName,
  String? accountBalance,
}) {
  final (name, balance) = context.select<AuthCubit, (String?, String?)>(
    (auth) => (
      accountName ?? auth.profileData?.name,
      accountBalance ?? (auth.can0Bet ? null : auth.gem),
    ),
  );
  final visibleName = name?.trim().isNotEmpty == true ? name : null;
  final formattedBalance = balance?.toCurrencyFormat();
  final balanceLabel = formattedBalance == null
      ? null
      : 'လက်ရှိငွေ $formattedBalance ကျပ်';

  if (pageTitle == null) {
    return appPageBar(
      context,
      title: visibleName ?? fallbackTitle,
      subtitle: balanceLabel,
    );
  }

  const badgeWidth = 112.0;
  final useBadge =
      formattedBalance != null &&
      formattedBalance.length <= 9 &&
      context.width >= 360 &&
      MediaQuery.textScalerOf(context).scale(AppFontSize.caption) <= 16;
  final subtitle = [
    visibleName,
    if (!useBadge && formattedBalance != null) '$formattedBalance ကျပ်',
  ].nonNulls.join('\n');
  return appPageBar(
    context,
    title: pageTitle,
    subtitle: subtitle.isEmpty ? null : subtitle,
    actionWidth: badgeWidth,
    actions: [
      if (useBadge)
        SizedBox(
          width: badgeWidth,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              shape: StadiumBorder(
                side: BorderSide(color: Colors.white.withValues(alpha: 0.32)),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 4,
                children: [
                  const Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 14,
                    color: Colors.white,
                  ),
                  Flexible(
                    child: Semantics(
                      label: balanceLabel,
                      excludeSemantics: true,
                      child: headerText(
                        '$formattedBalance ကျပ်',
                        fontSize: AppFontSize.caption,
                        fontFamily: AppTheme.fontFamily,
                        textColor: Colors.white,
                        textAlign: TextAlign.center,
                        maxLine: null,
                        textScaler: null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

class MyBalanceAppBar extends StatelessWidget implements PreferredSizeWidget {
  final List<Widget>? actions;
  final String? title;
  final String? agentBalance;
  const MyBalanceAppBar({
    super.key,
    this.title,
    this.agentBalance,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final authCubit = context.read<AuthCubit>();
    return AppBar(
      elevation: 1,
      backgroundColor: primaryColor,
      centerTitle: false,
      titleSpacing: 0,
      leading: IconButton(
        onPressed: () => context.pop(),
        icon: Icon(Bootstrap.chevron_left, color: Colors.white),
      ),
      title: title != null
          ? headerText(
              title,
              fontSize: 16,
              textColor: Colors.white,
              fontFamily: "Pyidaungsu",
            )
          : BlocBuilder<AuthCubit, AuthState>(
              buildWhen: (previous, current) => (current is ProfileDataState),
              builder: (_, state) {
                return headerText(
                  authCubit.profileData?.name,
                  textColor: Colors.white,
                );
              },
            ),

      actions: [
        BlocBuilder<AuthCubit, AuthState>(
          buildWhen: (previous, current) => (current is ProfileDataState),
          builder: (_, state) {
            if (agentBalance == null && authCubit.can0Bet) return emptyUI;
            return Row(
              children: [
                normalText(
                  agentBalance != null ? "Agent Balance: " : "Balance: ",
                  textColor: Colors.white,
                ),
                horizontalWidth4,
                normalText(
                  (agentBalance ?? authCubit.gem).toCurrencyFormat(),
                  textColor: Colors.white,
                ).withDia(color: Colors.white),
              ],
            );
          },
        ),
        if (actions != null) ...[horizontalWidth8, ...actions!],
        horizontalWidth8,
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(54.0);
}

class MyAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MyAppBar({
    required this.title,
    this.balanceTitle = false,
    this.centerTitle = true,
    this.automaticallyImplyLeading = false,
    this.actions,
    this.agentBalance,
    this.elevation = 1,
    this.appBarColor,
    super.key,
  });

  final double elevation;
  final String title;
  final bool? centerTitle;
  final bool balanceTitle;
  final String? agentBalance;
  final bool automaticallyImplyLeading;
  final List<Widget>? actions;
  final Color? appBarColor;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: elevation,
      backgroundColor: appBarColor ?? primaryColor,
      title: headerText(
        title,
        fontSize: 16,
        textColor: Colors.white,
        fontFamily: "Pyidaungsu",
      ),
      titleSpacing: 0,
      centerTitle: centerTitle,
      leading: automaticallyImplyLeading
          ? IconButton(
              onPressed: () => context.pop(),
              icon: Icon(Bootstrap.chevron_left, color: Colors.white),
            )
          : emptyUI,
      actions: [if (actions != null) ...actions ?? [], horizontalWidth8],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(54.0);
}
