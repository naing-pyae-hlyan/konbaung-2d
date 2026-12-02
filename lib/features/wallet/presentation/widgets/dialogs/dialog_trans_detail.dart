import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/transaction_resp.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/transaction_status_badge.dart';

class TransDetailDialog {
  static void show(BuildContext context, {required TransactionData data}) {
    final isCompensation = data.done == 2;
    final isTopup = data.status == '+';
    AppDialog.show<void>(
      context,
      builder: (context) {
        final scheme = Theme.of(context).colorScheme;
        return AppDialog(
          title: 'ငွေလွှဲ အသေးစိတ်',
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  headerText(
                    '${data.status ?? ''}${data.amount.toCurrencyFormat()} ကျပ်',
                    fontSize: AppFontSize.balanceAmount,
                    textColor: scheme.onSurface,
                    fontFamily: AppTheme.fontFamily,
                    maxLine: null,
                    textScaler: null,
                  ),
                  verticalHeight8,
                  TransactionStatusBadge(
                    isSuccess: data.done == 1 || isCompensation,
                  ),
                  verticalHeight16,
                  Divider(height: 1, color: scheme.outlineVariant),
                  verticalHeight16,
                  _detail(
                    'လုပ်ဆောင်မှုအမျိုးအစား',
                    isCompensation
                        ? 'လျော်ကြေး'
                        : (isTopup ? 'ငွေဖြည့်' : 'ငွေထုတ်'),
                    scheme,
                  ),
                  _detail('လွှဲခဲ့သည့်ရက်စွဲ', data.date.ddMMMyyyy, scheme),
                  _detail('လွှဲခဲ့သည့်အချိန်', data.date.formatHHmmAAA, scheme),
                  _detail(
                    isCompensation ? 'ပေါက်ဂဏန်း' : 'လုပ်ဆောင်မှုအမှတ်စဉ်',
                    data.last6DigitLog,
                    scheme,
                  ),
                  _detail('ဘဏ်', data.paymentType, scheme),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget _detail(String label, String? value, ColorScheme scheme) {
    if (value == null || value.isEmpty) return emptyUI;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xSmall,
        children: [
          normalText(
            label,
            fontSize: AppFontSize.caption,
            textColor: scheme.onSurfaceVariant,
            fontFamily: AppTheme.fontFamily,
            maxLine: null,
            textScaler: null,
          ),
          headerText(
            value,
            fontSize: AppFontSize.body,
            textColor: scheme.onSurface,
            fontFamily: AppTheme.fontFamily,
            maxLine: null,
            textScaler: null,
          ),
        ],
      ),
    );
  }
}
