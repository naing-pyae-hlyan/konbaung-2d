import 'package:intl/intl.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';

class BetHeader2D extends StatelessWidget {
  const BetHeader2D({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return ColoredBox(
      color: infoSurfaceColor,
      child: Semantics(
        header: true,
        child: _BetTableRow(
          minHeight: 36,
          index: _betText('စဥ်', bold: true, color: color),
          number: _betText('ဂဏန်း', bold: true, color: color),
          amount: _betText(
            'ထိုးကြေး',
            bold: true,
            color: color,
            align: TextAlign.end,
          ),
          actions: _betText(
            'ပြင်/ဖျက်',
            bold: true,
            color: color,
            align: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class BetItem2D extends StatefulWidget {
  const BetItem2D({
    super.key,
    required this.index,
    required this.group,
    required this.onEdit,
    required this.onRemove,
    required this.onRemoveNumber,
  });

  final int index;
  final BetModelGroup group;
  final VoidCallback onEdit;
  final VoidCallback onRemove;
  final ValueChanged<String?> onRemoveNumber;

  @override
  State<BetItem2D> createState() => _BetItem2DState();
}

class _BetItem2DState extends State<BetItem2D> {
  static final _countFormat = NumberFormat.decimalPattern('my');
  final _expansion = ExpansibleController();

  @override
  void dispose() {
    _expansion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final group = widget.group;
    final bets = group.betList ?? const <BetModel>[];
    final single = bets.length == 1 ? bets.single : null;
    final number = single?.bet ?? group.name ?? '-';
    final total = bets.fold(0, (total, bet) => total + (bet.amount ?? 0));
    final stakes = bets.map((bet) => bet.amount ?? 0).toSet();
    final stakeDescription = stakes.length == 1
        ? '၁ ကွက် ${stakes.single.toCurrencyFormat()} ကျပ်'
        : '${stakes.map((stake) => stake.toCurrencyFormat()).join(' / ')} ကျပ်';

    Widget row([Animation<double>? animation]) => Padding(
      padding: const EdgeInsets.all(8.0),
      child: _BetTableRow(
        index: _betText('${widget.index + 1}.', color: scheme.onSurfaceVariant),
        number: _betText(number, bold: true),
        amount: _betText(
          '${total.toCurrencyFormat()} ကျပ်',
          bold: single == null,
          align: TextAlign.end,
        ),
        amountCaption: bets.length < 2
            ? null
            : _betText(
                stakeDescription,
                color: stakes.length == 1
                    ? scheme.onSurfaceVariant
                    : scheme.primary,
                align: TextAlign.end,
                fontSize: AppFontSize.caption,
              ),
        indicator: animation == null
            ? null
            : _expansionIndicator(bets.length, animation),
        onToggle: animation == null
            ? null
            : () {
                if (_expansion.isExpanded) {
                  _expansion.collapse();
                } else {
                  _expansion.expand();
                }
              },
        expanded: _expansion.isExpanded,
        actions: Row(
          children: [
            _action(
              icon: Icons.edit_outlined,
              label: '$number ထိုးကြေးပြင်ရန်',
              foreground: scheme.primary,
              background: primaryTonalColor,
              onPressed: widget.onEdit,
            ),
            _action(
              icon: Icons.delete_outline,
              label: '$number ဖျက်ရန်',
              foreground: scheme.error,
              background: scheme.errorContainer.withValues(alpha: 0.4),
              onPressed: widget.onRemove,
            ),
          ],
        ),
      ),
    );

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: bets.length < 2
          ? row()
          : Expansible(
              key: PageStorageKey<BetModelGroup>(group),
              controller: _expansion,
              maintainState: false,
              headerBuilder: (_, animation) => row(animation),
              bodyBuilder: (context, _) => _buildDetails(context, bets),
            ),
    );
  }

  Widget _buildDetails(BuildContext context, List<BetModel> bets) {
    final scheme = Theme.of(context).colorScheme;
    final name = widget.group.name ?? '';
    final reverse = name.contains('R');
    final radius = BorderRadius.circular(defaultRadius * 1.5);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 5),
      child: Material(
        color: surfaceColor,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: cardBorderColor),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final twoColumns =
                name.contains('*') &&
                constraints.maxWidth >=
                    23 *
                        MediaQuery.textScalerOf(
                          context,
                        ).scale(AppFontSize.body);
            if (twoColumns) {
              return Padding(
                padding: const EdgeInsets.all(8),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final bet in bets)
                      SizedBox(
                        width: (constraints.maxWidth - 22) / 2,
                        child: Material(
                          color: cardColor,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(
                              Radius.circular(defaultRadius),
                            ),
                            side: BorderSide(color: cardBorderColor),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Row(
                              spacing: 4,
                              children: [
                                _betText(
                                  bet.bet ?? '-',
                                  bold: true,
                                  color: scheme.primary,
                                ),
                                Expanded(
                                  child: _detailAmount(
                                    bet,
                                    scheme.onSurfaceVariant,
                                  ),
                                ),
                                _removeNumber(bet, scheme.error),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }
            return Column(
              children: [
                for (final (index, bet) in bets.indexed) ...[
                  if (index > 0) const Divider(height: 1),
                  _BetTableRow(
                    inset: 0,
                    minHeight: reverse ? 40 : kMinInteractiveDimension,
                    number: Wrap(
                      spacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _betText(bet.bet ?? '-', bold: true),
                        if (reverse)
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: primaryTonalColor,
                              borderRadius: BorderRadius.circular(
                                defaultRadius,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: _betText(
                                index == 0 ? 'ဒဲ့' : 'R',
                                fontSize: AppFontSize.caption,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    amount: _detailAmount(bet, scheme.primary),
                    actions: reverse
                        ? null
                        : Align(
                            alignment: Alignment.centerRight,
                            child: _removeNumber(bet, scheme.error),
                          ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _detailAmount(BetModel bet, Color color) => _betText(
    '${bet.amount.toCurrencyFormat()} ကျပ်',
    color: color,
    align: TextAlign.end,
  );

  Widget _removeNumber(BetModel bet, Color color) => _action(
    icon: Icons.remove_circle_outline,
    label: '${bet.bet} ဖျက်ရန်',
    foreground: color,
    onPressed: () => widget.onRemoveNumber(bet.bet),
  );

  Widget _action({
    required IconData icon,
    required String label,
    required Color foreground,
    Color? background,
    required VoidCallback onPressed,
  }) => IconButton(
    style: IconButton.styleFrom(
      fixedSize: const Size.square(kMinInteractiveDimension),
      foregroundColor: foreground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(defaultRadius * 1.5),
      ),
    ),
    onPressed: onPressed,
    tooltip: label,
    icon: Ink(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(defaultRadius * 1.5),
      ),
      child: Icon(icon, size: 20),
    ),
    padding: const EdgeInsets.all(6),
  );

  Widget _expansionIndicator(int count, Animation<double> animation) =>
      DecoratedBox(
        decoration: const ShapeDecoration(
          color: primaryTonalColor,
          shape: StadiumBorder(),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 2,
            children: [
              Flexible(
                child: _betText(
                  '${_countFormat.format(count)} ကွက်',
                  bold: true,
                  color: primaryColor,
                  fontSize: AppFontSize.caption,
                ),
              ),
              RotationTransition(
                turns: animation.drive(Tween(begin: 0.0, end: 0.5)),
                child: const Icon(
                  Icons.expand_more,
                  size: 16,
                  color: primaryColor,
                ),
              ),
            ],
          ),
        ),
      );
}

/// The heading, amounts, and single-column details share the same column widths.
class _BetTableRow extends StatelessWidget {
  const _BetTableRow({
    this.index,
    required this.number,
    required this.amount,
    this.amountCaption,
    this.actions,
    this.indicator,
    this.onToggle,
    this.expanded = false,
    this.inset = 8,
    this.minHeight = kMinInteractiveDimension,
  });

  final Widget? index;
  final Widget number;
  final Widget amount;
  final Widget? amountCaption;
  final Widget? actions;
  final Widget? indicator;
  final VoidCallback? onToggle;
  final bool expanded;
  final double inset;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final amountColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [amount, ?amountCaption],
    );
    final columns = LayoutBuilder(
      builder: (context, constraints) {
        final scaledBody = MediaQuery.textScalerOf(
          context,
        ).scale(AppFontSize.body);
        final stack = constraints.maxWidth < 13 * scaledBody;
        final numberColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [number, ?indicator],
        );
        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Align(
            alignment: Alignment.centerLeft,
            heightFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 4,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      SizedBox(
                        width: (1.5 * scaledBody).clamp(20.0, 40.0),
                        child: index,
                      ),
                      Expanded(flex: 2, child: numberColumn),
                      if (!stack) Expanded(flex: 3, child: amountColumn),
                    ],
                  ),
                  if (stack) amountColumn,
                ],
              ),
            ),
          ),
        );
      },
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 4,
        children: [
          Expanded(
            child: onToggle == null
                ? columns
                : Semantics(
                    button: true,
                    expanded: expanded,
                    child: InkWell(onTap: onToggle, child: columns),
                  ),
          ),
          SizedBox(width: 2 * kMinInteractiveDimension, child: actions),
        ],
      ),
    );
  }
}

Widget _betText(
  String text, {
  bool bold = false,
  Color color = AppTheme.mainTabTextColor,
  TextAlign align = TextAlign.start,
  double fontSize = AppFontSize.body,
}) => normalText(
  text,
  fontSize: fontSize,
  fontWeight: bold ? FontWeight.w700 : null,
  fontFamily: AppTheme.fontFamily,
  textAlign: align,
  textColor: color,
  maxLine: null,
  textScaler: null,
);
