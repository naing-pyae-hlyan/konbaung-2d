import 'package:intl/intl.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';

class BetEntryHeader extends StatelessWidget {
  const BetEntryHeader({super.key, this.editable = true});

  final bool editable;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Semantics(
      header: true,
      child: BetTableRow(
        editable: editable,
        minHeight: 36,
        index: _betText('စဉ်', bold: true, color: color),
        number: _betText('ဂဏန်း', bold: true, color: color),
        amount: _betText(
          'ထိုးကြေး',
          bold: true,
          color: color,
          align: TextAlign.end,
        ),
        actions: editable
            ? _betText(
                'ပြင်/ဖျက်',
                bold: true,
                color: color,
                align: TextAlign.center,
              )
            : null,
      ),
    );
  }
}

class BetEntryItem extends StatefulWidget {
  const BetEntryItem({
    super.key,
    required this.is2D,
    required this.index,
    required this.group,
    required this.onEdit,
    required this.onRemove,
    required this.onRemoveNumber,
  });

  final int index;
  final bool is2D;
  final BetModelGroup group;
  final VoidCallback onEdit;
  final VoidCallback onRemove;
  final ValueChanged<String?> onRemoveNumber;

  @override
  State<BetEntryItem> createState() => _BetEntryItemState();
}

class _BetEntryItemState extends State<BetEntryItem> {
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

    Widget row([Animation<double>? animation]) => BetTableRow(
      index: _betText('${widget.index + 1}.', color: scheme.onSurfaceVariant),
      number: _betText(betNumberLabel(number, is2D: widget.is2D), bold: true),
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
    return BetTableDetails._content(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final twoColumns =
              bets.length > 2 &&
              constraints.maxWidth >=
                  23 * MediaQuery.textScalerOf(context).scale(AppFontSize.body);
          if (twoColumns) {
            return _buildDetailGrid(
              bets,
              scheme,
              constraints.maxWidth,
              reverse: reverse,
            );
          }
          return BetTableDetails._rowList([
            for (final (index, bet) in bets.indexed)
              BetTableRow(
                inset: BetTableDetails.rowInset,
                minHeight: reverse ? 40 : kMinInteractiveDimension,
                number: _detailNumber(
                  bet,
                  scheme,
                  reverseLabel: reverse ? (index == 0 ? 'ဒဲ့' : 'R') : null,
                ),
                amount: _detailAmount(bet, scheme.primary),
                actions: reverse
                    ? null
                    : Align(
                        alignment: Alignment.centerRight,
                        child: _removeNumber(bet, scheme.error),
                      ),
              ),
          ]);
        },
      ),
    );
  }

  Widget _buildDetailGrid(
    List<BetModel> bets,
    ColorScheme scheme,
    double width, {
    required bool reverse,
  }) {
    const gap = AppSpacing.small;
    final cellWidth = (width - 3 * gap) / 2;
    return Padding(
      padding: const EdgeInsets.all(gap),
      child: Wrap(
        spacing: gap,
        runSpacing: AppSpacing.xSmall,
        children: [
          for (final (index, bet) in bets.indexed)
            SizedBox(
              width: cellWidth,
              child: Card(
                margin: EdgeInsets.zero,
                elevation: 0,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: kMinInteractiveDimension,
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: gap,
                      right: reverse ? gap : 0,
                    ),
                    child: Row(
                      spacing: AppSpacing.xSmall,
                      children: [
                        if (reverse)
                          Expanded(
                            child: _detailNumber(
                              bet,
                              scheme,
                              reverseLabel: index == 0 ? 'ဒဲ့' : 'R',
                            ),
                          )
                        else
                          _betText(
                            bet.bet ?? '-',
                            bold: true,
                            color: scheme.primary,
                          ),
                        Expanded(
                          child: _detailAmount(bet, scheme.onSurfaceVariant),
                        ),
                        if (!reverse) _removeNumber(bet, scheme.error),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _detailNumber(
    BetModel bet,
    ColorScheme scheme, {
    String? reverseLabel,
  }) => Wrap(
    spacing: AppSpacing.xSmall,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      _betText(bet.bet ?? '-', bold: true),
      if (reverseLabel != null)
        AppPill(
          child: _betText(
            reverseLabel,
            fontSize: AppFontSize.caption,
            color: scheme.primary,
          ),
        ),
    ],
  );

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
      backgroundColor: background,
    ),
    onPressed: onPressed,
    tooltip: label,
    icon: Icon(icon, size: 20),
  );

  Widget _expansionIndicator(int count, Animation<double> animation) => AppPill(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xSmall,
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
          child: const Icon(Icons.expand_more, size: 16, color: primaryColor),
        ),
      ],
    ),
  );
}

/// Inset rows retain the same horizontal column edges as the parent table.
class BetTableDetails extends StatelessWidget {
  BetTableDetails({super.key, required List<Widget> rows})
    : child = _rowList(rows);

  const BetTableDetails._content({required this.child});

  static const _outerInset = AppSpacing.xSmall;
  static const rowInset = BetTableRow.horizontalInset - _outerInset;

  final Widget child;

  static Widget _rowList(List<Widget> rows) => Column(
    children: [
      for (final (index, row) in rows.indexed) ...[
        if (index > 0) const Divider(height: 1),
        row,
      ],
    ],
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      _outerInset,
      0,
      _outerInset,
      _outerInset,
    ),
    child: MyCard.inset(child: child),
  );
}

/// Shared column layout for entry and confirmation headings, amounts, and details.
class BetTableRow extends StatelessWidget {
  const BetTableRow({
    super.key,
    this.editable = true,
    this.index,
    required this.number,
    required this.amount,
    this.amountCaption,
    this.actions,
    this.indicator,
    this.onToggle,
    this.expanded = false,
    this.inset = horizontalInset,
    this.minHeight = kMinInteractiveDimension,
  });

  static const double horizontalInset = AppSpacing.small;

  final bool editable;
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
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xSmall),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.xSmall,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.xSmall,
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
      padding: EdgeInsets.symmetric(
        horizontal: inset,
        vertical: AppSpacing.xSmall,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: AppSpacing.xSmall,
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
          if (editable)
            SizedBox(width: 2 * kMinInteractiveDimension, child: actions),
        ],
      ),
    );
  }
}

/// Formats wildcard numbers for display while retaining their original values.
String betNumberLabel(String number, {required bool is2D}) {
  if (!is2D || number.length != 2) return number;

  final wildcardIndex = number.indexOf('*');
  if (wildcardIndex == -1) return number;

  final digitIndex = 1 - wildcardIndex;
  final digit = number.codeUnitAt(digitIndex);
  if (digit < 0x30 || digit > 0x39) return number;

  final position = wildcardIndex == 0 ? 'နောက်' : 'ထိပ်';
  return '${number[digitIndex]}$position';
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
