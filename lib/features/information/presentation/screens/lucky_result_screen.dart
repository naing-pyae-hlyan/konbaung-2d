import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/data/models/results_resp.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_cubit.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_state.dart';
import 'package:shwebo2d_v2/features/information/presentation/widgets/switch2d3d.dart';

class LuckyResultScreen extends StatefulWidget {
  const LuckyResultScreen({super.key});

  @override
  State<LuckyResultScreen> createState() => _LuckyResultScreenState();
}

class _LuckyResultScreenState extends State<LuckyResultScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late InfoCubit infoCubit;
  final switchIs2DListener = ValueNotifier<bool>(true);

  @override
  void initState() {
    super.initState();
    infoCubit = context.read<InfoCubit>();
    _tabController = TabController(length: 2, vsync: this);
    doAfterBuild(() {
      infoCubit.fetchResults();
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
          title: "ပေါက်ဂဏန်းများ",
          automaticallyImplyLeading: true,
          centerTitle: false,
          elevation: 0,
        ),
        body: SafeArea(
          child: Column(
            children: [
              CommonTabbar(
                tabController: _tabController,
                indicatorColor: primaryColor,
                tabs: [
                  Tab(text: "2D ထွက်ဂဏန်းများ"),
                  Tab(text: "3D ထွက်ဂဏန်းများ"),
                ],
              ),
              Expanded(
                child: BlocBuilder<InfoCubit, InfoState>(
                  buildWhen: (previous, current) => current is InfoResultsState,
                  builder: (context, state) {
                    if (state is InfoResultsLoading) {
                      return MyLinearProgressBar();
                    }
                    if (state is InfoResultsFail) {
                      if (state.err.code == 401) {
                        MyAlertDialog.showErrorDialog(context, err: state.err);
                        return emptyUI;
                      }
                      return Center(child: normalText(state.err.message));
                    }

                    if (state is InfoResultsLoaded) {
                      final ResultsData? data = state.resp.data;
                      return TabBarView(
                        controller: _tabController,
                        children: [
                          _buildResults2D(data?.results2D ?? []),
                          _buildResults3D(data?.results3D ?? []),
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

  Widget _buildResults2D(List<Result2D> results2D) {
    if (results2D.isEmpty) {
      return _build404Text();
    }
    return ListView.separated(
      itemCount: results2D.length,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(top: 12),
      separatorBuilder: (_, _) => verticalHeight12,
      itemBuilder: (_, index) => _build2DTile(results2D[index]),
    );
  }

  Widget _build2DTile(Result2D result) {
    return MyCard(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(Bootstrap.calendar4, color: primaryColor, size: 16),
                horizontalWidth8,
                normalText(result.date.ddMMMyyyyE, fontWeight: FontWeight.bold),
              ],
            ),
            const MyDivider(),
            _IconWithLabel(
              label: "မနက် (Morning)",
              value: result.morning,
              isMorning: true,
            ),
            _IconWithLabel(
              label: "ညနေ (Evening)",
              value: result.evening,
              isMorning: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults3D(List<Result3D> results3D) {
    if (results3D.isEmpty) {
      return _build404Text();
    }
    return ListView.separated(
      itemCount: results3D.length,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(top: 12),
      separatorBuilder: (_, _) => verticalHeight12,
      itemBuilder: (_, index) => _build3DTile(results3D[index]),
    );
  }

  Widget _build3DTile(Result3D result) {
    return MyCard(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(Bootstrap.calendar4, color: primaryColor, size: 16),
                horizontalWidth8,
                normalText(result.date.ddMMMyyyyE, fontWeight: FontWeight.bold),
              ],
            ),
            const MyDivider(),
            headerText(
              result.number,
              fontSize: 48,
              shadows: [
                BoxShadow(
                  color: darkBlue.withValues(alpha: 0.75),
                  offset: Offset(0, 2),
                ),
              ],
              textColor: darkBlue,
              fontWeight: FontWeight.bold,
            ),
          ],
        ),
      ),
    );
  }

  // ignore: unused_element
  Widget _IconWithLabel({
    required String label,
    required String? value,
    required bool isMorning,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          isMorning ? Bootstrap.brightness_high : Bootstrap.moon,
          color: isMorning ? Colors.orange : primaryColor,
          size: 16,
        ),
        horizontalWidth8,
        normalText(label),
        Expanded(
          child: headerText(
            value,
            textAlign: TextAlign.end,
            fontSize: 28,
            textColor: isMorning ? darkBlue : Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _build404Text() => Container(
    width: context.width - 16,
    alignment: Alignment.center,
    child: Center(
      child: normalText('အချက်လက်များရှာမတွေ့ပါ။', textColor: primaryColor),
    ),
  );
}
