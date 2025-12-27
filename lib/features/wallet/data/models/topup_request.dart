class TopupRequest {
  String? amount;
  String? phone;
  String? type;
  String? log;
  TopupRequest({
    required this.amount,
    required this.phone,
    required this.type,
    required this.log,
  });

  Map<String, dynamic> toJson() => {
    'status': 'add',
    'amount': amount,
    'phone': phone,
    'type': type,
    'log': log,
  };
}
