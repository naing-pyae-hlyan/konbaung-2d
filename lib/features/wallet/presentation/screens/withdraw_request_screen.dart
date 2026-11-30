import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/main_layout/main_layout_screen.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_payment_list_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_request.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/bank_card.dart';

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
    return Theme(
      data: AppTheme.mainTab,
      child: Scaffold(
        appBar: appPageBar(context, title: 'ငွေထုတ်ရန်'),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: appPagePadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const BankCard(),
                verticalHeight16,
                BlocConsumer<WalletCubit, WalletState>(
                  listener: _withdrawListener,
                  buildWhen: (_, state) => state is WalletWithdrawState,
                  listenWhen: (_, state) => state is WalletWithdrawState,
                  builder: _buildRequestCard,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRequestCard(BuildContext context, WalletState state) {
    final method = widget.paymentMethod;
    final accountDetails = [
      method.type,
      method.phone,
    ].whereType<String>().where((value) => value.isNotEmpty).join(' · ');
    final scheme = Theme.of(context).colorScheme;
    final loading = state is WalletWithdrawLoading;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            headerText(
              'ငွေလက်ခံမည့် အကောင့်',
              fontSize: AppFontSize.heading,
              textColor: scheme.onSurface,
              fontFamily: AppTheme.fontFamily,
              maxLine: null,
              textScaler: null,
            ),
            if (method.username?.isNotEmpty == true) ...[
              verticalHeight8,
              headerText(
                method.username,
                fontSize: AppFontSize.label,
                textColor: scheme.onSurface,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
            ],
            if (accountDetails.isNotEmpty) ...[
              verticalHeight4,
              normalText(
                accountDetails,
                fontSize: AppFontSize.body,
                textColor: scheme.onSurfaceVariant,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
            ],
            verticalHeight16,
            Divider(height: 1, color: scheme.outlineVariant),
            verticalHeight16,
            CommonInputWidget(
              title: 'ငွေထုတ်မည့် ပမာဏ',
              controller: amtTxtCtrl,
              focusNode: amtFn,
              hintText: '1000',
              textInputType: TextInputType.number,
              textInputAction: TextInputAction.done,
              description: state is WalletWithdrawFail && state.err.code == -12
                  ? state.err.message
                  : null,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExpUtils.allowPhone),
                LengthLimitingTextInputFormatter(10),
              ],
            ),
            verticalHeight8,
            normalText(
              'အနည်းဆုံး ၁ ကျပ်မှ လက်ရှိငွေ ပမာဏအထိ ထုတ်ယူနိုင်ပါသည်။',
              fontSize: AppFontSize.body,
              textColor: scheme.onSurfaceVariant,
              fontFamily: AppTheme.fontFamily,
              maxLine: null,
              textScaler: null,
            ),
            verticalHeight16,
            FilledButton(
              onPressed: loading ? null : _onConfirm,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                padding: const EdgeInsets.symmetric(
                  horizontal: defaultPadding,
                  vertical: 12,
                ),
              ),
              child: headerText(
                'ငွေထုတ်မည်',
                fontSize: AppFontSize.label,
                textColor: loading ? scheme.onSurface : scheme.onPrimary,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
            ),
            if (loading) ...[verticalHeight12, const LinearProgressIndicator()],
          ],
        ),
      ),
    );
  }
}
