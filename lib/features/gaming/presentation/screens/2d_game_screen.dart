import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/bet_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_entry_page.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keyboard_2d.dart';

class GameScreen2D extends StatefulWidget {
  const GameScreen2D({super.key, this.agent});

  final BetAgent? agent;

  @override
  State<GameScreen2D> createState() => _GameScreen2DState();
}

class _GameScreen2DState extends State<GameScreen2D> {
  late BetUICubit _betUICubit;

  @override
  void initState() {
    super.initState();
    _betUICubit = context.read<BetUICubit>();
    doAfterBuild(() async {
      _betUICubit.reset();
      await Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          showKeyboard2D(context, agent: widget.agent);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) => BetEntryPage(
    is2D: true,
    agent: widget.agent,
    onOpenKeyboard: () => showKeyboard2D(context, agent: widget.agent),
    onReview: () =>
        context.push(BetGameScreen(is2D: true, agent: widget.agent)),
  );
}
