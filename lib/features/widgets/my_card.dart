import 'package:flutter/material.dart';
import 'package:shwebo2d_v2/core/_exp.dart';

class MyCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry? margin;
  final double? radius;

  /// Defaults keep the legacy look (elevation 4, no border).
  final double elevation;
  final BorderSide side;
  final Clip clipBehavior;
  final Color? shadowColor;

  const MyCard({
    super.key,
    required this.child,
    this.margin,
    this.color,
    this.radius,
    this.elevation = 4,
    this.side = BorderSide.none,
    this.clipBehavior = Clip.none,
    this.shadowColor,
  });

  /// A flat, outlined detail surface inside a Material 3 card.
  const MyCard.inset({super.key, required this.child})
    : margin = EdgeInsets.zero,
      color = surfaceColor,
      radius = AppTheme.insetCardRadius,
      elevation = 0,
      side = const BorderSide(color: AppTheme.mainTabOutlineColor),
      clipBehavior = Clip.antiAlias,
      shadowColor = null;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: margin,
      elevation: elevation,
      color: color ?? Colors.white,
      surfaceTintColor: color ?? Colors.white,
      clipBehavior: clipBehavior,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius ?? defaultRadius),
        side: side,
      ),
      shadowColor: shadowColor ?? purpleBackgroundColor,
      child: child,
    );
  }
}
