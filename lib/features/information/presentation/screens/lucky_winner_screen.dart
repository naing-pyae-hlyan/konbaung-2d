import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/presentation/widgets/switch2d3d.dart';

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
          alignment: Alignment.centerLeft,
          child: Switch2d3d(
            onSelectedTab: (bool is2D) {
              printDebugLog(log: is2D, tag: "Switch2d3d");
            },
          ),
        ),
      ],
    );
  }
}
