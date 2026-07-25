import 'package:flutter/services.dart';
import 'package:marquee/marquee.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/wallet_payment_list_resp.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/topup_request_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/dialogs/dialog_bank_selector.dart';

// TODO : Increase to 5000, ၅၀၀၀ before release to PlayStore
const topupLimitMM = "၃၀၀၀";
const topupLimitEn = 3000;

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

  Future<void> _onContinue() async {
    walletCubit.customEmit(WalletSateReset());
    final amount = _amtTxtCtrl.text.trim();
    if (parseInt(amount) < topupLimitEn) {
      walletCubit.customEmit(
        WalletTopupFail(err: simpleError(-1, "$topupLimitMMကျပ် အနည်းဆုံး")),
      );
      _amtFn.requestFocus();
      return;
    }

    late List<Payment> payments;
    Loading.show();
    try {
      final resp = await walletCubit.fetchTopupPayments();
      if (resp is WalletTopupPaymentListResp) {
        payments = resp.payments;
      } else if (resp is ErrorResp) {
        walletCubit.customEmit(
          WalletTopupFail(err: simpleError(-1, resp.message)),
        );
        payments = authCubit.loginData?.payments ?? [];
      } else {
        payments = authCubit.loginData?.payments ?? [];
      }
    } catch (_) {
      payments = authCubit.loginData?.payments ?? [];
    } finally {
      Loading.hide();
    }
    if (!mounted) return;
    DialogBankSelector.show(
      context,
      title: "ငွေဖြည့်မည့်အကောင့်တစ်ခုကိုရွေးပါ",
      payments: payments,
      onSelectedPayment: (Payment payment) {
        context.push(TopupRequestScreen(amount: amount, payment: payment));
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
      appBar: MyBalanceAppBar(title: "ငွေဖြည့်ရန်"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            SizedBox(
              height: 32,
              child: Marquee(
                text:
                    "အနည်းဆုံး $topupLimitMMကျပ်မှ စ၍ စိတ်ကြိုက်ငွေပမာဏ ရိုက်ထည့်ပြီး ငွေသွင်းနိုင်ပါသည်။",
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
                        hintText: '$topupLimitEn',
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
                          isMMText: true,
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
