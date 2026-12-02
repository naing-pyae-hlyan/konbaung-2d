import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/game_repository.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/3d_quick_select_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/game_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/3d_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/3d_quick_select_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/bet_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_entry_item.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keyboard_3d.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/quick_select_layout.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await (FontLoader(AppTheme.fontFamily)
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf')))
        .load();
  });

  testWidgets(
    '3D entry shows both footer actions and the client 3D commission',
    (tester) async {
      const agent = BetAgent(
        id: 7,
        name: 'Mg Mg',
        balance: '2900',
        commission2D: 10,
        commission3D: 15,
      );
      final bets = BetUICubit();
      _setViewport(tester, width: 280, scale: 3);
      await _pump(
        tester,
        bets: bets,
        screen: const GameScreen3D(agent: agent),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      final keyboard = find.byType(Keyboard3D);
      expect(tester.widget<Keyboard3D>(keyboard).agent, same(agent));
      for (final label in ['7', '000', 'ထည့်မည်']) {
        final key = find.widgetWithText(ElevatedButton, label);
        await tester.ensureVisible(key);
        await tester.pumpAndSettle();
        expect(key.hitTestable(), findsOneWidget);
        expect(tester.getSize(key).shortestSide, greaterThanOrEqualTo(48));
      }
      expect(tester.takeException(), isNull);

      Navigator.of(tester.element(keyboard)).pop();
      await tester.pumpAndSettle();
      expect(keyboard, findsNothing);
      final entryAction = find.widgetWithText(OutlinedButton, 'ဂဏန်းထည့်ရန်');
      final review = find.widgetWithText(FilledButton, 'ထိုးမည်');
      expect(tester.widget<OutlinedButton>(entryAction).onPressed, isNotNull);
      expect(tester.widget<FilledButton>(review).onPressed, isNull);

      bets.insertMultiple3D([
        BetModel(bet: '123', amount: 1000, isSelected: true),
      ]);
      await tester.pumpAndSettle();

      final entryScroll = find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('123'),
        80,
        scrollable: entryScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('123').hitTestable(), findsOneWidget);
      expect(find.byType(Expansible), findsNothing);
      expect(find.text('ကော်မရှင် 15 %'), findsOneWidget);
      expect(find.text('150 ကျပ်'), findsOneWidget);
      expect(find.text('850 ကျပ်'), findsOneWidget);

      expect(tester.widget<FilledButton>(review).onPressed, isNotNull);
      expect(
        tester.getSize(entryAction).shortestSide,
        greaterThanOrEqualTo(48),
      );
      expect(tester.getSize(review).shortestSide, greaterThanOrEqualTo(48));
      await tester.ensureVisible(review);
      await tester.pumpAndSettle();
      expect(review.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('3D keyboard keeps shortcuts, split stakes, and client review', (
    tester,
  ) async {
    const agent = BetAgent(
      id: 7,
      name: 'Mg Mg',
      balance: '10000',
      commission2D: 10,
      commission3D: 15,
    );
    final bets = BetUICubit();
    _setViewport(tester);
    await _pump(
      tester,
      bets: bets,
      screen: const GameScreen3D(agent: agent),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.text('ဥပမာ 123'), findsOneWidget);
    expect(find.text('ပြည့်ဂဏန်း'), findsNothing);
    expect(find.text('ကူးထည့်'), findsNothing);
    final quick = find.widgetWithText(ElevatedButton, 'အမြန်');
    final kyway = find.widgetWithText(ElevatedButton, 'ခွေ');
    expect(tester.getTopLeft(quick).dy, tester.getTopLeft(kyway).dy);
    expect(tester.getSize(quick).shortestSide, greaterThanOrEqualTo(48));
    expect(tester.getSize(kyway).shortestSide, greaterThanOrEqualTo(48));

    await tester.tap(quick);
    await tester.pumpAndSettle();
    final quickSelect = find.byType(QuickSelectScreen3D);
    expect(quickSelect, findsOneWidget);
    Navigator.of(tester.element(quickSelect)).pop();
    await tester.pumpAndSettle();

    await tester.tap(kyway);
    await tester.pumpAndSettle();
    final kywayAction = find.text('ခွေမည်');
    expect(kywayAction, findsOneWidget);
    Navigator.of(tester.element(kywayAction)).pop();
    await tester.pumpAndSettle();

    Future<void> tapKey(String label) async {
      final key = find.widgetWithText(ElevatedButton, label);
      await tester.ensureVisible(key);
      await tester.tap(key);
      await tester.pumpAndSettle();
    }

    await tapKey('ထည့်မည်');
    expect(find.text('ထိုးမည့်ဂဏန်းထည့်ပါ'), findsOneWidget);
    for (final label in ['4', '5', '6', 'R']) {
      await tapKey(label);
    }
    await tapKey('ထည့်မည်');
    expect(find.text('ထိုးမည့်ပမာဏထည့်ပါ'), findsOneWidget);
    for (final label in ['1', '000', '/', '5', '00', 'ထည့်မည်']) {
      await tapKey(label);
    }
    expect(bets.betList.single.name, '456 R');
    expect(bets.allBets.map((bet) => bet.bet), [
      '456',
      '465',
      '546',
      '564',
      '645',
      '654',
    ]);
    expect(bets.allBets.map((bet) => bet.amount), [
      1000,
      500,
      500,
      500,
      500,
      500,
    ]);
    expect(
      find.text('စုစုပေါင်း 6 ကွက် • 3,500 ကျပ်', findRichText: true),
      findsOneWidget,
    );

    final review = find.widgetWithText(
      FilledButton,
      'ထိုးမည် (6 ကွက် • 3,500 ကျပ်)',
    );
    await tester.ensureVisible(review);
    await tester.tap(review);
    await tester.pumpAndSettle();
    expect(find.byType(Keyboard3D), findsNothing);
    final confirmation = tester.widget<BetGameScreen>(
      find.byType(BetGameScreen),
    );
    expect(confirmation.is2D, isFalse);
    expect(confirmation.agent, same(agent));
    expect(tester.takeException(), isNull);
  });

  testWidgets('3D reverse details adapt columns and retain their badges', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.mainTab,
        home: Scaffold(
          body: ListView(
            children: [
              BetEntryItem(
                is2D: false,
                index: 0,
                group: BetModelGroup(
                  name: '123 R',
                  gAmount: '1000/500',
                  betList: [
                    for (final (index, number) in [
                      '123',
                      '132',
                      '213',
                      '231',
                      '312',
                      '321',
                    ].indexed)
                      BetModel(
                        bet: number,
                        amount: index == 0 ? 1000 : 500,
                        isSelected: true,
                      ),
                  ],
                ),
                onEdit: () => fail('Unexpected edit'),
                onRemove: () => fail('Unexpected group removal'),
                onRemoveNumber: (_) => fail('Unexpected number removal'),
              ),
            ],
          ),
        ),
      ),
    );
    final group = tester.widget<Expansible>(find.byType(Expansible));
    expect(group.controller.isExpanded, isFalse);
    expect(find.text('3,500 ကျပ်'), findsOneWidget);
    group.controller.expand();
    await tester.pumpAndSettle();
    expect(find.text('123'), findsOneWidget);
    expect(find.text('321'), findsOneWidget);
    expect(find.text('1,000 ကျပ်'), findsOneWidget);
    expect(find.text('500 ကျပ်'), findsNWidgets(5));
    expect(find.byIcon(Icons.remove_circle_outline), findsNothing);
    expect(find.byTooltip('123 R ဖျက်ရန်'), findsOneWidget);
    expect(find.text('ဒဲ့'), findsOneWidget);
    expect(find.text('R'), findsNWidgets(5));
    final first = tester.getTopLeft(find.text('123'));
    final second = tester.getTopLeft(find.text('132'));
    expect(second.dy, first.dy);
    expect(second.dx, greaterThan(first.dx));

    tester.view.physicalSize = const Size(280, 720);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await tester.pumpAndSettle();
    final narrowFirst = tester.getTopLeft(find.text('123'));
    final narrowSecond = tester.getTopLeft(find.text('132'));
    expect(narrowSecond.dy, greaterThan(narrowFirst.dy));
    expect(narrowSecond.dx, narrowFirst.dx);
    expect(find.byIcon(Icons.remove_circle_outline), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('3D Quick Select fits at 280dp and 300% with keyboard insets', (
    tester,
  ) async {
    _setViewport(tester, width: 280, scale: 3);
    await _pump(
      tester,
      bets: BetUICubit(),
      screen: QuickSelectScreen3D(
        onQuickSelected: (_) => fail('Unexpected quick-select submission'),
      ),
    );
    await tester.pumpAndSettle();

    final firstDouble = find.widgetWithText(FilterChip, aPuuNumberList3D.first);
    final selectionScroll = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      firstDouble,
      80,
      scrollable: selectionScroll,
    );
    await tester.pumpAndSettle();
    expect(find.text('အပူးဂဏန်းများ'), findsOneWidget);
    expect(tester.getSize(firstDouble).shortestSide, greaterThanOrEqualTo(48));
    expect(tester.widget<FilterChip>(firstDouble).selected, isFalse);

    final layout = tester.element(find.byType(QuickSelectLayout));
    final quick = layout.read<QuickSelectCubit3D>();
    quick.setSelectedBet(0, QuickSelectEnum3D.APUU);
    quick.setSelectedBet(0, QuickSelectEnum3D.HUNDRED);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(firstDouble).selected, isTrue);
    expect(find.text('ရွေးထားသော ဂဏန်း 2 ကွက်'), findsOneWidget);

    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    final action = find.widgetWithText(FilledButton, 'ထိုးစာရင်းထဲ ထည့်မည်');
    await tester.ensureVisible(action);
    await tester.pumpAndSettle();
    expect(action.hitTestable(), findsOneWidget);
    expect(tester.getSize(action).shortestSide, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
  });
}

void _setViewport(WidgetTester tester, {double width = 390, double scale = 1}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 720);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetViewInsets);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _pump(
  WidgetTester tester, {
  required BetUICubit bets,
  required Widget screen,
}) => tester.pumpWidget(
  MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => AuthCubit(
          authRepository: AuthRepository(dioClient: _OfflineDioClient()),
        ),
      ),
      BlocProvider(create: (_) => KeyboardCubit()),
      BlocProvider(
        create: (_) => GameCubit(
          betRepository: GameRepository(dioClient: _OfflineDioClient()),
        ),
      ),
      BlocProvider(create: (_) => bets),
    ],
    child: MaterialApp(theme: AppTheme.mainTab, home: screen),
  ),
);

class _OfflineDioClient implements DioClient {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected network call: ${invocation.memberName}');
}
