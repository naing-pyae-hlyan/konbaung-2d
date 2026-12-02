import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_keyboard.dart';

void showKeyboard3D(BuildContext context, {BetAgent? agent}) {
  showBetKeyboard(
    context,
    keyboard: Keyboard3D(agent: agent),
    barrierColor: Colors.black12,
  );
}

class Keyboard3D extends StatelessWidget {
  const Keyboard3D({super.key, this.agent});

  final BetAgent? agent;

  @override
  Widget build(BuildContext context) => BetKeyboard(is2D: false, agent: agent);
}
