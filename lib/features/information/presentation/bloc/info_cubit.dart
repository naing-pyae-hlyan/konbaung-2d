import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/data/models/noti_resp.dart';
import 'package:shwebo2d_v2/features/information/data/repository/info_repository.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_state.dart';

class InfoCubit extends Cubit<InfoState> {
  InfoRepository infoRepository;
  InfoCubit({required this.infoRepository}) : super(InfoStateInit());

  Future<void> fetchNoti() async {
    emit(InfoNotiLoading());

    tryCatchApiCall(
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
}
