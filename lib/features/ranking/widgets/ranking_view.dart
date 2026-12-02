import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/data/models/winners_resp.dart';

class RankingView extends StatelessWidget {
  const RankingView({super.key, required this.winners});

  final List<WinnerData> winners;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (winners.isEmpty) {
      return ListView(
        padding: appPagePadding,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: headerText(
                'ကံထူးရှင် မရှိသေးပါ။',
                fontSize: AppFontSize.heading,
                fontFamily: AppTheme.fontFamily,
                textColor: scheme.onSurface,
                maxLine: null,
                textScaler: null,
              ),
            ),
          ),
        ],
      );
    }

    final featuredCount = winners.length.clamp(1, 3);
    final featuredCountLabel = ['၁', '၂', '၃'][featuredCount - 1];
    final otherCount = winners.length - featuredCount;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: appPagePadding,
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.medium,
                  children: [
                    _sectionTitle(scheme, 'ထိပ်ဆုံး $featuredCountLabel ဦး'),
                    Card(
                      color: scheme.primary,
                      child: _WinnerRow(rank: 1, winner: winners.first),
                    ),
                    if (featuredCount > 1)
                      Card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (
                              var index = 1;
                              index < featuredCount;
                              index++
                            ) ...[
                              if (index > 1)
                                Divider(
                                  height: 1,
                                  indent: defaultPadding,
                                  endIndent: defaultPadding,
                                  color: scheme.outlineVariant,
                                ),
                              _WinnerRow(
                                rank: index + 1,
                                winner: winners[index],
                              ),
                            ],
                          ],
                        ),
                      ),
                    if (otherCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.small),
                        child: _sectionTitle(scheme, 'အခြားကံထူးရှင်များ'),
                      ),
                  ],
                ),
              ),
              if (otherCount > 0)
                SliverPadding(
                  padding: const EdgeInsets.only(top: AppSpacing.medium),
                  sliver: DecoratedSliver(
                    decoration: ShapeDecoration(
                      color:
                          theme.cardTheme.color ??
                          scheme.surfaceContainerLowest,
                      shape:
                          theme.cardTheme.shape ??
                          const RoundedRectangleBorder(),
                    ),
                    sliver: SliverList.separated(
                      itemCount: otherCount,
                      itemBuilder: (_, index) {
                        final winnerIndex = index + featuredCount;
                        return _WinnerRow(
                          rank: winnerIndex + 1,
                          winner: winners[winnerIndex],
                        );
                      },
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, color: scheme.outlineVariant),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(ColorScheme scheme, String label) => Semantics(
    header: true,
    child: normalText(
      label,
      fontSize: AppFontSize.body,
      fontFamily: AppTheme.fontFamily,
      textColor: scheme.onSurfaceVariant,
      maxLine: null,
      textScaler: null,
    ),
  );
}

class _WinnerRow extends StatelessWidget {
  const _WinnerRow({required this.rank, required this.winner});

  final int rank;
  final WinnerData winner;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isFirst = rank == 1;
    final ordinal = switch (rank) {
      1 => 'ပထမ',
      2 => 'ဒုတိယ',
      3 => 'တတိယ',
      _ => null,
    };
    final foreground = isFirst ? scheme.onPrimary : scheme.onSurface;
    final muted = isFirst
        ? Color.alphaBlend(
            scheme.onPrimary.withValues(alpha: 0.84),
            scheme.primary,
          )
        : scheme.onSurfaceVariant;
    final phone = winner.phone?.trim();
    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xSmall,
      children: [
        if (ordinal != null)
          normalText(
            ordinal,
            fontSize: AppFontSize.caption,
            fontFamily: AppTheme.fontFamily,
            textColor: muted,
            maxLine: null,
            textScaler: null,
          ),
        normalText(
          phone?.isNotEmpty == true ? phone : '—',
          fontWeight: ordinal == null ? FontWeight.normal : FontWeight.bold,
          fontSize: AppFontSize.body,
          fontFamily: AppTheme.fontFamily,
          textColor: foreground,
          maxLine: null,
          textScaler: null,
        ),
      ],
    );

    return Semantics(
      container: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: defaultPadding,
          vertical: AppSpacing.medium,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scaledBody = MediaQuery.textScalerOf(
              context,
            ).scale(AppFontSize.body);
            final stack = constraints.maxWidth < 16 * scaledBody;
            final amount = Wrap(
              alignment: stack ? WrapAlignment.start : WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xSmall,
              children: [
                headerText(
                  winner.amount.toCurrencyFormat(),
                  fontSize: isFirst
                      ? AppFontSize.badgeNumber
                      : AppFontSize.heading,
                  fontFamily: AppTheme.fontFamily,
                  textColor: foreground,
                  textAlign: stack ? TextAlign.start : TextAlign.end,
                  maxLine: null,
                  textScaler: null,
                ),
                normalText(
                  'ကျပ်',
                  fontSize: AppFontSize.caption,
                  fontFamily: AppTheme.fontFamily,
                  textColor: muted,
                  maxLine: null,
                  textScaler: null,
                ),
              ],
            );
            final values = stack
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.xSmall,
                    children: [identity, amount],
                  )
                : Row(
                    spacing: AppSpacing.small,
                    children: [
                      Expanded(child: identity),
                      Expanded(child: amount),
                    ],
                  );

            if (isFirst || (stack && ordinal != null)) return values;

            return Row(
              spacing: AppSpacing.small,
              children: [
                SizedBox(
                  width: AppSpacing.large + scaledBody,
                  child: ExcludeSemantics(
                    excluding: ordinal != null,
                    child: normalText(
                      '$rank',
                      fontWeight: ordinal == null
                          ? FontWeight.normal
                          : FontWeight.bold,
                      fontSize: ordinal == null
                          ? AppFontSize.body
                          : AppFontSize.heading,
                      fontFamily: AppTheme.fontFamily,
                      textColor: ordinal == null ? muted : scheme.primary,
                      textAlign: TextAlign.center,
                      maxLine: null,
                      textScaler: null,
                    ),
                  ),
                ),
                Expanded(child: values),
              ],
            );
          },
        ),
      ),
    );
  }
}
