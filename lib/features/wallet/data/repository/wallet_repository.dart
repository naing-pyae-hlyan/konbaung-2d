import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shwebo2d_v2/core/_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/error_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/topup_request.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/transaction_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/wallet_payment_list_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_payment_list_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_request.dart';

enum PamyentAction {
  add("add"),
  update("update"),
  delete("delete");

  final String endPoint;
  const PamyentAction(this.endPoint);
}

// Parsing helpers to offload JSON decoding to a background isolate
TransactionResp _parseTransactionResp(dynamic json) =>
    TransactionResp.fromJson(json);
WalletTopupPaymentListResp _parseTopupPaymentListResp(dynamic json) =>
    WalletTopupPaymentListResp.fromJson(json);
WithdrawPaymentListResp _parseWithdrawPaymentListResp(dynamic json) =>
    WithdrawPaymentListResp.fromJson(json);
ErrorResp _parseErrorResp(dynamic json) => ErrorResp.fromJson(json);

class WalletRepository {
  final DioClient dioClient;
  WalletRepository({required this.dioClient});

  Future<TransactionResp> fetchTransaction() async {
    try {
      final response = await dioClient.post(
        ApiConstants.wallet,
        data: jsonEncode({"status": "view"}),
      );

      return await compute(_parseTransactionResp, response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<WalletTopupPaymentListResp> fetchTopupPayments() async {
    try {
      final response = await dioClient.post(
        ApiConstants.walletTopupPaymentList,
      );
      return await compute(_parseTopupPaymentListResp, response.data);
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
      return await compute(_parseWithdrawPaymentListResp, response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<ErrorResp> paymentActions({
    required PaymentMethod method,
    required PamyentAction actions,
  }) async {
    final Map<String, dynamic> body = {};
    String fullUrl = '';
    switch (actions) {
      case PamyentAction.add:
        body['type'] = method.type;
        body['phone'] = method.phone;
        body['username'] = method.username;
        fullUrl = ApiConstants.paymentMethodAdd;
        break;
      case PamyentAction.update:
        body['id'] = method.id;
        body['type'] = method.type;
        body['phone'] = method.phone;
        body['username'] = method.username;
        fullUrl = ApiConstants.paymentMethodUpdate;
        break;
      case PamyentAction.delete:
        body['id'] = method.id;
        fullUrl = ApiConstants.paymentMethodDelete;
        break;
    }
    body['password'] = method.password;

    try {
      final response = await dioClient.post(fullUrl, data: jsonEncode(body));
      return ErrorResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}
