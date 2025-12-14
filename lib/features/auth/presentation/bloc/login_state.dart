import 'package:shwebo2d_v2/features/auth/data/models/error_resp.dart'; 
abstract class LoginState {}

class LoginInitial extends LoginState {}

class LoginLoading extends LoginState {}

class LoginSuccess extends LoginState {
}

class LoginFailure extends LoginState {
  final ErrorResp error;
  LoginFailure(this.error);
}
