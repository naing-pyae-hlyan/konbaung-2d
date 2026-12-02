import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_keyboard.dart';

void showKeyboard2D(BuildContext context, {BetAgent? agent}) {
  showBetKeyboard(context, keyboard: Keyboard2D(agent: agent));
}

class Keyboard2D extends StatelessWidget {
  const Keyboard2D({super.key, this.agent});

  final BetAgent? agent;

  @override
  Widget build(BuildContext context) => BetKeyboard(is2D: true, agent: agent);
}
