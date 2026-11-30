import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/wallet_payment_list_resp.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/topup_request_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/bank_card.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/dialogs/dialog_bank_selector.dart';

const topupLimitMM = "၅၀၀၀";
const topupLimitEn = 5000;

class TopupScreen extends StatefulWidget {
  const TopupScreen({super.key});

  @override
  State<TopupScreen> createState() => _TopupScreenState();
}

class _TopupScreenState extends State<TopupScreen> {
  final _amtTxtCtrl = TextEditingController();
  final _amtFn = FocusNode();
  late final AuthCubit authCubit;
  late final WalletCubit walletCubit;
  bool _loadingPayments = false;

  Future<void> _onContinue() async {
    if (_loadingPayments) return;
    walletCubit.customEmit(WalletSateReset());
    final amount = _amtTxtCtrl.text.trim();
    if (parseInt(amount) < topupLimitEn) {
      walletCubit.customEmit(
        WalletTopupFail(err: simpleError(-1, "$topupLimitMMကျပ် အနည်းဆုံး")),
      );
      _amtFn.requestFocus();
      return;
    }

    _amtFn.unfocus();
    setState(() => _loadingPayments = true);
    late List<Payment> payments;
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
      if (mounted) setState(() => _loadingPayments = false);
    }
    if (!mounted) return;
    final payment = await DialogBankSelector.show(
      context,
      title: 'ငွေဖြည့်မည့် အကောင့် ရွေးပါ',
      payments: payments,
    );
    if (mounted && payment != null) {
      context.push(TopupRequestScreen(amount: amount, payment: payment));
    }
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
    return Theme(
      data: AppTheme.mainTab,
      child: Scaffold(
        appBar: appPageBar(context, title: 'ငွေဖြည့်ရန်'),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: appPagePadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const BankCard(),
                verticalHeight16,
                BlocBuilder<WalletCubit, WalletState>(
                  builder: _buildAmountCard,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountCard(BuildContext context, WalletState state) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CommonInputWidget(
              title: 'ငွေဖြည့်မည့် ပမာဏ',
              controller: _amtTxtCtrl,
              focusNode: _amtFn,
              hintText: '$topupLimitEn',
              textInputType: TextInputType.number,
              textInputAction: TextInputAction.done,
              description: state is WalletTopupFail && state.err.code == -1
                  ? state.err.message
                  : null,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExpUtils.allowPhone),
                LengthLimitingTextInputFormatter(10),
              ],
            ),
            verticalHeight8,
            normalText(
              'အနည်းဆုံး $topupLimitMM ကျပ် ဖြည့်နိုင်ပါသည်။',
              fontSize: AppFontSize.body,
              textColor: scheme.onSurfaceVariant,
              fontFamily: AppTheme.fontFamily,
              maxLine: null,
              textScaler: null,
            ),
            verticalHeight16,
            AppFormSubmitButton(
              label: 'ဆက်လုပ်မည်',
              onPressed: _onContinue,
              loading: _loadingPayments || state is WalletTopupLoading,
            ),
          ],
        ),
      ),
    );
  }
}
