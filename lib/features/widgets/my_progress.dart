import 'package:flutter/material.dart';

class MyLinearProgressBar extends StatelessWidget {
  final double? width;
  const MyLinearProgressBar({super.key, this.width});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: LinearProgressIndicator(color: Colors.black),
    );
  }
}

CircularProgressIndicator MyCircularProgress() =>
    CircularProgressIndicator(color: Colors.black);
