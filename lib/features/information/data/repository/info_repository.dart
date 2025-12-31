import 'package:shwebo2d_v2/core/_exp.dart';
import 'package:shwebo2d_v2/features/information/data/models/noti_resp.dart';
import 'package:shwebo2d_v2/features/information/data/models/results_resp.dart';
import 'package:shwebo2d_v2/features/information/data/models/winners_resp.dart';

class InfoRepository {
  final DioClient dioClient;
  InfoRepository({required this.dioClient});

  Future<NotiResp> fetchNoti() async {
    try {
      final response = await dioClient.get(ApiConstants.notification);
      return NotiResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<WinnersResp> fetchWinners() async {
    try {
      final response = await dioClient.get(ApiConstants.winner);
      return WinnersResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<ResultsResp> fetchResults() async {
    try {
      final response = await dioClient.get(ApiConstants.result);
      return ResultsResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}
