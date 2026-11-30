import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/transaction_resp.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/dialogs/dialog_trans_detail.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/transaction_status_badge.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  late final WalletCubit walletCubit;

  @override
  void initState() {
    super.initState();
    walletCubit = context.read<WalletCubit>();
    doAfterBuild(() {
      if (mounted) walletCubit.fetchTransaction();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.mainTab,
      child: Scaffold(
        appBar: appPageBar(
          context,
          title: 'ငွေလွှဲမှတ်တမ်း',
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: walletCubit.fetchTransaction,
              style: appPageActionStyle,
              tooltip: 'ငွေလွှဲမှတ်တမ်း ပြန်စစ်ရန်',
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: BlocBuilder<WalletCubit, WalletState>(
            buildWhen: (_, current) => current is WalletHistoryState,
            builder: _buildHistory,
          ),
        ),
      ),
    );
  }

  Widget _buildHistory(BuildContext context, WalletState state) {
    if (state is! WalletHistoryState || state is WalletHistoryLoading) {
      return const Padding(
        padding: appPagePadding,
        child: Align(
          alignment: Alignment.topCenter,
          child: LinearProgressIndicator(),
        ),
      );
    }

    final transactions = state.transactions ?? [];
    if (transactions.isEmpty) {
      final failed = state is WalletHistoryFailed;
      final scheme = Theme.of(context).colorScheme;
      return ListView(
        padding: appPagePadding,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  headerText(
                    failed
                        ? 'ငွေလွှဲမှတ်တမ်း ရယူ၍မရပါ။'
                        : 'ငွေလွှဲမှတ်တမ်း မရှိသေးပါ။',
                    fontSize: AppFontSize.heading,
                    textColor: scheme.onSurface,
                    fontFamily: AppTheme.fontFamily,
                    maxLine: null,
                    textScaler: null,
                  ),
                  if (failed) ...[
                    verticalHeight12,
                    OutlinedButton.icon(
                      onPressed: walletCubit.fetchTransaction,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      icon: const Icon(Icons.refresh_rounded),
                      label: headerText(
                        'ထပ်မံ စမ်းသပ်မည်',
                        fontSize: AppFontSize.label,
                        textColor: scheme.primary,
                        fontFamily: AppTheme.fontFamily,
                        maxLine: null,
                        textScaler: null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      );
    }

    final auth = context.read<AuthCubit>();
    return ListView.separated(
      itemCount: transactions.length,
      padding: appPagePadding,
      separatorBuilder: (_, _) => verticalHeight12,
      itemBuilder: (context, index) {
        final data = transactions[index];
        return _TransactionCard(
          data: data,
          paymentLogo: auth.parsedLogoUrlFromPaymentType(data.paymentType),
        );
      },
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.data, required this.paymentLogo});

  final TransactionData data;
  final String paymentLogo;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isTopup = data.status == '+';
    final isSuccess = data.done == 1 || data.done == 2;

    final paymentIcon = SizedBox.square(
      dimension: 48,
      child: networkImage(
        context,
        imageUrl: paymentLogo,
        radius: 12,
        errWidget: CircleAvatar(
          backgroundColor: primaryTonalColor,
          foregroundColor: scheme.primary,
          child: Icon(
            isTopup ? Icons.south_west_rounded : Icons.north_east_rounded,
          ),
        ),
      ),
    );
    final chevron = Icon(Icons.chevron_right, color: scheme.primary);
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            headerText(
              isTopup ? 'ငွေဖြည့်' : 'ငွေထုတ်',
              fontSize: AppFontSize.heading,
              textColor: scheme.onSurface,
              fontFamily: AppTheme.fontFamily,
              maxLine: null,
              textScaler: null,
            ),
            headerText(
              '${data.status ?? ''}${data.amount.toCurrencyFormat()} ကျပ်',
              fontSize: AppFontSize.heading,
              textColor: scheme.onSurface,
              fontFamily: AppTheme.fontFamily,
              maxLine: null,
              textScaler: null,
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (data.date != null)
              normalText(
                data.date.ddMMMHHmm,
                fontSize: AppFontSize.caption,
                textColor: scheme.onSurfaceVariant,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
            TransactionStatusBadge(
              isSuccess: isSuccess,
              isCompensation: isTopup && data.done == 2,
            ),
          ],
        ),
      ],
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => TransDetailDialog.show(context, data: data),
        child: Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final minRowWidth =
                  96 +
                  8 * MediaQuery.textScalerOf(context).scale(AppFontSize.body);
              if (constraints.maxWidth < minRowWidth) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [paymentIcon, chevron],
                    ),
                    details,
                  ],
                );
              }
              return Row(
                spacing: 12,
                children: [
                  paymentIcon,
                  Expanded(child: details),
                  chevron,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
