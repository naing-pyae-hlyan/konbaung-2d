import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_payment_list_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/repository/wallet_repository.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/payment_selector.dart';

class PaymentDialog {
  static void addNewPayment(
    BuildContext context, {
    required List<Payment> payments,
  }) => _show(context, payments: payments, method: null);

  static void updatePayment(
    BuildContext context, {
    required PaymentMethod method,
    required String paymentUrl,
  }) => _show(
    context,
    payments: [Payment(bankName: method.type, logoUrl: paymentUrl)],
    method: method,
  );

  static void _show(
    BuildContext context, {
    required List<Payment> payments,
    required PaymentMethod? method,
  }) {
    final nameErrListener = ValueNotifier("");
    final phoneErrListener = ValueNotifier("");
    final pwdErrListener = ValueNotifier("");
    final bankSelectorErrListener = ValueNotifier(false);
    final nameTxtCtrl = TextEditingController();
    final phoneTxtCtrl = TextEditingController();
    final pwdTxtCtrl = TextEditingController();
    final nameFn = FocusNode();
    final phoneFn = FocusNode();
    final pwdFn = FocusNode();
    Payment? payment;

    // This is for update
    if (method != null) {
      nameTxtCtrl.text = method.username ?? "";
      phoneTxtCtrl.text = method.phone ?? "";
      bankSelectorErrListener.value = true;
      payment = payments.first;
    }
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
            controller: nameTxtCtrl,
            focusNode: nameFn,
            title: 'ငွေလက်ခံမည့်အကောင့် အမည်',
            hintText: "Name",
            textInputType: TextInputType.name,

            textInputAction: TextInputAction.next,
          ),
          _buildErrListenerBuilder(nameErrListener),
          verticalHeight16,
          CommonInputWidget(
            controller: phoneTxtCtrl,
            focusNode: phoneFn,
            title: 'ငွေလက်ခံမည့်အကောင့် နံပါတ်',
            hintText: "09123456789",
            textInputType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExpUtils.allowPhone),
            ],
            textInputAction: TextInputAction.next,
          ),
          _buildErrListenerBuilder(phoneErrListener),
          verticalHeight16,
          CommonPasswordInputWidget(
            title: 'လျှို့ဝှက်နံပါတ်',
            hintText: '******',
            controller: pwdTxtCtrl,
            focusNode: pwdFn,
            textInputAction: TextInputAction.done,
          ),
          _buildErrListenerBuilder(pwdErrListener),
          verticalHeight16,
          ValueListenableBuilder<bool>(
            valueListenable: bankSelectorErrListener,
            builder: (_, value, _) {
              return Align(
                alignment: Alignment.centerLeft,
                child: headerText(
                  "ငွေလက်ခံမည့် စနစ်ရွေးချယ်ပါ။",
                  fontSize: 14,
                  textColor: value ? Colors.black87 : errorColor,
                ),
              );
            },
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: PaymentSelector(
              initial: payments,
              onSelectedPayment: (Payment p) {
                payment = p;
                bankSelectorErrListener.value = true;
              },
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
                if (state is WalletPaymentActionsFail) {
                  pwdErrListener.value = state.err.message ?? "";
                  return;
                }
                if (state is WalletPaymentActionsSuccess && context.mounted) {
                  // close current dialog
                  context.pop(rootNavigator: true);
                  final ctx = navigatorKey.currentContext;
                  if (ctx != null) {
                    MyAlertDialog.show(
                      ctx,
                      type: AlertType.success,
                      title: "Success",
                      description: state.success.message,
                      onTapActionButton: () {
                        context.read<WalletCubit>().fetchWithdrawPayments();
                      },
                    );
                  }
                }
              },
              buildWhen: (previous, current) =>
                  current is WalletPaymentActoinsState,
              listenWhen: (previous, current) =>
                  current is WalletPaymentActoinsState,
              builder: (context, state) {
                if (state is WalletPaymentActoinsLoading) {
                  return MyCircularProgress();
                }
                return ActionButton(
                  label: "အတည်ပြုမည်",
                  isMMText: true,
                  onPressed: () async {
                    nameErrListener.value = "";
                    phoneErrListener.value = "";
                    pwdErrListener.value = "";
                    bankSelectorErrListener.value = true;
                    final name = nameTxtCtrl.text.trim();
                    if (name.isEmpty) {
                      nameErrListener.value =
                          "ငွေလက်ခံမည့်အကောင့် အမည်ကိုထည့်ပါ။";
                      nameFn.requestFocus();
                      return;
                    }
                    final phone = phoneTxtCtrl.text;

                    if (phone.length < 8 || phone.length > 13) {
                      phoneErrListener.value =
                          "အကောင့် နံပါတ်ကို မှန်အောင်ရိုက်ထည့်ပါ။";
                      phoneFn.requestFocus();
                      return;
                    }
                    final pwd = pwdTxtCtrl.text;
                    final cachedPwd = await SpServices.password;
                    if (pwd.length < 6 || pwd != cachedPwd) {
                      pwdErrListener.value =
                          "လျှို့ဝှက်နံပါတ်ကို မှန်အောင်ရိုက်ထည့်ပါ။";
                      pwdFn.requestFocus();
                      return;
                    }
                    if (payment == null) {
                      bankSelectorErrListener.value = false;
                      return;
                    }
                    if (!context.mounted) return;
                    context.read<WalletCubit>().paymentActions(
                      method: PaymentMethod(
                        id: method?.id,
                        type: payment?.bankName,
                        username: name,
                        phone: phone,
                        password: pwd,
                      ),
                      actions: method == null
                          ? PamyentAction.add
                          : PamyentAction.update,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildErrListenerBuilder(ValueListenable<String> listener) {
    return ValueListenableBuilder<String>(
      valueListenable: listener,
      builder: (_, value, _) {
        if (value.isEmpty) return emptyUI;
        return Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(top: 8),
          child: normalText(
            value,
            textColor: errorColor,
            fontSize: 12,
            maxLine: 4,
          ),
        );
      },
    );
  }
}
