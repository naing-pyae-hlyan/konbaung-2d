import 'package:shwebo2d_v2/core_exp.dart';

class BetHeader extends StatelessWidget {
  final double screenWidth;
  final bool addActionButtons;
  const BetHeader({
    super.key,
    required this.screenWidth,
    this.addActionButtons = true,
  });

  @override
  Widget build(BuildContext context) {
    return CommonHeader(
      cells: [
        CommonHeaderCell(text: "စဥ်", width: screenWidth * 0.1),
        CommonHeaderCell(
          text: "ဂဏန်း",
          flex: 2,
          width: screenWidth * 0.3,
          alignment: Alignment.centerLeft,
          textAlign: TextAlign.start,
        ),
        CommonHeaderCell(
          text: "ငွေပမာဏ",
          width: screenWidth * 0.3,
          alignment: addActionButtons
              ? Alignment.centerLeft
              : Alignment.centerRight,
        ),
        if (addActionButtons)
          CommonHeaderCell(
            text: "ပြင် / ဖျက်",
            width: screenWidth * 0.25,
            alignment: Alignment.centerRight,
          ),
      ],
    );
  }
}
