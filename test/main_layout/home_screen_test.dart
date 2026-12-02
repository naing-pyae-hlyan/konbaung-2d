import 'package:firebase_core/firebase_core.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_resp.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/live_repository.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/live_cubit.dart';
import 'package:shwebo2d_v2/features/information/data/models/results_resp.dart';
import 'package:shwebo2d_v2/features/information/data/models/winners_resp.dart';
import 'package:shwebo2d_v2/features/information/data/repository/info_repository.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_cubit.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_state.dart';
import 'package:shwebo2d_v2/features/information/presentation/screens/lucky_result_screen.dart';
import 'package:shwebo2d_v2/features/lottery/presentation/screens/lottery_home_screen.dart';
import 'package:shwebo2d_v2/features/main_layout/home_screen.dart';
import 'package:shwebo2d_v2/features/main_layout/main_layout_screen.dart';
import 'package:shwebo2d_v2/features/ranking/screens/home_ranking_screen.dart';
import 'package:shwebo2d_v2/features/ranking/widgets/ranking_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();

    final font = FontLoader(AppTheme.fontFamily)
      ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf'));
    await font.load();
  });

  testWidgets('guest Home gives both bets full-width actions at 200% text', (
    tester,
  ) async {
    await _pumpHome(tester, scale: 2);
    expect(find.text('မှတ်တမ်းကြည့်ရန်'), findsNothing);
    for (final label in ['2D ပေါက်စဉ်', '3D ပေါက်စဉ်']) {
      expect(
        find.ancestor(of: find.text(label), matching: find.byType(InkWell)),
        findsNothing,
      );
    }
    expect(find.text('2D တိုက်ရိုက်'), findsNothing);
    expect(find.byType(HomeAccouncement), findsNothing);
    expect(find.byType(AdsSlider), findsNothing);

    for (final label in ['2D ထိုးမည်', '3D ထိုးမည်']) {
      final text = find.text(label);
      final tile = find.ancestor(of: text, matching: find.byType(InkWell));
      final size = tester.getSize(tile);
      expect(size.width, 288);
      expect(size.height, greaterThanOrEqualTo(48));

      await tester.ensureVisible(text);
      await tester.tap(text);
      await tester.pumpAndSettle();
      expect(find.text('Login သို့သွားရန်'), findsOneWidget);

      Navigator.of(tester.element(find.text('Login သို့သွားရန်'))).pop();
      await tester.pumpAndSettle();
    }

    expect(tester.takeException(), isNull);
  });

  testWidgets('The Home preview buttons use the guest login guard', (
    tester,
  ) async {
    final info = _HomeInfoCubit();
    await _pumpHome(tester, info: info);
    for (final (label, destination) in [
      ('ကံထူးရှင်များ', HomeRankingScreen),
      ('မဲများ ကြည့်ရန်', LotteryHomeScreen),
    ]) {
      final action = find.widgetWithText(OutlinedButton, label);
      await tester.ensureVisible(action);
      expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
      await tester.tap(action);
      await tester.pumpAndSettle();

      expect(find.text('Login သို့သွားရန်'), findsOneWidget);
      expect(find.byType(destination), findsNothing);
      await tester.tap(find.widgetWithText(TextButton, 'ပိတ်မည်'));
      await tester.pumpAndSettle();
    }
    expect(info.winnerFetches, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home opens the Lottery empty state at 300% text', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      width: 280,
      scale: 3,
      profile: ProfileData(name: 'Mg Mg', gem: '123456789'),
    );
    final action = find.widgetWithText(OutlinedButton, 'မဲများ ကြည့်ရန်');
    await tester.ensureVisible(action);
    expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
    await tester.tap(action);
    await tester.pumpAndSettle();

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
    await _pumpHome(
      tester,
      screen: const LotteryHomeScreen(),
      profile: ProfileData(gem: '12345'),
      zeroBet: true,
    );
    expect(find.text('မဲများ လက်တလော မရှိသေးပါ။'), findsOneWidget);
    expect(find.text('လက်ရှိငွေ'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home opens 2D and 3D Rankings at 300% text', (tester) async {
    final info = _HomeInfoCubit();
    await _pumpHome(
      tester,
      scale: 3,
      width: 280,
      profile: ProfileData(name: 'Mg Mg'),
      info: info,
    );
    final action = find.widgetWithText(OutlinedButton, 'ကံထူးရှင်များ');
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();

    final ranking = find.byType(HomeRankingScreen);
    expect(ranking, findsOneWidget);
    expect(info.winnerFetches, 1);
    expect(
      tester.widget<AppBar>(find.byType(AppBar)).backgroundColor,
      primaryColor,
    );
    final first = find.text('09••••111');
    final second = find.text('09••••222');
    expect(first, findsOneWidget);
    expect(find.text('ပထမ'), findsOneWidget);
    expect(find.text('43,350,000'), findsOneWidget);

    final list = find.descendant(
      of: find.byKey(const PageStorageKey('ranking-2d')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(second, 100, scrollable: list);
    expect(second, findsOneWidget);
    expect(find.text('ဒုတိယ'), findsOneWidget);
    expect(find.text('တတိယ'), findsOneWidget);

    final other = find.text('09••••444');
    await tester.scrollUntilVisible(other, 100, scrollable: list);
    await tester.pumpAndSettle();
    expect(other.hitTestable(), findsOneWidget);
    expect(find.text('ကျပ်'), findsWidgets);

    final tab = find.ancestor(
      of: find.text('3D ကံထူးရှင်များ'),
      matching: find.byType(InkWell),
    );
    expect(tester.getSize(tab).height, greaterThanOrEqualTo(48));
    await tester.tap(tab);
    await tester.pumpAndSettle();
    expect(find.text('09••••333'), findsOneWidget);
    expect(find.text('9,000'), findsOneWidget);
    expect(find.text('09••••111').hitTestable(), findsNothing);
    expect(info.winnerFetches, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ranking groups the first three and uses the exact labels', (
    tester,
  ) async {
    final info = _HomeInfoCubit();
    await _pumpHome(
      tester,
      width: 390,
      info: info,
      screen: const HomeRankingScreen(),
    );

    Finder cardFor(String label) =>
        find.ancestor(of: find.text(label), matching: find.byType(Card));
    final first = cardFor('ပထမ');
    expect(tester.widget<Card>(first).color, primaryColor);
    expect(
      tester.element(cardFor('ဒုတိယ')),
      same(tester.element(cardFor('တတိယ'))),
    );
    expect(find.textContaining(RegExp(r'(ပထမ|ဒုတိယ|တတိယ)\s*ဆု')), findsNothing);
    expect(find.byType(DecoratedSliver), findsOneWidget);
    expect(find.text('အခြားကံထူးရှင်များ'), findsOneWidget);
    final otherPhone = find.text('09••••444');
    final otherAmount = find.text('21,590,000');
    expect(
      tester.getCenter(otherPhone).dy,
      closeTo(tester.getCenter(otherAmount).dy, 1),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ranking retries an error and displays an empty list', (
    tester,
  ) async {
    final info = _HomeInfoCubit()
      ..winnerError = simpleError(500, 'Test failure');
    await _pumpHome(tester, info: info, screen: const HomeRankingScreen());
    expect(info.winnerFetches, 1);
    expect(find.text('ကံထူးရှင်စာရင်း ရယူ၍မရပါ။'), findsOneWidget);

    info.winnerError = null;
    info.winners = WinnersData();
    final retry = find.widgetWithText(OutlinedButton, 'ပြန်စမ်းမည်');
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(info.winnerFetches, 2);
    expect(find.byType(RankingView), findsOneWidget);
    expect(find.text('ကံထူးရှင် မရှိသေးပါ။'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home keeps both result cards side by side at normal text size', (
    tester,
  ) async {
    await _pumpHome(tester);
    final result2D = tester.getTopLeft(find.text('2D ပေါက်စဉ်'));
    final result3D = tester.getTopLeft(find.text('3D ပေါက်စဉ်'));
    expect(result2D.dy, result3D.dy);
    expect(result2D.dx, lessThan(result3D.dx));
    expect(tester.takeException(), isNull);
  });

  testWidgets('signed-in Home supports balance and history at 300% text', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      scale: 3,
      width: 280,
      profile: ProfileData(
        name: 'မောင်မောင် အလွန်ရှည်သော အကောင့်အမည်',
        phone: '09123456789',
        gem: '123456789',
        announcement: 'ကြေညာချက်',
        announcementUrl: 'https://example.com',
      ),
    );

    expect(find.byType(HomeAccouncement), findsOneWidget);
    final amount = find.text('123,456,789 ကျပ်');
    expect(amount, findsOneWidget);
    final hide = find.byTooltip('ဖျောက်မည်');
    expect(tester.getSize(hide).height, greaterThanOrEqualTo(48));
    await tester.ensureVisible(hide);
    await tester.tap(hide);
    await tester.pump();
    expect(amount, findsNothing);
    expect(find.text('••••••'), findsOneWidget);
    await tester.tap(find.byTooltip('ပြမည်'));
    await tester.pump();
    expect(amount, findsOneWidget);

    final result2D = tester.getTopLeft(find.text('2D ပေါက်စဉ်'));
    final result3D = tester.getTopLeft(find.text('3D ပေါက်စဉ်'));
    expect(result2D.dy, lessThan(result3D.dy));

    expect(find.text('မှတ်တမ်းကြည့်ရန်'), findsNothing);
    for (final (label, is2D) in [
      ('2D ပေါက်စဉ်', true),
      ('3D ပေါက်စဉ်', false),
    ]) {
      final card = find.ancestor(
        of: find.text(label),
        matching: find.byType(InkWell),
      );
      expect(tester.getSize(card).shortestSide, greaterThanOrEqualTo(48));
      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pump();
      // Advance the transition without waiting for the scrolling notice.
      await tester.pump(const Duration(seconds: 1));

      final screen = find.byType(LuckyResultScreen);
      expect(tester.widget<LuckyResultScreen>(screen).is2D, is2D);
      expect(find.byType(TabBar), findsNothing);
      expect(
        find.descendant(of: screen, matching: find.text('27 Nov 2026 Fri')),
        findsOneWidget,
      );
      for (final text in ['မနက်ပိုင်း', 'ညနေပိုင်း', '07', '81']) {
        expect(
          find.descendant(of: screen, matching: find.text(text)),
          is2D ? findsOneWidget : findsNothing,
        );
      }
      expect(
        find.descendant(of: screen, matching: find.text('064')),
        is2D ? findsNothing : findsOneWidget,
      );

      Navigator.of(tester.element(screen)).pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home AppBar keeps both 48dp actions at 300% text', (
    tester,
  ) async {
    const messaging = MethodChannel('plugins.flutter.io/firebase_messaging');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(messaging, (_) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(messaging, null));
    await _pumpHome(tester, scale: 3, width: 280, shell: true);

    final title = find.text(appName);
    final appBar = find.byType(AppBar);
    expect(tester.widget<AppBar>(appBar).backgroundColor, primaryColor);
    expect(tester.getRect(appBar).contains(tester.getCenter(title)), isTrue);
    for (final tooltip in ['လက်ရှိငွေ ပြန်စစ်ရန်', 'အသိပေးချက်များ']) {
      final button = find.byTooltip(tooltip);
      final style = IconButtonTheme.of(tester.element(button)).style;
      expect(
        style?.backgroundColor?.resolve({}),
        Colors.white.withValues(alpha: 0.19),
      );
      final size = tester.getSize(button);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpHome(
  WidgetTester tester, {
  ProfileData? profile,
  double scale = 1,
  double width = 320,
  bool shell = false,
  bool zeroBet = false,
  _HomeInfoCubit? info,
  Widget? screen,
}) async {
  await tester.binding.setSurfaceSize(Size(width, 640));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) => _HomeAuthCubit(profile, zeroBet: zeroBet),
        ),
        BlocProvider<LiveCubit>(create: (_) => _HomeLiveCubit()),
        BlocProvider<InfoCubit>(create: (_) => info ?? _HomeInfoCubit()),
      ],
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home:
            screen ??
            (shell ? const MainLayoutScreen() : const MainHomeScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _HomeAuthCubit extends AuthCubit {
  _HomeAuthCubit(this.profileData, {required bool zeroBet})
    : super(authRepository: AuthRepository(dioClient: DioClient())) {
    if (profileData != null) loginData = LoginData(zeroBet: zeroBet ? 1 : 0);
  }

  @override
  final ProfileData? profileData;

  @override
  String get gem => profileData?.gem ?? '0';
}

class _HomeLiveCubit extends LiveCubit {
  _HomeLiveCubit()
    : super(liveRepository: LiveRepository(dioClient: DioClient()));

  @override
  Future<void> live({bool animate = false}) async {}
}

class _HomeInfoCubit extends InfoCubit {
  _HomeInfoCubit()
    : super(infoRepository: InfoRepository(dioClient: DioClient()));

  int winnerFetches = 0;
  ErrorResp? winnerError;
  WinnersData winners = WinnersData(
    winner2D: [
      WinnerData(phone: '09••••111', amount: 43350000),
      WinnerData(phone: '09••••222', amount: 40362250),
      WinnerData(phone: '09••••555', amount: 37374500),
      WinnerData(phone: '09••••444', amount: 21590000),
    ],
    winner3D: [WinnerData(phone: '09••••333', amount: 9000)],
  );

  @override
  Future<void> fetchWinners() async {
    winnerFetches++;
    emit(InfoWinnersLoading());
    final error = winnerError;
    emit(
      error == null
          ? InfoWinnersLoaded(resp: WinnersResp(data: winners))
          : InfoWinnersFail(err: error),
    );
  }

  @override
  Future<void> fetchResults() async {
    final date = DateTime(2026, 11, 27);
    emit(InfoResultsLoading());
    emit(
      InfoResultsLoaded(
        resp: ResultsResp(
          data: ResultsData(
            results2D: [Result2D(date: date, morning: '07', evening: '81')],
            results3D: [Result3D(date: date, number: '064')],
          ),
        ),
      ),
    );
  }
}
