import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/game_repository.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/game_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_game_screen.dart';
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

  testWidgets('keyboard and footer work at 280dp with 300% text', (
    tester,
  ) async {
    const agent = BetAgent(
      id: 7,
      name: 'Mg Mg',
      balance: '2900',
      commission2D: 10,
      commission3D: 0,
    );
    final bets = BetUICubit();
    final dio = DioClient();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(280, 720);
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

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
        child: MaterialApp(home: GameScreen2D(agent: agent)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    final keypad = find.byType(Keyboard2D);
    expect(keypad, findsOneWidget);
    for (final label in ['7', '000', 'ထည့်မည်']) {
      final key = find.widgetWithText(ElevatedButton, label);
      await tester.ensureVisible(key);
      await tester.pumpAndSettle();
      expect(key.hitTestable(), findsOneWidget);
      expect(tester.getSize(key).shortestSide, greaterThanOrEqualTo(48));
    }
    expect(tester.takeException(), isNull);

    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(keypad, findsNothing);

    final openKeyboard = find.widgetWithText(OutlinedButton, 'ဂဏန်းထည့်ရန်');
    final review = find.widgetWithText(FilledButton, 'ထိုးမည်');
    expect(tester.widget<FilledButton>(review).onPressed, isNull);
    expect(tester.getSize(openKeyboard).shortestSide, greaterThanOrEqualTo(48));
    expect(tester.getSize(review).shortestSide, greaterThanOrEqualTo(48));
    await tester.ensureVisible(openKeyboard);
    await tester.tap(openKeyboard);
    await tester.pumpAndSettle();
    expect(keypad, findsOneWidget);
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();

    bets.insert(
      BetModelGroup(
        name: '56',
        gAmount: '1000',
        betList: [BetModel(bet: '56', isSelected: true, amount: 1000)],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('စုစုပေါင်း 1 ကွက်'), findsOneWidget);
    expect(find.text('ကော်မရှင် 10 %'), findsOneWidget);
    expect(find.text('100 ကျပ်'), findsOneWidget);
    expect(find.text('900 ကျပ်'), findsOneWidget);

    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    await tester.ensureVisible(review);
    await tester.pumpAndSettle();
    expect(review.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.ensureVisible(review);
    await tester.tap(review);
    await tester.pumpAndSettle();
    final confirmation = tester.widget<BetGameScreen>(
      find.byType(BetGameScreen),
    );
    expect(confirmation.agent, same(agent));
    expect(confirmation.is2D, isTrue);
    expect(tester.takeException(), isNull);
  });
}
