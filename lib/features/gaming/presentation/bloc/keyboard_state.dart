import 'package:shwebo2d_v2/features/_exp.dart';

abstract class KeyboardState {
  final ErrorResp? err;
  KeyboardState({this.err});
}

class KeyboardInitial extends KeyboardState {}

class KeyboardErrorRestart extends KeyboardState {}

class KeyboardFail extends KeyboardState {
  KeyboardFail({required super.err});
}
