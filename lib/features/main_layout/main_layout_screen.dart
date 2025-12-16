import "package:shwebo2d_v2/core_exp.dart";
import "package:shwebo2d_v2/features/main_layout/home_screen.dart";
import "package:shwebo2d_v2/features/main_layout/setting_screen.dart";
import "package:shwebo2d_v2/features/main_layout/summary_screen.dart";
import "package:shwebo2d_v2/features/main_layout/wallet_screen.dart";

class MainLayoutScreen extends StatefulWidget {
  const MainLayoutScreen({super.key});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  int _selectedIndex = 0;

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
        appBar: MyAppBar(title: "Shwebo2D"),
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
