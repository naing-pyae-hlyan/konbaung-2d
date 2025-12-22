import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_game_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_game_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_header.dart';
import 'package:shwebo2d_v2/features/main_layout/main_layout_screen.dart';

import '../widgets/bet_total_item.dart';

class BetGameScreen extends StatefulWidget {
  final bool is2D;
  const BetGameScreen({super.key, required this.is2D});

  @override
  State<BetGameScreen> createState() => _BetGameScreenState();
}

class _BetGameScreenState extends State<BetGameScreen> {
  late BetUICubit _betUICubit;
  late AuthCubit _authCubit;
  late BetCubit _betCubit;
  double screenWidth = 0;
  final _noteTxtCtrl = TextEditingController();
  final ValueNotifier<bool> _showNoteField = ValueNotifier(false);

  Future<void> _doBet(int totalAmount) async {
    if (widget.is2D) {
      await _betCubit.place2DBet(
        totalAmount: totalAmount,
        list2D: _betUICubit.allBets,
        note: _showNoteField.value ? _noteTxtCtrl.text : "",
        isMorning: UiUxUtils.checkIfIsMorning(),
      );
    } else {
      await _betCubit.place3DBet(
        totalAmount: totalAmount,
        list3D: _betUICubit.allBets,
        note: _showNoteField.value ? _noteTxtCtrl.text : "",
      );
    }
  }

  void _betCubitListener(BetState state) {
    if (state is BetGameLoading) {
      context.showLoading();
      return;
    }

    context.stopLoading();

    if (state is BetGameBetSuccess) {
      _onBetGameIsSuccess(state);
      return;
    }

    if (state is BetGameFail) {
      MyAlertDialog.showErrorDialog(context, err: state.err);
      return;
    }
  }

  void _onBetGameIsSuccess(BetGameBetSuccess state) {
    String formatted = state.resp.unavailableNumbers ?? "";
    formatted
        .replaceAll("{", "")
        .replaceAll("}", "")
        .replaceAll("\'", "")
        .replaceAll(":", "=")
        .replaceAll(",", ", ");
    MyAlertDialog.show(
      context,
      type: AlertType.success,
      title: "Success",
      description: state.resp.message ?? "",
      subDescription: formatted,
      onTapActionButton: () {
        context.pushAndRemoveUntil(
          MainLayoutScreen(refreshProfile: true, isRegistred: true),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _betUICubit = context.read<BetUICubit>();
    _authCubit = context.read<AuthCubit>();
    _betCubit = context.read<BetCubit>();
    doAfterBuild(() {
      _betCubit.stream.listen((state) {
        _betCubitListener(state);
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
                                  editingController: _noteTxtCtrl,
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
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Builder(
                // child: BlocConsumer<BetCubit, BetState>(
                // listener: _betCubitListener,
                // listenWhen: (previous, current) => current is Bet2D,
                // buildWhen: (previous, current) => current is Bet2D,
                builder: (context) {
                  final balance = parseInt(_authCubit.profileData?.gem);
                  final totalAmt = _betUICubit.totalAmount();
                  final hasEnoughBalance = balance >= totalAmt;
                  final canProceed = _authCubit.can0Bet || hasEnoughBalance;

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
                            label: "ပြန်ရွေးမည်",
                            width: screenWidth * 0.45,
                          ),

                          ActionButton(
                            onPressed: () {
                              if (canProceed) {
                                _doBet(totalAmt);
                              } else {
                                // Go to Wallet Top-up Page
                              }
                            },
                            label: canProceed ? "အတည်ပြုမည်" : "ငွေဖြည့်မည်",
                            width: screenWidth * 0.45,
                          ),
                        ],
                      ),
                      if (!canProceed) ...[
                        verticalHeight8,
                        normalText(
                          "လက်ကျန်ငွေမလုံလောက်ပါသဖြင့် ငွေဖြည့်သွင်းပါ။",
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
          ),
        ],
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
        _buildItemCell(group.name ?? '-', width: screenWidth * 0.3),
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
  }) {
    return Flexible(
      child: Container(
        width: width,
        alignment: alignment,
        child: normalText(text, textColor: textColor),
      ),
    );
  }
}
