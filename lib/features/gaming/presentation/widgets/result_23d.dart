import 'package:shwebo2d_v2/core_exp.dart';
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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LiveCubit, LiveState>(
      buildWhen: (previous, current) => current is LiveScoreState,
      builder: (_, state) {
        if (state is LiveScoreLoaded) {
          final data = state.success.liveData ?? tempLiveScoreResp();
          final isEvening = UiUxUtils.checkIfIsEvening();

          return _buildCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _textWidget(
                  isEvening ? data.m2D : data.e2D,
                  DateTime.now().toLocal().ddMMMyyyyE,
                  isEvening ? "12:01 PM" : "4:30 PM",
                ),
                horizontalWidth8,
                _textWidget(data.last3D, data.last3Ddate.ddMMMyyyyE, "3:30 PM"),
              ],
            ),
          );
        }

        return _buildCard(child: _defaultWidget());
      },
    );
  }

  Widget _buildCard({required Widget child}) => Card(
    margin: EdgeInsets.zero,
    elevation: 4,
    color: Colors.white,
    surfaceTintColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(defaultRadius),
    ),
    shadowColor: purpleBackgroundColor,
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
                  "ကံထူးရှင်များ နှင့် ထီပေါက်စဥ်များ",
                  fontSize: 14,
                  textColor: Colors.white,
                ),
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

  Widget _defaultWidget() => Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _textWidget("--", "----", "--"),
        horizontalWidth8,
        _textWidget("--", "----", "--"),
      ],
    ),
  );

  Widget _textWidget(String? result, String? date, String? time) => SizedBox(
    // color: Colors.amber,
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
