import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/3d_quick_select_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/quick_select_layout.dart';

class QuickSelectScreen3D extends StatelessWidget {
  const QuickSelectScreen3D({super.key, required this.onQuickSelected});

  final ValueChanged<List<BetModel>> onQuickSelected;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => QuickSelectCubit3D()..startInit(),
    child: _QuickSelectScreen3D(onQuickSelected: onQuickSelected),
  );
}

class _QuickSelectScreen3D extends StatefulWidget {
  const _QuickSelectScreen3D({required this.onQuickSelected});

  final ValueChanged<List<BetModel>> onQuickSelected;

  @override
  State<_QuickSelectScreen3D> createState() => _QuickSelectScreen3DState();
}

class _QuickSelectScreen3DState extends State<_QuickSelectScreen3D> {
  static const _inputErrorCode = -300;
  final _controller = TextEditingController();
  final _amountFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    doAfterBuild(() {
      if (mounted) context.read<KeyboardCubit>().resetErrorMessage();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  void _submit() {
    final quickSelect = context.read<QuickSelectCubit3D>();
    final keyboard = context.read<KeyboardCubit>();
    keyboard.resetErrorMessage();
    if (!quickSelect.selectedLotayaBetsHasData) {
      _setError('ထိုးမည့် ဂဏန်းရွေးပါ။');
      return;
    }

    final amount = _controller.text.trim();
    if (parseInt(amount) < atLeaseBetAmt) {
      _setError('အနည်းဆုံး $atLeaseBetAmtBurmese ထည့်ပါ။');
      _amountFocus.requestFocus();
      return;
    }

    quickSelect.quickBets(
      amount,
      onCompleted: (bets) {
        widget.onQuickSelected(bets);
        context.pop(rootNavigator: true);
      },
    );
  }

  void _setError(String message) => context.read<KeyboardCubit>().customEmit(
    KeyboardFail(err: simpleError(_inputErrorCode, message)),
  );

  void _clearError() {
    final keyboard = context.read<KeyboardCubit>();
    if (_quickSelectError(keyboard) != null) keyboard.resetErrorMessage();
  }

  String? _quickSelectError(KeyboardCubit keyboard) {
    final state = keyboard.state;
    return state is KeyboardFail && state.err?.code == _inputErrorCode
        ? state.err?.message
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final quickSelect = context.watch<QuickSelectCubit3D>();
    final error = context.select<KeyboardCubit, String?>(_quickSelectError);
    final sections = [
      ('အပူးဂဏန်းများ', QuickSelectEnum3D.APUU, quickSelect.aPuuQuickBets),
      ('ရာဂဏန်းများ', QuickSelectEnum3D.HUNDRED, quickSelect.hundredQuickBets),
    ];
    final selectedCount = sections
        .expand((section) => section.$3)
        .where((group) => group.isSelected == true)
        .length;

    return QuickSelectLayout(
      pageTitle: '3D အမြန်ရွေးရန်',
      heading: 'ထိုးမည့် ဂဏန်း ရွေးပါ',
      sections: [
        for (final (title, type, groups) in sections)
          QuickSelectSection(
            title: title,
            choices: [
              for (final group in groups)
                (label: group.bet, selected: group.isSelected == true),
            ],
            onSelected: (index) {
              quickSelect.setSelectedBet(index, type);
              _clearError();
            },
          ),
      ],
      controller: _controller,
      amountFocus: _amountFocus,
      selectedCount: selectedCount,
      selectionLabel: 'ရွေးထားသော ဂဏန်း $selectedCount ကွက်',
      emptySelectionLabel: 'ဂဏန်း မရွေးရသေးပါ',
      error: error,
      onAmountChanged: (_) => _clearError(),
      onSubmit: _submit,
    );
  }
}
