import 'package:flutter/material.dart';
import 'package:shwebo2d_v2/core/_exp.dart';

class MyCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry? margin;
  final double? radius;
  const MyCard({
    super.key,
    required this.child,
    this.margin,
    this.color,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: margin,
      elevation: 4,
      color: color ?? Colors.white,
      surfaceTintColor: color ?? Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius ?? defaultRadius),
      ),
      shadowColor: purpleBackgroundColor,
      child: child,
    );
  }
}
