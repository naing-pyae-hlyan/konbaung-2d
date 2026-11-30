import 'package:shwebo2d_v2/core_exp.dart';

class TransactionStatusBadge extends StatelessWidget {
  const TransactionStatusBadge({
    super.key,
    required this.isSuccess,
    this.isCompensation = false,
  });

  final bool isSuccess;
  final bool isCompensation;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final icon = isSuccess ? Icons.check_circle_outline : Icons.schedule;
    final label = isCompensation
        ? 'လျော်ကြေး'
        : isSuccess
        ? 'အောင်မြင်ပါသည်'
        : 'လုပ်ဆောင်နေပါသည်';
    final foreground = isSuccess ? scheme.onSurface : onInfoSurfaceColor;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: isSuccess ? successBackgroundColor : infoSurfaceColor,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Icon(icon, size: 16, color: foreground),
            Flexible(
              child: normalText(
                label,
                fontSize: AppFontSize.caption,
                textColor: foreground,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
