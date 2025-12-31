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
      // _requestNotificationPermission(
      //   onCompleted: () {
      //     _checkNotificationPermission();
      //   },
      // );
      // _checkVersionUpdate();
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
        appBar: AppBar(
          elevation: 0,
          backgroundColor: primaryColor,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              headerText(
                appName,
                textColor: Colors.white,
                fontFamily: "Roboto",
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  headerText(
                    "လက်ကျန်ငွေ ",
                    fontSize: 10,
                    textColor: blueBackgroundColor,
                  ),
                  BlocBuilder<AuthCubit, AuthState>(
                    buildWhen: (previous, current) =>
                        current is ProfileDataState,
                    builder: (_, sate) {
                      return headerText(
                        _authCubit.gem.toCurrencyFormat(),
                        fontSize: 13,
                        textColor: blueBackgroundColor,
                      ).withDia(color: blueBackgroundColor, size: 13);
                    },
                  ),
                ],
              ),
            ],
          ),
          automaticallyImplyLeading: false,
          leading: Center(
            child: Clickable(
              borderRadius: BorderRadius.circular(32),
              child: const CircularProfile(size: 32),
              onTap: () {
                if (_authCubit.alreadyLogin) {
                  context.push(const AccountInfoScreen());
                }
              },
            ),
          ),
          centerTitle: false,
          titleSpacing: 0,
          actions: [
            if (_selectedIndex != 2) const ProfileRefreshButton(),
            IconButton(
              icon: const Icon(Bootstrap.bell, color: Colors.white, size: 20),
              onPressed: () {
                context.push(const NotiScreen());
              },
            ),
            horizontalWidth8,
          ],
        ),

        body: _tabs()[_selectedIndex],
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(62),
            color: Colors.white,
            boxShadow: [
              BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 1),
            ],
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavItem(
                index: 0,
                icon: Bootstrap.house,
                activeIcon: Bootstrap.house_fill,
                label: "ပင်မ",
              ),
              _buildNavItem(
                index: 1,
                icon: IonIcons.wallet,
                activeIcon: IonIcons.wallet,
                label: "ပိုက်ဆံအိပ်",
              ),
              _buildNavItem(
                index: 2,
                icon: Bootstrap.file_earmark_text,
                activeIcon: Bootstrap.file_earmark_text_fill,
                label: "စာရင်းချုပ်",
              ),
              _buildNavItem(
                index: 3,
                icon: Bootstrap.gear,
                activeIcon: Bootstrap.gear_fill,
                label: "ကျွန်ုပ်",
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Navigation Item တစ်ခုချင်းစီကို တည်ဆောက်တဲ့ Function
  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    bool isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => _onItemTap(index),
      borderRadius: BorderRadius.circular(defaultRadius),
      child: Container(
        width: 80,
        color: Colors.transparent, // နှိပ်ရလွယ်အောင်
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              decoration: isSelected
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      color: primaryColor.withValues(alpha: 0.15),
                    )
                  : null,
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 24),
              child: Icon(
                isSelected ? activeIcon : icon,
                color: isSelected ? primaryColor : Colors.grey,
              ),
            ),
            verticalHeight4,
            normalText(
              label,
              textColor: isSelected ? primaryColor : Colors.grey,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w300,
            ),
          ],
        ),
      ),
    );
  }
}
