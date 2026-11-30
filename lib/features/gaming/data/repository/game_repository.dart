import 'dart:convert';

import 'package:quiver/collection.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_success_resp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';

import '../../../../core_exp.dart';

class GameRepository {
  final DioClient dioClient;
  GameRepository({required this.dioClient});

  // 1. Place 2D Bet API
  Future<BetSuccessResp> place2DBet({
    required int totalAmount,
    required List<BetModel> list2D,
    required String note,
    required bool isMorning,
    int? agentId,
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
      if (agentId != null) 'agent': agentId,
    };
    try {
      final response = await dioClient.post(
        ApiConstants.bet2D,
        data: jsonEncode(map),
      );
      return BetSuccessResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  // 1. Place 2D Bet API
  Future<BetSuccessResp> place3DBet({
    required int totalAmount,
    required List<BetModel> list3D,
    required String note,
    int? agentId,
  }) async {
    final Map<String, int> betMap = {};
    var multiMap = Multimap<String, int>();
    for (var element in list3D) {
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
      'bet': betMap,
      'total_amount': totalAmount,
      'note': note,
      if (agentId != null) 'agent': agentId,
    };
    try {
      final response = await dioClient.post(
        ApiConstants.bet3D,
        data: jsonEncode(map),
      );
      return BetSuccessResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<BetAgent>> fetchAgents() async {
    final response = await dioClient.get(ApiConstants.agentList);
    final payload = response.data;
    if (payload is! Map) {
      throw ErrorResp(message: 'Client စာရင်းကို ရယူ၍မရပါ။');
    }
    final code = int.tryParse('${payload['code']}') ?? response.statusCode;
    if (code != 200) {
      throw ErrorResp(code: code, message: payload['message']?.toString());
    }
    final records = payload['data'];
    if (records == null) return [];
    if (records is! List) {
      throw ErrorResp(message: 'Client စာရင်းကို ရယူ၍မရပါ။');
    }
    return records
        .whereType<Map>()
        .map(BetAgent.fromJson)
        .whereType<BetAgent>()
        .toList();
  }

  Future<dynamic> placeGameLog({required bool is2D, bool? isWeekly}) async {
    final map = <String, dynamic>{};
    if (isWeekly == true) {
      map["status"] = "weekly";
    }
    try {
      final response = await dioClient.get(
        is2D ? ApiConstants.log2D : ApiConstants.log3D,
        queryParameters: map,
      );
      return GameLogResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}
