import 'package:shwebo2d_v2/features/auth/data/models/error_resp.dart';
import 'package:shwebo2d_v2/features/information/data/models/noti_resp.dart';
import 'package:shwebo2d_v2/features/information/data/models/results_resp.dart';
import 'package:shwebo2d_v2/features/information/data/models/winners_resp.dart';

abstract class InfoState {}

class InfoStateInit extends InfoState {}

// 1. Notification
abstract class InfoNotiState extends InfoState {}

class InfoNotiLoading extends InfoNotiState {}

class InfoNotiLoaded extends InfoNotiState {
  final List<NotiData>? notiList;
  InfoNotiLoaded({required this.notiList});
}

class InfoNotiFailed extends InfoNotiState {
  final ErrorResp err;
  InfoNotiFailed({required this.err});
}

// 2. Winners
abstract class InfoWinnersState extends InfoState {}

class InfoWinnersLoading extends InfoWinnersState {}

class InfoWinnersFail extends InfoWinnersState {
  final ErrorResp err;
  InfoWinnersFail({required this.err});
}

class InfoWinnersLoaded extends InfoWinnersState {
  final WinnersResp resp;
  InfoWinnersLoaded({required this.resp});
}

// 3. Results
abstract class InfoResultsState extends InfoState {}

class InfoResultsLoading extends InfoResultsState {}

class InfoResultsFail extends InfoResultsState {
  final ErrorResp err;
  InfoResultsFail({required this.err});
}

class InfoResultsLoaded extends InfoResultsState {
  final ResultsResp resp;
  InfoResultsLoaded({required this.resp});
}
