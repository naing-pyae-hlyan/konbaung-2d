import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keyboard_2d.dart';

class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ActionButton(
              onPressed: () {
                context.push(const GameScreen2D());
              },
              label: "2D",
            ),
            ActionButton(onPressed: () {}, label: "3D"),
            verticalHeight32,
            CircularIconButton(
              icon: const Icon(Bootstrap.keyboard, color: Colors.white),
              onPressed: () {
                showKeyboard2D(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
