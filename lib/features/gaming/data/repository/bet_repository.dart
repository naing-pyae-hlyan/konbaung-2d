import 'dart:convert';

import 'package:quiver/collection.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_success_resp.dart';

import '../../../../core_exp.dart';

class BetRepository {
  final DioClient dioClient;
  BetRepository({required this.dioClient});

  // 1. Place 2D Bet API
  Future<BetSuccessResp> place2DBet({
    required int totalAmount,
    required List<BetModel> list2D,
    required String note,
    required bool isMorning,
  }) async {
    final Map<String, int> betMap = {};
    var multiMap = Multimap<String, int>();
    for (var element in list2D) {
      multiMap.add(element.bet!, element.amount!);
    }

    multiMap.asMap().forEach((key, value) {
      int sum = 0;
      for (var element in value) {
        sum += element;
      }
      betMap[key] = sum;
    });

    final Map<String, dynamic> map = {
      'status': isMorning ? 'Morning' : 'Evening',
      'bet': betMap,
      'total_amount': totalAmount,
      'note': note,
    };
    try {
      final response = await dioClient.post(
        ApiConstants.bet2D,
        data: jsonEncode(map),
      );
      final responseData = response.data;
      final betResp = BetSuccessResp.fromJson(responseData);
      return betResp;
    } catch (e) {
      rethrow;
    }
  }
}
