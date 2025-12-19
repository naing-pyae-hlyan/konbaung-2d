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
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[200], // Header background color
        border: Border(
          bottom: BorderSide(color: Colors.grey[400]!, width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildHeaderCell('စဥ်', width: screenWidth * 0.1),
          _buildHeaderCell('ဂဏန်း', width: screenWidth * 0.3),
          _buildHeaderCell(
            'ငွေပမာဏ',
            width: screenWidth * 0.3,
            alignment: addActionButtons
                ? Alignment.centerLeft
                : Alignment.centerRight,
          ),
          if (addActionButtons)
            _buildHeaderCell(
              'ပြင် / ဖျက်',
              width: screenWidth * 0.25,
              alignment: Alignment.centerRight,
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(
    String text, {
    required double width,
    Alignment alignment = Alignment.centerLeft,
  }) {
    return Flexible(
      child: Container(
        width: width,
        alignment: alignment,
        child: normalText(
          text,
          fontWeight: FontWeight.bold,
          fontSize: 14,
          textAlign: TextAlign.end,
        ),
      ),
    );
  }
}
