import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/presentation/screens/lucky_result_screen.dart';
import 'package:shwebo2d_v2/features/information/presentation/screens/lucky_winner_screen.dart';
import 'package:shwebo2d_v2/features/widgets/history_action_card.dart';

class HomeLuckyScreen extends StatefulWidget {
  const HomeLuckyScreen({super.key});

  @override
  State<HomeLuckyScreen> createState() => _HomeLuckyScreenState();
}

class _HomeLuckyScreenState extends State<HomeLuckyScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<Widget> _tabBarViews = const [
    LuckyWinnerScreen(),
    _ResultHistoryLinks(),
  ];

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
                    Tab(text: "ပေါက်စဉ်များ"),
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

class _ResultHistoryLinks extends StatelessWidget {
  const _ResultHistoryLinks();

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.mainTab,
      child: ListView(
        padding: appPagePadding,
        children: [
          HistoryActionCard(
            title: '2D ပေါက်စဉ်',
            subtitle: 'မနက်ပိုင်းနှင့် ညနေပိုင်း ထွက်ဂဏန်းများ',
            leading: const Icon(
              Icons.calendar_today_outlined,
              color: primaryColor,
            ),
            onTap: () => context.push(const LuckyResultScreen.twoD()),
          ),
          verticalHeight12,
          HistoryActionCard(
            title: '3D ပေါက်စဉ်',
            subtitle: 'ရက်စွဲအလိုက် 3D ထွက်ဂဏန်းများ',
            leading: const Icon(
              Icons.calendar_today_outlined,
              color: primaryColor,
            ),
            onTap: () => context.push(const LuckyResultScreen.threeD()),
          ),
        ],
      ),
    );
  }
}
