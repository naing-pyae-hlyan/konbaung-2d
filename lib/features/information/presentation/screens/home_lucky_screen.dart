import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/presentation/screens/lucky_result_screen.dart';
import 'package:shwebo2d_v2/features/information/presentation/screens/lucky_winner_screen.dart';

class HomeLuckyScreen extends StatefulWidget {
  const HomeLuckyScreen({super.key});

  @override
  State<HomeLuckyScreen> createState() => _HomeLuckyScreenState();
}

class _HomeLuckyScreenState extends State<HomeLuckyScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<Widget> _tabBarViews = [LuckyWinnerScreen(), LuckyResultScreen()];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabBarViews.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(
        title: appName,
        automaticallyImplyLeading: true,
        centerTitle: false,
      ),
      body: DefaultTabController(
        length: _tabBarViews.length,
        child: Column(
          children: [
            Material(
              child: Container(
                height: 56,
                color: scaffoldBackgroundColor,
                child: TabBar(
                  controller: _tabController,
                  isScrollable: false,
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelPadding: EdgeInsets.zero,
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(32),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: primaryColor,
                  labelStyle: const TextStyle(
                    fontSize: 15,
                    fontFamily: "Pyidaungsu",
                    fontWeight: FontWeight.bold,
                  ),
                  tabs: const [
                    Tab(text: "ကံထူးရှင်များ"),
                    Tab(text: "ပေါက်စဥ်များ"),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: _tabBarViews,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
