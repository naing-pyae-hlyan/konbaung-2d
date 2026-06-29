import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/main_layout/main_layout_screen.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_payment_list_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_request.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';

class WithdrawDialog {
  static void show(
    BuildContext context, {
    required PaymentMethod payment,
    required String? paymentUrl,
  }) {
    final ValueNotifier<String> amtErrListener = ValueNotifier("");
    final amtTxtCtrl = TextEditingController();
    final fn = FocusNode();
    final totalGems = context.read<AuthCubit>().gem;
    BaseInputDialog.show(
      context,
      title: "ငွေထုတ်မည်",
      addCloseButton: true,
      actionButtonLabel: null,
      onTapActionButton: null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            tileColor: blueBackgroundColor,
            dense: true,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(defaultRadius),
            ),
            contentPadding: const EdgeInsets.only(left: 12),
            leading: networkImage(
              context,
              imageUrl: paymentUrl,
              size: const Size(42, 42),
              errWidget: const Icon(
                Bootstrap.cash_stack,
                size: 42,
                color: darkBlue,
              ),
            ),
            title: headerText(
              "ငွေထုတ်ယူမည့်အကောင့်",
              fontSize: 14,
              textColor: descriptionColor,
              fontFamily: "Pyidaungsu",
            ),

            subtitle: normalText(
              "${payment.phone} (${payment.username})",
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),

          verticalHeight16,
          CommonInputWidget(
            controller: amtTxtCtrl,
            focusNode: fn,
            title: 'ထုတ်ယူမည့် ပမာဏ',
            hintText: "ငွေပမာဏ",
            textInputType: TextInputType.number,
            inputFormatters: [
              LengthLimitingTextInputFormatter(10),
              FilteringTextInputFormatter.allow(RegExpUtils.allowPhone),
            ],
            textInputAction: TextInputAction.done,
          ),
          ValueListenableBuilder<String>(
            valueListenable: amtErrListener,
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
          ),
          verticalHeight16,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              normalText(
                "လက်ကျန်ငွေ ${totalGems.toCurrencyFormat()}",
                fontSize: 12,
                fontFamily: "Pyidaungsu",
              ),
              Clickable(
                onTap: () {
                  amtTxtCtrl.text = totalGems;
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: normalText(
                    "အားလုံးထုတ်မည်",
                    fontSize: 12,
                    decoration: TextDecoration.underline,
                    textColor: importantColor,
                    fontFamily: "Pyidaungsu",
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          verticalHeight24,
          normalText(
            "အနည်းဆုံး ၁၀၀၀ကျပ် မှစ၍ မိမိအကောင့်ထဲတွင်ရှိသော ငွေပမာဏ အားလုံး အကုန်ထုတ်ယူနိုင်ပါသည်။",
            maxLine: 4,
            fontSize: 12,
            textColor: importantColor,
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
                  amtErrListener.value = state.err.message ?? "";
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
                        ctx.pushAndRemoveUntil(
                          MainLayoutScreen(refreshProfile: true),
                        );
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
                  isMMText: true,
                  onPressed: () async {
                    amtErrListener.value = "";
                    final amount = amtTxtCtrl.text;
                    final parsedAmt = parseInt(amount);
                    if (parsedAmt < 1000) {
                      amtErrListener.value = "၁၀၀၀ကျပ် အနည်းဆုံး";
                      fn.requestFocus();
                      return;
                    }
                    if (parsedAmt > parseInt(totalGems)) {
                      amtErrListener.value = "ကျော်လွန်နေပါသည်။";
                      fn.requestFocus();
                      return;
                    }
                    final pwd = await SpServices.password;
                    if (!context.mounted) return;
                    context.read<WalletCubit>().withdraw(
                      WithdrawRequest(
                        id: payment.id,
                        amount: amount,
                        password: pwd,
                      ),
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
}
