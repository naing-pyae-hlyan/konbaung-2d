import 'package:shwebo2d_v2/features/auth/data/models/error_resp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/register_request.dart';
import 'package:shwebo2d_v2/features/auth/presentation/bloc/auth_cubit.dart';

abstract class AuthState {
  final ErrorResp? err;
  AuthState({this.err});
}

class AuthInitial extends AuthState {}

// 1. Login
abstract class LoginState extends AuthState {
  LoginState({super.err});
}

class LoginLoading extends LoginState {}

class LoginSuccess extends LoginState {}

class LoginFail extends LoginState {
  LoginFail({required super.err});
}

// 2. Register
abstract class RegisterState extends AuthState {
  RegisterState({super.err});
}

class RegisterLoading extends RegisterState {}

class RegisterRequestSuccess extends RegisterState {
  final OtpType otpType;
  final AuthRequestParam request;
  final ErrorResp? response;
  RegisterRequestSuccess({
    required this.otpType,
    required this.request,
    this.response,
  });
}

class RegisterActivateSuccess extends RegisterState {
  final OtpType otpType;
  final AuthRequestParam request;
  final ErrorResp? response;
  RegisterActivateSuccess({
    required this.otpType,
    required this.request,
    this.response,
  });
}

class RegisterFail extends RegisterState {
  RegisterFail({required super.err});
}

// 3. ForgotPassword
abstract class ForgotState extends AuthState {
  ForgotState({super.err});
}

class ForgotLoading extends ForgotState {}

class ForgotRequestSuccess extends ForgotState {
  final OtpType otpType;
  final AuthRequestParam request;
  final ErrorResp? response;
  ForgotRequestSuccess({
    required this.otpType,
    required this.request,
    this.response,
  });
}

class ForgotActivateSuccess extends ForgotState {
  final OtpType otpType;
  final AuthRequestParam request;
  final ErrorResp? response;
  ForgotActivateSuccess({
    required this.otpType,
    required this.request,
    this.response,
  });
}

class ForgotFail extends ForgotState {
  ForgotFail({required super.err});
}

// 4. Profile Data
abstract class ProfileDataState extends AuthState {
  final bool showToast;
  ProfileDataState({super.err, this.showToast = false});
}

class ProfileDataLoading extends ProfileDataState {
  ProfileDataLoading({super.showToast});
}

class ProfileDataSuccess extends ProfileDataState {
  ProfileDataSuccess({super.showToast});
}

class ProfileDataFail extends ProfileDataState {
  ProfileDataFail({required super.err, super.showToast});
}

// 5. ChangePwd
abstract class ChangePwdState extends AuthState {
  ChangePwdState({super.err});
}

class ChangePwdLoading extends ChangePwdState {}

class ChangePwdSuccess extends ChangePwdState {
  final String? phone;
  final ErrorResp success;
  ChangePwdSuccess({required this.success, required this.phone});
}

class ChangePwdFail extends ChangePwdState {
  ChangePwdFail({super.err});
}

// 6. ChangeName
abstract class ChangeNameState extends AuthState {
  ChangeNameState({super.err});
}

class ChangeNameLoading extends ChangeNameState {}

class ChangeNameSuccess extends ChangeNameState {
  final ErrorResp success;
  ChangeNameSuccess({super.err, required this.success});
}

class ChangeNameFail extends ChangeNameState {
  ChangeNameFail({super.err});
}
