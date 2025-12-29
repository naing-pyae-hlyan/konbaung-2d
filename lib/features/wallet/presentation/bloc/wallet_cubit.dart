import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/topup_request.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_payment_list_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_request.dart';
import 'package:shwebo2d_v2/features/wallet/data/repository/wallet_repository.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';

class WalletCubit extends Cubit<WalletState> {
  final WalletRepository walletRepository;
  WalletCubit({required this.walletRepository}) : super(WalletInitial());

  Future<void> fetchTransaction() async {
    emit(WalletHistoryLoading());

    tryCatchApiCall(
      trY: () async {
        final resp = await walletRepository.fetchTransaction();
        emit(WalletHistorySuccess(transactions: resp.transactions ?? []));
      },
      catcH: (err) {
        emit(WalletHistoryFailed(err: err));
      },
    );
  }

  void customEmit(WalletState state) {
    emit(state);
  }

  Future<void> topup(TopupRequest request) async {
    emit(WalletTopupLoading());

    tryCatchApiCall(
      trY: () async {
        final resp = await walletRepository.topup(request);
        if (resp.code != 201) {
          emit(WalletTopupFail(err: resp));
          return;
        }
        emit(WalletTopupSuccess(resp));
      },
      catcH: (err) {
        emit(WalletTopupFail(err: err));
      },
    );
  }

  Future<void> withdraw(WithdrawRequest request) async {
    emit(WalletWithdrawLoading());

    tryCatchApiCall(
      trY: () async {
        final resp = await walletRepository.withdraw(request);
        if (resp.code != 201) {
          emit(WalletWithdrawFail(err: resp));
          return;
        }
        emit(WalletWithdrawSuccess(resp));
      },
      catcH: (err) {
        emit(WalletWithdrawFail(err: err));
      },
    );
  }

  Future<void> fetchWithdrawPayments() async {
    emit(WalletPaymentsLoading());

    tryCatchApiCall(
      trY: () async {
        final resp = await walletRepository.fetchWithdrawPayments();
        emit(WalletPaymentsSuccess(resp));
      },
      catcH: (err) {
        emit(WalletPaymentsFail(err));
      },
    );
  }

  Future<void> paymentActions({
    required PaymentMethod method,
    required PamyentAction actions,
    Function(ErrorResp)? onFailure,
    Function(ErrorResp)? onSuccess,
  }) async {
    final canEmit = onFailure == null && onSuccess == null;
    if (canEmit) emit(WalletPaymentActoinsLoading());
    tryCatchApiCall(
      trY: () async {
        final resp = await walletRepository.paymentActions(
          method: method,
          actions: actions,
        );

        if (resp.code != 201) {
          if (canEmit) {
            emit(WalletPaymentActionsFail(err: resp));
          } else {
            onFailure!(resp);
          }
          return;
        }
        if (canEmit) {
          emit(WalletPaymentActionsSuccess(success: resp));
        } else {
          onSuccess!(resp);
        }
      },
      catcH: (err) {
        if (canEmit) {
          emit(WalletPaymentActionsFail(err: err));
        } else {
          onFailure!(err);
        }
      },
    );
  }
}
