import 'package:marquee/marquee.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_dialog_edit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_header.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_item.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_total_item.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keyboard_3d.dart';

class GameScreen3D extends StatefulWidget {
  const GameScreen3D({super.key});

  @override
  State<GameScreen3D> createState() => _GameScreen3DState();
}

class _GameScreen3DState extends State<GameScreen3D> {
  late AuthCubit _authCubit;
  late BetUICubit _betUICubit;
  double screenWidth = 0;

  @override
  void initState() {
    super.initState();
    _authCubit = context.read<AuthCubit>();
    _betUICubit = context.read<BetUICubit>();
    doAfterBuild(() async {
      _betUICubit.reset();
      await Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          showKeyboard3D(context);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    screenWidth = context.width;
    return Scaffold(
      appBar: const MyBalanceAppBar(),
      body: Column(
        children: [
          // 1. MarqueeText limitted message for 2d
          BlocBuilder<AuthCubit, AuthState>(
            buildWhen: (previous, current) => current is ProfileDataState,
            builder: (_, state) {
              final limit = _authCubit.profileData?.limittedText3D;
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
          BetHeader(screenWidth: screenWidth, addActionButtons: true),

          // 3. Bet ListView
          BlocBuilder<BetUICubit, BetUIState>(
            builder: (context, state) {
              final List<BetModelGroup> groups = _betUICubit.betList;
              return Flexible(
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: groups.length,
                        itemBuilder: (context, index) {
                          return BetItem(
                            index: index,
                            group: groups[index],
                            screenWidth: screenWidth,
                            removeByBetAt: (bet, groupName) {
                              _betUICubit.removeByBetAt(bet, groupName);
                            },
                            removeByGroupAt: () {
                              _betUICubit.removeByGroupAt(index);
                            },

                            editAmountAt: () {
                              BetEditDialog.show(
                                context,
                                title: groups[index].name,
                                amount: groups[index].gAmount,
                                onUpdated: (newAmount) {
                                  _betUICubit.updateDataAt(index, newAmount);
                                },
                              );
                            },
                          );
                        },
                      ),
                    ),
                    BetTotalItem(
                      totalBets: _betUICubit.totalBets(),
                      totalAmount: _betUICubit.totalAmount(),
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
                showKeyboard3D(context);
              },
            ),
          ),
          verticalHeight8,
        ],
      ),
    );
  }
}
