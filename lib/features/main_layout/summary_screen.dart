import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_game_log_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/3d_game_log_screen.dart';

class MainSummaryScreen extends StatefulWidget {
  const MainSummaryScreen({super.key});

  @override
  State<MainSummaryScreen> createState() => _MainSummaryScreenState();
}

class _MainSummaryScreenState extends State<MainSummaryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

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
    return DefaultTabController(
      length: _tabBarViews.length,
      child: Scaffold(
        backgroundColor: scaffoldBackgroundColor,
        body: Column(
          children: [
            Material(
              child: Container(
                height: 56,
                color: Colors.white,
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
                    fontFamily: "Roboto",
                    fontWeight: FontWeight.bold,
                  ),
                  tabs: const [
                    Tab(text: "2D"),
                    Tab(text: "2D(Weekly)"),
                    Tab(text: "3D"),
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

  final List<Widget> _tabBarViews = const [
    GameLogScreen2D(),
    GameLogScreen2D(isWeekly: true),
    GameLogScreen3D(),
  ];
}
