import "package:shwebo2d_v2/core_exp.dart";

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
