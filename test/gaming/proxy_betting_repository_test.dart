import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core/network/api_constants.dart';
import 'package:shwebo2d_v2/core/network/dio_client.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/game_repository.dart';

void main() {
  test(
    'parses client IDs, balances and commissions from the agent list',
    () async {
      final client = _RecordingClient();
      final agents = await GameRepository(dioClient: client).fetchAgents();

      expect(client.path, ApiConstants.agentList);
      final agent = agents.single;
      expect(agent.id, 3);
      expect(agent.commission2D, 2);
      expect(agent.commission3D, 3);
      expect(agent.canCover(2500), isTrue);
      expect(agent.canCover(2501), isFalse);
    },
  );

  test(
    'forwards agent on both bet endpoints and leaves it out of personal bets',
    () async {
      final client = _RecordingClient();
      final repository = GameRepository(dioClient: client);
      final bets = [BetModel(bet: '12', amount: 100, isSelected: false)];

      await repository.place2DBet(
        totalAmount: 100,
        list2D: bets,
        note: '',
        isMorning: true,
        agentId: 3,
      );
      expect(client.path, ApiConstants.bet2D);
      expect(client.body, containsPair('agent', 3));
      expect(client.body, containsPair('total_amount', 100));

      await repository.place3DBet(
        totalAmount: 100,
        list3D: bets,
        note: '',
        agentId: 3,
      );
      expect(client.path, ApiConstants.bet3D);
      expect(client.body, containsPair('agent', 3));

      await repository.place3DBet(totalAmount: 100, list3D: bets, note: '');
      expect(client.body, isNot(contains('agent')));
    },
  );
}

class _RecordingClient implements DioClient {
  String? path;
  Map<String, dynamic>? body;

  @override
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    this.path = path;
    return Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: {
        'code': '200',
        'data': [
          {
            'id': '3',
            'name': 'Client One',
            'gem': '2,500',
            'two_d_commession': '2',
            'three_d_commession': 3,
          },
          {'id': null, 'name': 'Invalid Client'},
        ],
      },
    );
  }

  @override
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    this.path = path;
    body = jsonDecode(data as String) as Map<String, dynamic>;
    return Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 201,
      data: {'code': 201},
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
