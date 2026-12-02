import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/game_repository.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/game_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/bet_game_screen.dart';
import 'package:shwebo2d_v2/features/wallet/data/repository/wallet_repository.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/topup_screen.dart';

const _agent = BetAgent(
  id: 7,
  name: 'Mg Mg',
  balance: '2,900',
  commission2D: 10,
  commission3D: 15,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await (FontLoader(AppTheme.fontFamily)
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf')))
        .load();
  });

  testWidgets('receipt shows actual stakes and personal balance shortfall', (
    tester,
  ) async {
    final game = await _pumpReview(tester, [
      _group('78', '500', [('78', 500)]),
      _group('နက္ခတ်', '500', [
        for (var digit = 0; digit < 10; digit++) ('${digit}1', 500),
      ]),
      _group('0*', '500', [
        for (var digit = 0; digit < 10; digit++) ('0$digit', 500),
      ]),
      _group('58 R', '500', [('58', 500), ('85', 500)]),
      _group('56 R', '1000/500', [('56', 1000), ('65', 500)]),
    ]);

    final receipt = find.ancestor(
      of: find.text('2D ထိုးမည့် စာရင်းအသေးစိတ်'),
      matching: find.byType(DecoratedSliver),
    );
    expect(receipt, findsOneWidget);
    final cardTheme = Theme.of(tester.element(receipt)).cardTheme;
    final decoration =
        tester.widget<DecoratedSliver>(receipt).decoration as ShapeDecoration;
    expect(decoration.shape, cardTheme.shape);
    expect(decoration.color, cardTheme.color);
    expect(
      tester.getTopLeft(find.text('78')).dx,
      tester.getTopLeft(find.text('ဂဏန်း')).dx,
    );

    expect(find.text('2,900 ကျပ်'), findsOneWidget);
    expect(find.text('25 ကွက်'), findsOneWidget);
    expect(find.text('0ထိပ်'), findsOneWidget);
    expect(find.text('0*'), findsNothing);
    expect(find.text('10 ကွက် × 500 ကျပ်'), findsNWidgets(2));
    expect(find.text('1,000 / 500'), findsOneWidget);
    expect(find.text('(ဒဲ့)'), findsOneWidget);
    expect(find.text('(R)'), findsOneWidget);
    await tester.ensureVisible(find.text('စုစုပေါင်း ထိုးကြေး'));
    await tester.pumpAndSettle();
    expect(find.text('13,000 ကျပ်'), findsOneWidget);
    expect(find.textContaining('10,100 ကျပ်'), findsOneWidget);
    expect(find.textContaining('ကော်မရှင်'), findsNothing);
    expect(find.text('ကျသင့်ငွေ'), findsNothing);

    final topUp = find.widgetWithText(FilledButton, 'ငွေဖြည့်မည်');
    expect(tester.getSize(topUp).shortestSide, greaterThanOrEqualTo(48));
    await tester.tap(topUp);
    await tester.pumpAndSettle();
    expect(find.byType(TopupScreen), findsOneWidget);
    expect(game.submission, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('confirmation only builds list rows near the viewport', (
    tester,
  ) async {
    await _pumpReview(tester, [
      for (var number = 100; number < 300; number++)
        _group('$number', '50', [('$number', 50)]),
    ], is2D: false);

    final last = find.text('299');
    expect(find.text('100'), findsOneWidget);
    expect(last, findsNothing);
    final receiptScroll = find.descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(last, 500, scrollable: receiptScroll);
    await tester.pumpAndSettle();
    expect(last.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('receipt shows personal commission from the login bet limit', (
    tester,
  ) async {
    final game = await _pumpReview(tester, [
      _group('78', '1505', [('78', 1505)]),
    ], personalCor: 10);

    final receipt = find.ancestor(
      of: find.text('2D ထိုးမည့် စာရင်းအသေးစိတ်'),
      matching: find.byType(DecoratedSliver),
    );
    for (final text in [
      'ကော်မရှင် 10 %',
      '151 ကျပ်',
      'ကျသင့်ငွေ',
      '1,354 ကျပ်',
    ]) {
      final row = find.text(text);
      expect(row, findsOneWidget);
      expect(
        find.descendant(of: receipt, matching: row).hitTestable(),
        findsOneWidget,
      );
    }

    await tester.tap(find.widgetWithText(FilledButton, 'အတည်ပြုမည်'));
    await tester.pumpAndSettle();
    expect(game.submission, (true, 1505, '', null));
  });

  testWidgets('note and proxy confirmation work at 280dp with 300% text', (
    tester,
  ) async {
    final game = await _pumpReview(
      tester,
      [
        _group('56 R', '1000/500', [('56', 1000), ('65', 500)]),
      ],
      width: 280,
      scale: 3,
      agent: _agent,
      admin: true,
      personalCor: 25,
    );

    final receiptScroll = find.descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    );
    final commission = find.text('ကော်မရှင် 10 %');
    await tester.scrollUntilVisible(commission, 80, scrollable: receiptScroll);
    await tester.pumpAndSettle();
    expect(commission.hitTestable(), findsOneWidget);
    final netPayable = find.text('1,350 ကျပ်');
    await tester.ensureVisible(netPayable);
    await tester.pumpAndSettle();
    expect(netPayable.hitTestable(), findsOneWidget);

    final noteToggle = find.byType(CheckboxListTile);
    await tester.scrollUntilVisible(noteToggle, 80, scrollable: receiptScroll);
    await tester.pumpAndSettle();
    expect(tester.getSize(noteToggle).height, greaterThanOrEqualTo(48));
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    final field = find.byType(TextFormField);
    await tester.ensureVisible(field);
    await tester.enterText(field, 'Morning');
    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    await tester.pumpAndSettle();
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    expect(field.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    final confirm = find.widgetWithText(FilledButton, 'အတည်ပြုမည်');
    await tester.ensureVisible(confirm);
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(game.submission, (true, 1500, 'Morning', _agent.id));
    expect(tester.takeException(), isNull);
  });

  testWidgets('3D proxy validation compares the balance with the gross stake', (
    tester,
  ) async {
    final game = await _pumpReview(
      tester,
      [
        _group('123', '3000', [('123', 3000)]),
      ],
      is2D: false,
      agent: _agent,
      admin: true,
    );
    expect(find.text('3D ထိုးမည့် စာရင်းအသေးစိတ်'), findsOneWidget);
    expect(find.text('ကော်မရှင် 15 %'), findsOneWidget);
    expect(find.text('2,550 ကျပ်'), findsOneWidget);
    expect(find.textContaining('Mg Mg ၏ လက်ရှိငွေ'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'ငွေဖြည့်မည်'), findsNothing);
    final confirm = find.widgetWithText(FilledButton, 'အတည်ပြုမည်');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    expect(game.submission, isNull);
    expect(tester.takeException(), isNull);
  });
}

BetModelGroup _group(String name, String amount, List<(String, int)> entries) =>
    BetModelGroup(
      name: name,
      gAmount: amount,
      betList: [
        for (final (number, stake) in entries)
          BetModel(bet: number, amount: stake, isSelected: true),
      ],
    );

Future<_RecordingGameCubit> _pumpReview(
  WidgetTester tester,
  List<BetModelGroup> groups, {
  double width = 390,
  double scale = 1,
  BetAgent? agent,
  bool admin = false,
  bool is2D = true,
  int personalCor = 0,
}) async {
  final dio = DioClient();
  final game = _RecordingGameCubit(GameRepository(dioClient: dio));
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 740);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetViewInsets);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) =>
              _TestAuthCubit(AuthRepository(dioClient: dio), admin)
                ..loginData = LoginData.fromJson({
                  'bet_limit': {'two_d_commession': personalCor},
                }),
        ),
        BlocProvider(create: (_) => BetUICubit()..insertMultiple2D(groups)),
        BlocProvider<GameCubit>(create: (_) => game),
        BlocProvider(
          create: (_) =>
              WalletCubit(walletRepository: WalletRepository(dioClient: dio)),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.mainTab,
        home: BetGameScreen(is2D: is2D, agent: agent),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return game;
}

class _TestAuthCubit extends AuthCubit {
  _TestAuthCubit(AuthRepository repository, this.isAdmin)
    : super(authRepository: repository);

  @override
  final bool isAdmin;

  @override
  String get gem => '2900';
}

class _RecordingGameCubit extends GameCubit {
  _RecordingGameCubit(GameRepository repository)
    : super(betRepository: repository);

  (bool, int, String, int?)? submission;

  @override
  Future<void> place2DBet({
    required int totalAmount,
    required List<BetModel> list2D,
    required String note,
    required bool isMorning,
    int? agentId,
  }) async {
    submission = (true, totalAmount, note, agentId);
  }

  @override
  Future<void> place3DBet({
    required int totalAmount,
    required List<BetModel> list3D,
    required String note,
    int? agentId,
  }) async {
    submission = (false, totalAmount, note, agentId);
  }
}
