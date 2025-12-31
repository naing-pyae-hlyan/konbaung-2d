class WinnersResp {
  dynamic code;
  String? message;
  WinnersData? data;
  WinnersResp({this.code, this.message, this.data});

  factory WinnersResp.fromJson(Map<dynamic, dynamic> json) => WinnersResp(
    code: json["code"],
    message: json["message"],
    data: json["data"] == null ? null : WinnersData.fromJson(json["data"]),
  );
}

class WinnersData {
  List<WinnerData>? winner2D;
  List<WinnerData>? winner3D;

  WinnersData({this.winner2D, this.winner3D});
  factory WinnersData.fromJson(Map<String, dynamic> json) => WinnersData(
    winner2D: json['two'] == null
        ? []
        : List<WinnerData>.from(json['two'].map((x) => WinnerData.fromJson(x))),
    winner3D: json['three'] == null
        ? []
        : List<WinnerData>.from(
            json['three'].map((x) => WinnerData.fromJson(x)),
          ),
  );
}

class WinnerData {
  String? profileUrl;
  String? phone;
  int? amount;
  String? result;
  WinnerData({this.profileUrl, this.phone, this.amount, this.result});

  factory WinnerData.fromJson(Map<String, dynamic> json) => WinnerData(
    profileUrl: json['profile_url'],
    phone: json["phone"],
    amount: json["amount"],
    result: json["result"],
  );
}
