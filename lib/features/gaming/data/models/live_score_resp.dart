class LiveScoreResp {
  LiveScoreResp({this.code, this.message, this.liveData});

  dynamic code;
  String? message;
  LiveScoreData? liveData;

  factory LiveScoreResp.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return LiveScoreResp(
      code: json['code'],
      message: json['message'],
      liveData: data is Map
          ? LiveScoreData.fromJson(data)
          : LiveScoreData.empty(),
    );
  }
}

class LiveScoreData {
  LiveScoreData({
    this.last2D,
    this.last2DDate,
    this.last2DTime,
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
  String? last2D;
  DateTime? last2DDate;
  String? last2DTime;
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

  factory LiveScoreData.empty({DateTime? fallbackTime}) {
    final now = fallbackTime ?? DateTime.now();
    return LiveScoreData(
      last2D: '',
      last2DDate: now,
      last2DTime: '',
      last3D: '---',
      last3Ddate: now,
      next3Ddate: now,
      m2D: '--',
      mInternet: '--',
      mModern: '--',
      e2D: '--',
      eInternet: '--',
      eModern: '--',
      live: '--',
      liveSet: '------',
      liveValue: '------',
      status: '--',
      part: '--',
      lastUpdate: now,
    );
  }

  factory LiveScoreData.fromJson(Map<dynamic, dynamic> json) {
    final fallbackTime = DateTime.now();
    return LiveScoreData(
      last2D: _stringOrDefault(json['last_two_d'], ''),
      last2DDate: _dateTimeOrDefault(json['last_two_d_date'], fallbackTime),
      last2DTime: _stringOrDefault(json['last_two_d_time'], ''),
      last3D: _nonEmptyStringOrDefault(json['last_three_d'], '---'),
      last3Ddate: _dateTimeOrDefault(json['last_three_d_date'], fallbackTime),
      next3Ddate: _dateTimeOrDefault(json['next_three_d_date'], fallbackTime),
      m2D: _stringOrDefault(json['morning_two_d'], '--'),
      mInternet: _stringOrDefault(json['morning_internet'], '--'),
      mModern: _stringOrDefault(json['morning_modern'], '--'),
      e2D: _stringOrDefault(json['evening_two_d'], '--'),
      eInternet: _stringOrDefault(json['evening_internet'], '--'),
      eModern: _stringOrDefault(json['evening_modern'], '--'),
      live: _stringOrDefault(json['live'], '--'),
      liveSet: _stringOrDefault(json['live_set'], '----'),
      liveValue: _stringOrDefault(json['live_value'], '----'),
      status: _stringOrDefault(json['status'], null),
      part: _stringOrDefault(json['part'], null),
      lastUpdate: _dateTimeOrDefault(json['last_update'], fallbackTime),
    );
  }
}

DateTime _dateTimeOrDefault(dynamic value, DateTime fallbackTime) {
  final text = value?.toString();
  if (text == null || text.isEmpty) return fallbackTime;

  return DateTime.tryParse(text)?.toLocal() ?? fallbackTime;
}

String? _stringOrDefault(dynamic value, String? fallback) =>
    value == null ? fallback : value.toString();

String _nonEmptyStringOrDefault(dynamic value, String fallback) {
  final text = _stringOrDefault(value, fallback)!;
  return text.isEmpty ? fallback : text;
}
