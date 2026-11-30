import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/main_layout/main_layout_screen.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/topup_request.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/topup_example_payment_slider.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/wallet_payment_account.dart';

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
  late final WalletCubit walletCubit;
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
    walletCubit = context.read<WalletCubit>();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.mainTab,
      child: Scaffold(
        appBar: appPageBar(context, title: 'ငွေလွှဲအတည်ပြုရန်'),
        body: SafeArea(
          top: false,
          child: BlocConsumer<WalletCubit, WalletState>(
            listener: _walletStateListener,
            buildWhen: (_, current) => current is WalletTopupState,
            listenWhen: (_, current) => current is WalletTopupState,
            builder: (context, state) {
              final scheme = Theme.of(context).colorScheme;
              return SingleChildScrollView(
                padding: appPagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    _buildTransferCard(context, scheme),
                    _buildConfirmationCard(state, scheme),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTransferCard(BuildContext context, ColorScheme scheme) {
    final payment = widget.payment;
    final accountNumber = payment.accountPh;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            normalText(
              'လွှဲရမည့် ပမာဏ',
              fontSize: AppFontSize.label,
              textColor: scheme.onSurfaceVariant,
              fontFamily: AppTheme.fontFamily,
              maxLine: null,
              textScaler: null,
            ),
            verticalHeight4,
            headerText(
              '${widget.amount.toCurrencyFormat()} ကျပ်',
              fontSize: AppFontSize.balanceAmount,
              textColor: scheme.onSurface,
              fontFamily: AppTheme.fontFamily,
              maxLine: null,
              textScaler: null,
            ),
            verticalHeight16,
            Divider(height: 1, color: scheme.outlineVariant),
            verticalHeight16,
            WalletPaymentAccount(payment: payment),
            if (accountNumber != null && accountNumber.isNotEmpty) ...[
              verticalHeight12,
              OutlinedButton.icon(
                onPressed: () => copyToClipBoard(context, accountNumber),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.content_copy_outlined),
                label: headerText(
                  'အကောင့်နံပါတ် ကူးယူမည်',
                  fontSize: AppFontSize.label,
                  textColor: scheme.primary,
                  fontFamily: AppTheme.fontFamily,
                  maxLine: null,
                  textScaler: null,
                ),
              ),
            ],
            verticalHeight12,
            normalText(
              'ဖော်ပြထားသော အကောင့်သို့သာ ငွေလွှဲပါ။ အခြားအကောင့်သို့ လွှဲပါက ငွေဖြည့်သွင်းမှု နှောင့်နှေးနိုင်ပါသည်။',
              fontSize: AppFontSize.body,
              textColor: scheme.onSurfaceVariant,
              fontFamily: AppTheme.fontFamily,
              maxLine: null,
              textScaler: null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmationCard(WalletState state, ColorScheme scheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CommonInputWidget(
              title: 'လုပ်ငန်းစဉ်နံပါတ် (နောက်ဆုံး ၄ လုံး)',
              controller: _lastTxtCtrl,
              focusNode: _lastFn,
              hintText: 'နောက်ဆုံး ၄ လုံး',
              textInputType: TextInputType.number,
              textInputAction: TextInputAction.done,
              description: state is WalletTopupFail && state.err.code == -11
                  ? state.err.message
                  : null,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExpUtils.allowPhone),
                LengthLimitingTextInputFormatter(4),
              ],
            ),
            verticalHeight8,
            normalText(
              'ငွေလွှဲပြီးရင် ပြေစာမှာပါတဲ့ လုပ်ငန်းစဉ်နံပါတ်ရဲ့ နောက်ဆုံး ၄ လုံးကို ထည့်ပါ။',
              fontSize: AppFontSize.body,
              textColor: scheme.onSurfaceVariant,
              fontFamily: AppTheme.fontFamily,
              maxLine: null,
              textScaler: null,
            ),
            TopupExamplePaymentSlider(payment: widget.payment),
            verticalHeight16,
            AppFormSubmitButton(
              label: 'အတည်ပြုမည်',
              onPressed: _onConfirm,
              loading: state is WalletTopupLoading,
            ),
          ],
        ),
      ),
    );
  }
}
