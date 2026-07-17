import 'dart:async';
import 'package:dio/dio.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/limitted_numbers_model.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/live_score_resp.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/live_repository.dart';

import 'package:shwebo2d_v2/features/gaming/presentation/bloc/live_state.dart';

class LiveCubit extends Cubit<LiveState> {
  final LiveRepository liveRepository;
  Timer? _timer;
  CancelToken? _cancelToken;

  /// Shared in-flight `live()` request so concurrent callers coalesce.
  Future<void>? _inFlightLive;

  /// Session last successful live score for stale-while-revalidate UI.
  LiveScoreData? _lastKnownLiveScore;

  LiveCubit({required this.liveRepository}) : super(LiveInitial());

  LiveScoreData? get lastKnownLiveScore => _lastKnownLiveScore;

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

    await tryCatchApiCall(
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
    // Prevent duplicate timers
    _timer?.cancel();

    // Trigger immediate fetch
    live(animate: true);

    // If live feature is disabled, stop animating and do not start periodic polling
    if (!UiUxUtils.liveIsAlive()) {
      emit(LiveAnimateStop());
      return;
    }

    _timer = Timer.periodic(const Duration(milliseconds: 2500), (_) {
      live(animate: true);
      // Stop polling if live becomes inactive
      if (!UiUxUtils.liveIsAlive()) {
        emit(LiveAnimateStop());
        _timer?.cancel();
      }
    });
  }

  Future<void> live({bool animate = false}) async {
    // Emit animate start for the UI when requested, otherwise show loading
    if (animate) {
      emit(LiveAnimateStart());
    } else {
      emit(LiveScoreLoading());
    }

    final inFlight = _inFlightLive;
    if (inFlight != null) {
      return inFlight;
    }

    final request = _performLive();
    _inFlightLive = request;
    request.whenComplete(() {
      if (identical(_inFlightLive, request)) {
        _inFlightLive = null;
      }
    });
    return request;
  }

  Future<void> _performLive() async {
    // Cancel previous request and use a fresh CancelToken for this call
    if (_cancelToken != null && !_cancelToken!.isCancelled) {
      _cancelToken!.cancel("cancelled_by_new_request");
    }
    _cancelToken = CancelToken();
    final currentCancel = _cancelToken;

    await tryCatchApiCall(
      trY: () async {
        final resp = await liveRepository.live(cancelToken: currentCancel);
        // If the request was cancelled, do not emit success
        if (currentCancel?.isCancelled ?? false) return;
        final data = resp.liveData;
        if (data != null) {
          _lastKnownLiveScore = data;
        }
        emit(LiveScoreLoaded(resp));
      },
      catcH: (err) {
        // Ignore cancellation errors; keep last-known on fail
        if (currentCancel?.isCancelled ?? false) return;
        emit(LiveScoreFail(err));
      },
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    if (_cancelToken != null && !_cancelToken!.isCancelled) {
      _cancelToken!.cancel("disposed");
      _cancelToken = null;
    }
    return super.close();
  }
}
