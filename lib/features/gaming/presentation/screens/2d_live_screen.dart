import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/live_score_resp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/live_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/live_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/fade_inout_animate_widget.dart';

class LiveScreen2D extends StatefulWidget {
  const LiveScreen2D({super.key});

  @override
  State<LiveScreen2D> createState() => _LiveScreen2DState();
}

class _LiveScreen2DState extends State<LiveScreen2D> {
  late LiveCubit liveCubit;
  @override
  void initState() {
    super.initState();
    liveCubit = context.read<LiveCubit>();
    doAfterBuild(() {
      liveCubit.fetchLive();
    });
  }

  @override
  void dispose() {
    liveCubit.stopPolling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: MyAppBar(
        title: appName,
        centerTitle: false,
        automaticallyImplyLeading: true,
      ),
      body: BlocBuilder<LiveCubit, LiveState>(
        buildWhen: (previous, current) => current is LiveScoreState,
        builder: (_, state) {
          LiveScoreData data = tempLiveScoreResp();
          if (state is LiveScoreLoaded) {
            data = state.success.liveData ?? tempLiveScoreResp();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildLiveNumber(data), verticalHeight16,

                /// no need to change UI with animation
                _dayModeCommonContainer(
                  context,
                  time: '12:01 PM',
                  dayMode: 'မနက်ထွက်ချိန်',
                  number: '${data.m2D}',
                  timeCheck: false,
                ),
                verticalHeight4,

                /// no need to change UI with animation
                _dayModeCommonContainer(
                  context,
                  time: '4:30 PM',
                  dayMode: 'ညနေထွက်ချိန်',
                  number: '${data.e2D}',
                  timeCheck: false,
                ),
                verticalHeight8,

                /// Morning [Modern] and [Internet]
                _timeModeCommonContainer(
                  time: '9:30 AM',
                  modern: 'Modern',
                  modernValue: data.mModern,
                  internet: 'Internet',
                  internetValue: data.mInternet,
                ),
                verticalHeight4,

                /// Morning [Modern] and [Internet]
                _timeModeCommonContainer(
                  time: '2:00 PM',
                  modern: 'Modern',
                  modernValue: data.eModern,
                  internet: 'Internet',
                  internetValue: data.eInternet,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLiveNumber(LiveScoreData data) {
    return FadeInoutAnimateWidget(
      child1: Column(
        children: [
          headerText(
            data.live ?? "--",
            textColor: primaryColor,
            fontSize: 96,
            fontWeight: FontWeight.w900,
            shadows: [BoxShadow(color: descriptionColor, offset: Offset(0, 1))],
          ),
          _setValueRow(data.liveSet, data.liveValue),
          verticalHeight12,
          _updateTime(data.lastUpdate.ddMMMyyyyHHmmss),
        ],
      ),
      child2: emptyUI,
    );
  }

  Widget _dayModeCommonContainer(
    BuildContext context, {
    required String time,
    required String dayMode,
    required String number,
    required bool timeCheck,
  }) {
    return MyCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: [
            normalText(
              "$dayMode : $time",
              fontWeight: FontWeight.bold,
              fontFamily: "Pyidaungsu",
              textColor: Colors.grey[800],
            ),
            _animatedWidget(
              number,
              timeCheck,
              size: 32,
              align: TextAlign.right,
              color: darkBlue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _timeModeCommonContainer({
    required String time,
    required String modern,
    required String? modernValue,
    required String internet,
    required String? internetValue,
  }) {
    return MyCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _setValText(time, textColor: Colors.grey[800]),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _setValText(modern, textColor: Colors.grey),
                _setValText(modernValue, textColor: primaryColor),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _setValText(internet, textColor: Colors.grey),
                _setValText(internetValue, textColor: primaryColor),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _setValueRow(String? set, String? value) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceAround,
    children: <Widget>[_setValText('Set - $set'), _setValText('Val - $value')],
  );

  Widget _updateTime(String time) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: <Widget>[
      Icon(Bootstrap.clock_history, size: 18.0, color: Colors.grey),
      horizontalWidth8,
      normalText(time, fontSize: 16.0, maxLine: 2, textColor: Colors.grey),
    ],
  );

  Widget _setValText(
    String? text, {
    Color? textColor,
    double size = 14,
    TextAlign align = TextAlign.center,
  }) {
    return normalText(
      text,
      textAlign: align,
      fontSize: size,
      textColor: textColor ?? primaryColor,
      fontWeight: FontWeight.bold,
      maxLine: 2,
    );
  }

  Widget _animatedWidget(
    String modernOrInternet,
    bool isLive, {
    Color? color,
    double size = 18,
    TextAlign align = TextAlign.center,
  }) {
    return Expanded(
      child: isLive
          ? FadeInoutAnimateWidget(
              child1: _setValText(
                modernOrInternet,
                size: size,
                align: align,
                textColor: color ?? primaryColor,
              ),
              child2: Container(),
            )
          : _setValText(
              modernOrInternet,
              size: size,
              align: align,
              textColor: color ?? primaryColor,
            ),
    );
  }
}
