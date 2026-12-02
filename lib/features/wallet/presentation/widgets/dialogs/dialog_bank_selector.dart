import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/wallet_payment_account.dart';

class DialogBankSelector {
  static Future<Payment?> show(
    BuildContext context, {
    required String title,
    required List<Payment> payments,
  }) => AppDialog.show<Payment>(
    context,
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return AppDialog(
        title: title,
        child: payments.isEmpty
            ? Card(
                child: Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: normalText(
                    'ငွေဖြည့်နိုင်မည့် အကောင့် မရှိသေးပါ။',
                    fontSize: AppFontSize.body,
                    textColor: scheme.onSurfaceVariant,
                    fontFamily: AppTheme.fontFamily,
                    maxLine: null,
                    textScaler: null,
                  ),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.medium,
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
      );
    },
  );
}
