import 'package:flutter/services.dart';
import 'package:marquee/marquee.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/topup_request_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/important_card.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/payment_selector.dart';

class TopupScreen extends StatefulWidget {
  const TopupScreen({super.key});

  @override
  State<TopupScreen> createState() => _TopupScreenState();
}

class _TopupScreenState extends State<TopupScreen> {
  final _amtTxtCtrl = TextEditingController();
  final _amtFn = FocusNode();
  late AuthCubit authCubit;
  late WalletCubit walletCubit;
  Payment? payment;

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
    if (payment == null) {
      walletCubit.customEmit(
        WalletTopupFail(
          err: simpleError(-2, "ငွေဖြည့်မည့်အကောင့်တစ်ခုကိုရွေးပါ"),
        ),
      );
      return;
    }
    context.push(TopupRequestScreen(amount: amount, payment: payment!));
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
                return Card(
                  elevation: 4,
                  color: Colors.white,
                  surfaceTintColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(defaultRadius),
                  ),
                  margin: const EdgeInsets.symmetric(
                    vertical: 0,
                    horizontal: 16,
                  ),
                  shadowColor: purpleBackgroundColor,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CommonInputWidget(
                          title: 'ငွေဖြည့်မည့် ပမာဏထည့်ပါ',
                          editingController: _amtTxtCtrl,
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
                        verticalHeight16,
                        headerText(
                          "ငွေပေးခြေမှုစနစ် ရွေးချယ်ပါ။",
                          fontFamily: "Pyidaungsu",
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        verticalHeight8,
                        PaymentSelector(
                          onSelectedPayment: (Payment p) {
                            payment = p;
                          },
                        ),
                        if (state is WalletTopupFail &&
                            state.err.code == -2) ...[
                          verticalHeight4,
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: normalText(
                              state.err.message,
                              textColor: errorColor,
                              fontSize: 13,
                            ),
                          ),
                        ],
                        verticalHeight16,
                        const ImportantCard(),
                        verticalHeight16,
                        if (state is WalletTopupLoading)
                          MyCircularProgress()
                        else
                          ActionButton(
                            onPressed: _onContinue,
                            label: "ငွေဖြည့်ရန် ဆက်သွားမည်",
                          ),
                      ],
                    ),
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
