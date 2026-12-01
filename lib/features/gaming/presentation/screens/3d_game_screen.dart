import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/bet_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_entry_page.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keyboard_3d.dart';

class GameScreen3D extends StatefulWidget {
  const GameScreen3D({super.key, this.agent});

  final BetAgent? agent;

  @override
  State<GameScreen3D> createState() => _GameScreen3DState();
}

class _GameScreen3DState extends State<GameScreen3D> {
  late BetUICubit _betUICubit;

  @override
  void initState() {
    super.initState();
    _betUICubit = context.read<BetUICubit>();
    doAfterBuild(() async {
      _betUICubit.reset();
      await Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          showKeyboard3D(context, agent: widget.agent);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) => BetEntryPage(
    is2D: false,
    agent: widget.agent,
    onOpenKeyboard: () => showKeyboard3D(context, agent: widget.agent),
    onReview: () =>
        context.push(BetGameScreen(is2D: false, agent: widget.agent)),
  );
}
