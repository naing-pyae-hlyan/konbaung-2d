import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/2d_quick_select_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/quick_select_layout.dart';

class QuickSelectScreen2D extends StatelessWidget {
  const QuickSelectScreen2D({super.key, required this.onQuickSelected});

  final ValueChanged<List<BetModelGroup>> onQuickSelected;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => QuickSelectCubit2D()..startInit(),
    child: _QuickSelectScreen2D(onQuickSelected: onQuickSelected),
  );
}

class _QuickSelectScreen2D extends StatefulWidget {
  const _QuickSelectScreen2D({required this.onQuickSelected});

  final ValueChanged<List<BetModelGroup>> onQuickSelected;

  @override
  State<_QuickSelectScreen2D> createState() => _QuickSelectScreen2DState();
}

class _QuickSelectScreen2DState extends State<_QuickSelectScreen2D> {
  static const _inputErrorCode = -200;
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
    final quickSelect = context.read<QuickSelectCubit2D>();
    final keyboard = context.read<KeyboardCubit>();
    keyboard.resetErrorMessage();
    if (!quickSelect.selectedLotayaBetsHasData) {
      _setError('ထိုးမည့် အုပ်စု အရင်ရွေးပါ။');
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
      onCompleted: (groups) {
        widget.onQuickSelected(groups);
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
    final quickSelect = context.watch<QuickSelectCubit2D>();
    final error = context.select<KeyboardCubit, String?>(_quickSelectError);
    final sections = [
      ('အထူး', QuickSelectEnum2D.SPECIAL, quickSelect.specialQuickBets),
      ('ပါတ်သီး', QuickSelectEnum2D.ROUND, quickSelect.roundQuickBets),
      ('ထိပ်', QuickSelectEnum2D.HTATE, quickSelect.htateQuickBets),
      ('နောက်', QuickSelectEnum2D.NOUGHT, quickSelect.noughtQuickBets),
      ('ဘရိတ်', QuickSelectEnum2D.BREAK, quickSelect.breakQuickBets),
    ];
    final selectedCount = sections
        .expand((section) => section.$3)
        .where((group) => group.isSelected == true)
        .length;

    return QuickSelectLayout(
      pageTitle: '2D အမြန်ရွေးရန်',
      heading: 'ထိုးမည့် အုပ်စု ရွေးပါ',
      sections: [
        for (final (title, type, groups) in sections)
          QuickSelectSection(
            title: title,
            choices: [
              for (final group in groups)
                (label: group.name, selected: group.isSelected == true),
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
      selectionLabel: 'ရွေးထားသော အုပ်စု $selectedCount ခု',
      emptySelectionLabel: 'အုပ်စု မရွေးရသေးပါ',
      error: error,
      onAmountChanged: (_) => _clearError(),
      onSubmit: _submit,
    );
  }
}
