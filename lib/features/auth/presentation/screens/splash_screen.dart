import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/main_layout/main_layout_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late AuthCubit _loginCubit;

  Future<void> _checkCredentials() async {
    String? phone = await SpServices.phone;
    String? password = await SpServices.password;
    _loginCubit.login(phone, password);
  }

  void _loginStateListener(BuildContext context, AuthState state) {
    if (state is LoginSuccess) {
      context.pushAndRemoveUntil(const MainLayoutScreen());
      return;
    }
    if (state is LoginFail) {
      // Maybe server-error, saved password was changed issue
      if (state.phone != null && state.password != null) {
        context.pushAndRemoveUntil(
          LoginScreen(phone: state.phone, password: state.password),
        );
        return;
      }
      context.pushAndRemoveUntil(const MainLayoutScreen());
      return;
    }
  }

  @override
  void initState() {
    super.initState();
    _loginCubit = context.read<AuthCubit>();
    doAfterBuild(() {
      _checkCredentials();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLogo(size: 132),
            verticalHeight24,
            versionText(color: Colors.white),
            verticalHeight24,
            BlocConsumer<AuthCubit, AuthState>(
              listener: _loginStateListener,
              builder: (_, state) {
                if (state is LoginLoading) {
                  return MyLinearProgressBar(width: 96);
                }
                return emptyUI;
              },
            ),
          ],
        ),
      ),
    );
  }
}
