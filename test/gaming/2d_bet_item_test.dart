import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/2d_bet_item.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_entry_page.dart';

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
    final amount = find.text('700 ကျပ်');
    expect(amount, findsOneWidget);
    expect(find.text('ထိုးကြေး'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('07')).dx,
      tester.getTopLeft(find.text('ဂဏန်း')).dx,
    );
    expect(
      tester.getTopRight(amount).dx,
      tester.getTopRight(find.text('ထိုးကြေး')).dx,
    );
    expect(
      tester.getTopRight(find.text('07')).dx,
      lessThanOrEqualTo(tester.getTopLeft(amount).dx),
    );
    expect(tester.widget<Text>(amount).textAlign, TextAlign.end);
    expect(find.byType(Expansible), findsNothing);
    final edit = find.byTooltip('07 ထိုးကြေးပြင်ရန်');
    final remove = find.byTooltip('07 ဖျက်ရန်');
    expect(tester.getSize(edit).shortestSide, greaterThanOrEqualTo(48));
    expect(tester.getSize(remove).shortestSide, greaterThanOrEqualTo(48));
    await tester.tap(edit);
    await tester.tap(remove);
    expect(edits, 1);
    expect(removals, 1);
  });

  testWidgets('heading and data row stack together at 320dp', (tester) async {
    _setViewport(tester, width: 320, scale: 1);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => AuthCubit(
              authRepository: AuthRepository(dioClient: DioClient()),
            ),
          ),
          BlocProvider(
            create: (_) =>
                BetUICubit()..insert(_group('07', '700', [('07', 700)])),
          ),
        ],
        child: MaterialApp(
          home: BetEntryPage(
            is2D: true,
            onOpenKeyboard: () {},
            onReview: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final numberHeading = tester.getTopLeft(find.text('ဂဏန်း'));
    final amountHeading = tester.getTopRight(find.text('ထိုးကြေး'));
    final number = tester.getTopLeft(find.text('07'));
    final amount = tester.getTopRight(
      find.descendant(
        of: find.byType(BetItem2D),
        matching: find.text('700 ကျပ်'),
      ),
    );
    expect(number.dx, numberHeading.dx);
    expect(amount.dx, amountHeading.dx);
    expect(amountHeading.dy, greaterThan(numberHeading.dy));
    expect(amount.dy, greaterThan(number.dy));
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
    final detailAmounts = find.text('500 ကျပ်');
    expect(detailAmounts, findsNWidgets(2));
    expect(
      tester.getTopRight(detailAmounts.first).dx,
      tester.getTopRight(detailAmounts.last).dx,
    );
    await tester.tap(find.byTooltip('22 ဖျက်ရန်'));
    expect(removed, '22');
    expect(find.text('11'), findsOneWidget);
  });

  testWidgets('wildcard details use two columns at normal phone width', (
    tester,
  ) async {
    String? removed;
    await _pumpRow(
      tester,
      _group('5*', '500', [('50', 500), ('51', 500), ('52', 500)]),
      onRemoveNumber: (number) => removed = number,
    );
    expect(find.text('5ထိပ်'), findsOneWidget);
    expect(find.text('1,500 ကျပ်'), findsOneWidget);
    expect(find.text('၁ ကွက် 500 ကျပ်'), findsOneWidget);
    expect(find.text('50'), findsNothing);

    await tester.tap(find.text('၃ ကွက်'));
    await tester.pumpAndSettle();
    final first = tester.getTopLeft(find.text('50'));
    final second = tester.getTopLeft(find.text('51'));
    final third = tester.getTopLeft(find.text('52'));
    expect(second.dy, first.dy);
    expect(second.dx, greaterThan(first.dx));
    expect(third.dx, first.dx);
    expect(third.dy, greaterThan(second.dy));
    expect(find.text('500 ကျပ်'), findsNWidgets(3));
    final inset = tester.widget<Card>(
      find
          .descendant(of: find.byType(MyCard), matching: find.byType(Card))
          .first,
    );
    final shape = inset.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(AppTheme.insetCardRadius));
    expect(shape.side.color, AppTheme.mainTab.colorScheme.outlineVariant);

    final remove = find.byTooltip('51 ဖျက်ရန်');
    expect(tester.getSize(remove).shortestSide, greaterThanOrEqualTo(48));
    await tester.tap(remove);
    expect(removed, '51');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'wildcard details stay aligned in one column at large text sizes',
    (tester) async {
      await _pumpRow(
        tester,
        _group('5*', '500', [('50', 500), ('51', 500), ('52', 500)]),
        width: 320,
        scale: 2,
      );
      await tester.tap(find.text('၃ ကွက်'));
      await tester.pumpAndSettle();

      final first = tester.getTopLeft(find.text('50'));
      final second = tester.getTopLeft(find.text('51'));
      expect(second.dy, greaterThan(first.dy));
      expect(first.dx, tester.getTopLeft(find.text('ဂဏန်း')).dx);
      expect(second.dx, first.dx);
      final amountEdge = tester.getTopRight(find.text('ထိုးကြေး')).dx;
      final detailAmounts = find.text('500 ကျပ်');
      expect(detailAmounts, findsNWidgets(3));
      for (var index = 0; index < 3; index++) {
        expect(tester.getTopRight(detailAmounts.at(index)).dx, amountEdge);
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('leading wildcard displays the fixed digit as နောက်', (
    tester,
  ) async {
    await _pumpRow(tester, _group('*8', '500', [('08', 500), ('18', 500)]));

    expect(find.text('8နောက်'), findsOneWidget);
    expect(find.text('*8'), findsNothing);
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
  _setViewport(tester, width: width, scale: scale);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.mainTab,
      home: Scaffold(
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
          children: [
            const BetHeader2D(),
            BetItem2D(
              is2D: true,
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

void _setViewport(
  WidgetTester tester, {
  required double width,
  required double scale,
}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 720);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}
