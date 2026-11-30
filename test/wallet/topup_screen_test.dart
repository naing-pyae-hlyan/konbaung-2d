import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/topup_request.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/wallet_payment_list_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/repository/wallet_repository.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/topup_request_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/topup_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await (FontLoader(AppTheme.fontFamily)
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf')))
        .load();
  });

  testWidgets(
    'Top-up validates, copies and submits the selected account at 300% text',
    (tester) async {
      final wallet = _TopupWalletCubit();
      final payment = Payment(
        bankName: 'KBZPay',
        accountName: 'Payment account holder',
        accountPh: '09123456789',
      );
      final messenger = tester.binding.defaultBinaryMessenger;
      String? copiedNumber;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedNumber = (call.arguments as Map)['text'] as String;
        }
        return null;
      });
      const toastChannel = MethodChannel('PonnamKarthik/fluttertoast');
      messenger.setMockMethodCallHandler(toastChannel, (_) async => true);
      addTearDown(() {
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
        messenger.setMockMethodCallHandler(toastChannel, null);
      });

      await _pumpTopup(tester, wallet);
      final field = find.byType(TextFormField);
      final next = find.widgetWithText(FilledButton, 'ဆက်လုပ်မည်');
      await tester.ensureVisible(field);
      await tester.enterText(field, '4999');
      await _tapVisible(tester, next);
      await tester.pumpAndSettle();

      expect(find.text('၅၀၀၀ကျပ် အနည်းဆုံး'), findsOneWidget);
      expect(wallet.fetchCount, 0);

      await tester.ensureVisible(field);
      await tester.enterText(field, '5000');
      await _tapVisible(tester, next);
      await tester.pump();
      expect(wallet.fetchCount, 1);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(tester.widget<FilledButton>(next).onPressed, isNull);

      wallet.paymentResponse.complete(
        WalletTopupPaymentListResp(payments: [payment]),
      );
      await tester.pumpAndSettle();
      final account = find.text('KBZPay').last;
      await _tapVisible(tester, account);
      await tester.pumpAndSettle();
      final page = find.byType(TopupRequestScreen);
      expect(tester.widget<TopupRequestScreen>(page).payment, same(payment));
      expect(find.text('5,000 ကျပ်'), findsOneWidget);
      expect(find.text('လုပ်ငန်းစဉ်နံပါတ် နမူနာ'), findsOneWidget);

      final copy = find.widgetWithText(
        OutlinedButton,
        'အကောင့်နံပါတ် ကူးယူမည်',
      );
      await _tapVisible(tester, copy);
      await tester.pump();
      expect(copiedNumber, payment.accountPh);
      expect(tester.getSize(copy).height, greaterThanOrEqualTo(48));

      final confirm = find.widgetWithText(FilledButton, 'အတည်ပြုမည်');
      final reference = find.descendant(of: page, matching: field);
      await tester.ensureVisible(reference);
      await tester.enterText(reference, '123');
      await _tapVisible(tester, confirm);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CommonInputWidget>(
              find.descendant(
                of: page,
                matching: find.byType(CommonInputWidget),
              ),
            )
            .description,
        isNotNull,
      );
      expect(wallet.request, isNull);

      await tester.ensureVisible(reference);
      await tester.enterText(reference, '12345');
      await _tapVisible(tester, confirm);
      await tester.pump();
      expect(wallet.request?.toJson(), {
        'status': 'add',
        'amount': '5000',
        'phone': '09123456789',
        'type': 'KBZPay',
        'log': '1234',
      });
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Top-up keeps the saved bank fallback when loading payments fails',
    (tester) async {
      final wallet = _TopupWalletCubit();
      final fallback = Payment(bankName: 'Saved payment account');
      await _pumpTopup(tester, wallet, savedPayments: [fallback]);

      final field = find.byType(TextFormField);
      await tester.ensureVisible(field);
      await tester.enterText(field, '5000');
      await _tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'ဆက်လုပ်မည်'),
      );
      wallet.paymentResponse.complete(simpleError(500, 'Unable to load banks'));
      await tester.pumpAndSettle();

      expect(find.text('Saved payment account'), findsOneWidget);
      await _tapVisible(tester, find.text('Saved payment account'));
      await tester.pumpAndSettle();
      final screen = tester.widget<TopupRequestScreen>(
        find.byType(TopupRequestScreen),
      );
      expect(screen.payment, same(fallback));
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

Future<void> _pumpTopup(
  WidgetTester tester,
  _TopupWalletCubit wallet, {
  List<Payment>? savedPayments,
}) async {
  await tester.binding.setSurfaceSize(const Size(280, 640));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) =>
              AuthCubit(authRepository: AuthRepository(dioClient: DioClient()))
                ..loginData = LoginData(payments: savedPayments),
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
        home: const TopupScreen(),
      ),
    ),
  );
}

class _TopupWalletCubit extends WalletCubit {
  _TopupWalletCubit()
    : super(walletRepository: WalletRepository(dioClient: DioClient()));

  final paymentResponse = Completer<Object?>();
  int fetchCount = 0;
  TopupRequest? request;

  @override
  Future<Object?> fetchTopupPayments() {
    fetchCount++;
    return paymentResponse.future;
  }

  @override
  Future<void> topup(TopupRequest request) async {
    this.request = request;
    emit(WalletTopupLoading());
  }
}
