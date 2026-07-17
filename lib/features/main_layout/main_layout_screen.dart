import "package:convex_bottom_bar/convex_bottom_bar.dart";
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
    return StyleProvider(
      style: BottomNavBarStyle(),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          ConvexAppBar(
            style: TabStyle.react,
            top: -18,
            height: 54,
            curveSize: 100,
            backgroundColor: primaryColor,
            items: const [
              TabItem(
                icon: Icon(Bootstrap.house, size: 18),
                activeIcon: Icon(Bootstrap.house_fill),
                title: "ပင်မ",
              ),
              TabItem(
                icon: Icon(Icons.account_balance_wallet_outlined, size: 18),
                activeIcon: Icon(Icons.account_balance_wallet),
                title: "ပိုက်ဆံအိတ်",
              ),
              TabItem(
                icon: Icon(Bootstrap.file_earmark_text, size: 18),
                activeIcon: Icon(Bootstrap.file_earmark_text_fill),
                title: "စာရင်းချုပ်",
              ),
              TabItem(
                icon: Icon(Bootstrap.gear, size: 18),
                activeIcon: Icon(Bootstrap.gear_fill),
                title: "ကျွန်ုပ်",
              ),
            ],
            onTap: _onItemTap,
          ),
          IgnorePointer(
            child: SafeArea(
              child: SizedBox(
                height: 50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(child: SizedBox(height: 50)),
                    const Expanded(child: SizedBox(height: 50)),
                    Expanded(
                      child: Center(
                        child: buildSummaryTabShowcase(
                          key: _showcaseTabSummaryKey,
                          child: IconButton(
                            onPressed: () {},
                            icon: Icon(Icons.circle, color: Colors.transparent),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: buildSettingsTabShowcase(
                          key: _showcaseTabSettingsKey,
                          child: IconButton(
                            onPressed: () {},
                            icon: Icon(Icons.circle, color: Colors.transparent),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
