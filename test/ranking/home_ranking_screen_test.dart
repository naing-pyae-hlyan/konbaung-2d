import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/data/models/winners_resp.dart';
import 'package:shwebo2d_v2/features/information/data/repository/info_repository.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_cubit.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_state.dart';
import 'package:shwebo2d_v2/features/ranking/screens/home_ranking_screen.dart';
import 'package:shwebo2d_v2/features/ranking/widgets/ranking_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await (FontLoader(AppTheme.fontFamily)
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf')))
        .load();
  });

  testWidgets('Ranking switches between 2D and 3D at 300% text', (
    tester,
  ) async {
    final info = _RankingInfoCubit();
    await _pumpRanking(tester, info, width: 280, scale: 3);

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
    final info = _RankingInfoCubit();
    await _pumpRanking(tester, info, width: 390);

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
    final info = _RankingInfoCubit()
      ..winnerError = simpleError(500, 'Test failure');
    await _pumpRanking(tester, info);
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
}

Future<void> _pumpRanking(
  WidgetTester tester,
  _RankingInfoCubit info, {
  double width = 320,
  double scale = 1,
}) async {
  await tester.binding.setSurfaceSize(Size(width, 640));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    BlocProvider<InfoCubit>(
      create: (_) => info,
      child: MaterialApp(
        home: const SizedBox.shrink(),
        initialRoute: '/ranking',
        routes: {'/ranking': (_) => const HomeRankingScreen()},
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _RankingInfoCubit extends InfoCubit {
  _RankingInfoCubit()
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
}
