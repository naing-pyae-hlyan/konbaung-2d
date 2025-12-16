import 'package:flutter/material.dart';
import 'package:shwebo2d_v2/core/_exp.dart';
import 'package:shwebo2d_v2/features/widgets/texts.dart';

class ActionButton extends StatelessWidget {
  final Function() onPressed;
  final String label;
  final Color? labelColor;
  final Color? backgroundColor;
  final double? fontSize;
  final double? width;
  const ActionButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.labelColor,
    this.backgroundColor = primaryColor,
    this.fontSize,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(backgroundColor: backgroundColor),
        child: normalText(
          label,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          textColor: Colors.white,
        ),
      ),
    );
  }
}
