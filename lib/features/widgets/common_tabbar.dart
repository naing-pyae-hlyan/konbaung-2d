import 'package:shwebo2d_v2/core_exp.dart';

class CommonTabbar extends StatelessWidget {
  final TabController tabController;
  final List<Tab> tabs;
  final Color? bgColor;
  final Color? indicatorColor;
  const CommonTabbar({
    super.key,
    required this.tabController,
    required this.tabs,
    this.bgColor,
    this.indicatorColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor ?? Colors.white,
        borderRadius: BorderRadius.circular(defaultRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: tabController,
        padding: EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        indicatorSize: TabBarIndicatorSize.tab,
        labelPadding: EdgeInsets.zero,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: indicatorColor ?? rubyColor3,
          borderRadius: BorderRadius.circular(defaultRadius),
        ),
        labelColor: bgColor ?? Colors.white,
        unselectedLabelColor: indicatorColor ?? rubyColor3,
        labelStyle: const TextStyle(
          fontSize: 16,
          fontFamily: "Pyidaungsu",
          fontWeight: FontWeight.bold,
        ),
        tabs: tabs,
      ),
    );
  }
}
