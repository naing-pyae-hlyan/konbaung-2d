import 'package:shwebo2d_v2/core_exp.dart';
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
}
