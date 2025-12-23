import 'package:shwebo2d_v2/features/_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_success_resp.dart';

abstract class GameState {}

class GameInitial extends GameState {}

// 1. 2D, 3D
abstract class BetGame extends GameState {}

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
