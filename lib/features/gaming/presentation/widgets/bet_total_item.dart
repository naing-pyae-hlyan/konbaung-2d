import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/utils/commission_utils.dart';

class BetTotalItem extends StatelessWidget {
  final int totalBets;
  final int totalAmount;
  final bool is2D;
  final int? agentCor;
  final bool compact;
  final String? totalLabel;
  final bool showCommission;

  const BetTotalItem({
    super.key,
    required this.totalBets,
    required this.totalAmount,
    required this.is2D,
    this.agentCor,
    this.compact = false,
    this.totalLabel,
    this.showCommission = true,
  });

  @override
  Widget build(BuildContext context) {
    final cor = showCommission
        ? context.select<AuthCubit, int>(
            (auth) => CommissionUtils.resolveCor(
              is2D: is2D,
              cor2D: auth.cor2D,
              cor3D: auth.cor3D,
              agentCor: agentCor,
            ),
          )
        : 0;
    final bool hasCommission = cor > 0;
    final int commission = CommissionUtils.calculateCommission(
      totalAmount: totalAmount,
      cor: cor,
    );
    final int netPayable = CommissionUtils.calculateNetPayable(
      totalAmount: totalAmount,
      cor: cor,
    );

    if (compact) {
      final scheme = Theme.of(context).colorScheme;
      return Column(
        spacing: AppSpacing.xSmall,
        children: [
          _compactRow(
            totalLabel ?? 'စုစုပေါင်း $totalBets ကွက်',
            totalAmount,
            labelColor: scheme.onSurfaceVariant,
            amountColor: scheme.primary,
            amountSize: AppFontSize.heading,
            labelWeight: totalLabel == null ? null : FontWeight.bold,
          ),
          if (hasCommission) ...[
            const Divider(height: 1),
            _compactRow(
              'ကော်မရှင် $cor %',
              commission,
              labelColor: scheme.onSurfaceVariant,
              amountColor: currencyGreen,
            ),
            _compactRow(
              'ကျသင့်ငွေ',
              netPayable,
              labelColor: scheme.onSurfaceVariant,
              amountColor: scheme.primary,
            ),
          ],
        ],
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: defaultPadding,
        vertical: hasCommission ? AppSpacing.medium : defaultPadding,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: descriptionColor, width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  normalText('စုစုပေါင်း ဂဏန်း', textColor: descriptionColor),
                  verticalHeight4,
                  normalText(
                    '$totalBets ကွက်',
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  normalText(
                    'စုစုပေါင်း ထိုးကြေး',
                    textColor: descriptionColor,
                  ),
                  verticalHeight4,
                  headerText(
                    totalAmount.toCurrencyFormat(),
                    textColor: hasCommission ? Colors.black87 : primaryColor,
                  ),
                ],
              ),
            ],
          ),
          if (hasCommission) ...[
            verticalHeight8,
            Divider(height: 1, thickness: 0.8, color: hintColor),
            verticalHeight8,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                normalText('ကော်မရှင် $cor %', textColor: descriptionColor),
                normalText(
                  commission.toCurrencyFormat(),
                  fontWeight: FontWeight.w600,
                  textColor: currencyGreen,
                ),
              ],
            ),
            verticalHeight4,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                normalText(
                  'ကျသင့်ငွေ',
                  textColor: descriptionColor,
                  fontWeight: FontWeight.w600,
                ),
                headerText(
                  netPayable.toCurrencyFormat(),
                  textColor: primaryColor,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _compactRow(
    String label,
    int amount, {
    required Color labelColor,
    required Color amountColor,
    double amountSize = AppFontSize.body,
    FontWeight? labelWeight,
  }) {
    return Row(
      spacing: AppSpacing.small,
      children: [
        Expanded(
          child: normalText(
            label,
            fontFamily: AppTheme.fontFamily,
            textColor: labelColor,
            fontWeight: labelWeight,
            maxLine: null,
            textScaler: null,
          ),
        ),
        Expanded(
          child: headerText(
            '${amount.toCurrencyFormat()} ကျပ်',
            fontFamily: AppTheme.fontFamily,
            fontSize: amountSize,
            textColor: amountColor,
            textAlign: TextAlign.end,
            maxLine: null,
            textScaler: null,
          ),
        ),
      ],
    );
  }
}
