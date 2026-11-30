import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_resp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_dialog_edit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_header.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_item.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_total_item.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keyboard_3d.dart';

class GameScreen3D extends StatefulWidget {
  const GameScreen3D({super.key, this.agent});

  final BetAgent? agent;

  @override
  State<GameScreen3D> createState() => _GameScreen3DState();
}

class _GameScreen3DState extends State<GameScreen3D> {
  late BetUICubit _betUICubit;
  double screenWidth = 0;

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
  Widget build(BuildContext context) {
    screenWidth = context.width;
    return Scaffold(
      appBar: MyBalanceAppBar(
        title: widget.agent?.name,
        agentBalance: widget.agent?.balance,
      ),
      body: Column(
        children: [
          // 1. MarqueeText limitted message for 2d
          AnnouncementMarqueeText(type: ProfileNotifyType.notify3),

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
                      is2D: false,
                      agentCor: widget.agent?.commission3D,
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
                showKeyboard3D(context, agent: widget.agent);
              },
            ),
          ),
          verticalHeight8,
        ],
      ),
    );
  }
}
