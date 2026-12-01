import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/game_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/game_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_header.dart';
import 'dart:async';
import 'package:shwebo2d_v2/features/main_layout/main_layout_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/topup_screen.dart';

import '../widgets/bet_total_item.dart';

class BetGameScreen extends StatefulWidget {
  final bool is2D;
  final BetAgent? agent;
  const BetGameScreen({super.key, required this.is2D, this.agent});

  @override
  State<BetGameScreen> createState() => _BetGameScreenState();
}

class _BetGameScreenState extends State<BetGameScreen> {
  late BetUICubit _betUICubit;
  late AuthCubit _authCubit;
  late GameCubit _betCubit;
  double screenWidth = 0;
  final _noteTxtCtrl = TextEditingController();
  final ValueNotifier<bool> _showNoteField = ValueNotifier(false);
  StreamSubscription<GameState>? _betStreamSub;

  bool _submittingProxyBet = false;

  Future<void> _doBet(int totalAmount) async {
    final agent = widget.agent;
    if (agent != null &&
        (_submittingProxyBet ||
            !_authCubit.isAdmin ||
            !agent.canCover(totalAmount))) {
      return;
    }

    _submittingProxyBet = agent != null;
    try {
      if (widget.is2D) {
        final isMorning = MyDateUtils.isFrom00To12AM();
        await _betCubit.place2DBet(
          totalAmount: totalAmount,
          list2D: _betUICubit.allBets,
          note: _showNoteField.value ? _noteTxtCtrl.text : "",
          isMorning: isMorning,
          agentId: agent?.id,
        );
      } else {
        await _betCubit.place3DBet(
          totalAmount: totalAmount,
          list3D: _betUICubit.allBets,
          note: _showNoteField.value ? _noteTxtCtrl.text : "",
          agentId: agent?.id,
        );
      }
    } finally {
      _submittingProxyBet = false;
    }
  }

  void _betCubitListener(GameState state) {
    if (state is BetGameLoading) {
      Loading.show();
      return;
    }

    if (state is BetGameBetSuccess) {
      Loading.hide();
      _onBetGameIsSuccess(state);
      return;
    }

    if (state is BetGameFail) {
      Loading.hide();
      if (mounted) {
        MyAlertDialog.showErrorDialog(context, err: state.err);
      }
      return;
    }
  }

