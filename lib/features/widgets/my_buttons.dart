import 'package:shwebo2d_v2/core_exp.dart';

class ActionButton extends StatelessWidget {
  final Function() onPressed;
  final String label;
  final Color? labelColor;
  final Color? backgroundColor;
  final double? fontSize;
  final double? width;
  final double? height;
  const ActionButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.labelColor,
    this.backgroundColor = primaryColor,
    this.fontSize,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(defaultRadius),
          ),
        ),
        child: normalText(
          label,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          textColor: labelColor ?? Colors.white,
        ),
      ),
    );
  }
}

class CircularIconButton extends StatelessWidget {
  final Function() onPressed;
  final Color? backgroundColor;
  final double padding;
  final Icon icon;
  final double? iconSize;
  const CircularIconButton({
    super.key,
    this.padding = 0,
    this.backgroundColor = primaryColor,
    required this.icon,
    this.iconSize = defaultIconSize,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        shape: CircleBorder(),
        iconSize: iconSize,
        padding: EdgeInsets.all(padding),
        foregroundColor: backgroundColor,
        backgroundColor: backgroundColor,
      ),
      child: icon,
    );
  }
}
