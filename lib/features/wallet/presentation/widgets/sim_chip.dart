import 'package:flutter/material.dart';

class SimChip extends StatelessWidget {
  const SimChip({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 28,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xffFDE047), Color(0xffCA8A04)],
        ),
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}
