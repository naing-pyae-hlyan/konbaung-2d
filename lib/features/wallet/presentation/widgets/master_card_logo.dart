import 'package:flutter/material.dart';

class MasterCardLogo extends StatelessWidget {
  const MasterCardLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      child: Stack(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.red.withValues(alpha: 0.8),
            ),
          ),
          Positioned(
            left: 14,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.orange.withValues(alpha: 0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