  void _onBetGameIsSuccess(BetGameBetSuccess success) {
    if (!mounted) return;
    String formatted = success.resp.unavailableNumbers ?? "";
    formatted = formatted
        .replaceAll("{", "")
        .replaceAll("}", "")
        .replaceAll('"', "")
        .replaceAll(":", "=")
        .replaceAll(",", ", ");
    MyAlertDialog.show(
      context,
      type: AlertType.success,
      title: "Success",
      description: success.resp.message ?? "",
      subDescription: formatted,
      onTapActionButton: () {
        if (!mounted) return;
        context.pushAndRemoveUntil(MainLayoutScreen(refreshProfile: true));
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _betUICubit = context.read<BetUICubit>();
    _authCubit = context.read<AuthCubit>();
    _betCubit = context.read<GameCubit>();
    doAfterBuild(() {
      _betStreamSub = _betCubit.stream.listen(_betCubitListener);
    });
  }

  @override
  void dispose() {
    _betStreamSub?.cancel();
    _noteTxtCtrl.dispose();
    _showNoteField.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    screenWidth = context.width;
    return Scaffold(
      appBar: appBalancePageBar(
        context,
        fallbackTitle: widget.is2D ? '2D အတည်ပြုရန်' : '3D အတည်ပြုရန်',
        accountName: widget.agent?.name,
        accountBalance: widget.agent?.balance,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Header
            BetHeader(screenWidth: screenWidth, addActionButtons: false),
            verticalHeight8,
            // 2. BetListView
            BlocBuilder<BetUICubit, BetUIState>(
              buildWhen: (previous, current) => false,
              builder: (context, state) {
                final List<BetModelGroup> groups = _betUICubit.betList;
                return Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: ListView.builder(
                          itemCount: groups.length,
                          itemBuilder: (context, index) {
                            return BetItem(index, groups[index]);
                          },
                        ),
                      ),
                      BetTotalItem(
                        totalBets: _betUICubit.totalBets(),
                        totalAmount: _betUICubit.totalAmount(),
                        is2D: widget.is2D,
                        agentCor: widget.is2D
                            ? widget.agent?.commission2D
                            : widget.agent?.commission3D,
                      ),

                      ValueListenableBuilder(
                        valueListenable: _showNoteField,
                        builder: (context, bool show, _) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (show) ...[
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: CommonInputWidget(
                                    controller: _noteTxtCtrl,
                                    hintText: "မှတ်ချက်",
                                    title: null,
                                    underLineInputColor: descriptionColor,
                                    maxLines: 3,
                                  ),
                                ),
                              ],
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                ),
                                child: LabeledCheckbox(
                                  label: "မှတ်ချက်ထည့်မည်",
                                  value: show,
                                  onChanged: (val) {
                                    _showNoteField.value = val;
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
            verticalHeight8,
            // 3. Action Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Builder(
                // child: BlocConsumer<BetCubit, BetState>(
                // listener: _betCubitListener,
                // listenWhen: (previous, current) => current is Bet2D,
                // buildWhen: (previous, current) => current is Bet2D,
                builder: (context) {
                  final balance = parseInt(_authCubit.gem);
                  final totalAmt = _betUICubit.totalAmount();
                  final hasEnoughBalance = balance >= totalAmt;
                  final agent = widget.agent;
                  final canProceed = agent == null
                      ? _authCubit.can0Bet || hasEnoughBalance
                      : _authCubit.isAdmin && agent.canCover(totalAmt);

                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ActionButton(
                            backgroundColor: hintColor,
                            labelColor: primaryColor,
                            onPressed: () {
                              context.pop();
                            },
                            isMMText: true,
                            label: "ပြန်ရွေးမည်",
                            width: screenWidth * 0.45,
                          ),

                          if (agent != null)
                            SizedBox(
                              width: screenWidth * 0.45,
                              child: FilledButton(
                                onPressed: canProceed
                                    ? () => _doBet(totalAmt)
                                    : null,
                                child: normalText(
                                  'အတည်ပြုမည်',
                                  fontFamily: AppTheme.fontFamily,
                                  textColor: canProceed
                                      ? Colors.white
                                      : descriptionColor,
                                ),
                              ),
                            )
                          else
                            ActionButton(
                              onPressed: () {
                                if (canProceed) {
                                  _doBet(totalAmt);
                                } else {
                                  context.push(const TopupScreen());
                                }
                              },
                              isMMText: true,
                              label: canProceed ? "အတည်ပြုမည်" : "ငွေဖြည့်မည်",
                              width: screenWidth * 0.45,
                            ),
                        ],
                      ),
                      if (!canProceed) ...[
                        verticalHeight8,
                        normalText(
                          agent == null
                              ? "လက်ရှိငွေမလုံလောက်ပါသဖြင့် ငွေဖြည့်သွင်းပါ။"
                              : !_authCubit.isAdmin
                              ? "ကိုယ်စား ထိုးပေးခွင့် မရှိပါ။"
                              : "${agent.name} ၏ လက်ရှိငွေ မလုံလောက်ပါ။",
                          textColor: errorColor,
                          textAlign: TextAlign.center,
                        ),
                        verticalHeight8,
                      ],
                    ],
                  );
                },
              ),
            ),
            verticalHeight8,
          ],
        ),
      ),
    );
  }

  Widget BetItem(int index, BetModelGroup group) => Container(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: hintColor, width: 1)),
    ),
    padding: const EdgeInsets.only(top: 4, right: 16, bottom: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildItemCell(
          "${index + 1}.",
          width: screenWidth * 0.1,
          alignment: Alignment.center,
          textColor: descriptionColor,
        ),
        _buildItemCell(group.name ?? '-', width: screenWidth * 0.3, flex: 2),
        _buildItemCell(
          group.gAmount.toCurrencyFormat(),
          width: screenWidth * 0.3,
          alignment: Alignment.centerRight,
        ),
      ],
    ),
  );

  Widget _buildItemCell(
    String text, {
    required double width,
    Alignment alignment = Alignment.centerLeft,
    Color? textColor,
    int flex = 1,
  }) {
    return Flexible(
      flex: flex,
      child: Container(
        width: width,
        alignment: alignment,
        child: normalText(text, textColor: textColor),
      ),
    );
  }
}
