import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/utils/bet_history_totals.dart';

class BetHistoryAmounts extends StatelessWidget {
  const BetHistoryAmounts({super.key, required this.totals});

  final BetHistoryTotals totals;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final values = [
      ('စုစုပေါင်းထိုးကြေး', totals.stake, false),
      if (totals.commission > 0) ('ကော်မရှင်', totals.commission, false),
      ('ကျသင့်ငွေ', totals.charge, false),
      ('လျော်ကြေး', totals.payout, false),
      ('အမြတ် / အရှုံး', totals.net, true),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final stack =
            constraints.maxWidth <
            16 * MediaQuery.textScalerOf(context).scale(AppFontSize.body);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            for (final (label, amount, isNet) in values) ...[
              if (isNet) Divider(height: 1, color: scheme.outlineVariant),
              _amountRow(label, amount, isNet, stack, scheme),
            ],
          ],
        );
      },
    );
  }

  Widget _amountRow(
    String label,
    int amount,
    bool isNet,
    bool stack,
    ColorScheme scheme,
  ) {
    final labelText = normalText(
      label,
      fontSize: AppFontSize.body,
      fontWeight: isNet ? FontWeight.bold : null,
      textColor: scheme.onSurfaceVariant,
      fontFamily: null,
      maxLine: null,
      textScaler: null,
    );
    final amountText = headerText(
      '${amount.toCurrencyFormat(needPlusSign: isNet)} ကျပ်',
      fontSize: AppFontSize.label,
      textColor: isNet && amount < 0 ? scheme.error : scheme.onSurface,
      fontFamily: null,
      textAlign: stack ? TextAlign.start : TextAlign.end,
      maxLine: null,
      textScaler: null,
    );

    if (stack) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [labelText, amountText],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Expanded(child: labelText),
        Expanded(child: amountText),
      ],
    );
  }
}
