import 'package:shwebo2d_v2/core_exp.dart';

class HistoryActionCard extends StatelessWidget {
  const HistoryActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.leading,
    required this.onTap,
    this.leadingBackgroundColor = primaryTonalColor,
  });

  final String title;
  final String subtitle;
  final Widget leading;
  final VoidCallback onTap;
  final Color leadingBackgroundColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final description = Row(
      spacing: 12,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: leadingBackgroundColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: SizedBox.square(dimension: 48, child: Center(child: leading)),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              headerText(
                title,
                fontSize: AppFontSize.heading,
                textColor: scheme.onSurface,
                fontFamily: null,
                maxLine: null,
                textScaler: null,
              ),
              normalText(
                subtitle,
                fontSize: AppFontSize.body,
                textColor: scheme.onSurfaceVariant,
                fontFamily: null,
                maxLine: null,
                textScaler: null,
              ),
            ],
          ),
        ),
      ],
    );
    final pill = ExcludeSemantics(
      child: DecoratedBox(
        decoration: const ShapeDecoration(
          color: primaryTonalColor,
          shape: StadiumBorder(),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 8, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: headerText(
                  'ကြည့်ရန်',
                  textColor: scheme.primary,
                  fontSize: AppFontSize.label,
                  fontFamily: null,
                  maxLine: null,
                  textScaler: null,
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.primary, size: 18),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final minRowWidth =
                    64 +
                    14 *
                        MediaQuery.textScalerOf(
                          context,
                        ).scale(AppFontSize.body);
                if (constraints.maxWidth < minRowWidth) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [description, pill],
                  );
                }
                return Row(
                  spacing: 12,
                  children: [
                    Expanded(child: description),
                    pill,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
