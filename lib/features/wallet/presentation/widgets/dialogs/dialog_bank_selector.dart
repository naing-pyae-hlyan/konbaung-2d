import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/wallet_payment_account.dart';

class DialogBankSelector {
  static Future<Payment?> show(
    BuildContext context, {
    required String title,
    required List<Payment> payments,
  }) {
    final theme = AppTheme.mainTab;
    final scheme = theme.colorScheme;

    return showDialog<Payment>(
      context: context,
      builder: (context) => Theme(
        data: theme,
        child: AlertDialog(
          scrollable: true,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: defaultPadding,
            vertical: 24,
          ),
          title: headerText(
            title,
            fontSize: AppFontSize.heading,
            textColor: scheme.onSurface,
            fontFamily: AppTheme.fontFamily,
            maxLine: null,
            textScaler: null,
          ),
          content: payments.isEmpty
              ? normalText(
                  'ငွေဖြည့်နိုင်မည့် အကောင့် မရှိသေးပါ။',
                  fontSize: AppFontSize.body,
                  textColor: scheme.onSurfaceVariant,
                  fontFamily: AppTheme.fontFamily,
                  maxLine: null,
                  textScaler: null,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    for (final payment in payments)
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(payment),
                          child: Padding(
                            padding: const EdgeInsets.all(defaultPadding),
                            child: WalletPaymentAccount(
                              payment: payment,
                              trailing: Icon(
                                Icons.chevron_right,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: headerText(
                'ပိတ်မည်',
                fontSize: AppFontSize.label,
                textColor: scheme.primary,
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
