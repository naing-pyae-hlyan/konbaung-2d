import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_cubit.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_state.dart';
import 'package:shwebo2d_v2/features/ranking/presentation/widgets/ranking_view.dart';

class HomeRankingScreen extends StatefulWidget {
  const HomeRankingScreen({super.key});

  @override
  State<HomeRankingScreen> createState() => _HomeRankingScreenState();
}

class _HomeRankingScreenState extends State<HomeRankingScreen> {
  int _currentIndex = 0;
  late InfoCubit _infoCubit;
  @override
  void initState() {
    _infoCubit = context.read<InfoCubit>();
    super.initState();
    doAfterBuild(() {
      _infoCubit.fetchWinners();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: MyAppBar(
        title: "ကံထူးရှင်များ",
        appBarColor: rubyColor3,
        automaticallyImplyLeading: true,
        centerTitle: false,
        elevation: 0,
        actions: [
          // headerText(_currentIndex == 0 ? "2D" : "3D", textColor: Colors.white),
        ],
      ),
      body: BlocBuilder<InfoCubit, InfoState>(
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
            return RankingView(winners: _currentIndex == 0 ? two : three);
          }
          return emptyUI;
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: rubyColor3,
        currentIndex: _currentIndex,
        showUnselectedLabels: false,
        onTap: (index) {
          if (_currentIndex == index) return;
          setState(() {
            _currentIndex = index;
          });
        },
        selectedLabelStyle: TextStyle(
          fontSize: 16,
          fontFamily: "Pyidaungsu",
          color: Colors.white,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 16,
          fontFamily: "Pyidaungsu",
          color: Colors.white,
        ),
        fixedColor: Colors.white,
        items: [
          BottomNavigationBarItem(
            icon: headerText("2D", fontSize: 24, textColor: Colors.white),
            label: "ကံထူးရှင်များ",
          ),
          BottomNavigationBarItem(
            icon: headerText("3D", fontSize: 24, textColor: Colors.white),
            label: "ကံထူးရှင်များ",
          ),
        ],
      ),
    );
  }
}
