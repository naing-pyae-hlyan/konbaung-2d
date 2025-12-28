import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/payment_selector.dart';

class AddNewPaymentDialog {
  static void show(BuildContext context, {required List<Payment> payments}) {
    final nameTxtCtrl = TextEditingController();
    final phoneTxtCtrl = TextEditingController();
    final pwdTxtCtrl = TextEditingController();
    final nameFn = FocusNode();
    final phoneFn = FocusNode();
    final pwdFn = FocusNode();
    BaseInputDialog.show(
      context,
      title: "အကောင့်သစ်ထည့်မည်",
      addCloseButton: true,
      actionButtonLabel: null,
      onTapActionButton: null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CommonInputWidget(
            editingController: nameTxtCtrl,
            focusNode: nameFn,
            title: 'ငွေလက်ခံမည့်အကောင့် အမည်',
            hintText: "Name",
            textInputType: TextInputType.name,

            textInputAction: TextInputAction.next,
          ),
          verticalHeight16,
          CommonInputWidget(
            editingController: phoneTxtCtrl,
            focusNode: phoneFn,
            title: 'ငွေလက်ခံမည့်အကောင့် နံပါတ်',
            hintText: "09123456789",
            textInputType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExpUtils.allowPhone),
            ],
            textInputAction: TextInputAction.next,
          ),
          verticalHeight16,
          CommonPasswordInputWidget(
            title: 'လျှို့ဝှက်နံပါတ်',
            hintText: '******',
            controller: pwdTxtCtrl,
            focusNode: pwdFn,
            textInputAction: TextInputAction.done,
          ),
          verticalHeight16,
          Align(
            alignment: Alignment.centerLeft,
            child: PaymentSelector(
              initial: payments,
              onSelectedPayment: (Payment p) {},
            ),
          ),
          verticalHeight24,
          Container(
            padding: EdgeInsets.symmetric(
              vertical: 12,
              horizontal: context.tenPercentOfWidth + 8,
            ),
            child: BlocConsumer<WalletCubit, WalletState>(
              listener: (_, state) {
                if (state is WalletWithdrawFail) {
                  // amtErrListener.value = state.err.message ?? "";
                  return;
                }
                if (state is WalletWithdrawSuccess && context.mounted) {
                  // close current dialog
                  context.pop(rootNavigator: true);
                  final ctx = navigatorKey.currentContext;
                  if (ctx != null) {
                    MyAlertDialog.show(
                      ctx,
                      type: AlertType.success,
                      title: "အောင်မြင်ပါတယ်",
                      description:
                          "Admin များမှ စစ်ဆေး၍ အမြန်ဆုံး ငွေထုတ်ပေးသွားပါမည်",
                      onTapActionButton: () {
                        if (!ctx.mounted) return;
                        // ctx.pushAndRemoveUntil(
                        //   MainLayoutScreen(refreshProfile: true),
                        // );
                      },
                    );
                  }
                }
              },
              buildWhen: (previous, current) => current is WalletWithdrawState,
              listenWhen: (previous, current) => current is WalletWithdrawState,
              builder: (context, state) {
                if (state is WalletWithdrawLoading) {
                  return MyCircularProgress();
                }
                return ActionButton(
                  label: "အတည်ပြုမည်",
                  onPressed: () async {
                    // // amtErrListener.value = "";
                    // final amount = amtTxtCtrl.text;
                    // final parsedAmt = parseInt(amount);
                    // if (parsedAmt < 1000) {
                    //   amtErrListener.value = "၁၀၀၀ကျပ် အနည်းဆုံး";
                    //   fn.requestFocus();
                    //   return;
                    // }
                    // if (parsedAmt > parseInt(totalGems)) {
                    //   amtErrListener.value = "ကျော်လွန်နေပါသည်။";
                    //   fn.requestFocus();
                    //   return;
                    // }
                    // final pwd = await SpServices.password;
                    // if (!context.mounted) return;
                    // context.read<WalletCubit>().withdraw(
                    //   WithdrawRequest(
                    //     id: payment.id,
                    //     amount: amount,
                    //     password: pwd,
                    //   ),
                    // );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
