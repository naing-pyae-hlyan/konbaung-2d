import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/2d_quick_select_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_state.dart';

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
    final theme = AppTheme.mainTab;
    final scheme = theme.colorScheme;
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

    return Theme(
      data: theme,
      child: Scaffold(
        appBar: appBalancePageBar(context, fallbackTitle: '2D အမြန်ရွေးရန်'),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Keep the amount and action together when the keyboard or text
              // scaling leaves less room. The form can scroll independently.
              final listPreview = math.min(80.0, constraints.maxHeight / 4);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ListView(
                      padding: appPagePadding,
                      children: [
                        Semantics(
                          header: true,
                          child: headerText(
                            'ထိုးမည့် အုပ်စု ရွေးပါ',
                            fontSize: AppFontSize.heading,
                            textColor: scheme.onSurface,
                            fontFamily: AppTheme.fontFamily,
                            maxLine: null,
                            textScaler: null,
                          ),
                        ),
                        for (final (title, type, groups) in sections) ...[
                          verticalHeight12,
                          _QuickSelectSection(
                            title: title,
                            groups: groups,
                            onSelected: (index) {
                              quickSelect.setSelectedBet(index, type);
                              _clearError();
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight - listPreview,
                    ),
                    child: _buildEntryForm(scheme, selectedCount, error),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEntryForm(ColorScheme scheme, int selectedCount, String? error) {
    final hasSelection = selectedCount > 0;
    return Material(
      color: cardColor,
      elevation: 2,
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.small,
          children: [
            Semantics(
              liveRegion: true,
              child: headerText(
                hasSelection
                    ? 'ရွေးထားသော အုပ်စု $selectedCount ခု'
                    : error ?? 'အုပ်စု မရွေးရသေးပါ',
                fontSize: AppFontSize.label,
                textColor: hasSelection
                    ? scheme.primary
                    : error != null
                    ? scheme.error
                    : scheme.onSurfaceVariant,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
            ),
            CommonInputWidget(
              controller: _controller,
              focusNode: _amountFocus,
              title: 'တစ်ကွက် ထိုးကြေး',
              hintText: 'ဥပမာ 500',
              description: hasSelection ? error : null,
              textInputType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
              ],
              onChanged: (_) => _clearError(),
            ),
            AppFormSubmitButton(
              label: 'ထိုးစာရင်းထဲ ထည့်မည်',
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickSelectSection extends StatelessWidget {
  const _QuickSelectSection({
    required this.title,
    required this.groups,
    required this.onSelected,
  });

  final String title;
  final List<BetModelGroup> groups;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.small,
          children: [
            Semantics(
              header: true,
              child: headerText(
                title,
                fontSize: AppFontSize.heading,
                textColor: scheme.onSurface,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
            ),
            Wrap(
              spacing: AppSpacing.small,
              runSpacing: AppSpacing.xSmall,
              children: [
                for (final (index, group) in groups.indexed)
                  _buildChoice(scheme, group, () => onSelected(index)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChoice(
    ColorScheme scheme,
    BetModelGroup group,
    VoidCallback toggle,
  ) {
    final selected = group.isSelected == true;
    return FilterChip(
      label: headerText(
        group.name,
        fontSize: AppFontSize.label,
        textColor: selected ? scheme.primary : scheme.onSurface,
        fontFamily: AppTheme.fontFamily,
        maxLine: null,
        textScaler: null,
      ),
      selected: selected,
      onSelected: (_) => toggle(),
      checkmarkColor: scheme.primary,
      selectedColor: primaryTonalColor,
      side: BorderSide(color: selected ? scheme.primary : scheme.outline),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small,
        vertical: AppSpacing.medium,
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
