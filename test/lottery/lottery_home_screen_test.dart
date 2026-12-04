import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/lottery/presentation/screens/lottery_home_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await (FontLoader(AppTheme.fontFamily)
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf')))
        .load();
  });

  testWidgets('Lottery shows the balance and empty state at 300% text', (
    tester,
  ) async {
    await _pumpLottery(tester, balance: '123456789');

    final screen = find.byType(LotteryHomeScreen);
    expect(screen, findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    expect(
      tester.widget<AppBar>(find.byType(AppBar)).backgroundColor,
      primaryColor,
    );
    final balance = find.descendant(
      of: screen,
      matching: find.text('123,456,789 ကျပ်', findRichText: true),
    );
    expect(balance, findsOneWidget);
    final emptyState = find.text('မဲများ လက်တလော မရှိသေးပါ။');
    await tester.ensureVisible(emptyState);
    await tester.pumpAndSettle();
    expect(emptyState.hitTestable(), findsOneWidget);
    expect(
      find.descendant(of: screen, matching: find.byType(FilledButton)),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Lottery hides the balance for accounts that bet at zero', (
    tester,
  ) async {
    await _pumpLottery(tester, balance: '12345', zeroBet: true);
    expect(find.text('မဲများ လက်တလော မရှိသေးပါ။'), findsOneWidget);
    expect(find.text('လက်ရှိငွေ'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpLottery(
  WidgetTester tester, {
  required String balance,
  bool zeroBet = false,
}) async {
  await tester.binding.setSurfaceSize(const Size(280, 640));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    BlocProvider<AuthCubit>(
      create: (_) => _LotteryAuthCubit(balance, zeroBet: zeroBet),
      child: MaterialApp(
        home: const SizedBox.shrink(),
        initialRoute: '/lottery',
        routes: {'/lottery': (_) => const LotteryHomeScreen()},
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(3)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _LotteryAuthCubit extends AuthCubit {
  _LotteryAuthCubit(this.gem, {required bool zeroBet})
    : super(authRepository: AuthRepository(dioClient: DioClient())) {
    loginData = LoginData(zeroBet: zeroBet ? 1 : 0);
  }

  @override
  final String gem;
}
