import 'dart:convert';

import 'package:shwebo2d_v2/core/_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/transaction_resp.dart';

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
}
