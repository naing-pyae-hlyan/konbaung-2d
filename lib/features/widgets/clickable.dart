import 'package:shwebo2d_v2/core_exp.dart';

class Clickable extends StatelessWidget {
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final Widget child;

  const Clickable({
    super.key,
    required this.onTap,
    this.borderRadius,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(defaultRadius),
      child: Material(
        color: Colors.transparent,
        shadowColor: purpleBackgroundColor,
        child: InkWell(onTap: onTap, child: child),
      ),
    );
  }
}
