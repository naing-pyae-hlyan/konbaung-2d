import 'package:shwebo2d_v2/core_exp.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late LoginCubit _loginCubit;

  Future<void> _checkCredentials() async {
    String? phone = await SpServices.phone;
    String? password = await SpServices.password;
    _loginCubit.login(phone, password);
  }

  dynamic _loginStateListener(BuildContext context, LoginState state) {
    if (state is LoginSuccess) {
      context.pushAndRemoveUntil(const MainScreen());
      return;
    }
    if (state is LoginFailure) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('အမှား: ${state.error}')));

      context.pushAndRemoveUntil(const LoginScreen());
    }
  }

  @override
  void initState() {
    super.initState();
    _loginCubit = context.read<LoginCubit>();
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
            BlocConsumer<LoginCubit, LoginState>(
              listener: _loginStateListener,
              builder: (_, state) {
                if (state is LoginLoading) {
                  return SizedBox(
                    width: 96,
                    child: LinearProgressIndicator(color: Colors.black),
                  );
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
