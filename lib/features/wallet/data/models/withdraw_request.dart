class WithdrawRequest {
  String? status;
  int? id;
  String? amount;
  String? password;
  WithdrawRequest({
    required this.id,
    required this.amount,
    required this.password,
    this.status,
  });

  Map<String, dynamic> toJson() => {
    "status": "minus",
    "id": id,
    "amount": amount,
    "password": password,
  };
}
