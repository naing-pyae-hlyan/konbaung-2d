import 'package:shwebo2d_v2/features/auth/data/models/error_resp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/limitted_numbers_model.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/live_score_resp.dart';

abstract class LiveState {}

class LiveInitial extends LiveState {}

class LiveLoadaing extends LiveState {}

// 1. Live 2D 3D
abstract class LiveScoreState extends LiveState {}

class LiveScoreLoading extends LiveScoreState {}

class LiveScoreFail extends LiveScoreState {
  final ErrorResp err;
  LiveScoreFail(this.err);
}

class LiveScoreLoaded extends LiveScoreState {
  final LiveScoreResp success;
  LiveScoreLoaded(this.success);
}

// 2. Live Aimated widget
abstract class LiveAnimateState extends LiveState {}

class LiveAnimateStart extends LiveAnimateState {}

class LiveAnimateStop extends LiveAnimateState {}

// 3. Live Limitted Numbers
abstract class LiveLimittedState extends LiveState {}

class LiveLimittedLoadaing extends LiveLimittedState {}

class LiveLimittedLoaded extends LiveLimittedState {
  LimittedNumbersData limitted;
  LiveLimittedLoaded(this.limitted);
}

class LiveLimittedFail extends LiveLimittedState {
  final ErrorResp? err;
  LiveLimittedFail({this.err});
}
