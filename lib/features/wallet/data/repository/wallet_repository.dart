import 'dart:convert';

import 'package:shwebo2d_v2/core/_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/error_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/topup_request.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/transaction_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_payment_list_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_request.dart';

class WalletRepository {
  final DioClient dioClient;
  WalletRepository({required this.dioClient});

  Future<TransactionResp> fetchTransaction() async {
    try {
      final response = await dioClient.post(
        ApiConstants.wallet,
        data: jsonEncode({"status": "view"}),
      );

      return TransactionResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<ErrorResp> topup(TopupRequest request) async {
    try {
      final response = await dioClient.post(
        ApiConstants.wallet,
        data: jsonEncode(request.toJson()),
      );
      return ErrorResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<ErrorResp> withdraw(WithdrawRequest request) async {
    try {
      final response = await dioClient.post(
        ApiConstants.wallet,
        data: jsonEncode(request.toJson()),
      );
      return ErrorResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<WithdrawPaymentListResp> fetchWithdrawPayments() async {
    try {
      final response = await dioClient.post(ApiConstants.paymentMethodList);
      return WithdrawPaymentListResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}
