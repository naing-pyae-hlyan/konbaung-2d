import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_history_detail_list.dart';

class GameLog2DWeeklyAnd3DDetailsScreen extends StatelessWidget {
  const GameLog2DWeeklyAnd3DDetailsScreen({
    super.key,
    required this.title,
    required this.logs,
    required this.za,
    required this.date,
    required this.is3D,
  });

  final String title;
  final List<GameLogDataModel> logs;
  final int za;
  final String date;
  final bool is3D;

  @override
  Widget build(BuildContext context) => BetHistoryDetailList(
    title: title,
    date: date,
    logs: logs,
    multiplier: za,
    reverseMultiplier: 10,
    is3D: is3D,
  );
}
