// ignore_for_file: use_build_context_synchronously

import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/presentation/widgets/account_info.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/3d_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/result_23d.dart';
import 'package:shwebo2d_v2/features/information/presentation/screens/lucky_result_screen.dart';
import 'package:shwebo2d_v2/features/lottery/presentation/screens/lottery_home_screen.dart';
import 'package:shwebo2d_v2/features/ranking/screens/home_ranking_screen.dart';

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

  Future<void> _open2D() async {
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
  }

  void _open3D() {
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
  }

  void _openSignedInPage(Widget page) {
    if (!_authCubit.alreadyLogin) {
      MyAlertDialog.showRquireLoginDialog(context);
      return;
    }
    context.push(page);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.mainTab,
      child: Scaffold(
        body: SingleChildScrollView(
          padding: appPagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountInfo(),
              verticalHeight24,
              Result23d(
                onTap2D: _authCubit.alreadyLogin
                    ? () => context.push(const LuckyResultScreen.twoD())
                    : null,
                onTap3D: _authCubit.alreadyLogin
                    ? () => context.push(const LuckyResultScreen.threeD())
                    : null,
              ),

              if (_authCubit.profileData?.announcement?.isNotEmpty == true) ...[
                verticalHeight24,
                HomeAccouncement(
                  announcementUrl: _authCubit.profileData?.announcementUrl,
                ),
              ],
              verticalHeight24,
              Row(
                spacing: 8,
                children: [
                  const Icon(Icons.touch_app_outlined, color: primaryColor),
                  Expanded(
                    child: headerText(
                      'ဂဏန်းထိုးရန် နှိပ်ပါ',
                      fontSize: AppFontSize.heading,
                      textColor: AppTheme.mainTabTextColor,
                      fontFamily: null,
                      maxLine: null,
                      textScaler: null,
                    ),
                  ),
                ],
              ),
              verticalHeight12,
              _BettingAction(
                title: '2D ထိုးမည်',
                badge: '2D',
                cue: 'မနက် / ညနေ ၂ လုံးထိုး',
                prominent: true,
                onTap: _open2D,
              ),
              verticalHeight12,
              _BettingAction(
                title: '3D ထိုးမည်',
                badge: '3D',
                cue: '၃ လုံးထီ ထိုးရန်',
                onTap: _open3D,
              ),
              // TODO: Remove these preview entries after the UI review.
              verticalHeight16,
              _HomePreviewButton(
                label: 'ကံထူးရှင်များ',
                icon: Icons.emoji_events_outlined,
                onPressed: () => _openSignedInPage(const HomeRankingScreen()),
              ),
              verticalHeight12,
              _HomePreviewButton(
                label: 'မဲများ ကြည့်ရန်',
                icon: Icons.confirmation_number_outlined,
                onPressed: () => _openSignedInPage(const LotteryHomeScreen()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomePreviewButton extends StatelessWidget {
  const _HomePreviewButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: appActionButtonStyle,
    onPressed: onPressed,
    icon: Icon(icon),
    label: Row(
      spacing: AppSpacing.small,
      children: [
        Expanded(
          child: headerText(
            label,
            fontSize: AppFontSize.label,
            fontFamily: AppTheme.fontFamily,
            textColor: Theme.of(context).colorScheme.primary,
            maxLine: null,
            textScaler: null,
          ),
        ),
        const Icon(Icons.chevron_right),
      ],
    ),
  );
}

class _BettingAction extends StatelessWidget {
  const _BettingAction({
    required this.title,
    required this.badge,
    required this.cue,
    required this.onTap,
    this.prominent = false,
  });

  final String title;
  final String badge;
  final String cue;
  final VoidCallback onTap;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pillForeground = scheme.onPrimary;

    return Semantics(
      button: true,
      child: Card(
        color: prominent ? scheme.primary : cardColor,
        elevation: prominent ? 4 : 1,
        shadowColor: scheme.primary.withValues(alpha: prominent ? 0.28 : 0.13),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.primary, width: prominent ? 1 : 1.5),
        ),
        child: InkWell(
          onTap: onTap,
          splashColor: (prominent ? scheme.onPrimary : scheme.primary)
              .withValues(alpha: 0.24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 88),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12,
                    children: [
                      ExcludeSemantics(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: prominent ? cardColor : primaryTonalColor,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: SizedBox.square(
                            dimension: 52,
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: headerText(
                                  badge,
                                  textColor: scheme.primary,
                                  fontSize: AppFontSize.badgeNumber,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: null,
                                  maxLine: null,
                                  textScaler: null,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 3,
                          children: [
                            headerText(
                              title,
                              textColor: prominent
                                  ? scheme.onPrimary
                                  : scheme.onSurface,
                              fontSize: AppFontSize.heading,
                              fontFamily: null,
                              maxLine: null,
                              textScaler: null,
                            ),
                            normalText(
                              cue,
                              fontSize: AppFontSize.body,
                              textColor: prominent
                                  ? scheme.onPrimary
                                  : scheme.onSurfaceVariant,
                              fontFamily: null,
                              maxLine: null,
                              textScaler: null,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  ExcludeSemantics(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: prominent ? null : scheme.primary,
                        border: prominent
                            ? Border.all(
                                color: pillForeground.withValues(alpha: 0.3),
                              )
                            : null,
                        borderRadius: BorderRadius.circular(36),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: headerText(
                                'ထိုးမည်',
                                textColor: pillForeground,
                                fontSize: AppFontSize.label,
                                fontFamily: null,
                                maxLine: null,
                                textScaler: null,
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: pillForeground,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
