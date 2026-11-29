import "package:shwebo2d_v2/core_exp.dart";
import "package:shwebo2d_v2/features/auth/presentation/widgets/profile_refresh_button.dart";
import "package:shwebo2d_v2/features/information/presentation/screens/noti_screen.dart";
import "package:shwebo2d_v2/features/main_layout/home_screen.dart";
import "package:shwebo2d_v2/features/main_layout/setting_screen.dart";
import "package:shwebo2d_v2/features/main_layout/summary_screen.dart";
import "package:shwebo2d_v2/features/main_layout/wallet_screen.dart";

class MainLayoutScreen extends StatefulWidget {
  final bool refreshProfile;

  const MainLayoutScreen({super.key, this.refreshProfile = false});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  int _selectedIndex = 0;
  late AuthCubit _authCubit;

  Future<void> _checkVersionUpdate() async {
    UiUxUtils.checkAndVersionUpdate(
      context,
      latestVersion: _authCubit.loginData?.version,
      showToast: false,
    );
  }

  Future<void> _requestNotificationPermission({
    required Function() onCompleted,
  }) async {
    if (await FCMUtils.checkNotificationPermission()) {
      onCompleted();
      return;
    }
    if (!mounted) return;
    MyAlertDialog.show(
      context,
      type: AlertType.info,
      title: "Notification Permission",
      description:
          "Allow notification permission to receive important updates.",
      onTapActionButtonNeedPop: true,
      actionButtonLabel2: "Decline",
      onTapActionButton2: onCompleted,
      actionButtonLabel: "Allow",
      onTapActionButton: () async {
        await FCMUtils.requestNotificationPermission();
        onCompleted();
      },
    );
  }

  Future<void> _checkNotificationPermission() async {
    if (await FCMUtils.checkNotificationPermission()) {
      final fcmToken = await FCMUtils.getFcmToken();
      if (fcmToken != null) {
        printDebugLog(tag: 'FCM', log: fcmToken);
        await SpServices.setFCMToken(fcmToken);
      }
      NotificationHelper.configure();
      return;
    }

    if (!mounted) return;
    MyAlertDialog.show(
      context,
      type: AlertType.warning,
      title: "Oops, Permission is Denied!",
      description:
          "Please allow notification permission \nSystem->Settings to receive important updates.",
      onTapActionButton: () {},
    );
  }

  @override
  void initState() {
    super.initState();
    _authCubit = context.read<AuthCubit>();
    doAfterBuild(() {
      _requestNotificationPermission(onCompleted: _checkNotificationPermission);
      _checkVersionUpdate();
    });
  }

  void _onItemTap(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  List<Widget> _tabs() => [
    MainHomeScreen(refreshProfile: widget.refreshProfile),
    MainWalletScreen(),
    MainSummaryScreen(),
    MainSettingScreen(),
  ];
  @override
  Widget build(BuildContext context) {
    final isHome = _selectedIndex == 0;
    final shellTheme = ThemeData(
      iconTheme: const IconThemeData(color: Colors.white, size: 24),
    );
    final actions = [
      if (_selectedIndex != 2) ProfileRefreshButton(isHome: isHome),
      IconButton(
        tooltip: isHome ? "အသိပေးချက်များ" : null,
        icon: Icon(
          isHome ? Icons.notifications_none_rounded : Bootstrap.bell,
          color: Colors.white,
          size: isHome ? 24 : 20,
        ),
        onPressed: () {
          context.push(const NotiScreen());
        },
      ),
    ];
    final appBar = isHome
        ? _buildHomeAppBar(context, actions)
        : MyAppBar(title: appName, centerTitle: false, actions: actions);

    return Theme(
      data: shellTheme,
      child: Scaffold(
        backgroundColor: scaffoldBackgroundColor,
        appBar: PreferredSize(
          preferredSize: appBar.preferredSize,
          child: Theme(
            data: AppTheme.light.copyWith(
              iconButtonTheme: IconButtonThemeData(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.19),
                  foregroundColor: Colors.white,
                  overlayColor: Colors.white,
                  fixedSize: const Size.square(48),
                  visualDensity: VisualDensity.standard,
                  tapTargetSize: MaterialTapTargetSize.padded,
                  shape: const CircleBorder(),
                ),
              ),
            ),
            child: appBar,
          ),
        ),
        body: _tabs()[_selectedIndex],
        bottomNavigationBar: _buildBottomNavigationBar(),
      ),
    );
  }

  AppBar _buildHomeAppBar(BuildContext context, List<Widget> actions) {
    const titleSpacing = 16.0;
    const actionPadding = 8.0;
    const actionSpacing = 4.0;
    const actionTouchWidth = 48.0;
    final title = headerText(
      appName,
      textColor: Colors.white,
      fontFamily: AppTheme.fontFamily,
      fontSize: 20,
      height: 1.2,
      maxLine: null,
      textScaler: null,
    );
    final titleWidth =
        context.width -
        2 * titleSpacing -
        actions.length * actionTouchWidth -
        (actions.length - 1) * actionSpacing -
        actionPadding;
    final titlePainter = TextPainter(
      text: TextSpan(text: title.data, style: title.style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: titleWidth.clamp(0.0, double.infinity));
    final toolbarHeight = (titlePainter.height + 16)
        .clamp(kToolbarHeight, double.infinity)
        .ceilToDouble();
    titlePainter.dispose();

    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: false,
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      titleSpacing: titleSpacing,
      toolbarHeight: toolbarHeight,
      title: title,
      actionsPadding: const EdgeInsets.only(right: actionPadding),
      actions: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: actionSpacing,
          children: actions,
        ),
      ],
    );
  }

  Widget _buildBottomNavigationBar() {
    return AppBottomNavBar(
      selectedIndex: _selectedIndex,
      onDestinationSelected: _onItemTap,
      items: const [
        AppNavItem(
          icon: Bootstrap.house,
          selectedIcon: Bootstrap.house_fill,
          label: "ပင်မ",
        ),
        AppNavItem(
          icon: Icons.account_balance_wallet_outlined,
          selectedIcon: Icons.account_balance_wallet,
          label: "ပိုက်ဆံအိတ်",
        ),
        AppNavItem(
          icon: Bootstrap.file_earmark_text,
          selectedIcon: Bootstrap.file_earmark_text_fill,
          label: "စာရင်းချုပ်",
        ),
        AppNavItem(
          icon: Bootstrap.gear,
          selectedIcon: Bootstrap.gear_fill,
          label: "ကျွန်ုပ်",
        ),
      ],
    );
  }
}
