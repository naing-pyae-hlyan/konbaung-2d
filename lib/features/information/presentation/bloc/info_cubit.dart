import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/data/models/noti_resp.dart';
import 'package:shwebo2d_v2/features/information/data/repository/info_repository.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_state.dart';

class InfoCubit extends Cubit<InfoState> {
  InfoRepository infoRepository;
  InfoCubit({required this.infoRepository}) : super(InfoStateInit());

  Future<void> fetchNoti() async {
    emit(InfoNotiLoading());

    await tryCatchApiCall(
      trY: () async {
        final resp = await infoRepository.fetchNoti();
        final List<NotiData> notis = resp.notiData ?? [];
        emit(InfoNotiLoaded(notiList: notis));
      },
      catcH: (err) {
        emit(InfoNotiFailed(err: err));
      },
    );
  }

  Future<void> fetchWinners() async {
    emit(InfoWinnersLoading());
    await tryCatchApiCall(
      trY: () async {
        final resp = await infoRepository.fetchWinners();
        emit(InfoWinnersLoaded(resp: resp));
      },
      catcH: (err) {
        emit(InfoWinnersFail(err: err));
      },
    );
  }

  Future<void> fetchResults() async {
    emit(InfoResultsLoading());
    await tryCatchApiCall(
      trY: () async {
        final resp = await infoRepository.fetchResults();
        emit(InfoResultsLoaded(resp: resp));
      },
      catcH: (err) {
        emit(InfoResultsFail(err: err));
      },
    );
  }
}
