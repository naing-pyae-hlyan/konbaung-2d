import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_cubit.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_state.dart';
import 'package:shwebo2d_v2/features/ranking/widgets/ranking_view.dart';

class HomeRankingScreen extends StatefulWidget {
  const HomeRankingScreen({super.key});

  @override
  State<HomeRankingScreen> createState() => _HomeRankingScreenState();
}

class _HomeRankingScreenState extends State<HomeRankingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController; 
  late InfoCubit _infoCubit;
  @override
  void initState() {
    _infoCubit = context.read<InfoCubit>();
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    doAfterBuild(() {
      _infoCubit.fetchWinners();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: scaffoldBackgroundColor,
        appBar: MyAppBar(
          title: "ကံထူးရှင်များ",
          appBarColor: rubyColor3,
          automaticallyImplyLeading: true,
          centerTitle: false,
          elevation: 0,
        ),
        body: SafeArea(
          child: Column(
            children: [
              Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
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
                  controller: _tabController,
                  padding: EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelPadding: EdgeInsets.zero,
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    color: rubyColor3,
                    borderRadius: BorderRadius.circular(defaultRadius),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: rubyColor3,
                  labelStyle: const TextStyle(
                    fontSize: 16,
                    fontFamily: "Pyidaungsu",
                    fontWeight: FontWeight.bold,
                  ),
                  tabs: const [
                    Tab(text: "2D ကံထူးရှင်များ"),
                    Tab(text: "3D ကံထူးရှင်များ"),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<InfoCubit, InfoState>(
                  buildWhen: (pre, cur) => cur is InfoWinnersState,
                  builder: (ctx, state) {
                    if (state is InfoWinnersLoading) {
                      return MyLinearProgressBar();
                    }
                    if (state is InfoWinnersFail) {
                      MyAlertDialog.showErrorDialog(context, err: state.err);
                    }
                    if (state is InfoWinnersLoaded) {
                      final two = state.resp.data?.winner2D ?? [];
                      final three = state.resp.data?.winner3D ?? [];

                      return TabBarView(
                        controller: _tabController,
                        children: [
                          RankingView(winners: two),
                          RankingView(winners: three),
                        ],
                      );
                    }
                    return emptyUI;
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
