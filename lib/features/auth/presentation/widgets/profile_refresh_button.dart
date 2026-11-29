import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/live_cubit.dart';

class ProfileRefreshButton extends StatefulWidget {
  final bool isHome;
  const ProfileRefreshButton({super.key, this.isHome = false});

  @override
  State<ProfileRefreshButton> createState() => _ProfileRefreshButtonState();
}

class _ProfileRefreshButtonState extends State<ProfileRefreshButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) => current is ProfileDataState,
      buildWhen: (previous, current) => current is ProfileDataState,
      listener: (context, state) {
        if (state is ProfileDataState) {
          final showToast = state.showToast;
          if (state is ProfileDataLoading) {
            _rotationController.forward();
            return;
          }
          if (state is ProfileDataSuccess) {
            _rotationController.stop();
            _rotationController.reset();
            if (showToast) ToastServices.show("Success");
            return;
          }
          if (state is ProfileDataFail) {
            _rotationController.stop();
            _rotationController.reset();

            if (state.err?.code == 401) {
              MyAlertDialog.showErrorDialog(
                context,
                code: 401,
                err: "Password has been changed, Please login again.",
              );
              return;
            }
            if (showToast) {
              ToastServices.show(state.err?.message ?? "Failed");
            }

            return;
          }
        }
      },
      builder: (context, state) {
        final bool alreadyLogin = context.read<AuthCubit>().alreadyLogin;
        return IconButton(
          tooltip: widget.isHome ? "လက်ကျန်ငွေ ပြန်စစ်ရန်" : null,
          icon: RotationTransition(
            turns: _rotationController,
            child: Icon(
              widget.isHome ? Icons.refresh_rounded : Bootstrap.arrow_repeat,
              color: Colors.white,
            ),
          ),
          onPressed: () {
            if (alreadyLogin) {
              context.read<AuthCubit>().profile(showToast: true);
              if (widget.isHome) {
                context.read<LiveCubit>().live();
              }
            }
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }
}
