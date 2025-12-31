import 'package:shwebo2d_v2/core_exp.dart';

class LuckyWinnerScreen extends StatefulWidget {
  const LuckyWinnerScreen({super.key});

  @override
  State<LuckyWinnerScreen> createState() => _LuckyWinnerScreenState();
}

class _LuckyWinnerScreenState extends State<LuckyWinnerScreen> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: CustomSwitch(
            activeColor: Colors.white,
            deActiveColor: Colors.white,
            activeText: '2D',
            deActiveText: '3D',
            radius: 32,
            activeTextColor: darkBlue,
            deActiveTextColor: disableColor,
            value: false,
            onChanged: (v) {},
          ),
        ),
      ],
    );
  }
}
