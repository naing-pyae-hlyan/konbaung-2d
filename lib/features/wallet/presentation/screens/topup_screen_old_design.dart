import 'package:flutter/services.dart';
import 'package:marquee/marquee.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/topup_request_screen_old_design.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/dialogs/dialog_bank_selector.dart';

class TopupScreenOldDesign extends StatefulWidget {
  const TopupScreenOldDesign({super.key});

  @override
  State<TopupScreenOldDesign> createState() => _TopupScreenOldDesignState();
}

class _TopupScreenOldDesignState extends State<TopupScreenOldDesign> {
  final _amtTxtCtrl = TextEditingController();
  final _amtFn = FocusNode();
  late AuthCubit authCubit;
  late WalletCubit walletCubit;

  Future<void> _onContinue() async {
    walletCubit.customEmit(WalletSateReset());
    final amount = _amtTxtCtrl.text.trim();
    if (parseInt(amount) < 1000) {
      walletCubit.customEmit(
        WalletTopupFail(err: simpleError(-1, "၁၀၀၀ကျပ် အနည်းဆုံး")),
      );
      _amtFn.requestFocus();
      return;
    }
    DialogBankSelector.show(
      context,
      title: "ငွေဖြည့်မည့်အကောင့်တစ်ခုကိုရွေးပါ",
      payments: authCubit.loginData?.payments ?? [],
      onSelectedPayment: (Payment payment) {
        context.push(
          TopupRequestScreenOldDesign(amount: amount, payment: payment),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    authCubit = context.read<AuthCubit>();
    walletCubit = context.read<WalletCubit>();
  }

  @override
  void dispose() {
    _amtTxtCtrl.dispose();
    _amtFn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: MyAppBar(
        title: "ငွေဖြည့်ရန်",
        centerTitle: false,
        automaticallyImplyLeading: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            SizedBox(
              height: 32,
              child: Marquee(
                text:
                    "အနည်းဆုံး ၁၀၀၀ကျပ်မှ စ၍ စိတ်ကြိုက်ငွေပမာဏ ရိုက်ထည့်ပြီး ငွေသွင်းနိုင်ပါသည်။",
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
            BlocBuilder<WalletCubit, WalletState>(
              builder: (_, state) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CommonInputWidget(
                        title: 'ငွေဖြည့်မည့် ပမာဏထည့်ပါ',
                        controller: _amtTxtCtrl,
                        focusNode: _amtFn,
                        hintText: '1000',
                        textInputType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        description: (state is WalletTopupFail)
                            ? state.err.code == -1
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
                      if (state is WalletTopupLoading)
                        MyCircularProgress()
                      else
                        ActionButton(
                          onPressed: _onContinue,
                          label: "ဆက်လုပ်မည်",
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
