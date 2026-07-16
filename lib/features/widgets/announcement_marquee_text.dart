import 'package:marquee/marquee.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_resp.dart';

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
