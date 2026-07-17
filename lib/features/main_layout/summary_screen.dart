import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_game_log_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/3d_game_log_screen.dart';

class MainSummaryScreen extends StatefulWidget {
  const MainSummaryScreen({super.key});

  @override
  State<MainSummaryScreen> createState() => _MainSummaryScreenState();
}

class _MainSummaryScreenState extends State<MainSummaryScreen> {
  // with SingleTickerProviderStateMixin {
  // late TabController _tabController;

  // final List<Widget> _tabBarViews = const [
  //   GameLogScreen2D(),
  //   GameLogScreen2D(isWeekly: true),
  //   GameLogScreen3D(),
  // ];

  @override
  void initState() {
    super.initState();
    // _tabController = TabController(length: _tabBarViews.length, vsync: this);
  }

  @override
  void dispose() {
    // _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = context.width;
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(width: width),
          verticalHeight8,
          ActionButton(
            width: width * 0.65,
            label: "2D ထိုးစာရင်းများကြည့်ရန်",
            onPressed: () {
              context.push(const GameLogScreen2D(isWeekly: false));
            },
            // fitSize: true,
          ),
          verticalHeight16,
          ActionButton(
            width: width * 0.65,
            label: "3D ထိုးစာရင်းများကြည့်ရန်",
            onPressed: () {
              context.push(const GameLogScreen3D());
            },
            // fitSize: true,
          ),
          verticalHeight16,
          ActionButton(
            width: width * 0.65,
            label: "အပါတ်စဥ် စာရင်းများကြည့်ရန်",
            onPressed: () {
              context.push(const GameLogScreen2D(isWeekly: true));
            },
            // fitSize: true,
          ),

          // Container(
          //   height: 56,
          //   margin: const EdgeInsets.symmetric(horizontal: 8),
          //   decoration: BoxDecoration(
          //     color: Colors.white,
          //     borderRadius: BorderRadius.circular(defaultRadius),
          //     boxShadow: [
          //       BoxShadow(
          //         color: Colors.black.withValues(alpha: 0.15),
          //         blurRadius: 4,
          //         offset: const Offset(0, 2),
          //       ),
          //     ],
          //   ),
          //   child: TabBar(
          //     controller: _tabController,
          //     isScrollable: false,
          //     padding: EdgeInsets.symmetric(vertical: 4, horizontal: 4),
          //     indicatorSize: TabBarIndicatorSize.tab,
          //     labelPadding: EdgeInsets.zero,
          //     dividerColor: Colors.transparent,
          //     indicator: BoxDecoration(
          //       color: primaryColor,
          //       borderRadius: BorderRadius.circular(defaultRadius),
          //     ),
          //     labelColor: Colors.white,
          //     unselectedLabelColor: primaryColor,
          //     labelStyle: const TextStyle(
          //       fontSize: 16,
          //       fontFamily: "Pyidaungsu",
          //       fontWeight: FontWeight.bold,
          //     ),
          //     tabs: const [
          //       Tab(text: "2D စာရင်း"),
          //       Tab(text: "2D(Weekly)"),
          //       Tab(text: "3D စာရင်း"),
          //     ],
          //   ),
          // ),
          // Expanded(
          //   child: Padding(
          //     padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          //     child: TabBarView(
          //       controller: _tabController,
          //       physics: const NeverScrollableScrollPhysics(),
          //       children: _tabBarViews,
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}
