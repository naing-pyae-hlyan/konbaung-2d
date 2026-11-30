import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/live_score_resp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/live_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/live_state.dart';

class Result23d extends StatefulWidget {
  final VoidCallback? onTap;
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
      builder: (context, state) {
        final scheme = Theme.of(context).colorScheme;
        final data = _displayData(state);
        final results = [
          _WinningResult(
            label: '2D ပေါက်စဉ်',
            value: data.last2D,
            date: data.last2DDate.ddMMMyyyy,
            time: data.last2DTime,
          ),
          _WinningResult(
            label: '3D ပေါက်စဉ်',
            value: data.last3D,
            date: data.last3Ddate.ddMMMyyyy,
            time: '3:30 PM',
          ),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                headerText(
                  'ပေါက်စဉ်များ',
                  fontSize: AppFontSize.heading,
                  textColor: scheme.onSurface,
                  fontFamily: null,
                  maxLine: null,
                  textScaler: null,
                ),
                if (widget.onTap != null)
                  FilledButton.tonalIcon(
                    onPressed: widget.onTap,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: primaryColor,
                      backgroundColor: primaryTonalColor,
                    ),
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.chevron_right),
                    label: normalText(
                      'မှတ်တမ်းကြည့်ရန်',
                      fontSize: AppFontSize.label,
                      textAlign: TextAlign.center,
                      textColor: scheme.primary,
                      fontFamily: null,
                      maxLine: null,
                      textScaler: null,
                    ),
                  ),
              ],
            ),
            verticalHeight12,
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = 12.0;
                final minCardWidth =
                    24 +
                    1.8 *
                        MediaQuery.textScalerOf(
                          context,
                        ).scale(AppFontSize.resultNumber);
                if (constraints.maxWidth < 2 * minCardWidth + gap) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: gap,
                    children: results,
                  );
                }
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: gap,
                    children: [
                      for (final result in results) Expanded(child: result),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _WinningResult extends StatelessWidget {
  const _WinningResult({
    required this.label,
    required this.value,
    required this.date,
    required this.time,
  });

  final String label;
  final String? value;
  final String date;
  final String? time;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 8,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: primaryTonalColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: headerText(
                  label,
                  textAlign: TextAlign.center,
                  textColor: scheme.primary,
                  fontSize: AppFontSize.label,
                  fontFamily: null,
                  maxLine: null,
                  textScaler: null,
                ),
              ),
            ),
            headerText(
              value,
              textAlign: TextAlign.center,
              textColor: scheme.primary,
              fontSize: AppFontSize.resultNumber,
              fontWeight: FontWeight.w800,
              height: 1.15,
              fontFamily: null,
              maxLine: null,
              textScaler: null,
            ),
            headerText(
              date,
              textAlign: TextAlign.center,
              textColor: scheme.onSurface,
              fontSize: AppFontSize.caption,
              fontFamily: null,
              maxLine: null,
              textScaler: null,
            ),
            normalText(
              time,
              textAlign: TextAlign.center,
              textColor: scheme.onSurfaceVariant,
              fontSize: AppFontSize.caption,
              fontFamily: null,
              maxLine: null,
              textScaler: null,
            ),
          ],
        ),
      ),
    );
  }
}
