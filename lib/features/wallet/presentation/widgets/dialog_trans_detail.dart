import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/transaction_resp.dart';

class TransDetailDialog {
  static void show(BuildContext context, {required TransactionData data}) {
    final isSuccess = data.done == 1 || data.done == 2;

    BaseDialog.show(
      context,
      addCloseButton: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(left: 8, top: 8, right: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        child: Column(
          children: [
            isSuccess
                ? Icon(Bootstrap.check2_circle, size: 64, color: successColor)
                : Icon(Bootstrap.clock_history, size: 64, color: pendingColor),
            verticalHeight8,
            normalText(
              isSuccess ? "အောင်မြင်ပါသည်" : "လုပ်ဆောင်နေပါသည်",
              textColor: isSuccess ? successColor : pendingColor,
              fontSize: 12,
            ),
            verticalHeight4,
            headerText(
              "${data.status}${data.amount.toCurrencyFormat()}",
              fontSize: 24,
              textColor: Colors.black87,
            ).withDia(color: Colors.black87),
            verticalHeight8,
            const MyDivider(),
            verticalHeight16,
            _buildDescText(key: "လွှဲခဲ့သည်ရက်စွဲ", value: data.date.ddMMMyyyy),
            verticalHeight4,
            _buildDescText(
              key: "လွှဲခဲ့သည့်အချိန်",
              value: data.date.formatHHmmAAA,
            ),
            verticalHeight4,
            _buildDescText(
              key: data.done == 2 ? "ပေါက်ဂဏန်း" : "လုပ်ဆောင်မှုအမှတ်စဥ်",
              value: data.last6DigitLog,
            ),
            verticalHeight4,
            _buildDescText(
              key: "လုပ်ဆောင်မှုအမျိုးအစား",
              value: data.done == 2
                  ? "လျော်ကြေး"
                  : data.status == "+"
                  ? "ငွေဖြည့်"
                  : "ငွေထုတ်",
              fontFamily: "Pyidaungsu",
            ),
            verticalHeight4,
            _buildDescText(key: "ဘဏ်", value: data.paymentType),
            verticalHeight8,
          ],
        ),
      ),
    );
  }

  static Widget _buildDescText({
    required String key,
    required String? value,
    String? fontFamily,
  }) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      normalText(key, fontFamily: "Pyidaungsu", textColor: descriptionColor),
      normalText(value, fontFamily: fontFamily ?? "Roboto"),
    ],
  );
}
