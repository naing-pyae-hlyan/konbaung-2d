import 'package:flutter/services.dart';
import 'package:marquee/marquee.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/main_layout/main_layout_screen.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_payment_list_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_request.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';

class WithdrawRequestScreen extends StatefulWidget {
  final PaymentMethod paymentMethod;
  const WithdrawRequestScreen({super.key, required this.paymentMethod});

  @override
  State<WithdrawRequestScreen> createState() => _WithdrawRequestScreenState();
}

class _WithdrawRequestScreenState extends State<WithdrawRequestScreen> {
  final amtTxtCtrl = TextEditingController();
  final amtFn = FocusNode();
  late WalletCubit walletCubit;

  void _onConfirm() {
    walletCubit.customEmit(WalletWithdrawReset());
    final amount = amtTxtCtrl.text.trim();
    final parsedAmt = parseInt(amount);
    if (parsedAmt < 1) {
      walletCubit.customEmit(
        WalletWithdrawFail(err: simpleError(-12, "၁ကျပ် အနည်းဆုံး")),
      );
      amtFn.requestFocus();
      return;
    }
    final totalGems = context.read<AuthCubit>().gem;
    if (parsedAmt > parseInt(totalGems)) {
      walletCubit.customEmit(
        WalletWithdrawFail(err: simpleError(-12, "ကျော်လွန်နေပါသည်။")),
      );
      amtFn.requestFocus();
      return;
    }

    PasswordDialog.show(
      context,
      title: "ငွေထုတ်ရန် အကောင့်စကားဝှက်ထည့်ပါ",
      onEnteredPassword: (String password) {
        walletCubit.withdraw(
          WithdrawRequest(
            amount: amount,
            id: widget.paymentMethod.id,
            password: password,
          ),
        );
      },
    );
  }

  void _withdrawListener(BuildContext context, WalletState state) {
    if (state is WalletWithdrawFail && mounted) {
      if (state.err.code == -12) {
        amtFn.requestFocus();
        return;
      }
      MyAlertDialog.show(
        context,
        type: AlertType.fail,
        title: "Oops, Sorry!",
        description: state.err.message,
        onTapActionButton: () {},
      );
    } else if (state is WalletWithdrawSuccess && mounted) {
      MyAlertDialog.show(
        context,
        type: AlertType.success,
        title: "အောင်မြင်ပါတယ်",
        description: "Admin များမှ စစ်ဆေး၍ အမြန်ဆုံး ငွေထုတ်ပေးသွားပါမည်",
        onTapActionButton: () {
          if (mounted) {
            context.pushAndRemoveUntil(MainLayoutScreen(refreshProfile: true));
          }
        },
      );
    }
  }

  @override
  void initState() {
    super.initState();
    walletCubit = context.read<WalletCubit>();
  }

  @override
  void dispose() {
    if (mounted) {
      amtTxtCtrl.dispose();
      amtFn.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: MyBalanceAppBar(title: "ငွေထုတ်ရန်"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            SizedBox(
              height: 32,
              child: Marquee(
                text:
                    "အနည်းဆုံး ပမာဏ ၁ကျပ်မှ စ၍ မိမိအကောင့်ထဲတွင်ရှိသော ငွေပမာဏအားလုံး ထုတ်ယူနိုင်ပါသည်။",
                blankSpace: 20,
                startAfter: const Duration(seconds: 1),
                scrollAxis: Axis.horizontal,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  fontFamily: "Pyidaungsu",
                ),
              ),
            ),
            verticalHeight8,
            BlocConsumer<WalletCubit, WalletState>(
              listener: _withdrawListener,
              buildWhen: (previous, current) => current is WalletWithdrawState,
              listenWhen: (previous, current) => current is WalletWithdrawState,
              builder: (_, state) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CommonInputWidget(
                        title: 'ငွေထုတ်မည့် ပမာဏထည့်ပါ',
                        controller: amtTxtCtrl,
                        focusNode: amtFn,
                        hintText: '1000',
                        textInputType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        description: (state is WalletWithdrawFail)
                            ? state.err.code == -12
                                  ? state.err.message
                                  : null
                            : null,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExpUtils.allowPhone,
                          ),
                          LengthLimitingTextInputFormatter(10),
                        ],
                      ),
                      verticalHeight32,
                      if (state is WalletWithdrawLoading)
                        Center(child: MyCircularProgress())
                      else
                        ActionButton(
                          onPressed: _onConfirm,
                          label: "ငွေထုတ်မည်",
                          isMMText: true,
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
