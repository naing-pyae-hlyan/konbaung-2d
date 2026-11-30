import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_payment_list_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/repository/wallet_repository.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/withdraw_request_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/withdraw_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await (FontLoader(AppTheme.fontFamily)
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf')))
        .load();
  });

  testWidgets('Pending account and management actions fit at 300% text', (
    tester,
  ) async {
    final wallet = await _pumpWithdraw(
      tester,
      scale: 3,
      data: WithdrawPaymentListResp(
        limit: 3,
        updateAccess: true,
        deleteAccess: true,
        paymentList: [
          PaymentMethod(id: 1, username: 'Approved', approved: true),
          PaymentMethod(id: 2, username: 'Pending', approved: false),
        ],
      ),
    );

    expect(find.byTooltip('အတည်ပြုပြီး'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(find.byTooltip('အတည်ပြုချက် စောင့်ဆိုင်းနေသည်'), findsOneWidget);
    expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);
    expect(find.text('ပြင်မည်'), findsOneWidget);
    expect(find.text('ဖြုတ်မည်'), findsOneWidget);
    expect(find.text('အကောင့်သစ် ထည့်မည်'), findsOneWidget);
    expect(wallet.fetchCount, 1);

    await tester.tap(find.byTooltip('ငွေလက်ခံအကောင့်များ ပြန်စစ်ရန်'));
    await tester.pumpAndSettle();
    expect(wallet.fetchCount, 2);

    final pending = find.textContaining('Pending');
    await tester.ensureVisible(pending);
    await tester.tap(pending);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'သင်၏ ငွေလက်ခံမည့် အကောင့်ကို Admin မှ အတည်ပြုပြီးမှသာ ငွေထုတ်နိုင်ပါမည်။',
      ),
      findsOneWidget,
    );
    expect(find.byType(WithdrawRequestScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Approved account opens the existing request for that account', (
    tester,
  ) async {
    final observer = _RouteObserver();
    final method = PaymentMethod(
      id: 3,
      username: 'Selected account',
      approved: true,
    );
    await _pumpWithdraw(
      tester,
      observer: observer,
      data: WithdrawPaymentListResp(limit: 1, paymentList: [method]),
    );

    expect(find.text('ပြင်မည်'), findsNothing);
    expect(find.text('ဖြုတ်မည်'), findsNothing);
    expect(find.text('အကောင့်သစ် ထည့်မည်'), findsNothing);
    await tester.tap(find.textContaining('Selected account'));
    final route = observer.lastRoute as CustomPageRoute;
    expect((route.child as WithdrawRequestScreen).paymentMethod, same(method));
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });
}

Future<_WithdrawWalletCubit> _pumpWithdraw(
  WidgetTester tester, {
  required WithdrawPaymentListResp data,
  double scale = 1,
  NavigatorObserver? observer,
}) async {
  final wallet = _WithdrawWalletCubit(data);
  await tester.binding.setSurfaceSize(const Size(280, 640));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) =>
              AuthCubit(authRepository: AuthRepository(dioClient: DioClient()))
                ..loginData = LoginData(),
        ),
        BlocProvider<WalletCubit>(create: (_) => wallet),
      ],
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        navigatorObservers: [if (observer != null) observer],
        home: const WithdrawScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return wallet;
}

class _WithdrawWalletCubit extends WalletCubit {
  _WithdrawWalletCubit(this.data)
    : super(walletRepository: WalletRepository(dioClient: DioClient()));

  final WithdrawPaymentListResp data;
  int fetchCount = 0;

  @override
  Future<void> fetchWithdrawPayments() async {
    fetchCount++;
    emit(WalletWithdrawPaymentsLoading());
    emit(WalletWithdrawPaymentsSuccess(data));
  }
}

class _RouteObserver extends NavigatorObserver {
  Route<dynamic>? lastRoute;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    lastRoute = route;
  }
}
