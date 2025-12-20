class BetSuccessResp {
  dynamic code;
  String? message;
  String? unavailableNumbers;
  BetRecord? record;
  BetSuccessResp({
    this.code,
    this.message,
    this.unavailableNumbers,
    this.record,
  });
  factory BetSuccessResp.fromJson(Map<dynamic, dynamic> json) => BetSuccessResp(
    code: json['code'],
    message: json['message'],
    unavailableNumbers: json['unavailable'],
    record: json['record'] == null ? null : BetRecord.fromJson(json['record']),
  );
}

class BetRecord {
  String? status;
  int? totalAmount;
  String? note;
  Map<String, String>? bet;
  BetRecord({this.status, this.totalAmount, this.note, this.bet});

  factory BetRecord.fromJson(Map<String, dynamic> json) => BetRecord(
    status: json['status'],
    totalAmount: json['total_amount'] ?? 0,
    note: json['note'],
    bet: json['bet'] == null
        ? null
        : Map.from(
            json['bet'],
          ).map((k, v) => MapEntry<String, String>(k, v.toString())),
  );
}
