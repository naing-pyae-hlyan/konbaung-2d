import 'package:shwebo2d_v2/features/auth/data/models/error_resp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/limitted_numbers_model.dart';

abstract class LiveState {
  final LimittedNumbersData limitted;
  LiveState(this.limitted);
}

class LiveInitial extends LiveState {
  LiveInitial(super.limitted);
}

class LiveLoadaing extends LiveState {
  LiveLoadaing(super.limitted);
}

// 1. Live Limitted Numbers
abstract class LiveLimittedState extends LiveState {
  LiveLimittedState(super.limitted);

}
class LiveLimittedLoadaing extends LiveLimittedState {
  LiveLimittedLoadaing(super.limitted);
}

class LiveLimittedLoaded extends LiveLimittedState {
  LiveLimittedLoaded(super.limitted);
}

class LiveLimittedFail extends LiveLimittedState {
  final ErrorResp? err;
  LiveLimittedFail(super.limitted, {this.err});
}
