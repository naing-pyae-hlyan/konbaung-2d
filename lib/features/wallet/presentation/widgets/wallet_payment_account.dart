import 'package:shwebo2d_v2/core_exp.dart';

class WalletPaymentAccount extends StatelessWidget {
  const WalletPaymentAccount({super.key, required this.payment, this.trailing});

  final Payment payment;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Row(
          spacing: 12,
          children: [
            SizedBox.square(
              dimension: 48,
              child: networkImage(
                context,
                imageUrl: payment.logoUrl,
                radius: 12,
                errWidget: CircleAvatar(
                  backgroundColor: primaryTonalColor,
                  foregroundColor: scheme.primary,
                  child: const Icon(Icons.account_balance_wallet_outlined),
                ),
              ),
            ),
            Expanded(
              child: headerText(
                payment.bankName,
                fontSize: AppFontSize.heading,
                textColor: scheme.onSurface,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        if (payment.accountName?.isNotEmpty == true)
          normalText(
            payment.accountName,
            fontSize: AppFontSize.body,
            textColor: scheme.onSurfaceVariant,
            fontFamily: AppTheme.fontFamily,
            maxLine: null,
            textScaler: null,
          ),
        if (payment.accountPh?.isNotEmpty == true)
          headerText(
            payment.accountPh,
            fontSize: AppFontSize.label,
            textColor: scheme.onSurface,
            fontFamily: AppTheme.fontFamily,
            maxLine: null,
            textScaler: null,
          ),
      ],
    );
  }
}
