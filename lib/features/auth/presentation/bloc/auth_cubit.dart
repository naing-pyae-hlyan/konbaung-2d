import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/register_request.dart';

enum OtpType { requested, activated }

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;
  AuthCubit({required this.authRepository}) : super(AuthInitial());

  // 1. Login
  Future<void> login(String? phone, String? password) async {
    String ph = phone ?? "";
    String pwd = password ?? "";

    if (ph.length < 8 || ph.length > 13) {
      emit(
        LoginFail(
          ErrorResp(code: -1, message: "ဖုန်းနံပါတ်ကို မှန်အောင်ဖြည့်သွင်းပါ။"),
          phone: null,
          password: null,
        ),
      );
      return;
    }

    if (pwd.length < 6) {
      emit(
        LoginFail(
          ErrorResp(
            code: -2,
            message:
                "လျှို့ဝှက်နံပါတ် လိုအပ်ပါသည်။ အနည်းဆုံး ၆ လုံးဖြစ်ရပါမည်။",
          ),
          phone: null,
          password: null,
        ),
      );
      return;
    }

    emit(LoginLoading());
    // Login API call
    await tryCatchApiCall(
      trY: () async {
        final LoginResp resp = await authRepository.login(
          phone: ph,
          password: pwd,
        );
        // Saved phone and password
        await SpServices.setUserCredentials(
          phone: ph,
          password: pwd,
          token: resp.loginData?.token ?? "",
        );

        emit(LoginSuccess());
      },
      catcH: (ErrorResp e) {
        emit(LoginFail(e, phone: phone, password: password));
      },
    );
  }

  // 2. Request OTP for Register
  Future<void> registerRequestOtp({required RegisterRequest request}) async {
    String n = request.name ?? "";
    String ph = request.phone ?? "";
    String pwd = request.password ?? "";
    if (n.length < 3) {
      emit(
        RegisterFail(ErrorResp(code: -1, message: "အမည် အပြည်အစုံထည့်ပေးပါ။")),
      );
      return;
    }
    if (ph.length < 8 || ph.length > 13) {
      emit(
        RegisterFail(
          ErrorResp(code: -2, message: "ဖုန်းနံပါတ်ကို မှန်အောင်ဖြည့်သွင်းပါ။"),
        ),
      );
      return;
    }
    if (pwd.length < 6) {
      emit(
        RegisterFail(
          ErrorResp(
            code: -3,
            message:
                "လျှို့ဝှက်နံပါတ် လိုအပ်ပါသည်။ အနည်းဆုံး ၆ လုံးဖြစ်ရပါမည်။",
          ),
        ),
      );
      return;
    }

    emit(RegisterLoading());

    await tryCatchApiCall(
      trY: () async {
        final response = await authRepository.registerRequestOtp(
          request: request,
        );
        emit(
          RegisterSuccess(
            otpType: OtpType.requested,
            request: request,
            success: response,
          ),
        );
      },
      catcH: (ErrorResp e) {
        emit(RegisterFail(e));
      },
    );
  }

  // 2b. Activate registration with OTP
  Future<void> registerActivate({required RegisterRequest request}) async {
    final o = request.otp ?? "";

    if (o.isEmpty || o.length < 3) {
      emit(
        RegisterFail(
          ErrorResp(
            code: -4,
            message: 'OTP ကုဒ်သည် ဂဏန်းခြောက်လုံးဖြစ်ရပါမည်။',
          ),
        ),
      );
      return;
    }

    emit(RegisterLoading());

    await tryCatchApiCall(
      trY: () async {
        await authRepository.registerActivate(request: request);

        emit(RegisterSuccess(otpType: OtpType.activated, request: request));
      },
      catcH: (ErrorResp e) {
        emit(RegisterFail(e));
      },
    );
  }
}
