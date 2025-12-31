import 'dart:async';
import 'package:dio/dio.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/limitted_numbers_model.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/live_repository.dart';

import 'package:shwebo2d_v2/features/gaming/presentation/bloc/live_state.dart';

class LiveCubit extends Cubit<LiveState> {
  final LiveRepository liveRepository;
  Timer? _timer;
  CancelToken? _cancelToken;

  LiveCubit({required this.liveRepository}) : super(LiveInitial());

  void fetchFullNumbers() {
    _fetchFullNumbers();
    _timer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _fetchFullNumbers(notify: false),
    );
  }

  Future<void> _fetchFullNumbers({bool notify = true}) async {
    if (notify) {
      emit(LiveLimittedLoadaing());
    }

    // Cancel any ongoing request before starting a new one
    if (_cancelToken != null && !_cancelToken!.isCancelled) {
      _cancelToken!.cancel("cancelled_by_new_request");
    }
    _cancelToken = CancelToken();

    tryCatchApiCall(
      trY: () async {
        final resp = await liveRepository.fetchFullNumbers(
          cancelToken: _cancelToken,
        );
        final LimittedNumbersData data = resp.data ?? tempLimittedNumbersData;
        emit(LiveLimittedLoaded(data));
      },
      catcH: (e) {
        // If cancellation was requested, do not emit error state
        if (_cancelToken?.isCancelled ?? false) {
          return;
        }
        emit(LiveLimittedFail(err: e));
      },
    );
  }

  void stopPolling() {
    _timer?.cancel();
    if (_cancelToken != null && !_cancelToken!.isCancelled) {
      _cancelToken!.cancel("stopped");
      _cancelToken = null;
    }
  }

  void fetchLive() {
    live(animate: true);

    _timer = Timer.periodic(const Duration(milliseconds: 2500), (_) {
      live(animate: true);
    });
    if (!UiUxUtils.liveIsAlive()) {
      emit(LiveAnimateStop());
      _timer?.cancel();
    }
  }

  Future<void> live({bool animate = false}) async {
    if (animate) {
      emit(LiveAnimateStart());
    }
    emit(LiveScoreLoading());
    tryCatchApiCall(
      trY: () async {
        final resp = await liveRepository.live(cancelToken: _cancelToken);

        emit(LiveScoreLoaded(resp));
      },
      catcH: (err) {
        emit(LiveScoreFail(err));
      },
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    if (_cancelToken != null && !_cancelToken!.isCancelled) {
      _cancelToken!.cancel("disposed");
    }
    return super.close();
  }
}
