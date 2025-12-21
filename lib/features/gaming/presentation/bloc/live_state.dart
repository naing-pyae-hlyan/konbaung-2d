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

class LiveLimittedLoadaing extends LiveState {
  LiveLimittedLoadaing(super.limitted);
}

class LiveLimittedLoaded extends LiveState {
  LiveLimittedLoaded(super.limitted);
}

class LiveLimittedFail extends LiveState {
  final ErrorResp? err;
  LiveLimittedFail(super.limitted, {this.err});
}
