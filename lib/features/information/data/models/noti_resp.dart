class NotiResp {
  dynamic code;
  String? messgae;
  List<NotiData>? notiData;

  NotiResp({this.code, this.messgae, this.notiData});

  factory NotiResp.fromJson(Map<dynamic, dynamic> json) => NotiResp(
    code: json['code'],
    messgae: json['message'],
    notiData: json['data'] == null
        ? []
        : List<NotiData>.from(json['data'].map((x) => NotiData.fromJson(x))),
  );
}

class NotiData {
  int? id;
  String? title;
  String? body;
  int? status;
  DateTime? createdAt;

  /// its mean read unread
  NotiData({this.id, this.title, this.body, this.status, this.createdAt});

  factory NotiData.fromJson(Map<String, dynamic> json) => NotiData(
    id: json['id'],
    title: json['title'],
    body: json['body'],
    status: json['status'],
    createdAt: json['created'] == null
        ? null
        : DateTime.tryParse(json['created']) == null
        ? null
        : DateTime.parse(json["created"]).toLocal(),
  );
}
