import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_request.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_resp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/register_request.dart';

enum OtpType { requested, activated }

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;
  AuthCubit({required this.authRepository}) : super(AuthInitial());

  // 0. Global Values
  LoginData? loginData;

  ProfileData? _profileData;
  ProfileData? get profileData => _profileData;

  String get gem => _profileData?.gem ?? "0";
  String get profileUrl => _profileData?.profileUrl ?? "";

  int get cor2D => loginData?.betLimits?.commession2D ?? 0;
  int get cor3D => loginData?.betLimits?.commession3D ?? 0;
  int get za2D => loginData?.betLimits?.compensation2D ?? defaultZa2D;
  int get za3D => loginData?.betLimits?.compensation3D ?? defaultZa3D;

  bool get alreadyLogin => loginData != null;
  bool get isAdmin => loginData?.role?.trim().toUpperCase() == 'ADMIN';
  bool get can0Bet => loginData?.zeroBet == 1;
  bool get canBet2D => _profileData?.status2D ?? true;
  bool get canBet3D => _profileData?.status3D ?? true;

  String parsedLogoUrlFromPaymentType(String? type) {
    if (type == null || type.isEmpty) return "";
    final normalizedPayment = type.toLowerCase();
    final payments = loginData?.payments ?? [];
    final match = payments.firstWhere(
      (p) => p.bankName?.toLowerCase() == normalizedPayment,
      orElse: () => Payment(),
    );
    return match.logoUrl ?? "";
  }

  // 1. Login
  Future<void> login(String? phone, String? password) async {
    String ph = phone ?? "";
    String pwd = password ?? "";

    if (ph.length < 8 || ph.length > 13) {
      emit(
        LoginFail(
          err: ErrorResp(
            code: -1,
            message: "ဖုန်းနံပါတ်ကို မှန်အောင်ဖြည့်သွင်းပါ။",
          ),
        ),
      );
      return;
    }

    if (pwd.length < 6) {
      emit(
        LoginFail(
          err: ErrorResp(
            code: -2,
            message:
                "လျှို့ဝှက်နံပါတ် လိုအပ်ပါသည်။ အနည်းဆုံး ၆ လုံးဖြစ်ရပါမည်။",
          ),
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
        emit(LoginFail(err: e));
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
            err: ErrorResp(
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
            err: ErrorResp(code: -1, message: "အမည် အပြည်အစုံထည့်ပေးပါ။"),
          ),
        );
        return;
      }
      if (ph.length < 8 || ph.length > 13) {
        emit(
          RegisterFail(
            err: ErrorResp(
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
            err: ErrorResp(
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
          emit(RegisterFail(err: response));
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
        emit(RegisterFail(err: e));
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
            err: ErrorResp(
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
            err: ErrorResp(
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
            err: ErrorResp(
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
          emit(ForgotFail(err: response));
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
        emit(ForgotFail(err: e));
      },
    );
  }

  Future<void> profile({bool showToast = false}) async {
    emit(ProfileDataLoading(showToast: showToast));
    await tryCatchApiCall(
      trY: () async {
        final response = await authRepository.profile();

        if (response.code != 200) {
          emit(
            ProfileDataFail(
              showToast: showToast,
              err: ErrorResp(code: response.code, message: response.message),
            ),
          );
          return;
        }

        // Store profileData on memory
        _profileData = response.data;
        emit(ProfileDataSuccess(showToast: showToast));
      },
      catcH: (e) {
        emit(ProfileDataFail(err: e, showToast: showToast));
      },
    );
  }

  Future<void> changePassword({
    required ProfileRequest request,
    required String confirmPwd,
  }) async {
    final currentPwd = request.currentPassaword ?? "";
    final newPwd = request.newPassword ?? "";
    final current = await SpServices.password;
    if (currentPwd.isEmpty) {
      emit(
        ChangePwdFail(
          err: ErrorResp(code: -1, message: "လက်ရှိ လျှို့ဝှက်နံပါတ်ထည့်ပါ"),
        ),
      );
      return;
    }
    if (current != null && currentPwd != current) {
      emit(
        ChangePwdFail(
          err: ErrorResp(
            code: -1,
            message: "လျှို့ဝှက်နံပါတ်မှားယွင်းနေပါသည်။",
          ),
        ),
      );
      return;
    }
    if (newPwd.length < 6) {
      emit(
        ChangePwdFail(
          err: ErrorResp(
            code: -2,
            message: "လျှို့ဝှက်နံပါတ်အသစ်ထည့်သွင်းပါ။(အနည်းဆုံးဂဏန်း၆လုံး)",
          ),
        ),
      );
      return;
    }
    if (newPwd != confirmPwd) {
      emit(
        ChangePwdFail(
          err: ErrorResp(
            code: -3,
            message: "လျှို့ဝှက်နံပါတ် ၂ခုသည် အတူတူဖြစ်ရပါမည်။",
          ),
        ),
      );
      return;
    }
    emit(ChangePwdLoading());
    await tryCatchApiCall(
      trY: () async {
        final response = await authRepository.updateProfile(request: request);
        if (response.code != 201) {
          emit(
            ChangePwdFail(err: ErrorResp(code: -3, message: response.message)),
          );
          return;
        }
        final phone = await SpServices.phone;
        emit(ChangePwdSuccess(success: response, phone: phone));
      },
      catcH: (err) {
        emit(ChangePwdFail(err: ErrorResp(code: -3, message: err.message)));
      },
    );
  }

  Future<void> changeUserName({required ProfileRequest request}) async {
    emit(ChangeNameLoading());
    await tryCatchApiCall(
      trY: () async {
        final response = await authRepository.updateProfile(request: request);
        if (response.code != 201) {
          emit(ChangeNameFail(err: simpleError(-2, response.message)));
          return;
        }
        emit(ChangeNameSuccess(success: response));
      },
      catcH: (err) {
        emit(ChangeNameFail(err: simpleError(-2, err.message)));
      },
    );
  }

  Future<void> changeProfilePhoto({
    required ProfileRequest request,
    required Function() onSuccess,
    required Function(ErrorResp) onFailure,
  }) async {
    await tryCatchApiCall(
      trY: () async {
        final response = await authRepository.updateProfile(request: request);
        if (response.code != 201) {
          onFailure(simpleError(response.code, response.message));
          return;
        }
        onSuccess();
      },
      catcH: (err) {
        onFailure(err);
      },
    );
  }
}
