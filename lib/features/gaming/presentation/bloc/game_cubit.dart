import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_success_resp.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/game_repository.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/game_state.dart';

import '../../../../core_exp.dart';

class GameCubit extends Cubit<GameState> {
  final GameRepository betRepository;
  GameCubit({required this.betRepository}) : super(GameInitial());

  Future<void> place2DBet({
    required int totalAmount,
    required List<BetModel> list2D,
    required String note,
    required bool isMorning,
    int? agentId,
  }) async {
    emit(BetGameLoading());
    await tryCatchApiCall(
      trY: () async {
        final BetSuccessResp resp = await betRepository.place2DBet(
          totalAmount: totalAmount,
          list2D: list2D,
          note: note,
          agentId: agentId,
          isMorning: isMorning,
        );

        if (resp.code != 201) {
          emit(
            BetGameFail(
              err: ErrorResp(code: resp.code, message: resp.message),
            ),
          );
          return;
        }
        emit(BetGameBetSuccess(resp: resp));
      },
      catcH: (ErrorResp e) {
        emit(BetGameFail(err: e));
      },
    );
  }

  Future<void> place3DBet({
    required int totalAmount,
    required List<BetModel> list3D,
    required String note,
    int? agentId,
  }) async {
    emit(BetGameLoading());

    await tryCatchApiCall(
      trY: () async {
        final BetSuccessResp resp = await betRepository.place3DBet(
          totalAmount: totalAmount,
          list3D: list3D,
          note: note,
          agentId: agentId,
        );

        if (resp.code != 201) {
          emit(
            BetGameFail(
              err: ErrorResp(code: resp.code, message: resp.message),
            ),
          );
          return;
        }
        emit(BetGameBetSuccess(resp: resp));
      },
      catcH: (ErrorResp e) {
        emit(BetGameFail(err: e));
      },
    );
  }

  Future<dynamic> placeGameLog({required bool is2D, bool? isWeekly}) async {
    dynamic result;
    await tryCatchApiCall(
      trY: () async {
        result = await betRepository.placeGameLog(
          is2D: is2D,
          isWeekly: isWeekly,
        );
      },
      catcH: (ErrorResp e) {
        result = e;
      },
    );
    return result;
  }
}
