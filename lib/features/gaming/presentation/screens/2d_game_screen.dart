import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_resp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/2d_bet_item.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_dialog_edit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_header.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_total_item.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keyboard_2d.dart';

class GameScreen2D extends StatefulWidget {
  const GameScreen2D({super.key, this.agent});

  final BetAgent? agent;

  @override
  State<GameScreen2D> createState() => _GameScreen2DState();
}

class _GameScreen2DState extends State<GameScreen2D> {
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
          showKeyboard2D(context, agent: widget.agent);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    screenWidth = context.width;
    return Scaffold(
      appBar: appBalancePageBar(
        context,
        fallbackTitle: '2D ထိုးစာရင်း',
        accountName: widget.agent?.name,
        accountBalance: widget.agent?.balance,
      ),
      body: Column(
        children: [
          // 1. MarqueeText limitted message for 2d
          AnnouncementMarqueeText(type: ProfileNotifyType.notify2),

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
                        findChildIndexCallback: (key) {
                          if (key case ObjectKey(
                            value: final BetModelGroup group,
                          )) {
                            final index = groups.indexOf(group);
                            return index < 0 ? null : index;
                          }
                          return null;
                        },
                        itemBuilder: (context, index) {
                          final group = groups[index];
                          return BetItem2D(
                            key: ObjectKey(group),
                            index: index,
                            group: group,
                            onRemoveNumber: (number) {
                              _betUICubit.removeByBetAt(number, group.name);
                            },
                            onRemove: () {
                              _betUICubit.removeByGroupAt(
                                groups.indexOf(group),
                              );
                            },
                            onEdit: () {
                              BetEditDialog.show(
                                context,
                                title: group.name,
                                amount: group.gAmount,
                                onUpdated: (newAmount) {
                                  _betUICubit.updateDataAt(
                                    groups.indexOf(group),
                                    newAmount,
                                  );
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
                      is2D: true,
                      agentCor: widget.agent?.commission2D,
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
                showKeyboard2D(context, agent: widget.agent);
              },
            ),
          ),
          verticalHeight8,
        ],
      ),
    );
  }
}
