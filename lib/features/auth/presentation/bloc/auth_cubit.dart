import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_resp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/register_request.dart';

enum OtpType { requested, activated }

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;
  AuthCubit({required this.authRepository}) : super(AuthInitial());

  // 0. Global Values
  LoginData? _loginData;
  LoginData? get loginData => _loginData;
  set loginData(LoginData? loginData) {
    _loginData = loginData;
  }

  ProfileData? _profileData;
  ProfileData? get profileData => _profileData;
  set profileData(ProfileData? data) {
    _profileData = data;
  }

  bool get can0Bet => _loginData?.zeroBet == 1;
  bool get canBet2D => _profileData?.status2D ?? true;
  bool get canBet3D => _profileData?.status3D ?? true;

  // 1. Login
  Future<void> login(String? phone, String? password) async {
    String ph = phone ?? "";
    String pwd = password ?? "";

    if (ph.length < 8 || ph.length > 13) {
      emit(
        LoginFail(
          error: ErrorResp(
            code: -1,
            message: "ဖုန်းနံပါတ်ကို မှန်အောင်ဖြည့်သွင်းပါ။",
          ),
          phone: null,
          password: null,
        ),
      );
      return;
    }

    if (pwd.length < 6) {
      emit(
        LoginFail(
          error: ErrorResp(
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
        // Store loginData on memory
        loginData = resp.loginData;

        emit(LoginSuccess());
      },
      catcH: (ErrorResp e) {
        emit(LoginFail(error: e, phone: phone, password: password));
      },
    );
  }

  // 2. Request OTP for Register
  Future<void> register({
    required bool isActivate,
    required AuthRequestParam request,
    Function()? isActivatedSuccess,
  }) async {
    if (isActivate) {
      final o = request.otp ?? "";
      if (o.isEmpty || o.length < 3) {
        emit(
          RegisterFail(
            error: ErrorResp(
              code: -4,
              message: 'OTP ကုဒ်သည် ဂဏန်းခြောက်လုံးဖြစ်ရပါမည်။',
            ),
          ),
        );
        return;
      }
    } else {
      String n = request.name ?? "";
      String ph = request.phone ?? "";
      String pwd = request.password ?? "";
      if (n.length < 3) {
        emit(
          RegisterFail(
            error: ErrorResp(code: -1, message: "အမည် အပြည်အစုံထည့်ပေးပါ။"),
          ),
        );
        return;
      }
      if (ph.length < 8 || ph.length > 13) {
        emit(
          RegisterFail(
            error: ErrorResp(
              code: -2,
              message: "ဖုန်းနံပါတ်ကို မှန်အောင်ဖြည့်သွင်းပါ။",
            ),
          ),
        );
        return;
      }
      if (pwd.length < 6) {
        emit(
          RegisterFail(
            error: ErrorResp(
              code: -3,
              message:
                  "လျှို့ဝှက်နံပါတ် လိုအပ်ပါသည်။ အနည်းဆုံး ၆ လုံးဖြစ်ရပါမည်။",
            ),
          ),
        );
        return;
      }
    }

    emit(RegisterLoading());
    // Register request OTP and activate OTP of Both API call
    await tryCatchApiCall(
      trY: () async {
        final response = await authRepository.register(request: request);
        if (response.code != 201) {
          emit(RegisterFail(error: response));
          return;
        }
        if (isActivate) {
          isActivatedSuccess?.call();

          emit(
            RegisterActivateSuccess(
              otpType: OtpType.activated,
              request: request,
              response: response,
            ),
          );
        } else {
          emit(
            RegisterRequestSuccess(
              otpType: OtpType.requested,
              request: request,
              response: response,
            ),
          );
        }
      },
      catcH: (ErrorResp e) {
        emit(RegisterFail(error: e));
      },
    );
  }

  // 3. Forgot Password
  Future<void> forgotPassword({
    required bool isActivate,
    required AuthRequestParam request,
    Function()? isActivatedSuccess,
  }) async {
    if (isActivate) {
      final o = request.otp ?? "";
      if (o.isEmpty || o.length < 3) {
        emit(
          ForgotFail(
            error: ErrorResp(
              code: -3,
              message: 'OTP ကုဒ်သည် ဂဏန်းခြောက်လုံးဖြစ်ရပါမည်။',
            ),
          ),
        );
        return;
      }
    } else {
      String ph = request.phone ?? "";
      String pwd = request.password ?? "";

      if (ph.length < 8 || ph.length > 13) {
        emit(
          ForgotFail(
            error: ErrorResp(
              code: -1,
              message: "ဖုန်းနံပါတ်ကို မှန်အောင်ဖြည့်သွင်းပါ။",
            ),
          ),
        );
        return;
      }
      if (pwd.length < 6) {
        emit(
          ForgotFail(
            error: ErrorResp(
              code: -2,
              message:
                  "လျှို့ဝှက်နံပါတ် လိုအပ်ပါသည်။ အနည်းဆုံး ၆ လုံးဖြစ်ရပါမည်။",
            ),
          ),
        );
        return;
      }
    }
    emit(ForgotLoading());
    // Forgot request OTP and activate OTP of Both API call
    await tryCatchApiCall(
      trY: () async {
        final response = await authRepository.forgotPassword(request: request);
        if (response.code != 201) {
          emit(ForgotFail(error: response));
          return;
        }
        if (isActivate) {
          isActivatedSuccess?.call();
          emit(
            ForgotActivateSuccess(
              otpType: OtpType.activated,
              request: request,
              response: response,
            ),
          );
        } else {
          emit(
            ForgotRequestSuccess(
              otpType: OtpType.requested,
              request: request,
              response: response,
            ),
          );
        }
      },
      catcH: (e) {
        emit(ForgotFail(error: e));
      },
    );
  }

  Future<void> profile() async {
    emit(ProfileDataLoading());
    await tryCatchApiCall(
      trY: () async {
        final response = await authRepository.profile();

        // Store profileData on memory
        profileData = response.data;
        emit(ProfileDataSuccess());
      },
      catcH: (e) {
        emit(ProfileDataFail(error: e));
      },
    );
  }
}
