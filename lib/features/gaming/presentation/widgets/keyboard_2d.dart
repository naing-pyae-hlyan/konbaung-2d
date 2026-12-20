import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_copy_paste_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_quick_select_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/bet_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_dialog_kyway.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_dialog_limitted.dart';

void showKeyboard2D(BuildContext context, {BetAgent? agent}) {
  final theme = AppTheme.mainTab;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    enableDrag: false,
    useSafeArea: true,
    barrierColor: Colors.black54,
    backgroundColor: theme.cardColor,
    clipBehavior: Clip.antiAlias,
    constraints: const BoxConstraints(maxWidth: defaultMaxWidth),
    builder: (context) => Theme(
      data: theme,
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) => ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: math.max(0, constraints.maxHeight - AppSpacing.large),
            ),
            child: Keyboard2D(agent: agent),
          ),
        ),
      ),
    ),
  );
}

class Keyboard2D extends StatefulWidget {
  const Keyboard2D({super.key, this.agent});

  final BetAgent? agent;

  @override
  State<Keyboard2D> createState() => _Keyboard2DState();
}

class _Keyboard2DState extends State<Keyboard2D> {
  late final KeyboardCubit _keyboard;
  late final BetUICubit _bets;

  @override
  void initState() {
    super.initState();
    _keyboard = context.read<KeyboardCubit>()..start(is2D: true);
    _bets = context.read<BetUICubit>();
  }

  void _close() => context.pop(rootNavigator: true);

  void _enter() => _keyboard.onPressedEnter(enterCallback: _bets.insert);

  void _review() {
    _keyboard.onPressedBet(
      enterCallback: _bets.insert,
      next: () {
        if (_bets.betList.isEmpty) {
          _enter();
          return;
        }
        _close();
        context.push(BetGameScreen(is2D: true, agent: widget.agent));
      },
    );
  }

  void _quickSelect() => context.push(
    QuickSelectScreen2D(onQuickSelected: _bets.insertMultiple2D),
  );

