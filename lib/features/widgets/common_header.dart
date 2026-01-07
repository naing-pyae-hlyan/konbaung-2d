import 'package:shwebo2d_v2/core_exp.dart';

class CommonHeader extends StatelessWidget {
  final List<CommonHeaderCell> cells;
  final Color? color;
  final double padding;
  const CommonHeader({
    super.key,
    required this.cells,
    this.color,
    this.padding = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: color ?? hintColor, // Header background color
        border: Border(
          bottom: BorderSide(color: color ?? hintColor, width: 0.5),
        ),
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
  final String fontFamily;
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
    this.fontFamily = "Pyidaungsu",
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Container(
        width: width,
        // color: Colors.amber,
        alignment: alignment,
        margin: const EdgeInsets.only(left: 1),
        child: normalText(
          text,
          fontWeight: fontWeight,
          fontSize: fontSize,
          textAlign: textAlign,
          textColor: textColor,
          fontFamily: fontFamily,
        ),
      ),
    );
  }
}
