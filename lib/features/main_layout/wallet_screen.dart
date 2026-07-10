import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/topup_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/transaction_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/withdraw_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/bank_card.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/important_card.dart';

class MainWalletScreen extends StatefulWidget {
  const MainWalletScreen({super.key});

  @override
  State<MainWalletScreen> createState() => _MainWalletScreenState();
}

class _MainWalletScreenState extends State<MainWalletScreen> {
  double width = 0;

  void _validateOnPressed({
    required bool alreadyLogin,
    required bool can0Bet,
    required Function() onComplete,
  }) {
    if (!alreadyLogin) {
      MyAlertDialog.showRquireLoginDialog(context);
      return;
    }
    if (can0Bet) {
      MyAlertDialog.show(
        context,
        type: AlertType.disable,
        onTapActionButton: () {},
        title: 'Info',
        description: 'အသုံးပြု၍မရပါ။',
      );
      return;
    }
    onComplete();
  }

  @override
  Widget build(BuildContext context) {
    width = context.width;
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (previous, current) => current is ProfileDataState,
      builder: (_, state) {
        final bool alreadyLogin = context.read<AuthCubit>().alreadyLogin;
        final bool can0Bet = context.read<AuthCubit>().can0Bet;
        return Scaffold(
          backgroundColor: scaffoldBackgroundColor,
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                verticalHeight16,
                const BankCard(),
                verticalHeight16,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ActionIconButton(
                      label: "ငွေဖြည့်မည်",
                      isMMText: true,
                      icon: const Icon(
                        Bootstrap.arrow_up_right,
                        color: Colors.white,
                      ),
                      width: width * 0.45,
                      radius: 64,
                      onPressed: () {
                        _validateOnPressed(
                          alreadyLogin: alreadyLogin,
                          can0Bet: can0Bet,
                          onComplete: () {
                            context.push(
                              const TopupScreen(),
                              rootNavigator: true,
                            );
                          },
                        );
                      },
                    ),
                    ActionIconButton(
                      label: "ငွေထုတ်မည်",
                      isMMText: true,
                      icon: const Icon(
                        Bootstrap.arrow_down_left,
                        color: primaryColor,
                      ),
                      backgroundColor: disableColor,
                      labelColor: primaryColor,
                      width: width * 0.45,
                      radius: 64,
                      onPressed: () {
                        _validateOnPressed(
                          alreadyLogin: alreadyLogin,
                          can0Bet: can0Bet,
                          onComplete: () {
                            context.push(
                              const WithdrawScreen(),
                              rootNavigator: true,
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
                verticalHeight16,
                ActionIconButton(
                  label: "ငွေဖြည့်/ငွေထုတ် အခြေအနေ",
                  isMMText: true,
                  icon: const Icon(
                    Bootstrap.clock_history,
                    color: Colors.white,
                  ),
                  radius: 64,
                  backgroundColor: darkBlue,
                  // labelColor: primaryColor,
                  onPressed: () {
                    _validateOnPressed(
                      alreadyLogin: alreadyLogin,
                      can0Bet: can0Bet,
                      onComplete: () {
                        context.push(const TransactionScreen());
                      },
                    );
                  },
                ),
                verticalHeight24,
                const ImportantCard(),
                verticalHeight24,
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildButton({
    required String label,
    required IconData icon,
    required Color bgColor,
    required Function() onTap,
  }) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(defaultRadius),
      color: Colors.white,
    ),
    padding: const EdgeInsets.all(8),
    child: Column(
      children: [
        Clickable(
          onTap: onTap,
          borderRadius: BorderRadius.circular(48),
          child: Container(
            decoration: BoxDecoration(shape: BoxShape.circle, color: bgColor),
            padding: const EdgeInsets.all(8),
            child: Icon(icon, size: 32, color: darkBlue),
          ),
        ),
        verticalHeight8,
        normalText(label, fontWeight: FontWeight.bold),
      ],
    ),
  );
}
