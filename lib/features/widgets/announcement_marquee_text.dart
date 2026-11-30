import 'package:marquee/marquee.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_resp.dart';

class HomeAccouncement extends StatelessWidget {
  final String? announcementUrl;
  const HomeAccouncement({super.key, required this.announcementUrl});

  @override
  Widget build(BuildContext context) {
    final url = announcementUrl;
    final hasLink = url != null && url.trim().isNotEmpty;
    final foreground = hasLink ? primaryColor : onInfoSurfaceColor;
    const radius = 12.0;

    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        spacing: 8,
        children: [
          Icon(Icons.campaign, color: foreground, size: 20),
          Expanded(
            child: MediaQuery.withNoTextScaling(
              child: AnnouncementMarqueeText(
                type: ProfileNotifyType.notify1,
                textColor: foreground,
                fontFamily: AppTheme.fontFamily,
              ),
            ),
          ),
          if (hasLink) Icon(Icons.open_in_new, color: foreground, size: 20),
        ],
      ),
    );

    return MyCard(
      color: hasLink ? const Color(0xFFFFD7C8) : const Color(0xFFFFE3D8),
      margin: EdgeInsets.zero,
      radius: radius,
      elevation: hasLink ? 1 : 0,
      shadowColor: Colors.black12,
      side: BorderSide(
        color: hasLink ? const Color(0xFFCA8C74) : const Color(0xFFF4BDA8),
      ),
      clipBehavior: Clip.antiAlias,
      child: hasLink
          ? Semantics(
              link: true,
              child: InkWell(
                onTap: () {
                  UiUxUtils.launchWithFallbacks(
                    context,
                    uris: [Uri.parse(url)],
                    errorMessage: "မရနိုင်ပါ။",
                  );
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: content,
                ),
              ),
            )
          : content,
    );
  }
}

class AnnouncementMarqueeText extends StatelessWidget {
  final ProfileNotifyType type;
  final Widget? prefix;
  final Color? textColor;
  final String? fontFamily;
  const AnnouncementMarqueeText({
    super.key,
    required this.type,
    this.prefix,
    this.textColor,
    this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (previous, current) => current is ProfileDataState,
      builder: (ctx, state) {
        final limit = ctx.read<AuthCubit>().profileData?.getNotify(type);
        Widget ui = emptyUI;
        if (limit?.isNotEmpty == true) {
          ui = SizedBox(
            height: 32,
            child: Marquee(
              text: limit!,
              style: TextStyle(
                color: textColor ?? errorColor,
                fontSize: AppFontSize.body,
                fontFamily: fontFamily,
              ),
              scrollAxis: Axis.horizontal,
              blankSpace: 20,
              startAfter: const Duration(seconds: 1),
            ),
          );

          if (prefix != null) {
            return Row(
              children: [
                prefix!,
                horizontalWidth2,
                Expanded(child: ui),
              ],
            );
          }
        }
        return ui;
      },
    );
  }
}