  void _kyway() => BetKywayDialog.show(
    context,
    is2D: true,
    onPressedKhway: (group) {
      _bets.insert(group);
      _close();
    },
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bets = context.watch<BetUICubit>();
    final count = bets.totalBets();
    final amount = bets.totalAmount().toCurrencyFormat();
    final horizontalPadding = MediaQuery.sizeOf(context).width < 320
        ? AppSpacing.small
        : defaultPadding;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        AppSpacing.small,
        horizontalPadding,
        AppSpacing.small,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.small,
        children: [
          _buildHeader(scheme, count, amount),
          _buildInputs(),
          _buildShortcuts(scheme),
          _buildKeypad(scheme),
          _buildFooter(scheme, count, amount),
        ],
      ),
    );
  }

  Widget _buildHeader(ColorScheme scheme, int count, String amount) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    spacing: AppSpacing.small,
    children: [
      Expanded(
        flex: 3,
        child: Semantics(
          liveRegion: true,
          child: richText(
            TextSpan(
              text: 'စုစုပေါင်း ',
              children: [
                TextSpan(
                  text: '$count ကွက် • ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: '$amount ကျပ်',
                  style: TextStyle(
                    color: scheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: AppFontSize.caption,
              color: scheme.onSurface,
            ),
          ),
        ),
      ),
      Flexible(
        child: TextButton(
          style: appActionButtonStyle.copyWith(
            minimumSize: const WidgetStatePropertyAll(
              Size.square(kMinInteractiveDimension / 1.3),
            ),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: AppSpacing.small),
            ),
            backgroundColor: const WidgetStatePropertyAll(primaryTonalColor),
          ),
          onPressed: _close,
          child: _keyLabel(
            'ပိတ်မည်',
            scheme.primary,
            icon: Icons.keyboard_arrow_down_rounded,
            iconAfter: true,
          ),
        ),
      ),
    ],
  );

  Widget _buildInputs() => BlocBuilder<KeyboardCubit, KeyboardState>(
    builder: (context, state) {
      final error = state is KeyboardFail ? state.err : null;
      final fields = [
        CommonInputWidget(
          title: 'ဂဏန်း',
          hintText: 'ဥပမာ 25',
          labelInField: true,
          fillColor: surfaceColor,
          controller: _keyboard.digitTxtCtrl,
          focusNode: _keyboard.digitFn,
          readOnly: true,
          textWeight: FontWeight.bold,
          description: error?.code == -1 ? error?.message : null,
        ),
        CommonInputWidget(
          title: 'ပမာဏ (ကျပ်)',
          hintText: 'ဥပမာ 500',
          labelInField: true,
          fillColor: surfaceColor,
          controller: _keyboard.amountTxtCtrl,
          focusNode: _keyboard.amountFn,
          readOnly: true,
          textWeight: FontWeight.bold,
          description: error?.code == -2 ? error?.message : null,
        ),
      ];
      return LayoutBuilder(
        builder: (context, constraints) {
          final labelSize = MediaQuery.textScalerOf(
            context,
          ).scale(AppFontSize.label);
          final stack = constraints.maxWidth < 16 * labelSize;
          return Flex(
            direction: stack ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: stack
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.start,
            spacing: AppSpacing.small,
            children: stack
                ? fields
                : [for (final field in fields) Expanded(child: field)],
          );
        },
      );
    },
  );

  Widget _buildShortcuts(ColorScheme scheme) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = AppSpacing.xSmall;
      final labelSize = MediaQuery.textScalerOf(
        context,
      ).scale(AppFontSize.label);
      final columns = constraints.maxWidth >= 22 * labelSize ? 4 : 2;
      final width = (constraints.maxWidth - (columns - 1) * gap) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (label, icon, onTap) in [
            ('အမြန်', Icons.bolt_outlined, _quickSelect),
            ('ခွေ', null, _kyway),
            ('ပြည့်ဂဏန်း', null, () => BetLimittedDialog.show(context)),
            (
              'ကူးထည့်',
              Icons.content_paste_outlined,
              () => context.push(const CopyPasteScreen2D()),
            ),
          ])
            SizedBox(
              width: width,
              child: _key(
                label,
                onTap,
                scheme: scheme,
                icon: icon,
                background: label == 'အမြန်'
                    ? blueBackgroundColor
                    : primaryTonalColor,
                foreground: label == 'အမြန်' ? darkBlue : scheme.primary,
              ),
            ),
        ],
      );
    },
  );

  Widget _buildKeypad(ColorScheme scheme) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = AppSpacing.xSmall;
      const splitWidth = 2 * kMinInteractiveDimension + gap;
      final columnWidth = (constraints.maxWidth - 3 * gap) / 4;
      final splitOnOneRow =
          constraints.maxWidth >=
          splitWidth + 3 * (kMinInteractiveDimension + gap);
      final actionWidth = splitOnOneRow
          ? math.max(columnWidth, splitWidth)
          : columnWidth;
      final wildcard = _key(
        '*',
        () => _keyboard.setDigit('*'),
        scheme: scheme,
        numeric: true,
        background: infoSurfaceColor,
      );
      final slash = _key(
        '/',
        _keyboard.onPressedSlash,
        scheme: scheme,
        numeric: true,
        background: infoSurfaceColor,
      );
      final actions = [
        _key(
          'ဖျက်ရန်',
          _keyboard.onPressedDel,
          scheme: scheme,
          icon: Icons.backspace_outlined,
          iconOnly: true,
          background: scheme.errorContainer.withValues(alpha: 0.45),
          foreground: scheme.error,
        ),
        _key(
          'R',
          _keyboard.onPressedR,
          scheme: scheme,
          numeric: true,
          background: Color.alphaBlend(
            warningColor.withValues(alpha: 0.7),
            cardColor,
          ),
        ),
        if (splitOnOneRow)
          Row(
            spacing: gap,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: wildcard),
              Expanded(child: slash),
            ],
          )
        else
          Column(
            spacing: gap,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [wildcard, slash],
          ),
        _key(
          'ထည့်မည်',
          _enter,
          scheme: scheme,
          icon: Icons.keyboard_return_rounded,
          iconAfter: true,
          background: scheme.onSurface,
          foreground: scheme.surface,
        ),
      ];
      const digits = [
        ['7', '8', '9'],
        ['4', '5', '6'],
        ['1', '2', '3'],
        ['0', '00', '000'],
      ];
      return Column(
        spacing: gap,
        children: [
          for (final (index, row) in digits.indexed)
            IntrinsicHeight(
              child: Row(
                spacing: gap,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final digit in row)
                    Expanded(
                      child: _key(
                        digit,
                        () => _keyboard.setDigit(digit),
                        scheme: scheme,
                        numeric: true,
                      ),
                    ),
                  SizedBox(width: actionWidth, child: actions[index]),
                ],
              ),
            ),
        ],
      );
    },
  );

  Widget _buildFooter(ColorScheme scheme, int count, String amount) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    spacing: AppSpacing.small,
    children: [
      Expanded(
        flex: 3,
        child: FilledButton(
          style: appActionButtonStyle,
          onPressed: _review,
          child: _keyLabel(
            'ထိုးမည် ($count ကွက် • $amount ကျပ်)',
            scheme.onPrimary,
            icon: Icons.chevron_right_rounded,
            iconAfter: true,
          ),
        ),
      ),
      Flexible(
        child: OutlinedButton(
          style: appActionButtonStyle.copyWith(
            minimumSize: const WidgetStatePropertyAll(
              Size.square(kMinInteractiveDimension),
            ),
            backgroundColor: const WidgetStatePropertyAll(primaryTonalColor),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.all(AppSpacing.small),
            ),
            side: const WidgetStatePropertyAll(
              BorderSide(color: cardBorderColor),
            ),
          ),
          onPressed: _close,
          child: _keyLabel(
            'ပိတ်',
            scheme.primary,
            icon: Icons.keyboard_hide_outlined,
          ),
        ),
      ),
    ],
  );

  Widget _key(
    String label,
    VoidCallback onTap, {
    required ColorScheme scheme,
    Color? background,
    Color? foreground,
    IconData? icon,
    bool iconOnly = false,
    bool iconAfter = false,
    bool numeric = false,
  }) {
    final color = foreground ?? scheme.onSurface;
    final button = ElevatedButton(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.square(kMinInteractiveDimension),
        padding: const EdgeInsets.all(AppSpacing.xSmall),
        backgroundColor: background ?? cardColor,
        foregroundColor: color,
        side: const BorderSide(color: cardBorderColor),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(AppTheme.insetCardRadius),
          ),
        ),
        elevation: 1,
        shadowColor: Colors.black12,
        visualDensity: VisualDensity.standard,
      ),
      onPressed: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: iconOnly
          ? Icon(icon, size: defaultIconSize - AppSpacing.small)
          : numeric
          ? FittedBox(
              fit: BoxFit.scaleDown,
              child: headerText(
                label,
                fontSize: AppFontSize.heading,
                textColor: color,
                fontFamily: AppTheme.fontFamily,
                maxLine: 1,
                textScaler: null,
              ),
            )
          : _keyLabel(label, color, icon: icon, iconAfter: iconAfter),
    );
    return iconOnly ? Tooltip(message: label, child: button) : button;
  }

  Widget _keyLabel(
    String label,
    Color color, {
    IconData? icon,
    bool iconAfter = false,
  }) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.xSmall,
    children: [
      if (icon != null && !iconAfter) Icon(icon, color: color, size: 16),
      headerText(
        label,
        fontSize: AppFontSize.label,
        textColor: color,
        textAlign: TextAlign.center,
        fontFamily: AppTheme.fontFamily,
        maxLine: null,
        textScaler: null,
      ),
      if (icon != null && iconAfter) Icon(icon, color: color, size: 16),
    ],
  );
}
