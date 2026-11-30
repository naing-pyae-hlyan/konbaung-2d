import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/game_repository.dart'
    show GameRepository;
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/game_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_game_log_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/3d_game_log_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/game_log_2d_3d_weekly_details_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/game_log_2d_details_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_history_amounts.dart';
import 'package:shwebo2d_v2/features/main_layout/summary_screen.dart';
import 'package:shwebo2d_v2/features/widgets/history_action_card.dart';

import '../gaming/fixtures/dummy_game_logs.dart' as fixtures;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await (FontLoader(AppTheme.fontFamily)
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf')))
        .load();
  });

  testWidgets('Summary can hide and reveal its current balance', (
    tester,
  ) async {
    await _pumpSummary(tester);

    final amount = find.text('2,900 ကျပ်');
    expect(amount, findsOneWidget);
    await tester.tap(find.byTooltip('ဖျောက်မည်'));
    await tester.pumpAndSettle();
    expect(amount, findsNothing);

    await tester.tap(find.byTooltip('ပြမည်'));
    await tester.pumpAndSettle();
    expect(amount, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Summary opens the existing log routes at 300% text', (
    tester,
  ) async {
    final games = await _pumpSummary(tester, width: 280, scale: 3);

    for (final (label, is2D, isWeekly) in [
      ('2D ထိုးစာရင်းများ', true, false),
      ('3D ထိုးစာရင်းများ', false, false),
      ('အပတ်စဉ် စာရင်းများ', true, true),
    ]) {
      final title = find.text(label);
      await tester.ensureVisible(title);
      await tester.tap(title);
      await tester.pumpAndSettle();

      final route = find.byType(is2D ? GameLogScreen2D : GameLogScreen3D);
      expect(route, findsOneWidget);
      expect(games.requests.last, (is2D, isWeekly));
      Navigator.of(tester.element(route)).pop();
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Weekly history labels each session and sorts dates newest first within it',
    (tester) async {
      await _pumpSummary(tester, width: 280, scale: 3, withLogs: true);
      final weeklyLink = find.text('အပတ်စဉ် စာရင်းများ');
      await tester.ensureVisible(weeklyLink);
      await tester.pumpAndSettle();
      await tester.tap(weeklyLink);
      await tester.pumpAndSettle();

      final route = find.byType(GameLogScreen2D);
      final cards = find.descendant(
        of: route,
        matching: find.byType(HistoryActionCard),
      );
      expect(
        tester.widgetList<HistoryActionCard>(cards).map((card) => card.title),
        [
          DateTime.parse('2026-11-27T10:15:00+06:30').ddMMMyyyy,
          DateTime.parse('2026-11-26T10:05:00+06:30').ddMMMyyyy,
          DateTime.parse('2026-11-27T15:05:00+06:30').ddMMMyyyy,
        ],
      );

      final morning = find.text('မနက်ပိုင်း');
      final evening = find.text('ညနေပိုင်း');
      expect(morning, findsOneWidget);
      expect(evening, findsOneWidget);
      expect(
        tester.getTopLeft(morning).dy,
        lessThan(tester.getTopLeft(cards.at(0)).dy),
      );
      expect(
        tester.getTopLeft(evening).dy,
        greaterThan(tester.getBottomLeft(cards.at(1)).dy),
      );
      expect(
        tester.getTopLeft(evening).dy,
        lessThan(tester.getTopLeft(cards.at(2)).dy),
      );
      expect(
        tester.getTopLeft(find.byType(BetHistoryAmounts)).dy,
        greaterThan(tester.getBottomLeft(cards.at(2)).dy),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Summary details show the recorded amounts and localized results at 300% text',
    (tester) async {
      await _pumpSummary(tester, width: 280, scale: 3, withLogs: true);

      for (final (
            label,
            listType,
            detailType,
            entryIndex,
            commission,
            charge,
            net,
            result,
          )
          in [
            (
              '2D ထိုးစာရင်းများ',
              GameLogScreen2D,
              GameLog2DDetailsScreen,
              0,
              '150',
              '1,350',
              '-1,350',
              null,
            ),
            (
              '3D ထိုးစာရင်းများ',
              GameLogScreen3D,
              GameLog2DWeeklyAnd3DDetailsScreen,
              0,
              '225',
              '1,275',
              '+598,725',
              'ဒဲ့ (P)',
            ),
            (
              '3D ထိုးစာရင်းများ',
              GameLogScreen3D,
              GameLog2DWeeklyAnd3DDetailsScreen,
              1,
              null,
              '1,000',
              '+5,000',
              'တွတ် (R)',
            ),
            (
              'အပတ်စဉ် စာရင်းများ',
              GameLogScreen2D,
              GameLog2DWeeklyAnd3DDetailsScreen,
              0,
              '300',
              '2,700',
              '+82,300',
              'ပေါက်သီး (P)',
            ),
          ]) {
        final title = find.text(label);
        await tester.ensureVisible(title);
        await tester.pumpAndSettle();
        await tester.tap(title);
        await tester.pumpAndSettle();

        final route = find.byType(listType);
        final entry = find
            .descendant(of: route, matching: find.byType(HistoryActionCard))
            .at(entryIndex);
        final action = find.descendant(
          of: entry,
          matching: find.text('ကြည့်ရန်'),
        );
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        await tester.tap(action);
        await tester.pumpAndSettle();

        final detail = find.byType(detailType);
        final amounts = find.descendant(
          of: detail,
          matching: find.byType(BetHistoryAmounts),
        );
        expect(
          find.descendant(of: amounts, matching: find.text('ကော်မရှင်')),
          commission == null ? findsNothing : findsOneWidget,
        );
        for (final amount in [?commission, charge, net]) {
          expect(
            find.descendant(of: amounts, matching: find.text('$amount ကျပ်')),
            findsWidgets,
          );
        }
        final badges = find.descendant(
          of: detail,
          matching: find.textContaining(RegExp(r'\([PR]\)$')),
        );
        expect(badges, result == null ? findsNothing : findsOneWidget);
        if (result != null) {
          final badge = find.descendant(
            of: detail,
            matching: find.text(result),
          );
          await tester.ensureVisible(badge);
          await tester.pumpAndSettle();
          expect(badge.hitTestable(), findsOneWidget);
        }
        expect(tester.takeException(), isNull);

        Navigator.of(tester.element(detail)).pop();
        await tester.pumpAndSettle();
        Navigator.of(tester.element(route)).pop();
        await tester.pumpAndSettle();
      }
    },
  );
}

Future<_SummaryGameCubit> _pumpSummary(
  WidgetTester tester, {
  double width = 390,
  double scale = 1,
  bool withLogs = false,
}) async {
  final games = _SummaryGameCubit(withLogs: withLogs);
  await tester.binding.setSurfaceSize(Size(width, 640));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (_) => _SummaryAuthCubit()),
        BlocProvider<GameCubit>(create: (_) => games),
      ],
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: const MainSummaryScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return games;
}

class _SummaryAuthCubit extends AuthCubit {
  _SummaryAuthCubit()
    : super(authRepository: AuthRepository(dioClient: DioClient())) {
    loginData = LoginData();
  }

  @override
  String get gem => '2900';
}

class _SummaryGameCubit extends GameCubit {
  _SummaryGameCubit({required this.withLogs})
    : super(betRepository: GameRepository(dioClient: DioClient()));

  final bool withLogs;

  final requests = <(bool, bool)>[];

  @override
  Future<GameLogResp> placeGameLog({required bool is2D, bool? isWeekly}) async {
    requests.add((is2D, isWeekly ?? false));
    return withLogs
        ? GameLogResp.fromJson(
            fixtures.dummyGameLogResponse(
              is2D: is2D,
              isWeekly: isWeekly ?? false,
            ),
          )
        : GameLogResp(data: []);
  }
}
