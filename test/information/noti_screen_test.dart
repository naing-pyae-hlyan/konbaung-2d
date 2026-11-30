import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/data/models/noti_resp.dart';
import 'package:shwebo2d_v2/features/information/data/repository/info_repository.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_cubit.dart';
import 'package:shwebo2d_v2/features/information/presentation/screens/noti_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await (FontLoader(AppTheme.fontFamily)
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf')))
        .load();
  });

  testWidgets('Notification text and dates fit at 280 dp and 300% text', (
    tester,
  ) async {
    final pending = Completer<NotiResp>();
    final repository = _NotificationRepository([() => pending.future]);
    await _pumpNotifications(tester, repository);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    const title = 'ငွေသွင်းငွေထုတ် ဝန်ဆောင်မှု အသိပေးချက်';
    const body = 'ငွေလွှဲမှုမှတ်တမ်းကို ပိုက်ဆံအိတ်ထဲတွင် ပြန်ကြည့်နိုင်ပါသည်။';
    final date = DateTime(2026, 11, 30, 16, 30);
    pending.complete(
      NotiResp(
        notiData: [
          NotiData(title: title, body: body, createdAt: date),
          NotiData(body: 'ရက်စွဲမပါသော အသိပေးချက်'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final list = find.byType(ListView);
    final first = find.widgetWithText(Card, title);
    expect(first, findsOneWidget);
    expect(
      find.descendant(of: first, matching: find.text(body)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: first, matching: find.text(date.ddMMMyyyyHHmm)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: first, matching: find.byType(InkWell)),
      findsNothing,
    );

    final second = find.text('ရက်စွဲမပါသော အသိပေးချက်');
    await tester.scrollUntilVisible(
      second,
      100,
      scrollable: find.descendant(of: list, matching: find.byType(Scrollable)),
    );
    expect(second, findsOneWidget);
    expect(repository.requests, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Notification failure offers a retry and can show the empty state',
    (tester) async {
      final repository = _NotificationRepository([
        () async => throw simpleError(500, 'Unavailable'),
        () async => NotiResp(),
      ]);
      await _pumpNotifications(tester, repository);
      await tester.pumpAndSettle();

      expect(find.text('အသိပေးချက်များ ရယူ၍မရပါ။'), findsOneWidget);
      final retry = find.widgetWithText(OutlinedButton, 'ပြန်စမ်းမည်');
      expect(tester.getSize(retry).height, greaterThanOrEqualTo(48));
      await tester.tap(retry);
      await tester.pumpAndSettle();

      expect(repository.requests, 2);
      expect(find.text('အသိပေးချက် မရှိသေးပါ။'), findsOneWidget);
      expect(retry, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _pumpNotifications(
  WidgetTester tester,
  _NotificationRepository repository,
) async {
  await tester.binding.setSurfaceSize(const Size(280, 640));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    BlocProvider<InfoCubit>(
      create: (_) => InfoCubit(infoRepository: repository),
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(3)),
          child: child!,
        ),
        home: const NotiScreen(),
      ),
    ),
  );
  await tester.pump();
}

class _NotificationRepository extends InfoRepository {
  _NotificationRepository(this.responses) : super(dioClient: DioClient());

  final List<Future<NotiResp> Function()> responses;
  int requests = 0;

  @override
  Future<NotiResp> fetchNoti() => responses[requests++]();
}
