import 'package:avatar_plus/avatar_plus.dart';
import 'package:shwebo2d_v2/core_exp.dart';

class CircularProfile extends StatelessWidget {
  final double size;
  const CircularProfile({super.key, this.size = 48});
  @override
  Widget build(BuildContext context) {
    const double padding = 1.0;
    final double innerSize = (size - padding * 2).clamp(0.0, double.infinity);
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (previous, current) => current is ProfileDataState,
      builder: (_, state) {
        final alreadyLogin = context.read<AuthCubit>().alreadyLogin;
        final profile = context.read<AuthCubit>().profileData;
        return Container(
          padding: const EdgeInsets.all(padding),
          decoration: BoxDecoration(
            border: Border.all(width: 2, color: disableColor),
            borderRadius: BorderRadius.circular(size),
            color: blueBackgroundColor,
          ),
          child: alreadyLogin
              ? AvatarPlus(
                  profile?.name ?? "",
                  trBackground: true,
                  height: innerSize,
                  width: innerSize,
                )
              : Icon(
                  Bootstrap.person_circle,
                  size: innerSize,
                  color: primaryColor,
                ),

          //  networkImage(
          //   context,
          //   imageUrl: profile?.profileUrl,
          //   size: Size(innerSize, innerSize),
          //   needLoading: false,
          //   radius: innerSize,

          //   errWidget: Icon(
          //     Bootstrap.person_circle,
          //     size: innerSize,
          //     color: hintColor,
          //   ),
          // ),
        );
      },
    );
  }
}
