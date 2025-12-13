import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/data/repositories/auth_repository.dart';

class LoginCubit extends Cubit<LoginState> {
  final AuthRepository authRepository;
  LoginCubit({required this.authRepository}) : super(LoginInitial());


  Future<void> login(String? phone, String? password) async {
    String ph = phone ?? "";
    String pwd = password ?? "";

    if (ph.length < 8 || ph.length > 13) {
      emit(
        LoginFailure(
          ErrorResp(code: -1, message: "ဖုန်းနံပါတ်ကို မှန်အောင်ဖြည့်သွင်းပါ။"),
        ),
      );
      return;
    }

    if (pwd.length < 6) {
      emit(
        LoginFailure(
          ErrorResp(
            code: -2,
            message:
                "လျှို့ဝှက်နံပါတ် လိုအပ်ပါသည်။ အနည်းဆုံး ၆ လုံးဖြစ်ရပါမည်။",
          ),
        ),
      );
      return;
    }

    emit(LoginLoading());

    try {
      final LoginResp resp = await authRepository.login(
        phone: ph,
        password: pwd,
      );

      await SpServices.setUserCredentials(
        phone: ph,
        password: pwd,
        token: resp.loginData?.token ?? "",
      );

      // Token သိမ်းဆည်းပြီး၊ UI ကို Success ပြန်ပို့
      // await localAuthService.saveToken(response.token);
      emit(LoginSuccess());
    } catch (e) {
      emit(LoginFailure(ErrorResp(message: e.toString())));
    }
  }
}
