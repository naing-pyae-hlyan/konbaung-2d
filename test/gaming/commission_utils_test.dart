import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/features/gaming/utils/commission_utils.dart';

void main() {
  group('CommissionUtils.resolveCor', () {
    test('returns cor2D for 2D and cor3D for 3D when agentCor is null', () {
      expect(
        CommissionUtils.resolveCor(is2D: true, cor2D: 12, cor3D: 8),
        12,
      );
      expect(
        CommissionUtils.resolveCor(is2D: false, cor2D: 12, cor3D: 8),
        8,
      );
    });

    test('prefers agentCor when provided (Phase 2 agent betting readiness)', () {
      expect(
        CommissionUtils.resolveCor(
          is2D: true,
          cor2D: 12,
          cor3D: 8,
          agentCor: 15,
        ),
        15,
      );
      expect(
        CommissionUtils.resolveCor(
          is2D: true,
          cor2D: 12,
          cor3D: 8,
          agentCor: 0,
        ),
        0,
      );
    });
  });

  group('CommissionUtils.calculateCommission & calculateNetPayable', () {
    test('returns 0 commission and unchanged netPayable when cor <= 0', () {
      expect(
        CommissionUtils.calculateCommission(totalAmount: 10000, cor: 0),
        0,
      );
      expect(
        CommissionUtils.calculateNetPayable(totalAmount: 10000, cor: 0),
        10000,
      );
    });

    test('returns 0 commission when totalAmount is 0', () {
      expect(
        CommissionUtils.calculateCommission(totalAmount: 0, cor: 10),
        0,
      );
      expect(
        CommissionUtils.calculateNetPayable(totalAmount: 0, cor: 10),
        0,
      );
    });

    test('calculates rounded commission and net payable matching legacy formula', () {
      // 10,000 at 12% => commission 1,200, net payable 8,800
      expect(
        CommissionUtils.calculateCommission(totalAmount: 10000, cor: 12),
        1200,
      );
      expect(
        CommissionUtils.calculateNetPayable(totalAmount: 10000, cor: 12),
        8800,
      );

      // Rounding check: (550 / 100 * 5).round() = (27.5).round() = 28
      expect(
        CommissionUtils.calculateCommission(totalAmount: 550, cor: 5),
        28,
      );
      expect(
        CommissionUtils.calculateNetPayable(totalAmount: 550, cor: 5),
        522,
      );
    });
  });
}
