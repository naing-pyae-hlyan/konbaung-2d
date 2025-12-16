class ProfileResp {
  ProfileResp({this.code, this.message, this.data});

  dynamic code;
  String? message;
  ProfileData? data;

  factory ProfileResp.fromJson(Map<dynamic, dynamic> json) => ProfileResp(
    code: json["code"] == null ? null : json['code'],
    message: json["message"] == null ? null : json['message'],
    data: json['data'] == null ? null : ProfileData.fromJson(json["data"]),
  );
}

class ProfileData {
  ProfileData({
    this.name,
    this.phone,
    this.gem,
    this.profileUrl,
    this.limittedText2D,
    this.limittedText3D,
    this.status2D = true,
    this.status3D = true,
  });

  String? name;
  String? phone;
  String? gem;
  String? profileUrl;
  String? limittedText2D;
  String? limittedText3D;
  bool status2D;
  bool status3D;

  factory ProfileData.fromJson(Map<String, dynamic> json) => ProfileData(
    name: json["name"] ?? '',
    phone: json["phone"],
    gem: json["gem"] ?? '***',
    profileUrl: json['profile_url'],
    limittedText2D: json['notify2'],
    limittedText3D: json['notify3'],
    status2D: json['2d_status'].toString() == '1',
    status3D: json['3d_status'].toString() == '1',
  );
}
