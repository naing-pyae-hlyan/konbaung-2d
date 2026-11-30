import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_history_list.dart';

class GameLogScreen3D extends StatelessWidget {
  const GameLogScreen3D({super.key});

  @override
  Widget build(BuildContext context) =>
      const BetHistoryList(kind: BetHistoryKind.threeD);
}
