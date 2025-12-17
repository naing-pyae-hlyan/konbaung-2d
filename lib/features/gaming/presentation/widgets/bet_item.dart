import 'package:flutter/material.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';

class BetItem extends StatelessWidget {
  final int index;
  final BetModelGroup group;
  final double screenWidth;
  const BetItem({
    super.key,
    required this.index,
    required this.group,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    final bool isRoundBet = group.name?.contains("R") ?? false;
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[200]!, width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ၁။ စဥ်
          _buildColumn(
            width: context.width * 0.1,
            child: normalText('${index + 1}', textAlign: TextAlign.center),
          ),

          // ၂။
          Expanded(
            child: Theme(
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                expandedAlignment: Alignment.centerLeft,
                title: _rowContent(
                  bet: group.name ?? '-',
                  amount: group.gAmount ?? '0',
                  isHeader: true,
                ),
                children: (group.betList ?? []).map((betModel) {
                  return _rowContent(
                    bet: betModel.bet ?? '-',
                    amount: betModel.amount?.toString() ?? '0',
                    isHeader: false,
                    onDelete: isRoundBet ? null : () {},
                    // () => _betCtrl.removeBetByEachItem(
                    //     betModel.bet,
                    //     data.nameOfBet,
                    //   ),
                  );
                }).toList(),
              ),
            ),
          ),

          _buildColumn(
            width: context.width * 0.25,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(top: 12, right: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _actionIcon(
                  icon: Bootstrap.pencil_square,
                  color: primaryColor,
                  onTap: () {
                    // EditAmountDialog.show(
                    //   context,
                    //   title: data.nameOfBet ?? '',
                    //   amount: data.amountOfBet ?? '',
                    //   onTapProceed: (amount) =>
                    //       _betCtrl.updateJustUiBet(index, amount),
                    // );
                  },
                ),
                const SizedBox(width: 12),
                _btnDelete(() {}),
                // _btnDelete(() => _betCtrl.removeJustUiBet(index)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Row Content Helper - Expansion ထဲက item ရော အပြင်က item ပါ သုံးလို့ရအောင်
  Widget _rowContent({
    required String bet,
    required String amount,
    bool isHeader = false,
    VoidCallback? onDelete,
  }) {
    return Padding(
      padding: EdgeInsets.only(right: 8, bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: screenWidth * 0.2,
            child: normalText(bet, textAlign: TextAlign.center),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: normalText(amount, textAlign: TextAlign.end),
            ),
          ),

          if (onDelete != null)
            _actionIcon(
              icon: Bootstrap.trash_fill,
              color: errorColor.withValues(alpha: 0.7),
              onTap: onDelete,
              size: 14,
            ),
        ],
      ),
    );
  }

  // Common Column Wrapper
  Widget _buildColumn({
    required double width,
    required Widget child,
    Alignment alignment = Alignment.center,
    EdgeInsets padding = const EdgeInsets.only(top: 16),
  }) => Container(
    width: width,
    alignment: alignment,
    padding: padding,
    child: child,
  );

  // Action Icon Helper
  Widget _actionIcon({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    double size = 16,
  }) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Padding(
      padding: const EdgeInsets.all(4.0),
      child: Icon(icon, size: size, color: color),
    ),
  );

  Widget _btnDelete(VoidCallback onTap) => _actionIcon(
    icon: Bootstrap.trash_fill,
    color: errorColor,
    onTap: onTap,
    size: 17,
  );
}
