import 'package:shwebo2d_v2/features/_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_success_resp.dart';

abstract class BetState {}

class BetInitial extends BetState {}

abstract class Bet2D extends BetState {}

class Bet2dLoading extends Bet2D {}

class Bet2dBet extends Bet2D {}

class Bet2dBetSuccess extends Bet2D {
  final BetSuccessResp resp;
  Bet2dBetSuccess({required this.resp});
}

class Bet2dFail extends Bet2D {
  final ErrorResp? err;
  Bet2dFail({this.err});
}

abstract class Bet3D extends BetState {}
