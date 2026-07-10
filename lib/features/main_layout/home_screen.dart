// ignore_for_file: use_build_context_synchronously

import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_resp.dart';
import 'package:shwebo2d_v2/features/auth/presentation/widgets/account_info.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_live_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/3d_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/result_23d.dart';
import 'package:shwebo2d_v2/features/information/presentation/screens/lucky_result_screen.dart';
import 'package:shwebo2d_v2/features/ranking/presentation/screens/home_ranking_screen.dart';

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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AccountInfo(),
            verticalHeight8,
            AdsSlider(),
            verticalHeight8,
            Result23d(
              onTap: () {
                if (_authCubit.alreadyLogin) {
                  context.push(const LuckyResultScreen());
                }
              },
            ),

            if (_authCubit.profileData?.homeNotifyText?.isNotEmpty == true) ...[
              verticalHeight16,
              Container(
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(defaultRadius),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: AnnouncementMarqueeText(
                  type: ProfileNotifyType.notify1,
                  textColor: Colors.white,
                  prefix: Transform.rotate(
                    angle: 345 * (3.14 / 180),
                    child: Icon(
                      Bootstrap.megaphone,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],

            verticalHeight16,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                _buildButton(
                  label: '2D',
                  text: 'ထိုးမည်',
                  icon: 'assets/icons/game_2d.png',
                  onTap: () async {
                    if (!_authCubit.alreadyLogin) {
                      MyAlertDialog.showRquireLoginDialog(context);
                      return;
                    }

                    if (_authCubit.profileData?.status2D == false) {
                      DialogCloseDay.show(
                        context,
                        message: _authCubit.profileData?.reasonOfClosed2D,
                      );
                      return;
                    }

                    if (await SpServices.isTermsAccepted()) {
                      if (!mounted) return;
                      context.push(const GameScreen2D());
                      return;
                    }
                    if (!mounted) return;
                    DialogTerms.show(
                      context,
                      onAccepted: () async {
                        await SpServices.setTermsAccepted(true);
                        context.push(const GameScreen2D());
                      },
                    );
                  },
                ),
                _buildButton(
                  label: '3D',
                  text: 'ထိုးမည်',
                  icon: 'assets/icons/game_3d.png',
                  onTap: () {
                    if (!_authCubit.alreadyLogin) {
                      MyAlertDialog.showRquireLoginDialog(context);
                      return;
                    }
                    if (_authCubit.profileData?.status3D == false) {
                      DialogCloseDay.show(
                        context,
                        message: _authCubit.profileData?.reasonOfClosed3D,
                      );
                      return;
                    }
                    context.push(const GameScreen3D());
                  },
                ),
              ],
            ),

            verticalHeight8,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                _buildButton(
                  label: '2D',
                  text: 'LIVE',
                  icon: 'assets/icons/live_2d.png',
                  onTap: () {
                    if (!_authCubit.alreadyLogin) {
                      MyAlertDialog.showRquireLoginDialog(context);
                      return;
                    }
                    context.push(const LiveScreen2D());
                  },
                ),
                _buildButton(
                  label: 'Rank',
                  text: 'ကံထူးရှင်များ',
                  icon: 'assets/icons/game_spin.png',
                  onTap: () {
                    if (!_authCubit.alreadyLogin) {
                      MyAlertDialog.showRquireLoginDialog(context);
                      return;
                    }
                    context.push(const HomeRankingScreen());
                    // context.push(const LotteryHomeScreen());
                  },
                ),
              ],
            ),

            verticalHeight24,
          ],
        ),
      ),
    );
  }

  Widget _buildPadding({required Widget child}) => Padding(
    padding: const EdgeInsetsGeometry.symmetric(horizontal: 16),
    child: child,
  );

  Widget _buildButton({
    required String label,
    required String text,
    required String icon,
    required Function() onTap,
  }) => SizedBox(
    width: context.width / 2 - 20,
    child: MyCard(
      margin: EdgeInsets.zero,
      color: primaryColor,
      radius: defaultRadius * 1.5,
      child: Clickable(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              leadingAssetImage(icon),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  normalText(
                    label,
                    fontSize: 32,
                    shadows: [
                      BoxShadow(
                        color: darkBlue.withValues(alpha: 0.75),
                        offset: Offset(0, -4),
                      ),
                    ],
                    textColor: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                  normalText(
                    text,
                    textColor: Colors.white,
                    // fontWeight: FontWeight.w900,
                    fontFamily: "Pyidaungsu",
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
