import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_payment_list_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/repository/wallet_repository.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/withdraw_request_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/dialogs/dialog_payment.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  late AuthCubit authCubit;
  late WalletCubit walletCubit;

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
                walletCubit.fetchWithdrawPayments();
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
      walletCubit.fetchWithdrawPayments();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyBalanceAppBar(
        title: "ငွေထုတ်ရန်",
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
        buildWhen: (previous, current) =>
            current is WalletWithdrawPaymentsState,
        builder: (_, state) {
          if (state is WalletWithdrawPaymentsLoading) {
            return MyLinearProgressBar();
          }
          if (state is WalletWithdrawPaymentsFail) {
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
    final remainingPayments = authCubit.loginData?.clonePayments ?? [];

    if (paymentList.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            headerText("ငွေလက်ခံမည့် အကောင့်များမရှိသေးပါ။"),
            verticalHeight16,
            AddDotBorder(
              label: "အကောင့်သစ်ထည့်မည်",
              onTap: () {
                PaymentDialog.addNewPayment(
                  context,
                  payments: remainingPayments,
                );
              },
            ),
          ],
        ),
      );
    }

    final newPaymentBtnCanAdd = limit > paymentList.length;
    if (newPaymentBtnCanAdd) {
      remainingPayments.removeWhere(
        (p) => paymentList.any((q) => p.bankName == q.type),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 4),
              child: normalText(
                'ငွေထုတ်မည့်အကောင့်ရွေးချယ်ပါ',
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          verticalHeight8,
          ListView.separated(
            itemCount: paymentList.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            separatorBuilder: (_, _) => verticalHeight8,
            itemBuilder: (_, index) => _buildPaymentTile(
              paymentList[index],
              canEdit: data.updateAccess,
              canDelete: data.deleteAccess,
            ),
          ),

          if (newPaymentBtnCanAdd) ...[
            verticalHeight32,
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: AddDotBorder(
                label: "အကောင့်သစ်ထည့်မည်",
                onTap: () {
                  PaymentDialog.addNewPayment(
                    context,
                    payments: remainingPayments,
                  );
                },
              ),
            ),
          ],
          verticalHeight32,
          if (!data.updateAccess)
            Container(
              decoration: BoxDecoration(
                border: Border.all(width: 1, color: const Color(0xffffdddd)),
                color: const Color(0xfffef1f1),
                borderRadius: BorderRadius.circular(defaultRadius),
              ),
              padding: const EdgeInsets.all(16),
              child: normalText(
                "ငွေလက်ခံအကောင့်ပြောင်းလဲလိုလျှင်\nအကောင့်ဖွင့်ထားသောဖုန်းနံပါတ်ဖြင့် Adminများထံ ဆက်သွယ်ပါ။",
                maxLine: 4,
                fontWeight: FontWeight.w700,
                textAlign: TextAlign.center,
                textColor: importantColor,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPaymentTile(
    PaymentMethod method, {
    required bool canEdit,
    required bool canDelete,
  }) {
    final paymentUrl = authCubit.parsedLogoUrlFromPaymentType(method.type);
    return Card(
      shadowColor: purpleBackgroundColor,
      elevation: 4,
      child: ListTile(
        onTap: () {
          if (method.approved == true) {
            // WithdrawDialog.show(
            //   context,
            //   payment: method,
            //   paymentUrl: paymentUrl,
            // );
            context.push(WithdrawRequestScreen(paymentMethod: method));
            return;
          } else {
            MyAlertDialog.show(
              context,
              type: AlertType.warning,
              title: "Pending!",
              description:
                  "သင်၏ ငွေလက်ခံမည့်အကောင့်ကို Admin မှ အတည်ပြုပြီးမှသာ ငွေထုတ်နိုင်ပါမည်။",
              onTapActionButton: () {},
            );
          }
        },
        tileColor: Colors.white,
        dense: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(defaultRadius),
        ),
        contentPadding: const EdgeInsets.only(left: 12),
        leading: networkImage(
          context,
          imageUrl: paymentUrl,
          size: const Size(42, 42),
          errWidget: const Icon(
            Bootstrap.cash_stack,
            size: 42,
            color: darkBlue,
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            headerText(method.username, fontSize: 14),
            horizontalWidth8,
            if (method.approved == true)
              Icon(Bootstrap.patch_check_fill, color: currencyGreen, size: 12)
            else
              normalText(
                "(Pending)",
                fontWeight: FontWeight.bold,
                textColor: pendingColor,
              ),
          ],
        ),
        subtitle: normalText(method.phone, fontSize: 14),
        trailing: method.approved == true
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (canEdit) ...[
                    IconButton(
                      onPressed: () {
                        PaymentDialog.updatePayment(
                          context,
                          method: method,
                          paymentUrl: paymentUrl,
                        );
                      },
                      icon: Icon(
                        Bootstrap.pencil_square,
                        size: 20,
                        color: kPayColor,
                      ),
                    ),
                  ],

                  if (canDelete) ...[
                    IconButton(
                      onPressed: () {
                        onDeletePayment(method.id);
                      },
                      icon: Icon(
                        Bootstrap.trash_fill,
                        size: 20,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ],
              )
            : null,
      ),
    );
  }
}
