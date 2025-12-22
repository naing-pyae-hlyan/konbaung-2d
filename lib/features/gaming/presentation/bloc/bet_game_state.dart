import 'package:shwebo2d_v2/features/_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_success_resp.dart';

abstract class BetState {}

class BetInitial extends BetState {}

// 1. 2D
abstract class BetGame extends BetState {}

class BetGameLoading extends BetGame {}

class BetBameBet extends BetGame {}

class BetGameBetSuccess extends BetGame {
  final BetSuccessResp resp;
  BetGameBetSuccess({required this.resp});
}

class BetGameFail extends BetGame {
  final ErrorResp? err;
  BetGameFail({this.err});
}
 