import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/transaction_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/bank_card.dart';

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
        type: AlertType.info,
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
      builder: (_, auth) {
        final bool alreadyLogin = context.read<AuthCubit>().alreadyLogin;
        final bool can0Bet = context.read<AuthCubit>().can0Bet;
        return Scaffold(
          backgroundColor: scaffoldBackgroundColor,
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                verticalHeight16,
                BankCard(),
                verticalHeight16,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ActionIconButton(
                      label: "ငွေဖြည့်မည်",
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
                          onComplete: () {},
                        );
                      },
                    ),
                    ActionIconButton(
                      label: "ငွေထုတ်မည်",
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
                          onComplete: () {},
                        );
                      },
                    ),
                  ],
                ),
                verticalHeight16,
                ActionIconButton(
                  label: "ငွေဖြည့်/ငွေထုတ် အခြေအနေ",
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
                _buildWarningContainer(),
                verticalHeight24,
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWarningContainer() => Container(
    decoration: BoxDecoration(
      border: Border.all(width: 1, color: const Color(0xffffdddd)),
      color: const Color(0xfffef1f1),
      borderRadius: BorderRadius.circular(defaultRadius),
    ),
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        _buildWarningTextRow(
          icon: Bootstrap.info_circle,
          label: "အရေးကြီးသောအချက်များ",
          color: const Color(0xffdf2023),
          isHeader: true,
        ),
        verticalHeight4,
        RichText(
          text: TextSpan(
            style: const TextStyle(
              fontSize: 13,
              fontFamily: "Pyidaungsu",
              color: Color(0xff94181a),
              height: 1.5,
            ),
            children: [
              TextSpan(text: "ငွေသွင်း/ငွေထုတ်ပြုလုပ်ရာတွင် "),
              TextSpan(
                text: "App အတွင်း ဖော်ပြထားသော တရားဝင် အကောင့်များ",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
              TextSpan(text: " ဖြင့်သာ လုပ်ဆောင်ပေးပါရန် အသိပေးအပ်ပါသည်။"),
            ],
          ),
        ),
        verticalHeight4,

        _buildWarningTextRow(
          icon: Bootstrap.dot,
          label: "ငွေမလွှဲမီ အကောင့်နံပါတ်ကို အမြဲဦးစွာ စစ်ဆေးပါ။",
          color: const Color(0xff94181a),
        ),
        _buildWarningTextRow(
          icon: Bootstrap.dot,
          label:
              "အပြင်လူ သို့မဟုတ် App ပြင်ပမှ ပေးသော အကောင့်များသို့ လွှဲမိပါက တာဝန်ယူမည် မဟုတ်ပါ။",
          color: const Color(0xff94181a),
        ),
      ],
    ),
  );

  Widget _buildWarningTextRow({
    required IconData icon,
    required String label,
    required Color color,
    bool isHeader = false,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: color, size: 18),
      horizontalWidth8,
      Flexible(
        child: normalText(
          label,
          textColor: color,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
          fontSize: isHeader ? 14 : 13,
          fontFamily: "Pyidaungsu",
        ),
      ),
    ],
  );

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
