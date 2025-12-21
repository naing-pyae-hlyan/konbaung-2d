import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/ai_2d_repository.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/ai_model_2d.dart';
import 'package:shwebo2d_v2/core/constants/data_const.dart';

void main() {
  test('formatAlignLeft trims left whitespace per-line', () {
    final input = '  a\n   b\n\tc ';
    final out = Ai2D.formatAlignLeft(input);
    expect(out.split('\n')[0], 'a');
    expect(out.split('\n')[1], 'b');
    expect(out.split('\n')[2], 'c ');
  });

  test('calculate returns empty model for empty input', () {
    final res = Ai2D.calculate('');
    expect(res.aiEnum, AiEnum.empty);
    expect(res.betList, isEmpty);
  });

  test('simple bet parses 12=500', () {
    final res = Ai2D.calculate('12=500');
    expect(res.aiEnum, AiEnum.success);
    expect(res.betList, isNotEmpty);
    final group = res.betList.first;
    expect(group.betList, isNotEmpty);
    final bet = group.betList!.first;
    expect(bet.bet, '12');
    expect(bet.amount, 500);
  });

  test('split amounts create two bets for 12=500/200', () {
    final res = Ai2D.calculate('12=500/200');
    expect(res.aiEnum, AiEnum.success);
    expect(res.betList, isNotEmpty);
    final group = res.betList.first;
    expect(group.betList!.length, 2);
    final b1 = group.betList![0];
    final b2 = group.betList![1];
    // 12 -> 500, 21 -> 200
    final bets = {b1.bet: b1.amount, b2.bet: b2.amount};
    expect(bets['12'], 500);
    expect(bets['21'], 200);
  });

  test('parses twoDCopyPasteExample sample', () {
    // Imported from constants to match real-world input
    final res = Ai2D.calculate(twoDCopyPasteExample);
    expect(res.aiEnum, AiEnum.success);
    expect(res.betList, isNotEmpty);

    // Ensure a reasonable number of bet groups were parsed (sample contains many lines)
    expect(res.betList.length >= 10, isTrue);

    // Ensure at least one bet has amount 10000 (several entries in sample use ၁၀၀၀၀)
    bool found10000 = false;
    for (final g in res.betList) {
      for (final b in g.betList!) {
        if (b.amount == 10000) {
          found10000 = true;
          break;
        }
      }
      if (found10000) break;
    }
    expect(found10000, isTrue);
  });
}
