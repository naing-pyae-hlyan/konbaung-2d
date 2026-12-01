import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_dialog_edit.dart';

void main() {
  for (final (is2D, digits, count, total) in [
    (false, '123', 6, 1600),
    (false, '112', 3, 1000),
    (false, '111', 1, 600),
    (true, '21', 2, 800),
  ]) {
    testWidgets('$digits R edit updates all $count stakes', (tester) async {
      final keyboard = KeyboardCubit()..start(is2D: is2D);
      final bets = BetUICubit();
      addTearDown(keyboard.close);
      addTearDown(bets.close);
      keyboard.digitTxtCtrl.text = '$digits R';
      keyboard.amountTxtCtrl.text = '500/100';
      keyboard.onPressedEnter(enterCallback: bets.insert);
      final group = bets.betList.single;
      final numbers = bets.allBets.map((entry) => entry.bet).toList();
      expect(numbers, hasLength(count));
      expect(numbers.first, digits);

      await tester.pumpWidget(
        BlocProvider.value(
          value: keyboard,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: FilledButton(
                  onPressed: () => BetEditDialog.show(
                    context,
                    title: group.name,
                    amount: group.gAmount,
                    onUpdated: (amount) => bets.updateDataAt(0, amount),
                  ),
                  child: const Text('Edit stake'),
                ),
              ),
            ),
          ),
        ),
      );

      await _editStake(tester, '600/200');
      expect(group.gAmount, '600/200');
      expect(bets.allBets.map((entry) => entry.bet), numbers);
      expect(bets.allBets.map((entry) => entry.amount), [
        600,
        for (var index = 1; index < count; index++) 200,
      ]);
      expect(bets.totalAmount(), total);

      await _editStake(tester, '700');
      expect(group.gAmount, '700');
      expect(bets.allBets.map((entry) => entry.amount), everyElement(700));
      expect(bets.totalAmount(), count * 700);
    });
  }
}

Future<void> _editStake(WidgetTester tester, String amount) async {
  await tester.tap(find.text('Edit stake'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField), amount);
  await tester.tap(find.text('ကောင်းပြီ'));
  await tester.pumpAndSettle();
  expect(find.byType(TextFormField), findsNothing);
}
