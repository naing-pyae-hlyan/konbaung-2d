import 'dart:math';

import 'package:shwebo2d_v2/core_exp.dart';

class CircularProfile extends StatelessWidget {
  final String? url;
  final double size;
  final double? radius;
  final Color? bgColor;
  const CircularProfile({
    super.key,
    this.size = 48,
    required this.url,
    this.radius,
    this.bgColor,
  });
  @override
  Widget build(BuildContext context) {
    const double padding = 1.0;
    final double innerSize = (size - padding * 2).clamp(0.0, double.infinity);
    final imgUrl = url == null ? null : ("$url?v=${Random().nextInt(1000000)}");
    return Container(
      padding: const EdgeInsets.all(padding),
      decoration: BoxDecoration(
        border: Border.all(width: 2, color: disableColor),
        shape: radius != null ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: radius != null ? BorderRadius.circular(radius!) : null,
        color: bgColor ?? blueBackgroundColor,
      ),
      child: networkImage(
        context,
        imageUrl: imgUrl,
        size: Size(innerSize, innerSize),
        needLoading: false,
        radius: innerSize,
        errWidget: leadingAssetImage(
          "assets/icons/profile.gif",
          size: Size(innerSize, innerSize),
        ),
      ),
    );
  }
}
