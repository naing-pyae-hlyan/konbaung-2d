import 'package:shwebo2d_v2/core_exp.dart';

class BetTotalItem extends StatelessWidget {
  final int totalBets;
  final int totalAmount;
  const BetTotalItem({
    super.key,
    required this.totalBets,
    required this.totalAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: descriptionColor, width: 1)),
      ),
      child: Row(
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
                fontSize: 16,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              normalText('စုစုပေါင်း ထိုးကြေး', textColor: descriptionColor),
              verticalHeight4,
              normalText(
                totalAmount.toCurrencyFormat(),
                fontWeight: FontWeight.bold,
                fontSize: 20,
                textColor: primaryColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
