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
  List<Widget> actions = const [],
  bool automaticallyImplyLeading = true,
}) {
  const titleSpacing = 16.0;
  const actionPadding = 8.0;
  const actionSpacing = 4.0;
  const actionTouchWidth = 48.0;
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
      automaticallyImplyLeading &&
      (ModalRoute.of(context)?.impliesAppBarDismissal ?? false);
  final actionsWidth = actions.isEmpty
      ? 0.0
      : actions.length * actionTouchWidth +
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
  String? accountName,
  String? accountBalance,
}) {
  final (name, balance) = context.select<AuthCubit, (String?, String?)>(
    (auth) => (
      accountName ?? auth.profileData?.name,
      accountBalance ?? (auth.can0Bet ? null : auth.gem),
    ),
  );
  return appPageBar(
    context,
    title: name == null || name.trim().isEmpty ? fallbackTitle : name,
    subtitle: balance == null
        ? null
        : 'လက်ရှိငွေ ${balance.toCurrencyFormat()} ကျပ်',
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
