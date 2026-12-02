import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_resp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/game_repository.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/proxy_betting_screen.dart';
import 'package:shwebo2d_v2/features/main_layout/setting_screen.dart';
import 'package:shwebo2d_v2/features/information/presentation/screens/contact_screen.dart';
import 'package:shwebo2d_v2/features/auth/presentation/screens/change_pwd_screen.dart';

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

  testWidgets('Settings keeps account actions usable at 300% text', (
    tester,
  ) async {
    await _pumpSettings(tester, role: 'user');

    expect(find.text('ADMIN'), findsNothing);
    expect(find.text('ကိုယ်စား ထိုးပေးခြင်း'), findsNothing);
    expect(find.text('09123456789'), findsOneWidget);

    final version = find.text('App ဗားရှင်း');
    await tester.ensureVisible(version);
    await tester.tap(version);
    await tester.pumpAndSettle();
    expect(find.text('နောက်ဆုံးဗားရှင်း သုံးနေပါသည်'), findsOneWidget);
    await tester.tap(find.text('ပိတ်မည်'));
    await tester.pumpAndSettle();

    final logout = find.text('အကောင့်မှ ထွက်မည်');
    await tester.ensureVisible(logout);
    await tester.tap(logout);
    await tester.pumpAndSettle();
    expect(find.text('အကောင့်မှ ထွက်မည်လား?'), findsOneWidget);
    await tester.tap(find.text('မထွက်ပါ'));
    await tester.pumpAndSettle();
    expect(find.byType(MainSettingScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Account edit opens the profile independently of balance visibility',
    (tester) async {
      await _pumpSettings(
        tester,
        role: 'user',
        width: 390,
        scale: 1,
        name: 'Mg Mg',
      );

      await tester.tap(find.byTooltip('ဖျောက်မည်'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('ပြမည်'), findsOneWidget);
      expect(find.byType(AccountInfoScreen), findsNothing);

      final edit = find.byTooltip('အကောင့်အချက်အလက် ပြင်ရန်');
      expect(tester.getSize(edit).shortestSide, greaterThanOrEqualTo(48));
      await tester.tap(edit);
      await tester.pumpAndSettle();
      final details = find.byType(AccountInfoScreen);
      expect(details, findsOneWidget);
      expect(find.text('2,900 ကျပ်'), findsOneWidget);

      final photo = find.widgetWithText(
        OutlinedButton,
        'ပရိုဖိုင်ပုံ ပြောင်းမည်',
      );
      await tester.ensureVisible(photo);
      expect(tester.getSize(photo).height, greaterThanOrEqualTo(48));
      await tester.tap(photo);
      await tester.pumpAndSettle();
      expect(find.text('ဓာတ်ပုံ ရိုက်မည်'), findsOneWidget);
      expect(find.text('ဓာတ်ပုံ ရွေးမည်'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'ပိတ်မည်'));
      await tester.pumpAndSettle();

      final submit = find.widgetWithText(FilledButton, 'အမည်ပြောင်းမည်');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('အမည်အသစ် ထည့်ပါ။'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Settings destinations fit at 280 dp and 300% text', (
    tester,
  ) async {
    for (final screen in [
      const AccountInfoScreen(),
      const ChangePwdScreen(),
      const ContactScreen(),
    ]) {
      await _pumpSettings(tester, role: 'user', home: screen);
      if (screen is ContactScreen) {
        final phone = find.widgetWithText(ListTile, 'ဖုန်းခေါ်မည်');
        expect(tester.getSize(phone).height, greaterThanOrEqualTo(56));
        expect(find.byType(ListTile), findsNWidgets(4));
      }
      final scroll = find.byType(Scrollable).first;
      await tester.drag(scroll, const Offset(0, -4000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Password form retains validation', (tester) async {
    await _pumpSettings(
      tester,
      role: 'user',
      home: const ChangePwdScreen(),
      width: 390,
      scale: 1,
    );
    SharedPreferences.setMockInitialValues({});
    final submit = find.byType(FilledButton);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('လက်ရှိ လျှို့ဝှက်နံပါတ်ထည့်ပါ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Admin can choose a client and open the game picker', (
    tester,
  ) async {
    final repository = _SettingsGameRepository();
    await _pumpSettings(tester, role: 'admin', repository: repository);
    expect(find.text('ADMIN'), findsOneWidget);
    expect(repository.fetchCount, 0);

    final action = find.text('ကိုယ်စား ထိုးပေးခြင်း');
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(repository.fetchCount, 1);

    await tester.tap(find.text('Client One'));
    await tester.pumpAndSettle();
    expect(find.text('2D ထိုးမည်'), findsOneWidget);
    expect(find.text('3D ထိုးမည်'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Direct proxy route refuses a non-admin before fetching', (
    tester,
  ) async {
    final repository = _SettingsGameRepository();
    await _pumpSettings(
      tester,
      role: 'user',
      repository: repository,
      home: const ProxyBettingScreen(),
    );

    expect(repository.fetchCount, 0);
    expect(find.text('ကိုယ်စား ထိုးပေးခွင့် မရှိပါ။'), findsOneWidget);
  });
}

Future<void> _pumpSettings(
  WidgetTester tester, {
  required String role,
  _SettingsGameRepository? repository,
  Widget home = const MainSettingScreen(),
  double width = 280,
  double scale = 3,
  String name = 'မောင်မောင် အလွန်ရှည်သော အကောင့်အမည်',
}) async {
  await tester.binding.setSurfaceSize(Size(width, 640));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    RepositoryProvider<GameRepository>(
      create: (_) => repository ?? _SettingsGameRepository(),
      child: BlocProvider<AuthCubit>(
        create: (_) => _SettingsAuthCubit(role, name),
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: home,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _SettingsAuthCubit extends AuthCubit {
  _SettingsAuthCubit(String role, String name)
    : profileData = ProfileData(name: name, phone: '09123456789', gem: '2900'),
      super(authRepository: AuthRepository(dioClient: DioClient())) {
    loginData = LoginData(
      role: role,
      version: '1.0.0',
      contact: Contact(
        phone: '09123456789',
        telegram: 'example',
        viber: '09123456789',
        messenger: 'example',
      ),
    );
  }

  @override
  final ProfileData profileData;
}

class _SettingsGameRepository extends GameRepository {
  _SettingsGameRepository() : super(dioClient: DioClient());

  int fetchCount = 0;

  @override
  Future<List<BetAgent>> fetchAgents() async {
    fetchCount++;
    return const [
      BetAgent(
        id: 3,
        name: 'Client One',
        balance: '2,500',
        commission2D: 2,
        commission3D: 3,
      ),
    ];
  }
}
