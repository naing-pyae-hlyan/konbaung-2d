import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/main_layout/main_layout_screen.dart';

class SplashScreen extends StatefulWidget {
  final bool requiredBootstrap;
  const SplashScreen({super.key, this.requiredBootstrap = true});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late AuthCubit _authCubit;
  String? _phone;
  String? _password;
  bool _bootstrapping = true;

  Future<void> _bootstrapThenLogin() async {
    // Paint Splash first; Firebase/FCM may hang offline — do not block runApp.
    if (widget.requiredBootstrap) {
      await AppBootstrap.ensureInitialized();
      if (!mounted) return;
    }
    setState(() => _bootstrapping = false);
    await _checkCredentials();
  }

  Future<void> _checkCredentials() async {
    // context.pushAndRemoveUntil(const MainLayoutScreen(isRegistred: false));
    // return;
    _phone = await SpServices.phone;
    _password = await SpServices.password;
    if (!mounted) return;
    _authCubit.login(_phone, _password);
  }

  Future<void> _callProfileApi() async {
    _authCubit.profile();
  }

  void _authStateListener(BuildContext context, AuthState state) {
    if (state is LoginSuccess) {
      _callProfileApi();
      return;
    }
    if (state is ProfileDataSuccess) {
      context.pushAndRemoveUntil(const MainLayoutScreen());
    }
    if (state is LoginFail) {
      if (state.err?.message != null &&
          state.err?.message?.isNotEmpty == true) {
        ToastServices.show(state.err?.message ?? "");
      }
      // Maybe server-error, saved password was changed issue
      if (_phone != null && _password != null) {
        context.pushAndRemoveUntil(
          LoginScreen(phone: _phone, password: _password),
        );
        return;
      }
      context.pushAndRemoveUntil(const MainLayoutScreen());
      return;
    }

    if (state is ProfileDataFail) {
      if (state.err?.message != null &&
          state.err?.message?.isNotEmpty == true) {
        ToastServices.show(state.err?.message ?? "");
      }
      context.pushAndRemoveUntil(
        LoginScreen(phone: _phone, password: _password),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _authCubit = context.read<AuthCubit>();
    doAfterBuild(() {
      _bootstrapThenLogin();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: appPagePadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.large,
              children: [
                const AppLogo(size: defaultHeaderIconSize * 2),
                versionText(
                  color: Colors.white,
                  maxLine: null,
                  textScaler: null,
                ),
                BlocConsumer<AuthCubit, AuthState>(
                  listener: _authStateListener,
                  buildWhen: (previous, current) =>
                      current is LoginState || current is ProfileDataState,
                  listenWhen: (previous, current) =>
                      current is LoginState || current is ProfileDataState,
                  builder: (_, state) {
                    if (_bootstrapping || state is LoginLoading) {
                      return MyLinearProgressBar(width: 96, showLabel: false);
                    }
                    return emptyUI;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
