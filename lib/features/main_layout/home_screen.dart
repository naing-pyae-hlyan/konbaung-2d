import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/3d_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/result_23d.dart';
import 'package:shwebo2d_v2/features/information/presentation/screens/home_lucky_screen.dart';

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
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdsSlider(),
            verticalHeight8,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Result23d(
                onTap: () {
                  if (_authCubit.alreadyLogin) {
                    context.push(const HomeLuckyScreen());
                  }
                },
              ),
            ),
            verticalHeight16,
            _buildTitle("ဝန်ဆောင်မှုများ", icon: Bootstrap.grid),
            verticalHeight12,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildButton(
                    "2D ထိုးမည်",
                    icon: Bootstrap.dice_2,
                    color: blueBackgroundColor,
                    onTap: () {
                      if (!_authCubit.alreadyLogin) {
                        MyAlertDialog.showRquireLoginDialog(context);
                        return;
                      }
                      context.push(const GameScreen2D());
                    },
                  ),
                  _buildButton(
                    "3D ထိုးမည်",
                    icon: Bootstrap.dice_3,
                    color: purpleBackgroundColor,
                    onTap: () {
                      if (!_authCubit.alreadyLogin) {
                        MyAlertDialog.showRquireLoginDialog(context);
                        return;
                      }
                      context.push(const GameScreen3D());
                    },
                  ),
                ],
              ),
            ),
            verticalHeight8,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildButton(
                    "2D LIVE",
                    icon: Bootstrap.clock_history,
                    color: successBackgroundColor,
                    onTap: () {
                      if (!_authCubit.alreadyLogin) {
                        MyAlertDialog.showRquireLoginDialog(context);
                        return;
                      }
                    },
                  ),
                  _buildButton(
                    "မဲ ကစားမည်",
                    icon: Bootstrap.clock_history,
                    color: disableColor,
                    onTap: () {},
                  ),
                ],
              ),
            ),
            verticalHeight24,
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(
    String label, {
    required IconData icon,
    Widget? trailing,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        horizontalWidth4,
        Icon(icon, color: primaryColor, size: 20),
        horizontalWidth8,
        normalText(label, fontWeight: FontWeight.bold),
        horizontalWidth4,
        if (trailing != null) ...[Spacer(), trailing],
      ],
    ),
  );

  Widget _buildButton(
    String label, {

    required IconData icon,
    required Function() onTap,
    required Color color,
  }) => SizedBox(
    width: context.width / 2 - 20,
    child: Card(
      margin: EdgeInsets.zero,
      elevation: 4,
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(defaultRadius),
      ),
      shadowColor: purpleBackgroundColor,
      child: Clickable(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(128),

                  color: color,
                ),
                padding: const EdgeInsets.all(16),
                child: Icon(icon, color: primaryColor, size: defaultIconSize),
              ),
              verticalHeight8,
              headerText(label, textColor: primaryColor),
            ],
          ),
        ),
      ),
    ),
  );
}
