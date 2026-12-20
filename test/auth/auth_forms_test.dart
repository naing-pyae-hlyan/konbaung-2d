import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/register_request.dart';
import 'package:shwebo2d_v2/features/information/presentation/screens/contact_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    PackageInfo.setMockInitialValues(
      appName: appName,
      packageName: 'com.konbaung.app2d',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    await (FontLoader(AppTheme.fontFamily)
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf')))
        .load();
  });

  testWidgets('Login keeps its fields and routes usable at 300% text', (
    tester,
  ) async {
    await _pumpPage(
      tester,
      const LoginScreen(phone: '09123456789', password: 'example-password'),
    );
    final submit = find.widgetWithText(FilledButton, 'အကောင့်ဝင်မည်');
    await _expectReachable(tester, submit);
    expect(
      tester
          .widget<CommonPasswordInputWidget>(
            find.byType(CommonPasswordInputWidget),
          )
          .controller
          .text,
      'example-password',
    );
    expect(
      tester
          .widget<CommonInputWidget>(
            find.widgetWithText(CommonInputWidget, 'ဖုန်းနံပါတ်'),
          )
          .controller
          .text,
      '09123456789',
    );

    final showPassword = find.byTooltip('လျှို့ဝှက်နံပါတ် ပြမည်');
    await _expectReachable(tester, showPassword);
    await tester.tap(showPassword);
    await tester.pumpAndSettle();
    expect(find.byTooltip('လျှို့ဝှက်နံပါတ် ဖျောက်မည်'), findsOneWidget);

    for (final (label, destination) in [
      ('လျှို့ဝှက်နံပါတ် မေ့နေပါသလား', ForgotPwdScreen),
      ('အကောင့်သစ် ဖွင့်မည်', RegisterScreen),
    ]) {
      final action = find.widgetWithText(OutlinedButton, label);
      await _expectReachable(tester, action);
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(find.byType(destination), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);

      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      await tester.pumpAndSettle();
      await _expectReachable(
        tester,
        find.widgetWithText(FilledButton, 'OTP ကုဒ် ရယူမည်'),
      );
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    }
  });

  testWidgets(
    'Android Back exits when Login is the root page',
    (tester) async {
      final exitCalls = _recordSystemExits(tester);
      await _pumpPage(tester, const LoginScreen());

      await tester.binding.handlePopRoute();

      expect(exitCalls, hasLength(1));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'Prefilled root Login opens without a keyboard and has a visible exit',
    (tester) async {
      final exitCalls = _recordSystemExits(tester);
      await _pumpPage(tester, const Scaffold());
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushAndRemoveUntil(
        CustomPageRoute<void>(const LoginScreen(phone: '09123456789')),
        (_) => false,
      );
      await tester.pumpAndSettle();

      final phone = tester.widget<CommonInputWidget>(
        find.widgetWithText(CommonInputWidget, 'ဖုန်းနံပါတ်'),
      );
      expect(phone.controller.text, '09123456789');
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.binding.handlePopRoute();
      expect(exitCalls, hasLength(1));

      final exit = find.byTooltip('အက်ပ်မှ ထွက်မည်');
      tester.view.viewInsets = const FakeViewPadding(bottom: 420);
      await tester.pumpAndSettle();
      expect(exit.hitTestable(), findsOneWidget);
      expect(tester.getSize(exit).shortestSide, greaterThanOrEqualTo(48));
      await tester.tap(exit);
      expect(exitCalls, hasLength(2));
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'Android Back returns to the previous page when Login was pushed',
    (tester) async {
      final exitCalls = _recordSystemExits(tester);
      const previousPage = ValueKey('previous-page');
      await _pumpPage(tester, const Scaffold(key: previousPage));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byTooltip('အက်ပ်မှ ထွက်မည်'), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byKey(previousPage), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(exitCalls, isEmpty);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('Login loading shows progress and disables its form action', (
    tester,
  ) async {
    final auth = await _pumpPage(tester, const LoginScreen());
    auth.showLoading();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    final submit = find.widgetWithText(FilledButton, 'အကောင့်ဝင်မည်');
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Help shows the empty state when contact data is missing', (
    tester,
  ) async {
    await _pumpPage(tester, const ContactScreen());
    expect(find.text('ဆက်သွယ်ရန် အချက်အလက် မရှိသေးပါ။'), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

List<MethodCall> _recordSystemExits(WidgetTester tester) {
  final calls = <MethodCall>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'SystemNavigator.pop') calls.add(call);
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return calls;
}

Future<_OfflineAuthCubit> _pumpPage(WidgetTester tester, Widget home) async {
  final auth = _OfflineAuthCubit();
  addTearDown(auth.close);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(280, 640);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetViewInsets);
  await tester.pumpWidget(
    BlocProvider<AuthCubit>.value(
      value: auth,
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(3)),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return auth;
}

Future<void> _expectReachable(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pump();
  expect(target.hitTestable(), findsOneWidget);
  expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
  expect(tester.takeException(), isNull);
}

class _OfflineAuthCubit extends AuthCubit {
  _OfflineAuthCubit()
    : super(authRepository: AuthRepository(dioClient: DioClient()));

  void showLoading() => emit(LoginLoading());

  @override
  Future<void> login(String? phone, String? password) async =>
      fail('Login must not submit');

  @override
  Future<void> register({
    required bool isActivate,
    required AuthRequestParam request,
    Function()? isActivatedSuccess,
  }) async => fail('Registration must not submit');

  @override
  Future<void> forgotPassword({
    required bool isActivate,
    required AuthRequestParam request,
    Function()? isActivatedSuccess,
  }) async => fail('Password recovery must not submit');
}
