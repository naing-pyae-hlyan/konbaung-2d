import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/transaction_resp.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/dialogs/dialog_trans_detail.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  late WalletCubit walletCubit;
  late AuthCubit authCubit;

  @override
  void initState() {
    super.initState();
    authCubit = context.read<AuthCubit>();
    walletCubit = context.read<WalletCubit>();
    doAfterBuild(() {
      walletCubit.fetchTransaction();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: MyAppBar(
        title: appName,
        centerTitle: false,
        automaticallyImplyLeading: true,
        actions: [
          IconButton(
            icon: const Icon(Bootstrap.arrow_repeat, color: Colors.white),
            onPressed: () {
              walletCubit.fetchTransaction();
            },
          ),
        ],
      ),
      body: BlocBuilder<WalletCubit, WalletState>(
        buildWhen: (previous, current) => current is WalletHistoryState,
        builder: (_, state) {
          if (state is WalletHistoryLoading) {
            return MyLinearProgressBar();
          }

          final List<TransactionData> transactions = state.transactions ?? [];
          if (transactions.isEmpty) {
            return Center(child: normalText("အချက်အလက်များမရှိသေးပါ။"));
          }

          return ListView.builder(
            itemCount: transactions.length,
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            itemBuilder: (_, index) {
              return _buildTransaction(transactions[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildTransaction(TransactionData data) {
    final isSuccess = data.done == 1 || data.done == 2;
    final isTopup = data.status == "+";
    final Color color = isSuccess
        ? isTopup
              ? currencyGreen
              : currencyRed
        : pendingColor;
    return Clickable(
      onTap: () {
        TransDetailDialog.show(context, data: data);
      },
      borderRadius: BorderRadius.circular(defaultRadius),
      child: Card(
        elevation: 4,
        color: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(defaultRadius),
        ),
        shadowColor: purpleBackgroundColor,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(defaultRadius),
                child: networkImage(
                  context,
                  imageUrl: authCubit.parsedLogoUrlFromPaymentType(
                    data.paymentType,
                  ),
                  size: const Size(36, 36),
                  errWidget: Icon(
                    Bootstrap.cash_stack,
                    color: data.status == "+" ? currencyGreen : currencyRed,
                    size: 36,
                  ),
                ),
              ),
              horizontalWidth16,
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        headerText(
                          data.status == "+" ? "ငွေဖြည့်" : "ငွေထုတ် ",
                          fontSize: 14,
                          fontFamily: "Pyidaungsu",
                        ),
                        normalText(
                          "${data.status}${data.amount.toCurrencyFormat()}",
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          textColor: color,
                        ).withDia(color: color),
                      ],
                    ),
                    verticalHeight4,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        normalText(
                          data.date.ddMMMHHmm,
                          fontSize: 12,
                          textColor: descriptionColor,
                          wordSpacing: 1,
                          letterSpacing: 1,
                        ),
                        _buildStatus(data, isSuccess, isTopup),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatus(TransactionData data, bool isSuccess, bool isTopup) {
    return Flexible(
      child: normalText(
        isTopup
            ? (isSuccess
                  ? (data.done == 2)
                        ? "လျော်ကြေး"
                        : "အောင်မြင်ပါသည်"
                  : "လုပ်ဆောင်နေပါသည်")
            : (isSuccess ? "အောင်မြင်ပါသည်" : "လုပ်ဆောင်နေပါသည်"),
        fontSize: 12,
        textColor: isSuccess ? currencyGreen : pendingColor,
        textAlign: TextAlign.end,
        fontFamily: "Pyidaungsu",
      ),
    );
  }
}
