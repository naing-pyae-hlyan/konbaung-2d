import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shwebo2d_v2/core_exp.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await (FontLoader(AppTheme.fontFamily)
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Pyidaungsu-Bold.ttf')))
        .load();
  });

  testWidgets(
    'Input keeps formatting, submission and full error text at 300%',
    (tester) async {
      final controller = TextEditingController();
      final focus = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focus.dispose);
      String? submitted;
      const error =
          'ငွေပမာဏကို ပြန်စစ်ပြီး အနည်းဆုံး သတ်မှတ်ထားသော ပမာဏထည့်ပါ။';

      await _pumpField(
        tester,
        CommonInputWidget(
          title: 'ငွေသွင်းမည့် ပမာဏ',
          hintText: '5000',
          description: error,
          controller: controller,
          focusNode: focus,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (value) => submitted = value,
        ),
        scale: 3,
      );

      final field = find.byType(TextField);
      final decoration = tester.widget<TextField>(field).decoration!;
      expect(decoration.fillColor, cardColor);
      expect(decoration.focusedBorder!.borderSide.color, primaryColor);
      expect(decoration.focusedBorder!.borderSide.width, 2);
      expect(find.text(error), findsOneWidget);
      expect(tester.getSize(field).height, greaterThanOrEqualTo(48));

      await tester.enterText(field, '50a00');
      expect(focus.hasFocus, isTrue);
      expect(controller.text, '5000');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(submitted, '5000');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Password visibility has a 48dp target and preserves its value', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'example-password');
    addTearDown(controller.dispose);
    await _pumpField(
      tester,
      CommonPasswordInputWidget(title: null, controller: controller),
    );

    final field = find.byType(TextField);
    final reveal = find.byTooltip('လျှို့ဝှက်နံပါတ် ပြမည်');
    expect(tester.widget<TextField>(field).obscureText, isTrue);
    expect(tester.getSize(reveal).shortestSide, greaterThanOrEqualTo(48));

    await tester.tap(reveal);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).obscureText, isFalse);
    expect(controller.text, 'example-password');

    await tester.tap(find.byTooltip('လျှို့ဝှက်နံပါတ် ဖျောက်မည်'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).obscureText, isTrue);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpField(
  WidgetTester tester,
  Widget field, {
  double scale = 1,
}) async {
  await tester.binding.setSurfaceSize(const Size(280, 640));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: field,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
