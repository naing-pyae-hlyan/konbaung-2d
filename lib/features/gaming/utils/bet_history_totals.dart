import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';

class BetHistoryTotals {
  const BetHistoryTotals({
    required this.stake,
    required this.commission,
    required this.charge,
    required this.payout,
  });

  final int stake;
  final int commission;
  final int charge;
  final int payout;

  int get net => payout - charge;

  factory BetHistoryTotals.forLog(
    GameLogDataModel log, {
    required int multiplier,
    required int reverseMultiplier,
  }) {
    final stake =
        log.totalBetAmount ??
        log.logs.fold<int>(0, (total, bet) => total + (bet.amount ?? 0));
    final commission = log.commession ?? 0;
    return BetHistoryTotals(
      stake: stake,
      commission: commission,
      charge: log.totalAmount ?? stake - commission,
      payout:
          _winningStake(log.logs) * multiplier +
          _winningStake(log.logs, reversed: true) * reverseMultiplier,
    );
  }

  factory BetHistoryTotals.forGroup(
    GameData group, {
    required int multiplier,
    required int reverseMultiplier,
    required bool is3D,
  }) {
    final morning = _sumLogs(group.morningList, multiplier, reverseMultiplier);
    final evening = _sumLogs(group.eveningList, multiplier, reverseMultiplier);
    final morningStake = group.mBetAmount ?? morning.stake;
    final eveningStake = group.eBetAmount ?? evening.stake;
    final morningCommission = group.mCommession ?? morning.commission;
    final eveningCommission = group.eCommession ?? evening.commission;
    final morningPayout = is3D
        ? ((group.mWin ??
                      _winningStake(
                        group.morningList.expand((log) => log.logs),
                      )) *
                  multiplier) +
              ((group.mWinR ??
                      _winningStake(
                        group.morningList.expand((log) => log.logs),
                        reversed: true,
                      )) *
                  reverseMultiplier)
        : group.mWin == null
        ? morning.payout
        : group.mWin! * multiplier;
    final eveningPayout = group.eWin == null
        ? evening.payout
        : group.eWin! * multiplier;
    return BetHistoryTotals(
      stake: morningStake + eveningStake,
      commission: morningCommission + eveningCommission,
      charge:
          (group.mCharge ??
              (group.mBetAmount != null || group.mCommession != null
                  ? morningStake - morningCommission
                  : morning.charge)) +
          (group.eCharge ??
              (group.eBetAmount != null || group.eCommession != null
                  ? eveningStake - eveningCommission
                  : evening.charge)),
      payout: morningPayout + eveningPayout,
    );
  }

  static BetHistoryTotals _sumLogs(
    Iterable<GameLogDataModel> logs,
    int multiplier,
    int reverseMultiplier,
  ) {
    var stake = 0;
    var commission = 0;
    var charge = 0;
    var payout = 0;
    for (final log in logs) {
      final amounts = BetHistoryTotals.forLog(
        log,
        multiplier: multiplier,
        reverseMultiplier: reverseMultiplier,
      );
      stake += amounts.stake;
      commission += amounts.commission;
      charge += amounts.charge;
      payout += amounts.payout;
    }
    return BetHistoryTotals(
      stake: stake,
      commission: commission,
      charge: charge,
      payout: payout,
    );
  }

  static int _winningStake(
    Iterable<GameBetModel> bets, {
    bool reversed = false,
  }) => bets
      .where((bet) => reversed ? bet.p != 1 && bet.r == 1 : bet.p == 1)
      .fold(0, (total, bet) => total + (bet.amount ?? 0));
}
