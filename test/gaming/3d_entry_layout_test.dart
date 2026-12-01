import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/3d_quick_select_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/3d_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/3d_quick_select_screen.dart';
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
      _setViewport(tester, width: 320, scale: 3);
      await _pump(
        tester,
        bets: bets,
        screen: const GameScreen3D(agent: agent),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      final keyboard = find.byType(Keyboard3D);
      expect(tester.widget<Keyboard3D>(keyboard).agent, same(agent));
      expect(tester.takeException(), isNull);

      Navigator.of(tester.element(keyboard)).pop();
      await tester.pumpAndSettle();
      expect(keyboard, findsNothing);
      final entryAction = find.widgetWithText(OutlinedButton, 'ဂဏန်းထည့်ရန်');
      final review = find.widgetWithText(FilledButton, 'ထိုးမည်');
      expect(tester.widget<OutlinedButton>(entryAction).onPressed, isNotNull);
      expect(tester.widget<FilledButton>(review).onPressed, isNull);

      tester.view.physicalSize = const Size(280, 720);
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

  testWidgets('expanded 3D reverse bets have no individual remove controls', (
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
