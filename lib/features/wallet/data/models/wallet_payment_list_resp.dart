import 'package:shwebo2d_v2/features/auth/data/models/login_resp.dart';

class WalletTopupPaymentListResp {
  dynamic code;
  String? message;
  List<Payment> payments;
  WalletTopupPaymentListResp({this.code, this.message, required this.payments});

  factory WalletTopupPaymentListResp.fromJson(Map<String, dynamic> json) {
    return WalletTopupPaymentListResp(
      code: json['code'],
      message: json['message'],
      payments: json['data'] == null
          ? []
          : json['data']?['payments'] == null
          ? []
          : (json['data']['payments'] as List<dynamic>)
                .map((e) => Payment.fromJson(e))
                .toList(),
    );
  }
}
