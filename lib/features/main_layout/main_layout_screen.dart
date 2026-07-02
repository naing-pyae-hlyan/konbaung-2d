import "package:convex_bottom_bar/convex_bottom_bar.dart";
import "package:onboarding_overlay/onboarding_overlay.dart";
import "package:shwebo2d_v2/core_exp.dart";
import "package:shwebo2d_v2/features/auth/presentation/widgets/profile_refresh_button.dart";
import "package:shwebo2d_v2/features/information/presentation/screens/noti_screen.dart";
import "package:shwebo2d_v2/features/main_layout/home_screen.dart";
import "package:shwebo2d_v2/features/main_layout/main_layout_onboarding.dart";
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
  final GlobalKey<OnboardingState> _onboardingKey =
      GlobalKey<OnboardingState>();
  late final FocusNode _focusProfileRefresh;
  late final FocusNode _focusNotificationBell;
  late final FocusNode _focusTabSummary;
  late final FocusNode _focusTabSettings;
  List<OnboardingStep>? _onboardingSteps;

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
    // TO Test: Uncomment the below line to show onboarding again for testing
    // await SpServices.setMainLayoutOnboardingCompleted(false);
    if (await SpServices.isMainLayoutOnboardingCompleted()) return;
    if (!mounted) return;

    final onboarding = _onboardingKey.currentState;
    if (onboarding == null) return;
    if (onboarding.controller.isVisible) return;

    if (_selectedIndex != 0) {
      setState(() => _selectedIndex = 0);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _onboardingKey.currentState?.show();
    });
  }

  void _onOnboardingEnd(int index) {
    SpServices.setMainLayoutOnboardingCompleted(true);
  }

  @override
  void initState() {
    super.initState();
    _authCubit = context.read<AuthCubit>();
    _focusProfileRefresh = FocusNode(debugLabel: 'onboarding_profile_refresh');
    _focusNotificationBell = FocusNode(
      debugLabel: 'onboarding_notification_bell',
    );
    _focusTabSummary = FocusNode(debugLabel: 'onboarding_tab_summary');
    _focusTabSettings = FocusNode(debugLabel: 'onboarding_tab_settings');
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
    _focusProfileRefresh.dispose();
    _focusNotificationBell.dispose();
    _focusTabSummary.dispose();
    _focusTabSettings.dispose();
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
    _onboardingSteps ??= buildMainLayoutOnboardingSteps(
      focusNodes: [
        _focusProfileRefresh,
        _focusNotificationBell,
        _focusTabSummary,
        _focusTabSettings,
      ],
      context: context,
    );

    return Theme(
      data: ThemeData(
        iconTheme: const IconThemeData(color: Colors.white, size: 24),
      ),
      child: Onboarding(
        key: _onboardingKey,
        steps: _onboardingSteps!,
        autoSizeTexts: true,
        onEnd: _onOnboardingEnd,
        child: Scaffold(
          backgroundColor: scaffoldBackgroundColor,
          appBar: MyAppBar(
            title: appName,
            centerTitle: true,
            automaticallyImplyLeading: false,
            actions: [
              if (_selectedIndex != 2)
                Focus(
                  focusNode: _focusProfileRefresh,
                  child: const ProfileRefreshButton(),
                ),
              Focus(
                focusNode: _focusNotificationBell,
                child: IconButton(
                  icon: const Icon(
                    Bootstrap.bell,
                    color: Colors.white,
                    size: 20,
                  ),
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
            height: 50,
            curveSize: 100,
            backgroundColor: primaryColor,
            items: const [
              TabItem(
                icon: Icon(Bootstrap.house, size: 18),
                activeIcon: Icon(Bootstrap.house_fill),
                title: "ပင်မ",
              ),
              TabItem(
                icon: Icon(IonIcons.wallet, size: 18),
                activeIcon: Icon(IonIcons.wallet),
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
              child: Row(
                children: [
                  const Expanded(child: SizedBox(height: 50)),
                  const Expanded(child: SizedBox(height: 50)),
                  Expanded(
                    child: Focus(
                      focusNode: _focusTabSummary,
                      child: SizedBox(height: 50),
                    ),
                  ),
                  Expanded(
                    child: Focus(
                      focusNode: _focusTabSettings,
                      child: SizedBox(height: 50),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
