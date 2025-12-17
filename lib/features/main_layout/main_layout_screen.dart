import "package:shwebo2d_v2/core_exp.dart";
import "package:shwebo2d_v2/features/main_layout/home_screen.dart";
import "package:shwebo2d_v2/features/main_layout/setting_screen.dart";
import "package:shwebo2d_v2/features/main_layout/summary_screen.dart";
import "package:shwebo2d_v2/features/main_layout/wallet_screen.dart";
import "package:version/version.dart";

class MainLayoutScreen extends StatefulWidget {
  final bool isRegistred;
  const MainLayoutScreen({super.key, required this.isRegistred});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  int _selectedIndex = 0;
  late AuthCubit _authCubit;

  Future<void> _checkVersionUpdate() async {
    if (!CommonUtils.isNativeAndroid) return;
    String v = await PackageInfoUtils.appVersion;
    if (v.isEmpty) v = "10.0.0";

    Version current = Version.parse(v);
    Version latest = Version.parse(_authCubit.loginData?.version ?? ("0.0.0"));
    if (latest > current) {
      // TODO: show version update dialog
    }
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
      // _requestNotificationPermission(
      //   onCompleted: () {
      //     _checkNotificationPermission();
      //   },
      // );
      // _checkVersionUpdate();
    });
  }

  void _onItemTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  final List<Widget> _tabs = const [
    MainHomeScreen(),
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
        appBar: MyAppBar(
          title: appName,
          actions: [
            if (_selectedIndex != 2)
              IconButton(
                icon: const Icon(Bootstrap.arrow_repeat, color: Colors.white),
                onPressed: () async {
                  // To Refresh the ProfileData
                  _authCubit.profile();
                },
              ),
            IconButton(
              icon: const Icon(Bootstrap.bell, color: Colors.white, size: 20),
              onPressed: () {
                // route to noti-page
              },
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          child: _tabs[_selectedIndex],
        ),
        bottomNavigationBar: BottomNavigationBar(
          // backgroundColor: backgroundColor,
          type: BottomNavigationBarType.fixed,
          currentIndex: _selectedIndex,
          onTap: _onItemTap,
          selectedItemColor: primaryColor,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Bootstrap.house, size: 20),
              activeIcon: Icon(Bootstrap.house_fill, color: primaryColor),
              label: 'ပင်မ',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Bootstrap.wallet, size: 20),
              activeIcon: Icon(Bootstrap.wallet, color: primaryColor),
              label: 'ပိုက်ဆံအိပ်',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Bootstrap.file_earmark_text, size: 20),
              activeIcon: Icon(
                Bootstrap.file_earmark_text_fill,
                color: primaryColor,
              ),
              label: 'စာရင်းချုပ်',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Bootstrap.gear, size: 20),
              activeIcon: Icon(Bootstrap.gear_fill, color: primaryColor),
              label: 'ကျွန်ုပ်',
            ),
          ],
        ),
      ),
    );
  }
}
