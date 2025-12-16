import 'package:marquee/marquee.dart';
import 'package:shwebo2d_v2/core_exp.dart';

class GameScreen2D extends StatefulWidget {
  const GameScreen2D({super.key});

  @override
  State<GameScreen2D> createState() => _GameScreen2DState();
}

class _GameScreen2DState extends State<GameScreen2D> {
  late AuthCubit authCubit;

  @override
  void initState() {
    authCubit = context.read<AuthCubit>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyBalanceAppBar(),
      body: Column(
        children: [
          // 1. MarqueeText limitted message for 2d
          BlocBuilder<AuthCubit, AuthState>(
            buildWhen: (previous, current) => current is ProfileDataState,
            builder: (_, state) {
              final limit = authCubit.profileData?.limittedText2D;
              if (limit?.isNotEmpty == true) {
                return SizedBox(
                  height: 32,
                  child: Marquee(
                    text: limit!,
                    style: TextStyle(color: errorColor, fontSize: 14),
                    scrollAxis: Axis.horizontal,
                    blankSpace: 20,
                    startAfter: const Duration(seconds: 1),
                  ),
                );
              }
              return emptyUI;
            },
          ),
        ],
      ),
    );
  }
}
