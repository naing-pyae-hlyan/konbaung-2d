import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core/network/dio_client.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/game_repository.dart'
    show GameRepository;
import 'package:shwebo2d_v2/features/gaming/utils/bet_history_totals.dart';

import 'fixtures/dummy_game_logs.dart' as fixtures;

void main() {
  test(
    'loads and parses daily, weekly and 3D logs from their API paths',
    () async {
      final client = _LogClient();
      final repository = GameRepository(dioClient: client);
      final daily2D = await repository.placeGameLog(is2D: true) as GameLogResp;
      final weekly2D =
          await repository.placeGameLog(is2D: true, isWeekly: true)
              as GameLogResp;
      final daily3D = await repository.placeGameLog(is2D: false) as GameLogResp;

      expect(client.paths, ['/log-2', '/log-2', '/log-3']);
      expect(client.queries, [
        {},
        {'status': 'weekly'},
        {},
      ]);

      final morning2D = daily2D.data!.first.morningList.single;
      expect(morning2D.logs.last.number, '09');
      final weekly = BetHistoryTotals.forGroup(
        weekly2D.data!.single,
        multiplier: 85,
        reverseMultiplier: 10,
        is3D: false,
      );
      expect(weekly.stake, 6500);
      expect(weekly.commission, 450);
      expect(weekly.charge, 6050);
      expect(weekly.net, 78950);

      final draw = daily3D.data!.single;
      expect(draw.groupBetsByDate(), hasLength(2));
      expect(draw.morningList.first.logs.first.number, '064');
      final totals3D = BetHistoryTotals.forGroup(
        draw,
        multiplier: 600,
        reverseMultiplier: 10,
        is3D: true,
      );
      expect(totals3D.commission, 225);
      expect(totals3D.charge, 2275);
      expect(totals3D.payout, 606000);
      expect(totals3D.net, 603725);
    },
  );

  test(
    'prefers a recorded charge and handles old records without a charge',
    () {
      BetHistoryTotals totalsFor(Map<String, dynamic> fields) =>
          BetHistoryTotals.forLog(
            GameLogDataModel.fromJson({
              'total_bet_amount': 1500,
              'commession': 150,
              ...fields,
            }),
            multiplier: 85,
            reverseMultiplier: 85,
          );

      expect(totalsFor({'total_amount': 1400}).net, -1400);
      expect(totalsFor({'total_amount': 0}).net, 0);
      expect(totalsFor({}).net, -1350);
    },
  );
}

class _LogClient implements DioClient {
  final paths = <String>[];
  final queries = <Map<String, dynamic>>[];

  @override
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    paths.add(path);
    queries.add(queryParameters ?? {});
    return Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: fixtures.dummyGameLogResponse(
        is2D: path == '/log-2',
        isWeekly: queryParameters?['status'] == 'weekly',
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
