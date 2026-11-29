import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/utils/commission_utils.dart';

class BetTotalItem extends StatelessWidget {
  final int totalBets;
  final int totalAmount;
  final bool is2D;
  final int? agentCor;

  const BetTotalItem({
    super.key,
    required this.totalBets,
    required this.totalAmount,
    required this.is2D,
    this.agentCor,
  });

  @override
  Widget build(BuildContext context) {
    final int cor = context.select<AuthCubit, int>(
      (auth) => CommissionUtils.resolveCor(
        is2D: is2D,
        cor2D: auth.cor2D,
        cor3D: auth.cor3D,
        agentCor: agentCor,
      ),
    );
    final bool hasCommission = cor > 0;
    final int commission = CommissionUtils.calculateCommission(
      totalAmount: totalAmount,
      cor: cor,
    );
    final int netPayable = CommissionUtils.calculateNetPayable(
      totalAmount: totalAmount,
      cor: cor,
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: hasCommission ? 12 : 16,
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
}
