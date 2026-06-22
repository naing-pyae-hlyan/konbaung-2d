import 'package:shwebo2d_v2/core_exp.dart';

class DialogBankSelector {
  static void show(
    BuildContext context, {
    required String title,
    required List<Payment> payments,
    bool removeExistingPayment = false,
    required Function(Payment) onSelectedPayment,
  }) {
    // final List<Payment> temp = [];
    // if (removeExistingPayment) {
    //   temp.addAll(removedExistingItemFromPaymentList(payments));
    // } else {
    //   temp.addAll(payments);
    // }

    ChooserDialog.show(
      context,
      title: title,
      itemCount: payments.length,
      itemBuilder: (_, index) => ListTile(
        onTap: () {
          context.pop();
          onSelectedPayment(payments[index]);
        },
        dense: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(defaultRadius),
        ),
        leading: networkImage(
          context,
          imageUrl: payments[index].logoUrl,
          errWidget: const Icon(Bootstrap.cash_coin, size: 48, color: darkBlue),
        ),
        title: normalText(
          removeExistingPayment
              ? payments[index].bankName
              : payments[index].accountPh,
          // fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        subtitle: removeExistingPayment
            ? null
            : headerText(payments[index].bankName, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      ),
    );
  }
}
