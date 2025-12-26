import 'package:shwebo2d_v2/features/_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/transaction_resp.dart';

abstract class WalletState {
  final List<TransactionData>? transactions;
  WalletState({this.transactions});
}

class WalletInitial extends WalletState {}

abstract class WalletHistoryState extends WalletState {
  WalletHistoryState({required super.transactions});
}

class WalletHistoryLoading extends WalletHistoryState {
  WalletHistoryLoading({super.transactions});
}

class WalletHistorySuccess extends WalletHistoryState {
  WalletHistorySuccess({required super.transactions});
}

class WalletHistoryFailed extends WalletHistoryState {
  final ErrorResp err;
  WalletHistoryFailed({required this.err, super.transactions});
}
