import 'package:shwebo2d_v2/core_exp.dart';

class CommonHeader extends StatelessWidget {
  final List<CommonHeaderCell> cells;
  const CommonHeader({super.key, required this.cells});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: hintColor, // Header background color
        border: Border(bottom: BorderSide(color: hintColor, width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: cells,
      ),
    );
  }
}

class CommonHeaderCell extends StatelessWidget {
  final String? text;
  final double width;
  final Alignment alignment;
  final double fontSize;
  final TextAlign textAlign;
  final FontWeight fontWeight;
  final Color? textColor;
  final int flex;
  const CommonHeaderCell({
    super.key,
    required this.text,
    required this.width,
    this.fontSize = 14,
    this.fontWeight = FontWeight.bold,
    this.alignment = Alignment.centerLeft,
    this.textAlign = TextAlign.end,
    this.textColor,
    this.flex = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Container(
        width: width,
        alignment: alignment,
        margin: const EdgeInsets.only(left: 1),
        child: normalText(
          text,
          fontWeight: fontWeight,
          fontSize: fontSize,
          textAlign: textAlign,
          textColor: textColor,
        ),
      ),
    );
  }
}
