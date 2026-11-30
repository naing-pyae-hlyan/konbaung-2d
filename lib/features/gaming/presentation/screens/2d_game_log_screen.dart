import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_history_list.dart';

class GameLogScreen2D extends StatelessWidget {
  const GameLogScreen2D({super.key, this.isWeekly = false});

  final bool isWeekly;

  @override
  Widget build(BuildContext context) => BetHistoryList(
    kind: isWeekly ? BetHistoryKind.weekly2D : BetHistoryKind.daily2D,
  );
}
