class ResultsResp {
  dynamic code;
  String? message;
  ResultsData? data;
  ResultsResp({this.code, this.message, this.data});

  factory ResultsResp.fromJson(Map<dynamic, dynamic> json) => ResultsResp(
    code: json['code'],
    message: json['message'],
    data: json['data'] == null ? null : ResultsData.fromJson(json['data']),
  );
}

class ResultsData {
  List<Result2D>? results2D;
  List<Result3D>? results3D;
  ResultsData({this.results2D, this.results3D});
  factory ResultsData.fromJson(Map<String, dynamic> json) => ResultsData(
    results2D: json['two'] == null
        ? []
        : List<Result2D>.from(json['two'].map((x) => Result2D.fromJson(x))),
    results3D: json['three'] == null
        ? []
        : List<Result3D>.from(json['three'].map((x) => Result3D.fromJson(x))),
  );
}

class Result2D {
  Result2D({this.date, this.morning, this.evening});

  DateTime? date;
  String? morning;
  String? evening;

  factory Result2D.fromJson(Map<String, dynamic> json) => Result2D(
    date: json["date"] == null || DateTime.tryParse(json['date']) == null
        ? DateTime.now().toLocal()
        : DateTime.parse(json["date"]).toLocal(),
    morning: json["morning"] ?? "--",
    evening: json["evening"] ?? "--",
  );
}

class Result3D {
  Result3D({this.date, this.number});

  DateTime? date;
  String? number;

  factory Result3D.fromJson(Map<String, dynamic> json) => Result3D(
    date: json["date"] == null || DateTime.tryParse(json['date']) == null
        ? DateTime.now().toLocal()
        : DateTime.parse(json["date"]).toLocal(),
    number: json["number"] ?? "---",
  );
}
