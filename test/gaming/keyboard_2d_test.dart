import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/game_repository.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/game_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_copy_paste_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_quick_select_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/bet_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keyboard_2d.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await (FontLoader(AppTheme.fontFamily)
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf')))
        .load();
  });

  testWidgets('keypad enters an R split, updates totals and opens review', (
    tester,
  ) async {
    final bets = await _openKeyboard(tester);
    final shortcuts = ['အမြန်', 'ခွေ', 'ပြည့်ဂဏန်း', 'ကူးထည့်'];
    final shortcutTop = tester.getTopLeft(_key(shortcuts.first)).dy;
    for (final shortcut in shortcuts) {
      final key = _key(shortcut);
      expect(tester.getTopLeft(key).dy, shortcutTop);
      expect(tester.getSize(key).shortestSide, greaterThanOrEqualTo(48));
    }
    final splitKeys = [_key('*'), _key('/')];
    expect(
      tester.getTopLeft(splitKeys.first).dy,
      tester.getTopLeft(splitKeys.last).dy,
    );
    for (final key in [_key('7'), _key('000'), ...splitKeys]) {
      expect(tester.getSize(key).shortestSide, greaterThanOrEqualTo(48));
    }

    await _tapKey(tester, 'ထည့်မည်');
    expect(find.text('ထိုးမည့်ဂဏန်းထည့်ပါ'), findsOneWidget);
    for (final label in ['2', '1', 'R', '5', '00', '/', '3', '00', 'ထည့်မည်']) {
      await _tapKey(tester, label);
    }
    expect(bets.allBets.map((bet) => bet.bet), ['21', '12']);
    expect(bets.allBets.map((bet) => bet.amount), [500, 300]);
    expect(
      find.text('စုစုပေါင်း 2 ကွက် • 800 ကျပ်', findRichText: true),
      findsOneWidget,
    );

    final review = find.widgetWithText(
      FilledButton,
      'ထိုးမည် (2 ကွက် • 800 ကျပ်)',
    );
    await tester.ensureVisible(review);
    await tester.tap(review);
    await tester.pumpAndSettle();
    expect(find.byType(Keyboard2D), findsNothing);
    expect(
      tester.widget<BetGameScreen>(find.byType(BetGameScreen)).is2D,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shortcuts open existing screens and return to the keyboard', (
    tester,
  ) async {
    await _openKeyboard(tester);
    await _tapKey(tester, 'အမြန်');
    final quickSelect = find.byType(QuickSelectScreen2D);
    expect(quickSelect, findsOneWidget);
    Navigator.of(tester.element(quickSelect)).pop();
    await tester.pumpAndSettle();

    await _tapKey(tester, 'ကူးထည့်');
    final copyPaste = find.byType(CopyPasteScreen2D);
    expect(copyPaste, findsOneWidget);
    Navigator.of(tester.element(copyPaste)).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'ပိတ်မည်'));
    await tester.pumpAndSettle();
    expect(find.byType(Keyboard2D), findsNothing);
  });
}

Finder _key(String label) => find.widgetWithText(ElevatedButton, label);

Future<void> _tapKey(WidgetTester tester, String label) async {
  final key = _key(label);
  await tester.ensureVisible(key);
  await tester.tap(key);
  await tester.pumpAndSettle();
}

Future<BetUICubit> _openKeyboard(WidgetTester tester) async {
  final bets = BetUICubit();
  final dio = DioClient();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 720);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              AuthCubit(authRepository: AuthRepository(dioClient: dio)),
        ),
        BlocProvider(create: (_) => bets),
        BlocProvider(create: (_) => KeyboardCubit()),
        BlocProvider(
          create: (_) =>
              GameCubit(betRepository: GameRepository(dioClient: dio)),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () => showKeyboard2D(context),
              child: const Text('Open keyboard'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open keyboard'));
  await tester.pumpAndSettle();
  expect(find.byType(Keyboard2D), findsOneWidget);
  return bets;
}
