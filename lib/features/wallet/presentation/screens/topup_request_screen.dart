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
    walletCubit.customEmit(WalletSateReset());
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
        phone: widget.payment.account,
        type: widget.payment.type,
        log: last4,
      ),
    );
  }

  void _walletStateListener(BuildContext context, WalletState state) {
    if (state is WalletTopupFail && mounted) {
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
      appBar: MyAppBar(
        title: "ငွေလွှဲအတည်ပြုရန်",
        centerTitle: false,
        automaticallyImplyLeading: true,
      ),
      body: BlocConsumer<WalletCubit, WalletState>(
        listener: _walletStateListener,
        buildWhen: (previous, current) => current is WalletTopupState,
        listenWhen: (previous, current) => current is WalletTopupState,
        builder: (_, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            child: Column(
              children: [
                TopupExamplePaymentSlider(paymentType: widget.payment.type),
                verticalHeight16,
                _buildCopyToClipboardNumber(),
                verticalHeight16,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: CommonInputWidget(
                    title: 'လုပ်ငန်းစဥ်နံပါတ် (နောက်ဆုံး ၄လုံး)',
                    editingController: _lastTxtCtrl,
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
                verticalHeight24,

                _buildWarningCard(),
                verticalHeight32,
                if (state is WalletTopupLoading)
                  MyCircularProgress()
                else
                  ActionButton(onPressed: _onConfirm, label: "အတည်ပြုမည်"),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCopyToClipboardNumber() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      border: Border.all(color: blueBackgroundColor),
      borderRadius: BorderRadius.circular(defaultRadius),
      color: Colors.white,
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              normalText("လွှဲရမည့် အကောင့်"),
              normalText(
                widget.payment.account,
                fontSize: 18,
                fontWeight: FontWeight.bold,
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
            copyToClipBoard(context, widget.payment.account);
          },
        ),
      ],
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
