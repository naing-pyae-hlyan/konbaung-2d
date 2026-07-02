import 'package:onboarding_overlay/onboarding_overlay.dart';
import 'package:shwebo2d_v2/core_exp.dart';

/// Step identifiers for main layout first-time onboarding.
abstract final class MainLayoutOnboardingStepIds {
  static const profileRefresh = 'profile_refresh';
  static const notificationBell = 'notification_bell';
  static const tabSummary = 'tab_summary';
  static const tabSettings = 'tab_settings';

  static const profileRefreshBody = '(ငွေသွင်းပြီး ငွေမရောက်ခဲ့ပါကနှိပ်ရန်)';
  static const notificationBellBody = '(ကြေငြာချက်၊ထွက်ဂဏန်းများကြည့်ရန်)';
  static const tabSummaryBody =
      '(2D၊3Dထိုးပြီးတိုင်း ထိုးစာရင်းများပြန်ကြည့်ရန်)';
  static const tabSettingsBody =
      '(လျှို့ဝှက်နံပါတ်ပြောင်းရန်၊ Viber၊ Telegram များဆက်သွယ်ရန်)';

  static const stepCount = 4;
  static const lastStepIndex = stepCount - 1;
}

List<OnboardingStep> buildMainLayoutOnboardingSteps({
  required List<FocusNode> focusNodes,
  required BuildContext context,
}) {
  assert(
    focusNodes.length == MainLayoutOnboardingStepIds.stepCount,
    'Expected ${MainLayoutOnboardingStepIds.stepCount} focus nodes',
  );

  final titleStyle = TextStyle(
    color: primaryColor,
    fontFamily: 'Pyidaungsu',
    fontWeight: FontWeight.bold,
    fontSize: 15,
  );
  final bodyStyle = TextStyle(
    color: Colors.black87,
    fontFamily: 'Pyidaungsu',
    fontSize: 13,
  );
  final labelDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(defaultRadius),
  );

  OnboardingStep step({
    required FocusNode focusNode,
    required String titleText,
    required String bodyText,
    bool showPulse = false,
  }) {
    return OnboardingStep(
      focusNode: focusNode,
      titleText: titleText,
      titleTextStyle: titleStyle,
      bodyText: bodyText,
      bodyTextStyle: bodyStyle,
      overlayColor: Colors.black87,
      shape:const CircleBorder(),
      overlayShape:const CircleBorder(),
      hasLabelBox: true,
      hasArrow: true,
      arrowPosition: ArrowPosition.autoVertical,
      labelBoxPadding: const EdgeInsets.all(24),
      labelBoxMargin: const EdgeInsets.symmetric(horizontal: 8),
      labelBoxDecoration: labelDecoration,
      showPulseAnimation: showPulse,
    );
  }

  return [
    step(
      focusNode: focusNodes[0],
      titleText: 'Refresh',
      bodyText: MainLayoutOnboardingStepIds.profileRefreshBody,
      // showPulse: true,
    ),
    step(
      focusNode: focusNodes[1],
      titleText: 'အသိပေးချက်များ',
      bodyText: MainLayoutOnboardingStepIds.notificationBellBody,
      // showPulse: true,
    ),
    step(
      focusNode: focusNodes[2],
      titleText: 'စာရင်းချုပ်',
      bodyText: MainLayoutOnboardingStepIds.tabSummaryBody,
    ),
    step(
      focusNode: focusNodes[3],
      titleText: 'ကျွန်ုပ်',
      bodyText: MainLayoutOnboardingStepIds.tabSettingsBody,
    ),
  ];
}
