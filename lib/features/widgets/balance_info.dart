import 'package:shwebo2d_v2/core_exp.dart';

class BalanceInfo extends StatefulWidget {
  const BalanceInfo({super.key, required this.amount, this.canToggle = true});

  final String amount;
  final bool canToggle;

  @override
  State<BalanceInfo> createState() => _BalanceInfoState();
}

class _BalanceInfoState extends State<BalanceInfo> {
  bool _showBalance = true;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final showBalance = !widget.canToggle || _showBalance;
    final label = normalText(
      'လက်ကျန်ငွေ',
      fontSize: AppFontSize.label,
      textColor: scheme.onSurfaceVariant,
      fontFamily: null,
      maxLine: null,
      textScaler: null,
    );
    final amount = richText(
      TextSpan(
        text: showBalance ? widget.amount.toCurrencyFormat() : '••••••',
        children: [
          if (showBalance)
            TextSpan(
              text: ' ကျပ်',
              style: TextStyle(
                fontSize: AppFontSize.label,
                color: scheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
      semanticsLabel: showBalance ? null : 'လက်ကျန်ငွေ ဖျောက်ထားသည်',
      style: const TextStyle(
        fontSize: AppFontSize.balanceAmount,
        fontWeight: FontWeight.w800,
      ),
    );
    if (!widget.canToggle) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [label, amount],
      );
    }

    final toggle = FilledButton.tonalIcon(
      onPressed: () => setState(() => _showBalance = !_showBalance),
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        foregroundColor: scheme.primary,
        backgroundColor: primaryTonalColor,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      icon: Icon(
        _showBalance
            ? Icons.visibility_off_outlined
            : Icons.visibility_outlined,
        size: 20,
      ),
      label: normalText(
        _showBalance ? 'ဖျောက်မည်' : 'ပြမည်',
        fontSize: AppFontSize.label,
        textColor: scheme.primary,
        fontFamily: null,
        maxLine: null,
        textScaler: null,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >=
            16 * MediaQuery.textScalerOf(context).scale(AppFontSize.label)) {
          return Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [label, amount],
                ),
              ),
              toggle,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [label, toggle],
            ),
            amount,
          ],
        );
      },
    );
  }
}
