class CommissionUtils {
  const CommissionUtils._();

  /// Resolves the active commission percentage (`cor`).
  ///
  /// When Admin/Agent on-behalf betting is added in the next phase, pass
  /// [agentCor] (`agentData?.commession2D` or `agentData?.commession3D`) to
  /// override the logged-in user's own commission rate.
  static int resolveCor({
    required bool is2D,
    required int cor2D,
    required int cor3D,
    int? agentCor,
  }) {
    if (agentCor != null) return agentCor;
    return is2D ? cor2D : cor3D;
  }

  /// Calculates commission amount from [totalAmount] and percentage [cor].
  ///
  /// Formula (ported from `Shwebo-2D-New`):
  /// `(totalAmount / 100 * cor).round()` when `cor > 0` and `totalAmount > 0`.
  static int calculateCommission({
    required int totalAmount,
    required int cor,
  }) {
    if (cor <= 0 || totalAmount <= 0) return 0;
    return (totalAmount / 100 * cor).round();
  }

  /// Calculates net payable amount (`ကျသင့်ငွေ`) after deducting commission:
  /// `totalAmount - commission`.
  static int calculateNetPayable({
    required int totalAmount,
    required int cor,
  }) {
    final commission = calculateCommission(
      totalAmount: totalAmount,
      cor: cor,
    );
    return totalAmount - commission;
  }
}
