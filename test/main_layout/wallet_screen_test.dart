import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_resp.dart';
import 'package:shwebo2d_v2/features/main_layout/wallet_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final font = FontLoader(AppTheme.fontFamily)
      ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf'));
    await font.load();
  });

  testWidgets('Wallet shows two adjacent actions and can hide its balance', (
    tester,
  ) async {
    await _pumpWallet(
      tester,
      profile: ProfileData(name: 'Mg Mg', gem: '2900'),
    );

    final topup = _action('ငွေဖြည့်မည်');
    final withdraw = _action('ငွေထုတ်မည်');
    expect(tester.getTopLeft(topup).dy, tester.getTopLeft(withdraw).dy);
    expect(
      tester.getTopLeft(topup).dx,
      lessThan(tester.getTopLeft(withdraw).dx),
    );

    final balance = find.text('2,900 ကျပ်');
    expect(balance, findsOneWidget);
    expect(find.text('ပိုင်ရှင်အမည်'), findsNothing);
    await tester.tap(find.byTooltip('ဖျောက်မည်'));
    await tester.pump();
    expect(find.text('••••••'), findsOneWidget);
    expect(balance, findsNothing);
    await tester.tap(find.byTooltip('ပြမည်'));
    await tester.pump();
    expect(balance, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Wallet stays usable at 300% text and gates guest actions', (
    tester,
  ) async {
    await _pumpWallet(tester, width: 280, scale: 3);

    final topup = _action('ငွေဖြည့်မည်');
    final withdraw = _action('ငွေထုတ်မည်');
    expect(
      tester.getTopLeft(topup).dy,
      lessThan(tester.getTopLeft(withdraw).dy),
    );

    for (final label in [
      'ငွေဖြည့်မည်',
      'ငွေထုတ်မည်',
      'ငွေဖြည့် / ငွေထုတ် မှတ်တမ်း',
    ]) {
      final action = _action(label);
      expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      final login = find.text('Login သို့သွားရန်');
      expect(login, findsOneWidget);
      Navigator.of(tester.element(login)).pop();
      await tester.pumpAndSettle();
    }

    await tester.ensureVisible(find.text('အရေးကြီးသောအချက်များ'));
    expect(tester.takeException(), isNull);
  });
}

Finder _action(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(InkWell));

Future<void> _pumpWallet(
  WidgetTester tester, {
  double width = 390,
  double scale = 1,
  ProfileData? profile,
}) async {
  await tester.binding.setSurfaceSize(Size(width, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    BlocProvider<AuthCubit>(
      create: (_) => _WalletAuthCubit(profile),
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: const MainWalletScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _WalletAuthCubit extends AuthCubit {
  _WalletAuthCubit(this.profileData)
    : super(authRepository: AuthRepository(dioClient: DioClient())) {
    if (profileData != null) loginData = LoginData();
  }

  @override
  final ProfileData? profileData;

  @override
  String get gem => profileData?.gem ?? '0';
}
