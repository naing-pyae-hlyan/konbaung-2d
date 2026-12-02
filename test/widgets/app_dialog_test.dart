import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/data/models/withdraw_payment_list_resp.dart';
import 'package:shwebo2d_v2/features/wallet/data/repository/wallet_repository.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/dialogs/dialog_bank_selector.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/dialogs/dialog_payment.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await (FontLoader(AppTheme.fontFamily)
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf')))
        .load();
  });

  testWidgets('Payment account edit fits a narrow screen with the keyboard', (
    tester,
  ) async {
    final wallet = _OfflineWalletCubit();
    addTearDown(wallet.close);
    await _open(
      tester,
      (context) => PaymentDialog.updatePayment(
        context,
        method: PaymentMethod(
          type: 'KBZPay',
          username: 'Mg Mg',
          phone: '09123456789',
        ),
        paymentUrl: '',
      ),
      wallet: wallet,
    );

    _expectOverlay(tester);
    expect(find.text('ငွေထုတ်အကောင့် ပြင်ရန်'), findsOneWidget);
    final name = find.widgetWithText(TextFormField, 'Mg Mg');
    expect(name, findsOneWidget);
    final phone = find.byWidgetPredicate(
      (widget) =>
          widget is EditableText && widget.controller.text == '09123456789',
    );
    expect(phone, findsOneWidget);
    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);

    await tester.showKeyboard(name);
    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    await tester.pumpAndSettle();
    expect(name.hitTestable(), findsOneWidget);

    final save = find.widgetWithText(FilledButton, 'အတည်ပြုမည်');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    expect(save.hitTestable(), findsOneWidget);
    expect(tester.getSize(save).height, greaterThanOrEqualTo(48));

    await _close(tester);
  });

  testWidgets('New payment account lets the user choose a single bank', (
    tester,
  ) async {
    final wallet = _OfflineWalletCubit();
    addTearDown(wallet.close);
    await _open(
      tester,
      (context) => PaymentDialog.addNewPayment(
        context,
        payments: [Payment(bankName: 'KBZPay')],
      ),
      wallet: wallet,
    );

    _expectOverlay(tester);
    expect(find.text('ငွေထုတ်အကောင့် ထည့်ရန်'), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_unchecked), findsOneWidget);
    final bank = find.text('KBZPay');
    await tester.ensureVisible(bank);
    await tester.tap(bank);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
    await _close(tester);
  });

  testWidgets('Password opens and closes without confirming', (tester) async {
    await _open(
      tester,
      (context) => PasswordDialog.show(
        context,
        title: 'လျှို့ဝှက်နံပါတ် အတည်ပြုရန်',
        onEnteredPassword: (_) => fail('Password must not be submitted'),
      ),
    );

    _expectOverlay(tester);
    final field = find.byType(TextFormField);
    expect(field, findsOneWidget);
    await tester.enterText(field, '123456');
    await tester.pumpAndSettle();
    await _close(tester);
  });

  testWidgets('A long notification scrolls to its action at 300% text', (
    tester,
  ) async {
    const lastLine = 'အသိပေးချက် အဆုံး';
    await _open(
      tester,
      (context) => MyAlertDialog.show(
        context,
        title: 'အသိပေး စာတမ်း',
        type: AlertType.info,
        description: [
          ...List.filled(24, 'အရေးကြီးသော စာသားကို အပြည့်ဖတ်နိုင်ပါသည်။'),
          lastLine,
        ].join('\n'),
        addCloseButton: true,
        onTapActionButton: () => fail('The notice action must not be tapped'),
      ),
    );

    _expectOverlay(tester);
    final action = find.widgetWithText(FilledButton, 'OK');
    await tester.ensureVisible(action);
    await tester.pumpAndSettle();
    expect(action.hitTestable(), findsOneWidget);
    expect(find.textContaining(lastLine), findsOneWidget);
    await _close(tester);
  });

  testWidgets('The bank picker returns the selected account locally', (
    tester,
  ) async {
    final payment = Payment(bankName: 'KBZPay', accountName: 'Mg Mg');
    Payment? selected;
    await _open(tester, (context) async {
      selected = await DialogBankSelector.show(
        context,
        title: 'ငွေဖြည့်အကောင့် ရွေးရန်',
        payments: [payment],
      );
    });
    _expectOverlay(tester);
    final choice = find.text('KBZPay');
    await tester.ensureVisible(choice);
    await tester.tap(choice);
    await tester.pumpAndSettle();
    expect(selected, same(payment));
    expect(find.byType(AppDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _open(
  WidgetTester tester,
  void Function(BuildContext) open, {
  WalletCubit? wallet,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(280, 640);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetViewInsets);
  final app = MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(3)),
      child: child!,
    ),
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () => open(context),
            child: normalText('Open'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpWidget(
    wallet == null ? app : BlocProvider.value(value: wallet, child: app),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

void _expectOverlay(WidgetTester tester) {
  final dialog = find.byType(Dialog);
  final surface = find.descendant(of: dialog, matching: find.byType(Material));
  final bounds = tester.getRect(surface.first);
  expect(bounds.left, greaterThanOrEqualTo(16));
  expect(bounds.right, lessThanOrEqualTo(264));
  expect(bounds.top, greaterThanOrEqualTo(24));
  expect(bounds.bottom, lessThanOrEqualTo(616));
  expect(bounds.center, const Offset(140, 320));
  expect(find.byType(AnimatedModalBarrier), findsOneWidget);
  expect(find.byType(AppBar), findsNothing);
  final close = find.widgetWithText(TextButton, 'ပိတ်မည်');
  expect(tester.getSize(close).shortestSide, greaterThanOrEqualTo(48));
  expect(tester.takeException(), isNull);
}

Future<void> _close(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(TextButton, 'ပိတ်မည်'));
  await tester.pumpAndSettle();
  expect(find.byType(AppDialog), findsNothing);
  expect(tester.takeException(), isNull);
}

class _OfflineWalletCubit extends WalletCubit {
  _OfflineWalletCubit()
    : super(walletRepository: WalletRepository(dioClient: DioClient()));

  @override
  Future<void> paymentActions({
    required PaymentMethod method,
    required PamyentAction actions,
    Function(ErrorResp)? onFailure,
    Function(ErrorResp)? onSuccess,
  }) async => fail('Payment must not be submitted');
}
