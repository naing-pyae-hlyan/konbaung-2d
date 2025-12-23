import 'package:flutter/material.dart';
import 'package:shwebo2d_v2/core/_exp.dart';

class MyLinearProgressBar extends StatelessWidget {
  final double? width;
  const MyLinearProgressBar({super.key, this.width});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: width,
          child: LinearProgressIndicator(color: Colors.black),
        ),
      ],
    );
  }
}

CircularProgressIndicator MyCircularProgress() =>
    CircularProgressIndicator(color: primaryColor);

class MyDivider extends StatelessWidget {
  const MyDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(thickness: 0.5, color: hintColor);
  }
}
