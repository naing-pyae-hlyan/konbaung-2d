 
class TransactionResp {
  dynamic code;
  String? message;
  List<TransactionData>? transactions;

  TransactionResp({this.code, this.message, this.transactions});

  factory TransactionResp.fromJson(Map<dynamic, dynamic> json) =>
      TransactionResp(
        code: json['code'],
        message: json['message'],
        transactions: json['data'] == null
            ? null
            : List<TransactionData>.from(
                json['data'].map((x) => TransactionData.fromJson(x)),
              ),
      );
}

class TransactionData {
  int? id;
  String? status;
  String? amount;
  String? paymentType;
  String? last6DigitLog;
  int? done;
  DateTime? date;
  TransactionData({
    this.id,
    this.status,
    this.amount,
    this.paymentType,
    this.last6DigitLog,
    this.done,
    this.date,
  });

  factory TransactionData.fromJson(Map<String, dynamic> json) =>
      TransactionData(
        id: json['id'],
        status: json['status'],
        amount: json['amount'],
        paymentType: json['type'],
        last6DigitLog: json['log'],
        done: json['done'],
        date: json['date'] == null || DateTime.tryParse(json['date']) == null
            ? DateTime.now().toLocal()
            : DateTime.parse(json['date']).toLocal(),
      );
}
