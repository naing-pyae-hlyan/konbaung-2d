import 'package:flutter/material.dart';
import 'package:shwebo2d_v2/core/_exp.dart';

class MyCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin;
  const MyCard({super.key, required this.child, this.margin});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: margin,
      elevation: 4,
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(defaultRadius),
      ),
      shadowColor: purpleBackgroundColor,
      child: child,
    );
  }
}
