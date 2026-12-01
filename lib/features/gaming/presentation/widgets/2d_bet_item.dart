import 'package:intl/intl.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';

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
  static const _actionStyle = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size.square(kMinInteractiveDimension)),
  );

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
    final amount = single == null
        ? (group.gAmount ?? '')
              .split('/')
              .map((amount) => amount.trim().toCurrencyFormat())
              .join(' / ')
        : single.amount.toCurrencyFormat();
    final hasDetails = bets.length > 1;
    final canRemoveNumber = !(group.name?.contains('R') ?? false);
    final values = _BetValues(
      number: number,
      amount: amount,
      indicator: hasDetails ? _expansionIndicator(bets.length) : null,
    );

    return Material(
      color: cardColor,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: cardBorderColor)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: kMinInteractiveDimension,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    heightFactor: 1,
                    child: normalText(
                      '${widget.index + 1}.',
                      fontSize: AppFontSize.caption,
                      fontFamily: AppTheme.fontFamily,
                      textColor: scheme.onSurfaceVariant,
                      maxLine: null,
                      textScaler: null,
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: hasDetails
                    ? ExpansionTile(
                        key: PageStorageKey<BetModelGroup>(group),
                        controller: _expansion,
                        showTrailingIcon: false,
                        minTileHeight: kMinInteractiveDimension,
                        tilePadding: const EdgeInsets.symmetric(vertical: 4),
                        shape: const Border(),
                        collapsedShape: const Border(),
                        title: values,
                        children: [
                          for (final bet in bets)
                            _buildDetail(
                              bet,
                              deleteColor: scheme.error,
                              canRemove: canRemoveNumber,
                            ),
                        ],
                      )
                    : ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: kMinInteractiveDimension,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          heightFactor: 1,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: values,
                          ),
                        ),
                      ),
              ),
              IconButton(
                style: _actionStyle,
                onPressed: widget.onEdit,
                tooltip: '$number ထိုးကြေးပြင်ရန်',
                color: scheme.primary,
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                style: _actionStyle,
                onPressed: widget.onRemove,
                tooltip: '$number ဖျက်ရန်',
                color: scheme.error,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetail(
    BetModel bet, {
    required Color deleteColor,
    required bool canRemove,
  }) => Ink(
    decoration: const BoxDecoration(
      color: surfaceColor,
      border: Border(top: BorderSide(color: cardBorderColor)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: _BetValues(
                number: bet.bet ?? '-',
                amount: bet.amount.toCurrencyFormat(),
              ),
            ),
          ),
          if (canRemove)
            IconButton(
              style: _actionStyle,
              onPressed: () => widget.onRemoveNumber(bet.bet),
              tooltip: '${bet.bet} ဖျက်ရန်',
              color: deleteColor,
              icon: const Icon(Icons.remove_circle_outline),
            ),
        ],
      ),
    ),
  );

  Widget _expansionIndicator(int count) => DecoratedBox(
    decoration: const ShapeDecoration(
      color: primaryTonalColor,
      shape: StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Flexible(
            child: headerText(
              '${_countFormat.format(count)} ကွက်',
              fontSize: AppFontSize.caption,
              fontFamily: AppTheme.fontFamily,
              textColor: primaryColor,
              maxLine: null,
              textScaler: null,
            ),
          ),
          ListenableBuilder(
            listenable: _expansion,
            builder: (context, child) => AnimatedRotation(
              turns: _expansion.isExpanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 180),
              child: child,
            ),
            child: const Icon(Icons.expand_more, size: 18, color: primaryColor),
          ),
        ],
      ),
    ),
  );
}

class _BetValues extends StatelessWidget {
  const _BetValues({
    required this.number,
    required this.amount,
    this.indicator,
  });

  final String number;
  final String amount;
  final Widget? indicator;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        headerText(
          number,
          fontSize: AppFontSize.heading,
          fontFamily: AppTheme.fontFamily,
          textColor: AppTheme.mainTabTextColor,
          maxLine: null,
          textScaler: null,
        ),
        normalText(
          '$amount ကျပ်',
          fontSize: AppFontSize.body,
          fontFamily: AppTheme.fontFamily,
          textColor: AppTheme.mainTabTextColor,
          maxLine: null,
          textScaler: null,
        ),
        ?indicator,
      ],
    ),
  );
}
