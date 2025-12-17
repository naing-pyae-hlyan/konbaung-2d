import 'package:marquee/marquee.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_header.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_item.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keyboard_2d.dart';

class GameScreen2D extends StatelessWidget {
  const GameScreen2D({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BetUICubit>(
      create: (_) => BetUICubit()..reset(notify: false),
      child: _GameScreen2D(key: key),
    );
  }
}

class _GameScreen2D extends StatefulWidget {
  const _GameScreen2D({super.key});

  @override
  State<_GameScreen2D> createState() => _GameScreen2DState();
}

class _GameScreen2DState extends State<_GameScreen2D> {
  late AuthCubit _authCubit;
  late BetUICubit _betUICubit;
  double screenWidth = 0;

  @override
  void initState() {
    super.initState();
    _authCubit = context.read<AuthCubit>();
    _betUICubit = context.read<BetUICubit>();
  }

  @override
  Widget build(BuildContext context) {
    screenWidth = context.width;
    return Scaffold(
      appBar: MyBalanceAppBar(),
      body: Column(
        children: [
          // 1. MarqueeText limitted message for 2d
          BlocBuilder<AuthCubit, AuthState>(
            buildWhen: (previous, current) => current is ProfileDataState,
            builder: (_, state) {
              final limit = _authCubit.profileData?.limittedText2D;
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

          // 2. စဥ် ဂဏန်း ငွေပမာဏ ပြင်/ဖျက်
          BetHeader(screenWidth: screenWidth),

          // 3. Bet ListView
          BlocBuilder<BetUICubit, BetUIState>(
            builder: (context, state) {
              final List<BetModelGroup> groups = _betUICubit.betList;
              return Flexible(
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        itemCount: groups.length,
                        separatorBuilder: (_, _) => emptyUI,
                        itemBuilder: (context, index) {
                          return BetItem(
                            index: index,
                            group: groups[index],
                            screenWidth: screenWidth,
                          );
                        },
                      ),
                    ),
                    const MyDivider(),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              normalText(
                                'စုစုပေါင်း ဂဏန်း',
                                textColor: Colors.grey[600],
                              ),
                              verticalHeight4,
                              normalText(
                                '${_betUICubit.totalBets()} ကွက်',
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              normalText(
                                'စုစုပေါင်း ထိုးကြေး',
                                textColor: Colors.grey[600],
                              ),
                              verticalHeight4,
                              normalText(
                                '${_betUICubit.totalAmount()}'
                                    .toCurrencyFormat(),
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                                textColor: primaryColor,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // 4. KeyboardButton
          SafeArea(
            child: CircularIconButton(
              icon: const Icon(Bootstrap.keyboard, color: Colors.white),
              onPressed: () {
                showKeyboard2D(context);
              },
            ),
          ),
          verticalHeight8,
        ],
      ),
    );
  }
}
