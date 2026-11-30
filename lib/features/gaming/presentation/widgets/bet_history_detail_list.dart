import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_history_amounts.dart';
import 'package:shwebo2d_v2/features/gaming/utils/bet_history_totals.dart';

class BetHistoryDetailList extends StatelessWidget {
  const BetHistoryDetailList({
    super.key,
    required this.title,
    required this.logs,
    required this.multiplier,
    required this.reverseMultiplier,
    this.date,
    this.is3D = false,
  });

  final String title;
  final String? date;
  final List<GameLogDataModel> logs;
  final int multiplier;
  final int reverseMultiplier;
  final bool is3D;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.mainTab;
    final scheme = theme.colorScheme;
    final showDate = date?.isNotEmpty == true;
    return Theme(
      data: theme,
      child: Scaffold(
        appBar: appPageBar(context, title: title),
        body: SafeArea(
          top: false,
          child: ListView.separated(
            padding: appPagePadding,
            itemCount: logs.length + (showDate ? 1 : 0),
            separatorBuilder: (_, _) => verticalHeight12,
            itemBuilder: (_, index) {
              if (showDate && index == 0) {
                return headerText(
                  date,
                  fontSize: AppFontSize.heading,
                  textColor: scheme.onSurface,
                  fontFamily: null,
                  maxLine: null,
                  textScaler: null,
                );
              }
              return _buildReceipt(logs[index - (showDate ? 1 : 0)], scheme);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildReceipt(GameLogDataModel log, ColorScheme scheme) {
    final totals = BetHistoryTotals.forLog(
      log,
      multiplier: multiplier,
      reverseMultiplier: reverseMultiplier,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            headerText(
              log.date?.formatHHmmAAA ?? 'ထိုးစာရင်း',
              fontSize: AppFontSize.heading,
              textColor: scheme.onSurface,
              fontFamily: null,
              maxLine: null,
              textScaler: null,
            ),
            verticalHeight12,
            BetHistoryAmounts(totals: totals),
            if (log.note?.isNotEmpty == true) ...[
              verticalHeight12,
              normalText(
                'မှတ်ချက်။ ${log.note}',
                fontSize: AppFontSize.body,
                textColor: scheme.onSurfaceVariant,
                fontFamily: null,
                maxLine: null,
                textScaler: null,
              ),
            ],
            if (log.logs.isNotEmpty) ...[
              verticalHeight16,
              Divider(height: 1, color: scheme.outlineVariant),
              verticalHeight12,
              headerText(
                'ထိုးထားသော ဂဏန်းများ',
                fontSize: AppFontSize.heading,
                textColor: scheme.onSurface,
                fontFamily: null,
                maxLine: null,
                textScaler: null,
              ),
              verticalHeight8,
              for (final bet in log.logs) _buildBet(bet, scheme),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBet(GameBetModel bet, ColorScheme scheme) {
    final isExactWin = bet.p == 1;
    final result = isExactWin
        ? (is3D ? 'ဒဲ့ (P)' : 'ပေါက်သီး (P)')
        : bet.r == 1
        ? 'တွတ် (R)'
        : null;
    final badge = result == null
        ? null
        : DecoratedBox(
            decoration: ShapeDecoration(
              color: isExactWin ? primaryTonalColor : infoSurfaceColor,
              shape: const StadiumBorder(),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: headerText(
                result,
                fontSize: AppFontSize.caption,
                textColor: isExactWin ? scheme.primary : onInfoSurfaceColor,
                fontFamily: null,
                maxLine: null,
                textScaler: null,
              ),
            ),
          );
    final number = headerText(
      bet.number,
      fontSize: AppFontSize.label,
      textColor: scheme.onSurface,
      fontFamily: null,
      maxLine: null,
      textScaler: null,
    );
    final amount = normalText(
      '${bet.amount.toCurrencyFormat()} ကျပ်',
      fontSize: AppFontSize.body,
      textColor: scheme.onSurface,
      fontFamily: null,
      maxLine: null,
      textAlign: TextAlign.end,
      textScaler: null,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stackBadge =
                constraints.maxWidth <
                16 *
                    MediaQuery.textScalerOf(context).scale(AppFontSize.caption);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          number,
                          if (badge != null && !stackBadge) badge,
                        ],
                      ),
                    ),
                    Expanded(child: amount),
                  ],
                ),
                if (badge != null && stackBadge) badge,
              ],
            );
          },
        ),
      ),
    );
  }
}
