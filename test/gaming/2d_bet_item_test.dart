import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/2d_bet_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final font = FontLoader(AppTheme.fontFamily)
      ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf'));
    await font.load();
  });

  testWidgets('one number shows its actual stake and has no expansion', (
    tester,
  ) async {
    var edits = 0;
    var removals = 0;
    await _pumpRow(
      tester,
      _group('07', '700/300', [('07', 700)]),
      onEdit: () => edits++,
      onRemove: () => removals++,
    );

    expect(find.text('07'), findsOneWidget);
    expect(find.text('700 ကျပ်'), findsOneWidget);
    expect(find.byType(ExpansionTile), findsNothing);
    final edit = find.byTooltip('07 ထိုးကြေးပြင်ရန်');
    final remove = find.byTooltip('07 ဖျက်ရန်');
    expect(tester.getSize(edit).shortestSide, greaterThanOrEqualTo(48));
    expect(tester.getSize(remove).shortestSide, greaterThanOrEqualTo(48));
    await tester.tap(edit);
    await tester.tap(remove);
    expect(edits, 1);
    expect(removals, 1);
  });

  testWidgets('group opens its own numbers and stakes at 280dp and 300%', (
    tester,
  ) async {
    var edits = 0;
    var removals = 0;
    await _pumpRow(
      tester,
      _group('21 R', '1500/300', [('21', 1500), ('12', 300)]),
      width: 280,
      scale: 3,
      onEdit: () => edits++,
      onRemove: () => removals++,
    );

    expect(find.text('21 R'), findsOneWidget);
    expect(find.text('1,500 / 300 ကျပ်'), findsOneWidget);
    expect(find.text('21'), findsNothing);
    final count = find.text('၂ ကွက်');
    expect(count, findsOneWidget);
    await tester.tap(find.byTooltip('21 R ထိုးကြေးပြင်ရန်'));
    await tester.tap(find.byTooltip('21 R ဖျက်ရန်'));
    expect(edits, 1);
    expect(removals, 1);
    expect(find.text('21'), findsNothing);

    await tester.tap(count);
    await tester.pumpAndSettle();
    expect(find.text('21'), findsOneWidget);
    expect(find.text('1,500 ကျပ်'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('300 ကျပ်'), findsOneWidget);
    expect(find.byTooltip('12 ဖျက်ရန်'), findsNothing);
    await tester.tap(count);
    await tester.pumpAndSettle();
    expect(find.text('12'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a non-reverse group still has a per-number remove action', (
    tester,
  ) async {
    String? removed;
    await _pumpRow(
      tester,
      _group('အပူး', '500', [('11', 500), ('22', 500)]),
      onRemoveNumber: (number) => removed = number,
    );
    await tester.tap(find.text('အပူး'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('22 ဖျက်ရန်'));
    expect(removed, '22');
    expect(find.text('11'), findsOneWidget);
  });
}

BetModelGroup _group(String name, String amount, List<(String, int)> bets) =>
    BetModelGroup(
      name: name,
      gAmount: amount,
      betList: [
        for (final (number, stake) in bets)
          BetModel(bet: number, amount: stake, isSelected: true),
      ],
    );

Future<void> _pumpRow(
  WidgetTester tester,
  BetModelGroup group, {
  double width = 390,
  double scale = 1,
  VoidCallback? onEdit,
  VoidCallback? onRemove,
  ValueChanged<String?>? onRemoveNumber,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 720);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: ListView(
          children: [
            BetItem2D(
              index: 0,
              group: group,
              onEdit: onEdit ?? () {},
              onRemove: onRemove ?? () {},
              onRemoveNumber: onRemoveNumber ?? (_) {},
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
