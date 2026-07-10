import 'package:flutter/material.dart';
import 'package:shwebo2d_v2/core/_exp.dart';
import 'package:shwebo2d_v2/features/widgets/texts.dart';

class MyLinearProgressBar extends StatelessWidget {
  final double? width;
  const MyLinearProgressBar({super.key, this.width});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        verticalHeight4,
        normalText("ခေတ္တစောင့်ပါ..."),
        verticalHeight4,
        SizedBox(
          width: width,
          child: LinearProgressIndicator(color: Colors.black87),
        ),
      ],
    );
  }
}

CircularProgressIndicator MyCircularProgress() =>
    CircularProgressIndicator(color: primaryColor);

class MyDivider extends StatelessWidget {
  final Color? color;
  const MyDivider({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return Divider(thickness: 0.7, color: color ?? hintColor);
  }
}
