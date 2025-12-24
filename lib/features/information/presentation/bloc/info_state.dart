import 'package:shwebo2d_v2/features/auth/data/models/error_resp.dart';
import 'package:shwebo2d_v2/features/information/data/models/noti_resp.dart';

abstract class InfoState {
  final List<NotiData>? notiList;
  InfoState({this.notiList});
}

class InfoStateInit extends InfoState {}

// 1. Notification
abstract class InfoNotiState extends InfoState {
  InfoNotiState({required super.notiList});
}

class InfoNotiLoading extends InfoNotiState {
  InfoNotiLoading({super.notiList});
}

class InfoNotiLoaded extends InfoNotiState {
  InfoNotiLoaded({required super.notiList});
}

class InfoNotiFailed extends InfoNotiState {
  final ErrorResp err;
  InfoNotiFailed({required this.err, super.notiList});
}
