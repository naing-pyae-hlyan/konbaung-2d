import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/2d_3d_quick_select_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/3d_quick_select_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keyboard_input.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keypad.dart';

import '../../../../core_exp.dart';

class QuickSelectScreen3D extends StatelessWidget {
  final Function(List<BetModel>) onQuickSelected;
  const QuickSelectScreen3D({super.key, required this.onQuickSelected});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => QuickSelectCubit3D()..startInit()),
      ],
      child: _QuickSelectScreen3D(key: key, onQuickSelected: onQuickSelected),
    );
  }
}

class _QuickSelectScreen3D extends StatefulWidget {
  final Function(List<BetModel>) onQuickSelected;
  const _QuickSelectScreen3D({super.key, required this.onQuickSelected});

  @override
  State<_QuickSelectScreen3D> createState() => __QuickSelectScreen3DState();
}

class __QuickSelectScreen3DState extends State<_QuickSelectScreen3D> {
  late QuickSelectCubit3D _quickSelectCubit;
  late KeyboardCubit _errorCubit;
  final controller = TextEditingController();
  final fn = FocusNode();
  double screenWidth = 0;

  Future<void> _onPressedBet() async {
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
      onCompleted: (List<BetModel> bets) {
        widget.onQuickSelected(bets);
        context.pop(rootNavigator: true);
      },
    );
  }

  void _setInputError({required String error}) {
    _errorCubit.customEmit(KeyboardFail(err: simpleError(-300, error)));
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
    _quickSelectCubit = context.read<QuickSelectCubit3D>();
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
            BlocBuilder<QuickSelectCubit3D, QuickSelectState>(
              builder: (context, state) {
                return Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        headerText("အပူးဂဏန်းများ"),
                        _builderLotayaGroup(
                          lotayaBets: _quickSelectCubit.aPuuQuickBets,
                          onTap: (index) {
                            _quickSelectCubit.setSelectedBet(
                              index,
                              QuickSelectEnum3D.APUU,
                            );
                          },
                        ),
                        const MyDivider(),
                        verticalHeight4,
                        headerText("ရာဂဏန်းများ"),
                        _builderLotayaGroup(
                          lotayaBets: _quickSelectCubit.hundredQuickBets,
                          onTap: (index) {
                            _quickSelectCubit.setSelectedBet(
                              index,
                              QuickSelectEnum3D.HUNDRED,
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
                    errorCode: -300,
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
    required List<BetModel> lotayaBets,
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
          final betModel = entry.value;
          return _builderLotayaItem(
            name: betModel.bet,
            isSelected: betModel.isSelected ?? false,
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
