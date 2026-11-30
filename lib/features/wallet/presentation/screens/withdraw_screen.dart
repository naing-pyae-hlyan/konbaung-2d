import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_payment_list_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/repository/wallet_repository.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/withdraw_request_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/bank_card.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/dialogs/dialog_payment.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  late AuthCubit authCubit;
  late WalletCubit walletCubit;
  bool _retriedPaymentList = false;

  void onDeletePayment(int? id) {
    PasswordDialog.show(
      context,
      title: "ငွေလက်ခံမည့်အကောင့်ကိုဖြုတ်ရန်",
      onEnteredPassword: (String password) async {
        Loading.show();
        await walletCubit.paymentActions(
          method: PaymentMethod(id: id, password: password),
          actions: PamyentAction.delete,
          onFailure: (ErrorResp err) {
            Loading.hide();
            MyAlertDialog.showErrorDialog(context, err: err);
          },
          onSuccess: (ErrorResp success) {
            Loading.hide();
            MyAlertDialog.show(
              context,
              type: AlertType.success,
              title: "Success",
              description: success.message,
              onTapActionButton: () {
                _refreshPayments();
              },
            );
          },
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    authCubit = context.read<AuthCubit>();
    walletCubit = context.read<WalletCubit>();
    doAfterBuild(() {
      if (mounted) _refreshPayments();
    });
  }

  void _refreshPayments() {
    _retriedPaymentList = false;
    walletCubit.fetchWithdrawPayments();
  }

  @override
  Widget build(BuildContext context) {
    final titleSize = MediaQuery.textScalerOf(
      context,
    ).scale(AppFontSize.appBarTitle);
    return Theme(
      data: AppTheme.mainTab,
      child: Scaffold(
        appBar: AppBar(
          foregroundColor: Colors.white,
          toolbarHeight: titleSize <= AppFontSize.appBarTitle
              ? kToolbarHeight
              : (titleSize * 2.4 + 12).clamp(kToolbarHeight, double.infinity),
          title: headerText(
            'ငွေထုတ်ရန်',
            fontSize: AppFontSize.appBarTitle,
            textColor: Colors.white,
            fontFamily: AppTheme.fontFamily,
            height: 1.2,
            textScaler: null,
          ),
          actionsPadding: const EdgeInsets.only(right: 8),
          actions: [
            IconButton(
              onPressed: _refreshPayments,
              tooltip: 'ငွေလက်ခံအကောင့်များ ပြန်စစ်ရန်',
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.19),
                foregroundColor: Colors.white,
                fixedSize: const Size.square(48),
                shape: const CircleBorder(),
              ),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: BlocConsumer<WalletCubit, WalletState>(
          buildWhen: (_, state) => state is WalletWithdrawPaymentsState,
          listenWhen: (_, state) => state is WalletWithdrawPaymentsFail,
          listener: (context, state) {
            if (state is! WalletWithdrawPaymentsFail) return;
            if (state.err.code != -1) {
              MyAlertDialog.showErrorDialog(context, err: state.err);
            } else if (!_retriedPaymentList) {
              _retriedPaymentList = true;
              walletCubit.fetchWithdrawPayments();
            }
          },
          builder: (context, state) {
            final scheme = Theme.of(context).colorScheme;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const BankCard(),
                  verticalHeight16,
                  if (state is WalletWithdrawPaymentsSuccess)
                    _buildPaymentList(state.resp, scheme)
                  else if (state is WalletWithdrawPaymentsFail)
                    _buildLoadError(state.err, scheme)
                  else
                    const LinearProgressIndicator(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPaymentList(WithdrawPaymentListResp data, ColorScheme scheme) {
    final paymentList = data.paymentList ?? [];
    final canAdd = paymentList.isEmpty || data.limit > paymentList.length;
    final availableBanks = (authCubit.loginData?.clonePayments ?? [])
        .where(
          (bank) => !paymentList.any((method) => bank.bankName == method.type),
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        headerText(
          'ငွေလက်ခံမည့် အကောင့်များ',
          fontSize: AppFontSize.heading,
          textColor: scheme.onSurface,
          fontFamily: AppTheme.fontFamily,
          maxLine: null,
          textScaler: null,
        ),
        verticalHeight4,
        _message('ငွေထုတ်ယူမည့် အကောင့်ကို ရွေးပါ။', scheme.onSurfaceVariant),
        verticalHeight12,
        if (paymentList.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _message(
                'ငွေလက်ခံမည့် အကောင့် မရှိသေးပါ။',
                scheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final method in paymentList) ...[
            _buildPaymentCard(method, scheme, data),
            if (method != paymentList.last) verticalHeight12,
          ],
        if (canAdd) ...[
          verticalHeight16,
          OutlinedButton.icon(
            onPressed: () =>
                PaymentDialog.addNewPayment(context, payments: availableBanks),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: scheme.primary,
              side: BorderSide(color: scheme.primary),
            ),
            icon: const Icon(Icons.add_rounded),
            label: _message('အကောင့်သစ် ထည့်မည်', scheme.primary),
          ),
        ],
        if (paymentList.isNotEmpty && !data.updateAccess) ...[
          verticalHeight16,
          Card(
            color: const Color(0xFFFCF7F3),
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Icon(Icons.info_outline_rounded, color: scheme.primary),
                  Expanded(
                    child: _message(
                      'ငွေလက်ခံအကောင့် ပြောင်းလိုပါက အကောင့်ဖွင့်ထားသော ဖုန်းနံပါတ်ဖြင့် Admin ထံ ဆက်သွယ်ပါ။',
                      scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPaymentCard(
    PaymentMethod method,
    ColorScheme scheme,
    WithdrawPaymentListResp permissions,
  ) {
    final approved = method.approved == true;
    final paymentUrl = authCubit.parsedLogoUrlFromPaymentType(method.type);
    final canEdit = approved && permissions.updateAccess;
    final canDelete = approved && permissions.deleteAccess;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () {
              if (approved) {
                context.push(WithdrawRequestScreen(paymentMethod: method));
                return;
              }
              MyAlertDialog.show(
                context,
                type: AlertType.warning,
                title: 'အတည်ပြုချက် စောင့်ဆိုင်းနေသည်',
                description:
                    'သင်၏ ငွေလက်ခံမည့် အကောင့်ကို Admin မှ အတည်ပြုပြီးမှသာ ငွေထုတ်နိုင်ပါမည်။',
                onTapActionButton: () {},
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                spacing: 12,
                children: [
                  networkImage(
                    context,
                    imageUrl: paymentUrl,
                    size: const Size.square(48),
                    radius: 12,
                    errWidget: CircleAvatar(
                      radius: 24,
                      backgroundColor: primaryTonalColor,
                      foregroundColor: scheme.primary,
                      child: const Icon(Icons.account_balance_wallet_outlined),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        richText(
                          TextSpan(
                            text: method.username,
                            children: [
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 6,
                                    bottom: 6,
                                  ),
                                  child: Tooltip(
                                    message: approved
                                        ? 'အတည်ပြုပြီး'
                                        : 'အတည်ပြုချက် စောင့်ဆိုင်းနေသည်',
                                    child: Icon(
                                      approved
                                          ? Icons.check_circle_rounded
                                          : Icons.schedule_rounded,
                                      color: approved
                                          ? currencyGreen
                                          : scheme.primary,
                                      size: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          style: TextStyle(
                            color: scheme.onSurface,
                            fontFamily: AppTheme.fontFamily,
                            fontSize: AppFontSize.heading,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        _message(
                          [method.type, method.phone]
                              .whereType<String>()
                              .where((text) => text.isNotEmpty)
                              .join(' · '),
                          scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: scheme.primary),
                ],
              ),
            ),
          ),
          if (canEdit || canDelete) ...[
            Divider(height: 1, color: scheme.outlineVariant),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Wrap(
                spacing: 8,
                children: [
                  if (canEdit)
                    TextButton.icon(
                      onPressed: () => PaymentDialog.updatePayment(
                        context,
                        method: method,
                        paymentUrl: paymentUrl,
                      ),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      icon: const Icon(Icons.edit_outlined),
                      label: _message('ပြင်မည်', scheme.primary),
                    ),
                  if (canDelete)
                    TextButton.icon(
                      onPressed: () => onDeletePayment(method.id),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        foregroundColor: scheme.error,
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: _message('ဖြုတ်မည်', scheme.error),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadError(ErrorResp error, ColorScheme scheme) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          _message(
            error.message ?? 'ငွေလက်ခံမည့် အကောင့်စာရင်းကို ရယူ၍မရပါ။',
            scheme.onSurface,
          ),
          OutlinedButton.icon(
            onPressed: _refreshPayments,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            icon: const Icon(Icons.refresh_rounded),
            label: _message('ထပ်မံ စမ်းသပ်မည်', scheme.primary),
          ),
        ],
      ),
    ),
  );

  Widget _message(String text, Color color) => normalText(
    text,
    fontSize: AppFontSize.body,
    textColor: color,
    fontFamily: AppTheme.fontFamily,
    maxLine: null,
    textScaler: null,
  );
}
