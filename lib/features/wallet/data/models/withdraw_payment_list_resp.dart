 
class WithdrawPaymentListResp {
  dynamic code;
  String? message;
  int limit;
  bool deleteAccess;
  bool updateAccess;
  List<PaymentMethod>? paymentList;
  WithdrawPaymentListResp({
    this.code,
    this.message,
    this.limit = 1,
    this.deleteAccess = false,
    this.updateAccess = false,
    this.paymentList,
  });

  factory WithdrawPaymentListResp.fromJson(Map<dynamic, dynamic> json) =>
      WithdrawPaymentListResp(
        code: json['code'],
        message: json['message'],
        limit: json['limit'] ?? 1,
        deleteAccess: json['delete_access'].toString() == '1',
        updateAccess: json['update_access'].toString() == '1',
        paymentList: json['data'] == null
            ? []
            : List<PaymentMethod>.from(
                json['data'].map((x) => PaymentMethod.fromJson(x)),
              ),
      );
}

class PaymentMethod {
  int? id;
  int? agents;
  String? type;
  String? phone;
  String? username;
  DateTime? created;
  DateTime? updated;
  String? password;
  bool? approved;
  PaymentMethod({
    this.id,
    this.agents,
    this.type,
    this.phone,
    this.username,
    this.created,
    this.updated,
    this.password,
    this.approved,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) => PaymentMethod(
    id: json['id'],
    agents: json['agents'],
    type: json['type'] ?? '',
    phone: json['phone'] ?? '',
    username: json['username'] ?? '',
    created: DateTime.tryParse(json['created'] ?? '') == null
        ? null
        : DateTime.parse(json['created']).toLocal(),
    updated: DateTime.tryParse(json['updated'] ?? '') == null
        ? null
        : DateTime.parse(json['updated']).toLocal(),
    approved: json['status'].toString() == '1',
  );
}
