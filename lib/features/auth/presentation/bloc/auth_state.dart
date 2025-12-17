import 'package:shwebo2d_v2/features/auth/data/models/error_resp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/register_request.dart';
import 'package:shwebo2d_v2/features/auth/presentation/bloc/auth_cubit.dart';

abstract class AuthState {
  final ErrorResp? error;
  AuthState({this.error});
}

class AuthInitial extends AuthState {}

// 1. Login
abstract class LoginState extends AuthState {
  LoginState({super.error});
}

class LoginLoading extends LoginState {}

class LoginSuccess extends LoginState {}

class LoginFail extends LoginState {
  LoginFail({required super.error});
}

// 2. Register
abstract class RegisterState extends AuthState {
  RegisterState({super.error});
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
  RegisterFail({required super.error});
}

// 3. ForgotPassword
abstract class ForgotState extends AuthState {
  ForgotState({super.error});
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
  ForgotFail({required super.error});
}

// 4. Profile Data
abstract class ProfileDataState extends AuthState {
  ProfileDataState({super.error});
}

class ProfileDataLoading extends ProfileDataState {}

class ProfileDataSuccess extends ProfileDataState {}

class ProfileDataFail extends ProfileDataState {
  ProfileDataFail({super.error});
}
