import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_success_resp.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/bet_repository.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_game_state.dart';

import '../../../../core_exp.dart';

class BetCubit extends Cubit<BetState> {
  final BetRepository betRepository;
  BetCubit({required this.betRepository}) : super(BetInitial());

  Future<void> place2DBet({
    required int totalAmount,
    required List<BetModel> list2D,
    required String note,
    required bool isMorning,
  }) async {
    emit(BetGameLoading());
    await tryCatchApiCall(
      trY: () async {
        final BetSuccessResp resp = await betRepository.place2DBet(
          totalAmount: totalAmount,
          list2D: list2D,
          note: note,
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
  }) async {
    emit(BetGameLoading());

    await tryCatchApiCall(
      trY: () async {
        final BetSuccessResp resp = await betRepository.place3DBet(
          totalAmount: totalAmount,
          list3D: list3D,
          note: note,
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
}
