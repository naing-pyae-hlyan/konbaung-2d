import 'package:marquee/marquee.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_resp.dart';

class HomeAccouncement extends StatelessWidget {
  final String? announcementUrl;
  const HomeAccouncement({super.key, required this.announcementUrl});

  @override
  Widget build(BuildContext context) {
    final widget = Container(
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(defaultRadius),
      ),
      padding: const EdgeInsets.fromLTRB(8, 2, 0, 2),
      child: AnnouncementMarqueeText(
        type: ProfileNotifyType.notify1,
        textColor: Colors.white,
        prefix: Transform.rotate(
          angle: 345 * (3.14 / 180),
          child: Icon(Bootstrap.megaphone, color: Colors.white, size: 20),
        ),
      ),
    );
    if (announcementUrl != null) {
      return Clickable(
        child: widget,
        onTap: () {
          UiUxUtils.launchWithFallbacks(
            context,
            uris: [Uri.parse(announcementUrl ?? "")],
            errorMessage: "မရနိုင်ပါ။",
          );
        },
      );
    }
    return widget;
  }
}

class AnnouncementMarqueeText extends StatelessWidget {
  final ProfileNotifyType type;
  final Widget? prefix;
  final Color? textColor;
  const AnnouncementMarqueeText({
    super.key,
    required this.type,
    this.prefix,
    this.textColor,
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
              style: TextStyle(color: textColor ?? errorColor, fontSize: 14),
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
