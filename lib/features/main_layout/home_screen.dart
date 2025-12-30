import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/3d_game_screen.dart';

class MainHomeScreen extends StatefulWidget {
  final bool refreshProfile;
  const MainHomeScreen({super.key, this.refreshProfile = false});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  late AuthCubit _authCubit;

  @override
  void initState() {
    super.initState();
    _authCubit = context.read<AuthCubit>();
    if (widget.refreshProfile) {
      doAfterBuild(() {
        _authCubit.profile();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ActionButton(
              onPressed: () {
                // VersionUpdateDialog.show(context, version: "2.0.0");
                context.push(const GameScreen2D());
              },
              label: "2D",
            ),
            ActionButton(
              onPressed: () {
                context.push(const GameScreen3D());
              },
              label: "3D",
            ),
            verticalHeight32,
          ],
        ),
      ),
    );
  }
}
