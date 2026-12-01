import 'package:shwebo2d_v2/core_exp.dart';

/// A compact surface for status labels, counts, and other passive indicators.
class AppPill extends StatelessWidget {
  const AppPill({
    super.key,
    required this.child,
    this.color = primaryTonalColor,
    this.side = BorderSide.none,
  });

  final Widget child;
  final Color color;
  final BorderSide side;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: color,
      shape: StadiumBorder(side: side),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small,
        vertical: AppSpacing.xSmall,
      ),
      child: child,
    ),
  );
}
