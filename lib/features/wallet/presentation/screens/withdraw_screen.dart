import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_payment_list_resp.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/payment_selector.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  late AuthCubit authCubit;
  late WalletCubit walletCubit;

  @override
  void initState() {
    super.initState();
    authCubit = context.read<AuthCubit>();
    walletCubit = context.read<WalletCubit>();
    doAfterBuild(() {
      walletCubit.fetchWithdrawPayments();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(
        title: "ငွေထုတ်ရန်",
        centerTitle: false,
        automaticallyImplyLeading: true,
        actions: [
          IconButton(
            icon: const Icon(Bootstrap.arrow_repeat, color: Colors.white),
            onPressed: () {
              walletCubit.fetchWithdrawPayments();
            },
          ),
        ],
      ),
      body: BlocBuilder<WalletCubit, WalletState>(
        buildWhen: (previous, current) => current is WalletWithdrawState,
        builder: (_, state) {
          if (state is WalletWithdrawLoading) {
            return MyLinearProgressBar();
          }
          if (state is WalletWithdrawFail) {
            if (state.err.code == -1) {
              walletCubit.fetchWithdrawPayments();
            } else {
              MyAlertDialog.showErrorDialog(context, err: state.err);
            }
            return emptyUI;
          }

          if (state is WalletWithdrawPaymentsSuccess) {
            return _buildWidgetBody(state.resp);
          }

          return emptyUI;
        },
      ),
    );
  }

  Widget _buildWidgetBody(WithdrawPaymentListResp data) {
    final List<PaymentMethod> paymentList = data.paymentList ?? [];
    final int limit = data.limit;
    final bool deleteAccess = data.deleteAccess;
    final bool updateAccess = data.updateAccess;
    final remainingPayments = authCubit.loginData?.clonePayments ?? [];

    if (paymentList.isEmpty) {
      return Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          normalText("ငွေလက်ခံမည့် အကောင့်များမရှိသေးပါ။"),
          verticalHeight32,
          PaymentSelector(onSelectedPayment: (Payment payment) {}),
        ],
      );
    }
    return emptyUI;
  }
}
