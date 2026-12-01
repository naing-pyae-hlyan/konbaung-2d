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

    return AppPill(
      color: isSuccess ? successBackgroundColor : infoSurfaceColor,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xSmall,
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
    );
  }
}
