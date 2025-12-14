import "package:shwebo2d_v2/core_exp.dart";

class MyBalanceAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MyBalanceAppBar({super.key, this.title, this.agentBalance});

  final String? title;
  final String? agentBalance;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 1,
      backgroundColor: primaryColor,
      centerTitle: false,
      leading: IconButton(
        onPressed: () => context.pop(),
        icon: Icon(Bootstrap.arrow_left, color: Colors.white),
      ),
      // title: Consumer<AuthCtrl>(
      //   builder: (__, auth, _) => normalText(
      //     title ?? auth.profileData?.name,
      //     textColor: Colors.white,
      //     fontSize: 16,
      //   ),
      // ),
      actions: [
        // BlocBuilder(builder: (_, state) {}),
        // Consumer<AuthCtrl>(
        //   builder: (__, auth, _) {
        //     if (auth.zeroBet) return emptyUI;
        //     return Row(
        //       children: [
        //         normalText(
        //           agentBalance != null ? 'Agent Balance' : 'Balance',
        //           textColor: Colors.white,
        //           fontSize: 16,
        //         ),
        //         horizontalWidth4,
        //         normalText(
        //           "${auth.profileData!.gem.toString().toCurrencyFormat()}",
        //           textColor: Colors.blueAccent,
        //           fontSize: 16,
        //           fontWeight: FontWeight.w600,
        //         ).withDia(),
        //       ],
        //     );
        //   },
        // ),
        horizontalWidth16,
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
    super.key,
  });

  final double elevation;
  final String title;
  final bool? centerTitle;
  final bool balanceTitle;
  final String? agentBalance;
  final bool automaticallyImplyLeading;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: elevation,
      backgroundColor: primaryColor,
      // title: balanceTitle
      //     ? agentBalance == null
      //           ? _balance(context)
      //           : _agentBalance(context, agentBalance!)
          // : normalText(title, fontSize: 16, textColor: Colors.white),
      centerTitle: centerTitle,
      leading: automaticallyImplyLeading
          ? IconButton(
              onPressed: () => context.pop(),
              icon: Icon(Bootstrap.arrow_left, color: Colors.white),
            )
          : emptyUI,
      // actions: actions ?? _actions(context),
    );
  }

  // List<Widget> _actions(BuildContext context) => <Widget>[
  //   IconButton(
  //     icon: const Icon(
  //       Icons.notifications_active_outlined,
  //       size: 24,
  //       color: Colors.white,
  //     ),
  //     onPressed: () => isNotRegisteredShowLoginDialog(
  //       context,
  //       alreadyRegistered: () => context.push(const NotificationPage()),
  //     ),
  //   ),
  // ];

  // Widget _balance(BuildContext context) => Consumer<AuthCtrl>(
  //   builder: (__, auth, _) => Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //     children: [
  //       normalText(title, textColor: Colors.white, fontSize: 16),
  //       auth.zeroBet
  //           ? emptyUI
  //           : normalText(
  //               'Balance' +
  //                   ' : ${auth.profileData!.gem.toString().toCurrencyFormat()}',
  //               textColor: Colors.white,
  //               fontSize: 12,
  //               fontWeight: FontWeight.w600,
  //             ).withDia(),
  //     ],
  //   ),
  // );

  // Widget _agentBalance(BuildContext context, String balance) => Column(
  //   crossAxisAlignment: CrossAxisAlignment.start,
  //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //   children: [
  //     normalText(title, textColor: Colors.white, fontSize: 16),
  //     context.read<AuthCtrl>().zeroBet
  //         ? emptyUI
  //         : normalText(
  //             'Agent ' + 'Balance' + ' : ${balance.toCurrencyFormat()}',
  //             textColor: Colors.white,
  //             fontSize: 12,
  //             fontWeight: FontWeight.w600,
  //           ).withDia(),
  //   ],
  // );

  @override
  Size get preferredSize => const Size.fromHeight(54.0);
}
