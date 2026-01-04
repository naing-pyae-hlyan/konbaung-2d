import "package:convex_bottom_bar/convex_bottom_bar.dart";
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
        context.pop();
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

  Future<void> _configureNotification() async {}

  @override
  void initState() {
    super.initState();
    _authCubit = context.read<AuthCubit>();
    doAfterBuild(() {
      _requestNotificationPermission(
        onCompleted: () {
          _checkNotificationPermission();
        },
      );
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
            if (_selectedIndex != 2) const ProfileRefreshButton(),
            IconButton(
              icon: const Icon(Bootstrap.bell, color: Colors.white, size: 20),
              onPressed: () {
                context.push(const NotiScreen());
              },
            ),
          ],
        ),

        //  AppBar(
        //   elevation: 0,
        //   backgroundColor: primaryColor,
        //   surfaceTintColor: primaryColor,
        //   title: Column(
        //     crossAxisAlignment: CrossAxisAlignment.start,
        //     mainAxisSize: MainAxisSize.min,
        //     children: [
        //       headerText(
        //         appName,
        //         textColor: Colors.white,
        //         fontFamily: "Roboto",
        //       ),
        //       Row(
        //         crossAxisAlignment: CrossAxisAlignment.start,
        //         children: [
        //           headerText(
        //             "လက်ကျန်ငွေ ",
        //             fontSize: 10,
        //             textColor: blueBackgroundColor,
        //           ),
        //           BlocBuilder<AuthCubit, AuthState>(
        //             buildWhen: (previous, current) =>
        //                 current is ProfileDataState,
        //             builder: (_, sate) {
        //               return headerText(
        //                 _authCubit.gem.toCurrencyFormat(),
        //                 fontSize: 13,
        //                 textColor: blueBackgroundColor,
        //               ).withDia(color: blueBackgroundColor, size: 13);
        //             },
        //           ),
        //         ],
        //       ),
        //     ],
        //   ),
        //   automaticallyImplyLeading: false,
        //   leading: Center(
        //     child: Clickable(
        //       borderRadius: BorderRadius.circular(32),
        //       child: const CircularProfile(size: 32),
        //       onTap: () {
        //         if (_authCubit.alreadyLogin) {
        //           context.push(const AccountInfoScreen());
        //         }
        //       },
        //     ),
        //   ),
        //   centerTitle: false,
        //   titleSpacing: 0,
        //   actions: [
        //     if (_selectedIndex != 2) const ProfileRefreshButton(),
        //     IconButton(
        //       icon: const Icon(Bootstrap.bell, color: Colors.white, size: 20),
        //       onPressed: () {
        //         context.push(const NotiScreen());
        //       },
        //     ),
        //     horizontalWidth8,
        //   ],
        // ),
        body: _tabs()[_selectedIndex],
        bottomNavigationBar: StyleProvider(
          style: BottomNavBarStyle(),
          child: ConvexAppBar(
            style: TabStyle.react,
            top: -18,
            height: 50,
            curveSize: 100,
            backgroundColor: primaryColor,
            items: [
              TabItem(
                icon: const Icon(Bootstrap.house, size: 18),
                activeIcon: const Icon(Bootstrap.house_fill),
                title: "ပင်မ",
              ),
              TabItem(
                icon: const Icon(IonIcons.wallet, size: 18),
                activeIcon: const Icon(IonIcons.wallet),
                title: "ပိုက်ဆံအိပ်",
              ),
              TabItem(
                icon: const Icon(Bootstrap.file_earmark_text, size: 18),
                activeIcon: const Icon(Bootstrap.file_earmark_text_fill),
                title: "စာရင်ချုပ်",
              ),
              TabItem(
                icon: const Icon(Bootstrap.gear, size: 18),
                activeIcon: const Icon(Bootstrap.gear_fill),
                title: "ကျွန်ုပ်",
              ),
            ],
            onTap: _onItemTap,
          ),
        ),
      ),
    );
  }
}
