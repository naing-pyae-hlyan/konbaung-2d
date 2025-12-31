import 'package:shwebo2d_v2/core/constants/data_const.dart';

class LiveScoreResp {
  LiveScoreResp({this.code, this.message, this.liveData});

  dynamic code;
  String? message;
  LiveScoreData? liveData;

  factory LiveScoreResp.fromJson(Map<String, dynamic> json) => LiveScoreResp(
    code: json['code'],
    message: json['message'],
    liveData: json['data'] == null
        ? tempLiveScoreResp()
        : LiveScoreData.fromJson(json['data']),
  );
}

class LiveScoreData {
  LiveScoreData({
    this.last3D,
    this.last3Ddate,
    this.next3Ddate,
    this.m2D,
    this.mInternet,
    this.mModern,
    this.e2D,
    this.eInternet,
    this.eModern,
    this.live,
    this.liveSet,
    this.liveValue,
    this.status,
    this.part,
    this.lastUpdate,
  });
  String? last3D;
  DateTime? last3Ddate;
  DateTime? next3Ddate;
  String? m2D;
  String? mInternet;
  String? mModern;
  String? e2D;
  String? eInternet;
  String? eModern;
  String? live;
  String? liveSet;
  String? liveValue;
  String? status;
  String? part;
  DateTime? lastUpdate;

  factory LiveScoreData.fromJson(Map<String, dynamic> json) => LiveScoreData(
    last3D: json["last_three_d"] == null || json['last_three_d'] == ''
        ? '---'
        : json["last_three_d"],
    last3Ddate:
        json["last_three_d_date"] == null ||
            DateTime.tryParse(json["last_three_d_date"]) == null
        ? DateTime.now().toLocal()
        : DateTime.parse(json["last_three_d_date"]).toLocal(),
    next3Ddate:
        json["next_three_d_date"] == null ||
            DateTime.tryParse(json["next_three_d_date"]) == null
        ? DateTime.now().toLocal()
        : DateTime.parse(json["next_three_d_date"]).toLocal(),
    m2D: json["morning_two_d"] ?? '--',
    mInternet: json["morning_internet"] ?? '--',
    mModern: json["morning_modern"] ?? '--',
    e2D: json["evening_two_d"] ?? '--',
    eInternet: json["evening_internet"] ?? '--',
    eModern: json["evening_modern"] ?? '--',
    live: json["live"] ?? '--',
    liveSet: json["live_set"] ?? '----',
    liveValue: json["live_value"] ?? '----',
    status: json["status"],
    part: json["part"],
    lastUpdate:
        json["last_update"] == null ||
            DateTime.tryParse(json["last_update"]) == null
        ? DateTime.now().toLocal()
        : DateTime.parse(json["last_update"]).toLocal(),
  );
}
