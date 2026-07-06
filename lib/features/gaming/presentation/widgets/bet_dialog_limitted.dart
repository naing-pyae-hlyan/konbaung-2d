import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/live_state.dart';
import '../../data/models/limitted_numbers_model.dart';
import '../bloc/live_cubit.dart';

class BetLimittedDialog {
  static void show(BuildContext context) =>
      BaseDialog.show(context, child: const _BetLimittedDialog());
}

class _BetLimittedDialog extends StatefulWidget {
  const _BetLimittedDialog();

  @override
  State<_BetLimittedDialog> createState() => __BetLimittedDialogState();
}

class __BetLimittedDialogState extends State<_BetLimittedDialog> {
  late LiveCubit _liveCubit;

  @override
  void initState() {
    super.initState();
    _liveCubit = context.read<LiveCubit>();
    doAfterBuild(() {
      _liveCubit.fetchFullNumbers();
    });
  }

  @override
  void dispose() {
    _liveCubit.stopPolling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LiveCubit, LiveState>(
      buildWhen: (previous, current) => current is LiveLimittedState,
      builder: (context, state) {
        LimittedNumbersData data = tempLimittedNumbersData;
        if (state is LiveLimittedLoaded) {
          data = state.limitted;
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.only(top: 24, bottom: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              headerText(data.title, maxLine: 100),
              verticalHeight4,
              normalText(
                data.updated?.formatHHmmAAA,
                maxLine: 2,
                textColor: descriptionColor,
              ),
              verticalHeight8,
              Wrap(
                children: List.generate(
                  (data.limittedNumbers).length,
                  (index) => _numberTile(data.limittedNumbers[index]),
                ),
              ),
              verticalHeight8,
              if (data.colorDescriptions.isNotEmpty) ...[
                const MyDivider(),
                verticalHeight4,
                SizedBox(
                  height: 28,
                  child: ListView.builder(
                    shrinkWrap: true,
                    scrollDirection: Axis.horizontal,
                    itemCount: data.colorDescriptions.length,
                    itemBuilder: (_, i) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.circle,
                            size: 16,
                            color: data.colorDescriptions[i].color,
                          ),
                          horizontalWidth2,
                          normalText(data.colorDescriptions[i].description),
                          horizontalWidth16,
                        ],
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _numberTile(LimittedNumber? fullNumber) => fullNumber == null
      ? emptyUI
      : Container(
          margin: const EdgeInsets.all(2),
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: primaryColor),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              normalText(
                fullNumber.number,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              verticalHeight4,
              _colorIndicator(
                fullNumber.color,
                indicator: fullNumber.available,
              ),
            ],
          ),
        );

  Widget _colorIndicator(Color color, {required int indicator}) => SizedBox(
    width: 32,
    height: 4,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        backgroundColor: color.withValues(alpha: 0.25),
        valueColor: AlwaysStoppedAnimation(color),
        value: indicator / 100,
      ),
    ),
  );
}
