import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/transaction_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/repository/wallet_repository.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/transaction_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await (FontLoader(AppTheme.fontFamily)
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf')))
        .load();
  });

  testWidgets('Transaction cards and selected details work at 300% text', (
    tester,
  ) async {
    final wallet = _TransactionWalletCubit(
      WalletHistorySuccess(
        transactions: [
          TransactionData(
            status: '-',
            amount: '2900',
            done: 0,
            date: DateTime(2026, 11, 30, 10, 30),
            paymentType: 'KBZPay',
            last6DigitLog: 'ABC-123456789',
          ),
          TransactionData(status: '+', amount: '5000', done: 1),
          TransactionData(status: '+', amount: '8000', done: 2),
        ],
      ),
    );
    await _openTransactions(tester, wallet);
    expect(wallet.fetchCount, 1);
    expect(find.byType(BackButton), findsOneWidget);

    final pending = find.text('လုပ်ဆောင်နေပါသည်');
    await tester.scrollUntilVisible(pending, 120);
    await tester.pumpAndSettle();
    expect(find.text('-2,900 ကျပ်'), findsOneWidget);
    await tester.tap(pending);
    await tester.pumpAndSettle();

    final dialog = find.byType(AppDialog);
    expect(
      find.descendant(of: dialog, matching: find.text('-2,900 ကျပ်')),
      findsOneWidget,
    );
    final reference = find.text('ABC-123456789');
    await tester.ensureVisible(reference);
    await tester.pumpAndSettle();
    expect(reference.hitTestable(), findsOneWidget);
    expect(find.text('KBZPay'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'ပိတ်မည်'));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);

    final success = find.text('အောင်မြင်ပါသည်');
    await tester.scrollUntilVisible(success, 120);
    expect(find.text('+5,000 ကျပ်'), findsOneWidget);
    final compensation = find.text('လျော်ကြေး');
    await tester.scrollUntilVisible(compensation, 120);
    expect(find.text('+8,000 ကျပ်'), findsOneWidget);

    final refresh = find.byTooltip('ငွေလွှဲမှတ်တမ်း ပြန်စစ်ရန်');
    expect(tester.getSize(refresh), const Size.square(48));
    await tester.tap(refresh);
    await tester.pumpAndSettle();
    expect(wallet.fetchCount, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Failed transaction history can retry and show the empty state', (
    tester,
  ) async {
    final wallet = _TransactionWalletCubit(
      WalletHistoryFailed(err: simpleError(500, 'Failed')),
    );
    await _openTransactions(tester, wallet);
    expect(find.text('ငွေလွှဲမှတ်တမ်း ရယူ၍မရပါ။'), findsOneWidget);
    wallet.result = WalletHistorySuccess(transactions: []);
    final retry = find.text('ထပ်မံ စမ်းသပ်မည်');
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();

    expect(wallet.fetchCount, 2);
    expect(find.text('ငွေလွှဲမှတ်တမ်း မရှိသေးပါ။'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _openTransactions(
  WidgetTester tester,
  _TransactionWalletCubit wallet,
) async {
  await tester.binding.setSurfaceSize(const Size(280, 640));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) =>
              AuthCubit(authRepository: AuthRepository(dioClient: DioClient())),
        ),
        BlocProvider<WalletCubit>(create: (_) => wallet),
      ],
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(3)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => context.push(const TransactionScreen()),
              child: normalText('Open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

class _TransactionWalletCubit extends WalletCubit {
  _TransactionWalletCubit(this.result)
    : super(walletRepository: WalletRepository(dioClient: DioClient()));

  WalletHistoryState result;
  int fetchCount = 0;

  @override
  Future<void> fetchTransaction() async {
    fetchCount++;
    emit(WalletHistoryLoading());
    emit(result);
  }
}
