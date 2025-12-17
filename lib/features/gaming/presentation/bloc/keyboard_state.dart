import 'package:shwebo2d_v2/features/_exp.dart';

abstract class KeyboardState {
  final ErrorResp? err;
  KeyboardState({this.err});
}

class KeyboardInitial extends KeyboardState {}

class KeyboardStateResetError extends KeyboardState {}

class KeyboardStateFail extends KeyboardState {
  KeyboardStateFail({required super.err});
}
