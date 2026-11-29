import "package:showcaseview/showcaseview.dart";
import "package:shwebo2d_v2/core_exp.dart";
import "package:shwebo2d_v2/features/auth/presentation/widgets/profile_refresh_button.dart";
import "package:shwebo2d_v2/features/information/presentation/screens/noti_screen.dart";
import "package:shwebo2d_v2/features/main_layout/home_screen.dart";
import "package:shwebo2d_v2/features/main_layout/main_layout_showcase_onboarding.dart";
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
  late final ShowcaseView _showcaseView;
  final GlobalKey _showcaseProfileRefreshKey = GlobalKey();
  final GlobalKey _showcaseNotificationBellKey = GlobalKey();
  final GlobalKey _showcaseTabSummaryKey = GlobalKey();
  final GlobalKey _showcaseTabSettingsKey = GlobalKey();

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

  Future<void> _maybeStartOnboarding() async {
    // SpServices.setMainLayoutOnboardingCompleted(false);
    if (await SpServices.isMainLayoutOnboardingCompleted()) return;
    if (!mounted) return;

    if (_showcaseView.isShowcaseRunning) return;

    if (_selectedIndex != 0) {
      setState(() => _selectedIndex = 0);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_showcaseView.isShowcaseRunning) return;
      _showcaseView.startShowCase(
        buildMainLayoutShowcaseKeys(
          profileRefreshKey: _showcaseProfileRefreshKey,
          notificationBellKey: _showcaseNotificationBellKey,
          tabSummaryKey: _showcaseTabSummaryKey,
          tabSettingsKey: _showcaseTabSettingsKey,
        ),
      );
    });
  }

  void _markOnboardingCompleted() {
    SpServices.setMainLayoutOnboardingCompleted(true);
  }

  @override
  void initState() {
    super.initState();
    _authCubit = context.read<AuthCubit>();
    _showcaseView = ShowcaseView.register(
      scope: mainLayoutShowcaseScope,
      onFinish: _markOnboardingCompleted,
      onComplete: (index, key) {
        if (index == MainLayoutShowcaseStepIds.lastStepIndex ||
            key == _showcaseTabSettingsKey) {
          _markOnboardingCompleted();
        }
      },
      onDismiss: (key) {
        if (key == _showcaseTabSettingsKey) {
          _markOnboardingCompleted();
        }
      },
      disableBarrierInteraction: true,
      overlayColor: Colors.black38,
      overlayOpacity: 0.5,
    );
    doAfterBuild(() {
      _requestNotificationPermission(
        onCompleted: () async {
          await _checkNotificationPermission();
          if (mounted) await _maybeStartOnboarding();
        },
      );
      _checkVersionUpdate();
    });
  }

  @override
  void dispose() {
    _showcaseView.unregister();
    super.dispose();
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
    return Theme(
      data: ThemeData(
        iconTheme: const IconThemeData(color: Colors.white, size: 24),
      ),
      child: Scaffold(
        backgroundColor: scaffoldBackgroundColor,
        appBar: MyAppBar(
          title: appName,
          centerTitle: true,
          automaticallyImplyLeading: false,
          actions: [
            if (_selectedIndex != 2)
              buildProfileRefreshShowcase(
                key: _showcaseProfileRefreshKey,
                child: ProfileRefreshButton(isHome: _selectedIndex == 0),
              ),
            buildNotificationBellShowcase(
              key: _showcaseNotificationBellKey,
              child: IconButton(
                icon: const Icon(Bootstrap.bell, color: Colors.white, size: 20),
                onPressed: () {
                  context.push(const NotiScreen());
                },
              ),
            ),
          ],
        ),
        body: _tabs()[_selectedIndex],
        bottomNavigationBar: _buildBottomNavigationBar(),
      ),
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
      iconWrapper: (index, icon) => switch (index) {
        2 => buildSummaryTabShowcase(key: _showcaseTabSummaryKey, child: icon),
        3 => buildSettingsTabShowcase(
          key: _showcaseTabSettingsKey,
          child: icon,
        ),
        _ => icon,
      },
    );
  }
}
