import 'package:shwebo2d_v2/features/_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/transaction_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_payment_list_resp.dart';

abstract class WalletState {
  final List<TransactionData>? transactions;
  WalletState({this.transactions});
}

class WalletInitial extends WalletState {}

class WalletSateReset extends WalletState {}


// 1. Topup
abstract class WalletTopupState extends WalletState {}

class WalletTopupReset extends WalletTopupState {}

class WalletTopupLoading extends WalletTopupState {}

class WalletTopupSuccess extends WalletTopupState {
  final ErrorResp success;
  WalletTopupSuccess(this.success);
}

class WalletTopupFail extends WalletTopupState {
  final ErrorResp err;
  WalletTopupFail({required this.err});
}

// 2. Withdraw
abstract class WalletWithdrawState extends WalletState {}

class WalletWithdrawReset extends WalletWithdrawState {}

class WalletWithdrawLoading extends WalletWithdrawState {}

class WalletWithdrawFail extends WalletWithdrawState {
  final ErrorResp err;
  WalletWithdrawFail({required this.err});
}

class WalletWithdrawSuccess extends WalletWithdrawState {
  final ErrorResp success;
  WalletWithdrawSuccess(this.success);
}

// 3. Withdraw PaymentList
abstract class WalletWithdrawPaymentsState extends WalletState {}

class WalletWithdrawPaymentsLoading extends WalletWithdrawPaymentsState {}

class WalletWithdrawPaymentsFail extends WalletWithdrawPaymentsState {
  final ErrorResp err;
  WalletWithdrawPaymentsFail(this.err);
}

class WalletWithdrawPaymentsSuccess extends WalletWithdrawPaymentsState {
  final WithdrawPaymentListResp resp;
  WalletWithdrawPaymentsSuccess(this.resp);
}

// 4. TransactionHistory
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

// 5. PaymentActions
abstract class WalletPaymentActoinsState extends WalletState {}

class WalletPaymentActoinsLoading extends WalletPaymentActoinsState {}

class WalletPaymentActionsFail extends WalletPaymentActoinsState {
  final ErrorResp err;
  WalletPaymentActionsFail({required this.err});
}

class WalletPaymentActionsSuccess extends WalletPaymentActoinsState {
  final ErrorResp success;
  WalletPaymentActionsSuccess({required this.success});
}
