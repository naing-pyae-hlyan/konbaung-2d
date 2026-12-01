import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_quick_select_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final font = FontLoader(AppTheme.fontFamily)
      ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf'));
    await font.load();
  });

  testWidgets('checks selection and minimum before returning bets in order', (
    tester,
  ) async {
    final bets = await _openQuickSelect(tester);
    expect(find.text('အုပ်စု မရွေးရသေးပါ'), findsOneWidget);
    await _submit(tester);
    expect(find.text('ထိုးမည့် အုပ်စု အရင်ရွေးပါ။'), findsOneWidget);
    expect(bets.betList, isEmpty);

    await _toggle(tester, '0 ပတ်');
    await _toggle(tester, 'ပါဝါ', scroll: -120);
    expect(find.text('ရွေးထားသော အုပ်စု 2 ခု'), findsOneWidget);

    final amount = find.byType(TextFormField);
    await tester.enterText(amount, '49');
    await _submit(tester);
    expect(
      find.text('အနည်းဆုံး $atLeaseBetAmtBurmese ထည့်ပါ။'),
      findsOneWidget,
    );
    expect(bets.betList, isEmpty);

    await tester.enterText(amount, '500');
    await _submit(tester);
    expect(find.byType(QuickSelectScreen2D), findsNothing);
    expect(bets.betList.map((group) => group.name), ['ပါဝါ', '0 ပတ်']);
    expect(
      bets.betList.first.betList!.map((bet) => bet.bet),
      containsAll(['05', '94']),
    );
    expect(bets.allBets.every((bet) => bet.amount == 500), isTrue);
  });

  testWidgets('choices and amount stay usable at 280dp with 300% text', (
    tester,
  ) async {
    final bets = await _openQuickSelect(tester, width: 280, scale: 3);
    await _toggle(tester, 'ပါဝါ');
    expect(tester.widget<FilterChip>(_choice('ပါဝါ')).selected, isTrue);
    expect(tester.getSize(_choice('ပါဝါ')).height, greaterThanOrEqualTo(48));
    await _toggle(tester, 'ပါဝါ');
    expect(tester.widget<FilterChip>(_choice('ပါဝါ')).selected, isFalse);

    await _toggle(tester, '0 ဘရိတ်');
    expect(find.text('ရွေးထားသော အုပ်စု 1 ခု'), findsOneWidget);
    final amount = find.byType(TextFormField);
    await tester.ensureVisible(amount);
    await tester.enterText(amount, '1000');
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await _submit(tester);
    expect(bets.betList.single.name, '0 ဘရိတ်');
    expect(bets.allBets.every((bet) => bet.amount == 1000), isTrue);
    expect(tester.takeException(), isNull);
  });
}

Finder _choice(String label) => find.widgetWithText(FilterChip, label);

Future<void> _toggle(
  WidgetTester tester,
  String label, {
  double scroll = 120,
}) async {
  final chip = _choice(label);
  final choices = find.descendant(
    of: find.byType(ListView),
    matching: find.byType(Scrollable),
  );
  await tester.scrollUntilVisible(chip, scroll, scrollable: choices);
  await tester.pumpAndSettle();
  await tester.tap(chip);
  await tester.pumpAndSettle();
}

Future<void> _submit(WidgetTester tester) async {
  final action = find.widgetWithText(FilledButton, 'ထိုးစာရင်းထဲ ထည့်မည်');
  await tester.ensureVisible(action);
  await tester.pumpAndSettle();
  await tester.tap(action);
  await tester.pumpAndSettle();
}

Future<BetUICubit> _openQuickSelect(
  WidgetTester tester, {
  double width = 390,
  double scale = 1,
}) async {
  final bets = BetUICubit();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 720);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              AuthCubit(authRepository: AuthRepository(dioClient: DioClient())),
        ),
        BlocProvider(create: (_) => KeyboardCubit()),
        BlocProvider(create: (_) => bets),
      ],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () => context.push(
                QuickSelectScreen2D(onQuickSelected: bets.insertMultiple2D),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  return bets;
}
