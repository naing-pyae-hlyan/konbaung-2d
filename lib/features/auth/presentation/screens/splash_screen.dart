import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_game_screen.dart';
import 'package:shwebo2d_v2/features/main_layout/main_layout_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late AuthCubit _authCubit;
  String? _phone;
  String? _password;

  Future<void> _checkCredentials() async {
    context.pushAndRemoveUntil(const GameScreen2D());
    return;
    _phone = await SpServices.phone;
    _password = await SpServices.password;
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
      context.pushAndRemoveUntil(const MainLayoutScreen(isRegistred: true));
    }
    if (state is LoginFail) {
      // Maybe server-error, saved password was changed issue
      if (_phone != null && _password != null) {
        context.pushAndRemoveUntil(
          LoginScreen(phone: _phone, password: _password),
        );
        return;
      }
      context.pushAndRemoveUntil(const MainLayoutScreen(isRegistred: false));
      return;
    }

    if (state is ProfileDataFail) {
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
              listener: _authStateListener,
              buildWhen: (previous, current) =>
                  (current is LoginState || current is ProfileDataState),
              listenWhen: (previous, current) =>
                  (current is LoginState || current is ProfileDataState),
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
