import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_header.dart';

import '../widgets/bet_total_item.dart';

class BetScreen2D extends StatefulWidget {
  const BetScreen2D({super.key});

  @override
  State<BetScreen2D> createState() => _BetScreen2DState();
}

class _BetScreen2DState extends State<BetScreen2D> {
  late BetUICubit _betUICubit;
  late AuthCubit _authCubit;
  double screenWidth = 0;
  final _noteTxtCtrl = TextEditingController();
  final ValueNotifier<bool> _showNoteField = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _betUICubit = context.read<BetUICubit>();
    _authCubit = context.read<AuthCubit>();
  }

  @override
  Widget build(BuildContext context) {
    screenWidth = context.width;
    return Scaffold(
      appBar: MyBalanceAppBar(),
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
                            onPressed: () {},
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
  }) {
    return Flexible(
      child: Container(
        width: width,
        alignment: alignment,
        child: normalText(text),
      ),
    );
  }
}
