import 'package:shwebo2d_v2/features/auth/data/models/error_resp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/register_request.dart';
import 'package:shwebo2d_v2/features/auth/presentation/bloc/auth_cubit.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

// 1. Login
class LoginLoading extends AuthState {}

class LoginSuccess extends AuthState {}

class LoginFail extends AuthState {
  final ErrorResp error;
  final String? phone;
  final String? password;
  LoginFail(this.error, {this.phone, this.password});
}

// 2. Register
class RegisterLoading extends AuthState {}

class RegisterSuccess extends AuthState {
  final OtpType otpType;
  final RegisterRequest request;
  final ErrorResp? success;
  RegisterSuccess({required this.otpType, required this.request, this.success});
}

class RegisterFail extends AuthState {
  final ErrorResp error;
  RegisterFail(this.error);
}
