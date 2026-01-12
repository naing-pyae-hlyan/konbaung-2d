import 'package:shwebo2d_v2/core_exp.dart';

class LotteryHomeScreen extends StatefulWidget {
  const LotteryHomeScreen({super.key});

  @override
  State<LotteryHomeScreen> createState() => _LotteryHomeScreenState();
}

class _LotteryHomeScreenState extends State<LotteryHomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: MyBalanceAppBar(title: "မဲကစားမည်"),
      body: Center(child: normalText("မဲများ လက်တလောမရှိသေးပါ။")),
    );
  }
}
