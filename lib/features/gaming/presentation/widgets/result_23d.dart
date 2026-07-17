import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/live_score_resp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/live_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/live_state.dart';

class Result23d extends StatefulWidget {
  final Function() onTap;
  const Result23d({super.key, required this.onTap});

  @override
  State<Result23d> createState() => _Result23dState();
}

class _Result23dState extends State<Result23d> {
  late LiveCubit liveCubit;

  @override
  void initState() {
    super.initState();
    liveCubit = context.read<LiveCubit>();
    doAfterBuild(() {
      liveCubit.live();
    });
  }

  LiveScoreData _displayData(LiveState state) {
    if (state is LiveScoreLoaded) {
      return state.success.liveData ??
          liveCubit.lastKnownLiveScore ??
          tempLiveScoreResp();
    }
    return liveCubit.lastKnownLiveScore ?? tempLiveScoreResp();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LiveCubit, LiveState>(
      buildWhen: (previous, current) => current is LiveScoreState,
      builder: (_, state) {
        final data = _displayData(state);
        return _buildCard(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _textWidget(
                data.last2D,
                data.last2DDate.ddMMMyyyyE,
                data.last2DTime,
              ),
              horizontalWidth8,
              _textWidget(data.last3D, data.last3Ddate.ddMMMyyyyE, "3:30 PM"),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCard({required Widget child}) => MyCard(
    margin: EdgeInsets.zero,
    child: Column(
      children: [
        Clickable(
          onTap: widget.onTap,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(defaultRadius),
            topRight: Radius.circular(defaultRadius),
          ),
          child: Container(
            width: double.maxFinite,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(defaultRadius),
                topRight: Radius.circular(defaultRadius),
              ),
              color: primaryColor,
            ),
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                headerText(
                  "ပေါက်စဥ်များ ကြည့်ရန် နှိပ်ပါ",
                  fontSize: 14,
                  textColor: Colors.white,
                ),
                horizontalWidth8,
                const Icon(Bootstrap.chevron_double_right, size: 16),
              ],
            ),
          ),
        ),
        verticalHeight8,
        child,
        verticalHeight16,
      ],
    ),
  );

  Widget _textWidget(String? result, String? date, String? time) => SizedBox(
    width: context.width * 0.4,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        headerText(result, fontSize: 48, textColor: primaryColor),
        normalText(date, textColor: descriptionColor, fontSize: 12, height: 1),
        normalText(time, textColor: descriptionColor, fontSize: 12, height: 1),
      ],
    ),
  );
}
