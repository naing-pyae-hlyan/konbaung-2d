import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/game_repository.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/game_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_game_log_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/3d_game_log_screen.dart';
import 'package:shwebo2d_v2/features/main_layout/summary_screen.dart';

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
}

Future<_SummaryGameCubit> _pumpSummary(
  WidgetTester tester, {
  double width = 390,
  double scale = 1,
}) async {
  final games = _SummaryGameCubit();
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
  _SummaryGameCubit()
    : super(betRepository: GameRepository(dioClient: DioClient()));

  final requests = <(bool, bool)>[];

  @override
  Future<GameLogResp> placeGameLog({required bool is2D, bool? isWeekly}) async {
    requests.add((is2D, isWeekly ?? false));
    return GameLogResp(data: []);
  }
}
