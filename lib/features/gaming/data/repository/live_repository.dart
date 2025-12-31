import 'package:dio/dio.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/live_score_resp.dart';
import '../models/limitted_numbers_model.dart';

/// Repository that fetches limited/full numbers from the API. Supports
/// passing a [CancelToken] so requests can be cancelled when the UI is
/// disposed.
class LiveRepository {
  final DioClient dioClient;
  LiveRepository({required this.dioClient});

  Future<LimittedNumbersResp> fetchFullNumbers({
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await dioClient.get(
        ApiConstants.limittedNumber,
        cancelToken: cancelToken,
      );
      return LimittedNumbersResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<LiveScoreResp> live({CancelToken? cancelToken}) async {
    try {
      final response = await dioClient.get(
        ApiConstants.live,
        cancelToken: cancelToken,
      );
      return LiveScoreResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}
