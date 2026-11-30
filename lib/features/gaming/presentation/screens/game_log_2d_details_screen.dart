import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_history_detail_list.dart';

class GameLog2DDetailsScreen extends StatelessWidget {
  const GameLog2DDetailsScreen({
    super.key,
    required this.data,
    required this.za,
  });

  final GameLogDataModel data;
  final int za;

  @override
  Widget build(BuildContext context) => BetHistoryDetailList(
    title: '2D ထိုးစာရင်း အသေးစိတ်',
    date: data.date.ddMMMyyyy,
    logs: [data],
    multiplier: za,
    reverseMultiplier: za,
  );
}
