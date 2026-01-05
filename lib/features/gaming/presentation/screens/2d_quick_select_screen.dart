import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/2d_quick_select_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/2d_3d_quick_select_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keyboard_input.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keypad.dart';

import '../../../../core_exp.dart';

class QuickSelectScreen2D extends StatelessWidget {
  final Function(List<BetModelGroup>) onQuickSelected;
  const QuickSelectScreen2D({super.key, required this.onQuickSelected});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<QuickSelectCubit2D>(
          create: (context) => QuickSelectCubit2D()..startInit(),
        ),
      ],
      child: _QuickSelectScreen2D(onQuickSelected: onQuickSelected, key: key),
    );
  }
}

class _QuickSelectScreen2D extends StatefulWidget {
  final Function(List<BetModelGroup>) onQuickSelected;
  const _QuickSelectScreen2D({super.key, required this.onQuickSelected});

  @override
  State<_QuickSelectScreen2D> createState() => _QuickSelectScreen2DState();
}

class _QuickSelectScreen2DState extends State<_QuickSelectScreen2D> {
  late QuickSelectCubit2D _quickSelectCubit;
  late KeyboardCubit _errorCubit;
  final controller = TextEditingController();
  final fn = FocusNode();
  double screenWidth = 0;

  Future<void> _onPressedBet() async {
    // reset all error message
    _errorCubit.resetErrorMessage();
    if (!_quickSelectCubit.selectedLotayaBetsHasData) {
      _setInputError(error: "ထိုးမည့်ဂဏန်းရွေးပါ");
      return;
    }

    final amount = controller.text.trim();

    if (parseInt(amount) < atLeaseBetAmt) {
      _setInputError(error: " အနည်းဆုံး $atLeaseBetAmtBurmese");
      fn.requestFocus();
      return;
    }

    _quickSelectCubit.quickBets(
      amount,
      onCompleted: (List<BetModelGroup> groups) {
        widget.onQuickSelected(groups);
        context.pop(rootNavigator: true);
      },
    );
  }

  void _setInputError({required String error}) {
    _errorCubit.customEmit(KeyboardFail(err: simpleError(-200, error)));
  }

  @override
  void dispose() {
    if (mounted) {
      controller.dispose();
      fn.dispose();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _errorCubit = context.read<KeyboardCubit>();
    _quickSelectCubit = context.read<QuickSelectCubit2D>();
    doAfterBuild(() {
      _errorCubit.resetErrorMessage();
    });
  }

  @override
  Widget build(BuildContext context) {
    screenWidth = context.width;
    return Scaffold(
      appBar: const MyBalanceAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            BlocBuilder<QuickSelectCubit2D, QuickSelectState>(
              builder: (context, state) {
                return Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        headerText("အထူး"),
                        _builderLotayaGroup(
                          lotayaBets: _quickSelectCubit.specialQuickBets,
                          onTap: (index) {
                            _quickSelectCubit.setSelectedBet(
                              index,
                              QuickSelectEnum2D.SPECIAL,
                            );
                          },
                        ),
                        const MyDivider(),
                        verticalHeight4,
                        headerText("ပါတ်သီး"),
                        _builderLotayaGroup(
                          lotayaBets: _quickSelectCubit.roundQuickBets,
                          onTap: (index) {
                            _quickSelectCubit.setSelectedBet(
                              index,
                              QuickSelectEnum2D.ROUND,
                            );
                          },
                        ),
                        const MyDivider(),
                        verticalHeight4,
                        headerText("ထိပ်"),
                        _builderLotayaGroup(
                          lotayaBets: _quickSelectCubit.htateQuickBets,
                          onTap: (index) {
                            _quickSelectCubit.setSelectedBet(
                              index,
                              QuickSelectEnum2D.HTATE,
                            );
                          },
                        ),
                        const MyDivider(),
                        verticalHeight4,
                        headerText("နောက်"),
                        _builderLotayaGroup(
                          lotayaBets: _quickSelectCubit.noughtQuickBets,
                          onTap: (index) {
                            _quickSelectCubit.setSelectedBet(
                              index,
                              QuickSelectEnum2D.NOUGHT,
                            );
                          },
                        ),
                        const MyDivider(),
                        verticalHeight4,
                        headerText("ဘရိတ်"),
                        _builderLotayaGroup(
                          lotayaBets: _quickSelectCubit.breakQuickBets,
                          onTap: (index) {
                            _quickSelectCubit.setSelectedBet(
                              index,
                              QuickSelectEnum2D.BREAK,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            Container(
              padding: const EdgeInsets.fromLTRB(8, 24, 8, 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(defaultRadius),
                  topRight: Radius.circular(defaultRadius),
                ),
                color: Colors.white,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  KeyboardInputField(
                    controller: controller,
                    fn: fn,
                    errorCode: -200,
                    width: screenWidth * 0.5 - 16,
                    hintText: "ငွေပမာဏ",
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
                    ],
                    readOnly: false,
                  ),

                  Keypad(
                    text: "ထိုးမည်",
                    width: screenWidth * 0.5 - 16,
                    onTap: _onPressedBet,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _builderLotayaGroup({
    required List<BetModelGroup> lotayaBets,
    required Function(int) onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 16),
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(defaultRadius),
        color: Colors.white,
      ),
      child: Wrap(
        children: lotayaBets.asMap().entries.map((entry) {
          final index = entry.key;
          final betModelGroup = entry.value;
          return _builderLotayaItem(
            name: betModelGroup.name,
            isSelected: betModelGroup.isSelected ?? false,
            onTap: () => onTap(index),
          );
        }).toList(),
      ),
    );
  }

  Widget _builderLotayaItem({
    required String? name,
    required bool isSelected,
    required Function() onTap,
  }) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(defaultRadius),
    child: Container(
      width: 64,
      height: 64,
      margin: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        color: isSelected ? primaryColor : Colors.white,
        borderRadius: BorderRadius.circular(defaultRadius),
        border: Border.all(
          color: !isSelected ? primaryColor : Colors.white,
          width: 0.5,
        ),
      ),
      child: Center(
        child: normalText(
          name,
          textColor: isSelected ? Colors.white : primaryColor,
        ),
      ),
    ),
  );
}
