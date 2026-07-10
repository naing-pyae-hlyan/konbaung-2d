import 'package:shwebo2d_v2/core_exp.dart';

class ActionButton extends StatelessWidget {
  final Function() onPressed;
  final String? label;
  final Color? labelColor;
  final Color? backgroundColor;
  final double? fontSize;
  final double? width;
  final double? height;
  final double? radius;
  final bool? isMMText;
  final bool? fitSize;
  const ActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.labelColor,
    this.backgroundColor = primaryColor,
    this.fontSize = 14,
    this.width,
    this.height = 38,
    this.radius,
    this.fitSize,
    this.isMMText = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: fitSize == true ? null : width ?? double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(
              radius ?? defaultRadius * 2,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
        ),
        child: normalText(
          label,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          textColor: labelColor ?? Colors.white,
          fontFamily: isMMText == true ? "Pyidaungsu" : "Roboto",
        ),
      ),
    );
  }
}

class ActionIconButton extends StatelessWidget {
  final Function() onPressed;
  final String label;
  final Widget icon;
  final Color? labelColor;
  final Color? backgroundColor;
  final double? fontSize;
  final double? width;
  final double? height;
  final double? radius;
  final IconAlignment? iconAlignment;
  final EdgeInsetsGeometry? padding;
  final bool? isMMText;
  const ActionIconButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.labelColor,
    this.backgroundColor = primaryColor,
    this.fontSize,
    this.width,
    this.height = 34,
    this.radius,
    this.iconAlignment,
    this.padding,
    this.isMMText,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(
              radius ?? defaultRadius,
            ),
          ),
          padding: padding,
        ),
        icon: icon,
        iconAlignment: iconAlignment ?? IconAlignment.end,
        label: normalText(
          label,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          textColor: labelColor ?? Colors.white,
          fontFamily: isMMText == true ? "Pyidaungsu" : "Roboto",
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
