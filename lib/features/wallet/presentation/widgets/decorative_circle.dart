import 'package:flutter/material.dart';

class DecorativeCircle extends StatelessWidget {
  const DecorativeCircle({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: -50,
      right: -20,
      child: Container(
        width: 150,
        height: 150,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.15),
        ),
      ),
    );
  }
}
