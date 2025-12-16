import 'package:shwebo2d_v2/features/auth/data/models/error_resp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/register_request.dart';
import 'package:shwebo2d_v2/features/auth/presentation/bloc/auth_cubit.dart';

abstract class AuthState {
  final ErrorResp? error;
  AuthState({this.error});
}

class AuthInitial extends AuthState {}

// 1. Login
class LoginLoading extends AuthState {}

class LoginSuccess extends AuthState {}

class LoginFail extends AuthState {
  final String? phone;
  final String? password;
  LoginFail({this.phone, this.password, required super.error});
}

// 2. Register
class RegisterLoading extends AuthState {}

class RegisterRequestSuccess extends AuthState {
  final OtpType otpType;
  final AuthRequestParam request;
  final ErrorResp? response;
  RegisterRequestSuccess({
    required this.otpType,
    required this.request,
    this.response,
  });
}

class RegisterActivateSuccess extends AuthState {
  final OtpType otpType;
  final AuthRequestParam request;
  final ErrorResp? response;
  RegisterActivateSuccess({
    required this.otpType,
    required this.request,
    this.response,
  });
}

class RegisterFail extends AuthState {
  RegisterFail({required super.error});
}

// 3. ForgotPassword
class ForgotLoading extends AuthState {}

class ForgotRequestSuccess extends AuthState {
  final OtpType otpType;
  final AuthRequestParam request;
  final ErrorResp? response;
  ForgotRequestSuccess({
    required this.otpType,
    required this.request,
    this.response,
  });
}

class ForgotActivateSuccess extends AuthState {
  final OtpType otpType;
  final AuthRequestParam request;
  final ErrorResp? response;
  ForgotActivateSuccess({
    required this.otpType,
    required this.request,
    this.response,
  });
}

class ForgotFail extends AuthState {
  ForgotFail({required super.error});
}

// 4. Profile Data
class ProfileDataLoading extends AuthState {}

class ProfileDataSuccess extends AuthState {}

class ProfileDataFail extends AuthState {
  ProfileDataFail({super.error});
}
