import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/main_layout/main_layout_screen.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/topup_request.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/topup_example_payment_slider.dart';

class TopupRequestScreen extends StatefulWidget {
  final String amount;
  final Payment payment;
  const TopupRequestScreen({
    super.key,
    required this.amount,
    required this.payment,
  });

  @override
  State<TopupRequestScreen> createState() => _TopupRequestScreenState();
}

class _TopupRequestScreenState extends State<TopupRequestScreen> {
  late AuthCubit authCubit;
  late WalletCubit walletCubit;
  final _lastTxtCtrl = TextEditingController();
  final _lastFn = FocusNode();

  void _onConfirm() {
    walletCubit.customEmit(WalletTopupReset());
    final last4 = _lastTxtCtrl.text.trim();
    if (last4.length < 4) {
      walletCubit.customEmit(
        WalletTopupFail(
          err: simpleError(-11, "လုပ်ငန်းစဥ်နံပါတ်နောက်ဆုံး၄လုံးထည့်ပါ"),
        ),
      );
      _lastFn.requestFocus();
      return;
    }
    walletCubit.topup(
      TopupRequest(
        amount: widget.amount,
        phone: widget.payment.accountPh,
        type: widget.payment.bankName,
        log: last4,
      ),
    );
  }

  void _walletStateListener(BuildContext context, WalletState state) {
    if (state is WalletTopupFail && mounted) {
      if (state.err.code == -11) {
        _lastFn.requestFocus();
        return;
      }
      MyAlertDialog.show(
        context,
        type: AlertType.fail,
        title: "Oops, Sorry!",
        description: state.err.message,
        onTapActionButton: () {},
      );
      return;
    }
    if (state is WalletTopupSuccess && mounted) {
      MyAlertDialog.show(
        context,
        type: AlertType.success,
        title: "အောင်မြင်ပါတယ်",
        description:
            "Admin များမှငွေလွှဲများကို စစ်ဆေး၍ အမြန်ဆုံး ငွေထည့်ပေးသွားပါမည်",
        onTapActionButton: () {
          if (!mounted) return;
          context.pushAndRemoveUntil(MainLayoutScreen(refreshProfile: true));
        },
      );
      return;
    }
  }

  @override
  void dispose() {
    _lastTxtCtrl.dispose();
    _lastFn.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    authCubit = context.read<AuthCubit>();
    walletCubit = context.read<WalletCubit>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: MyBalanceAppBar(title: "ငွေလွှဲအတည်ပြုရန်"),
      body: BlocConsumer<WalletCubit, WalletState>(
        listener: _walletStateListener,
        buildWhen: (previous, current) => current is WalletTopupState,
        listenWhen: (previous, current) => current is WalletTopupState,
        builder: (_, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                normalText(
                  "ဖော်ပြပါ အကောင့်ကိုသာ ငွေလွှဲပေးပါ။ အခြားအကောင့်များသည် မိမိ၏ငွေဖြည့်သွင်းခြင်းကို နှောင့်နှေးစေနိုင်ပါသည်။",
                  textAlign: TextAlign.start,
                  fontWeight: FontWeight.bold,
                  maxLine: 4,
                  fontSize: 16,
                  fontFamily: "Pyidaungsu",
                ),
                verticalHeight16,
                _buildCopyToClipboardNumber(),
                verticalHeight16,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: CommonInputWidget(
                    title: 'လုပ်ငန်းစဥ်နံပါတ် (နောက်ဆုံး ၄လုံး)',
                    controller: _lastTxtCtrl,
                    focusNode: _lastFn,
                    hintText: 'နောက်ဆုံး ၄လုံး',
                    textInputType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    description: (state is WalletTopupFail)
                        ? state.err.code == -11
                              ? state.err.message
                              : null
                        : null,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExpUtils.allowPhone),
                      LengthLimitingTextInputFormatter(4),
                    ],
                  ),
                ),
                verticalHeight16,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: normalText(
                    "အထက်ဖော်ပြပါ ${widget.payment.bankName} နံပါတ်သို့ငွေလွှဲထားသော\n"
                    "လုပ်ငန်းစဥ်နံပါတ် နောက်ဆုံး၄လုံးကိုထည့်ပါ။",
                    fontFamily: "Pyidaungsu",
                    fontSize: 13,
                  ),
                ),
                verticalHeight16,

                TopupExamplePaymentSlider(paymentType: widget.payment.bankName),

                verticalHeight32,
                if (state is WalletTopupLoading)
                  Center(child: MyCircularProgress())
                else
                  ActionButton(
                    onPressed: _onConfirm,
                    label: "အတည်ပြုမည်",
                    isMMText: true,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCopyToClipboardNumber() => MyCard(
    margin: EdgeInsets.zero,
    color: primaryColor,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          networkImage(
            context,
            size: const Size(42, 42),
            imageUrl: widget.payment.logoUrl,
            errWidget: const Icon(
              Bootstrap.cash_coin,
              size: 42,
              color: darkBlue,
            ),
          ),
          horizontalWidth8,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                normalText(
                  widget.payment.accountName,
                  // "လွှဲရမည့် အကောင့်",
                  textColor: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                headerText(
                  widget.payment.accountPh,
                  fontSize: 16,
                  textColor: Colors.white,
                ),
              ],
            ),
          ),
          ActionIconButton(
            label: "Copy",
            width: 96,
            backgroundColor: disableColor,
            labelColor: Colors.black87,
            icon: Icon(Bootstrap.copy, color: Colors.black87),
            iconAlignment: IconAlignment.start,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            onPressed: () {
              copyToClipBoard(context, widget.payment.accountPh);
            },
          ),
        ],
      ),
    ),
  );

  Widget _buildWarningCard() => Container(
    decoration: BoxDecoration(
      border: Border.all(width: 1, color: const Color(0xffffdddd)),
      color: const Color(0xfffef1f1),
      borderRadius: BorderRadius.circular(defaultRadius),
    ),
    padding: const EdgeInsets.all(16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Bootstrap.info_circle, color: Color(0xffdf2023)),
        horizontalWidth8,

        Flexible(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 13,
                fontFamily: "Pyidaungsu",
                color: Color(0xff94181a),
                height: 1.5,
              ),
              children: [
                TextSpan(text: "ငွေလွှဲပြီးပါက ရရှိလာသော Transaction ID ၏ "),
                TextSpan(
                  text: "နောက်ဆုံးဂဏန်း ၄ လုံး ",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                ),
                TextSpan(text: " ကိုသာ တိကျစွာ ရိုက်ထည့်ပေးပါ။"),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
