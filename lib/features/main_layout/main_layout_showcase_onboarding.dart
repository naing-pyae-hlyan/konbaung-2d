import 'package:showcaseview/showcaseview.dart';
import 'package:shwebo2d_v2/core_exp.dart';

/// Step identifiers for main layout first-time ShowcaseView onboarding.
abstract final class MainLayoutShowcaseStepIds {
  static const profileRefresh = 'profile_refresh';
  static const notificationBell = 'notification_bell';
  static const tabSummary = 'tab_summary';
  static const tabSettings = 'tab_settings';

  static const profileRefreshBody = '(ငွေသွင်းပြီး ငွေမရောက်ခဲ့ပါကနှိပ်ရန်)';
  static const notificationBellBody = '(ကြေငြာချက်၊ထွက်ဂဏန်းများကြည့်ရန်)';
  static const tabSummaryBody =
      '(2D၊3D ထိုးပြီးတိုင်း ထိုးစာရင်းများပြန်ကြည့်ရန်)';
  static const tabSettingsBody =
      '(လျှို့ဝှက်နံပါတ်ပြောင်းရန်၊ Viber၊ Telegram များဆက်သွယ်ရန်)';

  static const stepCount = 4;
  static const lastStepIndex = stepCount - 1;
}

const mainLayoutShowcaseScope = 'main_layout_showcase_onboarding';

List<GlobalKey> buildMainLayoutShowcaseKeys({
  required GlobalKey profileRefreshKey,
  required GlobalKey notificationBellKey,
  required GlobalKey tabSummaryKey,
  required GlobalKey tabSettingsKey,
}) {
  return [
    profileRefreshKey,
    notificationBellKey,
    tabSummaryKey,
    tabSettingsKey,
  ];
}

TextStyle get _showcaseTitleStyle => TextStyle(
  color: Colors.black,
  fontFamily: 'Pyidaungsu',
  fontWeight: FontWeight.bold,
  fontSize: 17,
);

TextStyle get _showcaseBodyStyle =>
    TextStyle(color: Colors.black, fontFamily: 'Pyidaungsu', fontSize: 15);

TooltipActionButton get _showcaseNextAction => TooltipActionButton(
  type: TooltipDefaultActionType.next,
  name: 'ဆက်သွားမည်',
  backgroundColor: darkBlue,
  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
  textStyle: TextStyle(
    color: Colors.white,
    fontFamily: 'Pyidaungsu',
    fontWeight: FontWeight.bold,
    fontSize: 14,
  ),
);

TooltipActionConfig get _showcaseActionConfig => TooltipActionConfig(
  alignment: MainAxisAlignment.end,
  actionGap: 8,
  position: TooltipActionPosition.inside,
);

Widget buildMainLayoutShowcaseTarget({
  required int index,
  required GlobalKey key,
  required Widget child,
  required String titleText,
  required String bodyText,
  required TooltipPosition? tooltipPosition,
}) {
  return Showcase(
    key: key,
    scope: mainLayoutShowcaseScope,
    title: titleText,
    description: bodyText,
    titleTextStyle: _showcaseTitleStyle,
    descTextStyle: _showcaseBodyStyle,
    titleTextAlign: TextAlign.center,
    descriptionTextAlign: TextAlign.center,
    titlePadding: const EdgeInsets.only(bottom: 12),
    descriptionPadding: const EdgeInsets.only(bottom: 24),
    tooltipBackgroundColor: Colors.white,
    tooltipBorderRadius: BorderRadius.circular(defaultRadius),
    tooltipPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
    tooltipActions: [_showcaseNextAction],
    tooltipActionConfig: _showcaseActionConfig,
    targetShapeBorder: const CircleBorder(),
    targetPadding: const EdgeInsets.all(4),
    overlayColor: Colors.black38,
    overlayOpacity: 0.5,
    tooltipPosition: tooltipPosition,
    targetTooltipGap: 12,
    toolTipMargin: 16,
    child: child,
  );
}

Widget buildProfileRefreshShowcase({
  required GlobalKey key,
  required Widget child,
}) {
  return buildMainLayoutShowcaseTarget(
    index: 0,
    key: key,
    titleText: 'Refresh',
    bodyText: MainLayoutShowcaseStepIds.profileRefreshBody,
    tooltipPosition: TooltipPosition.bottom,
    child: child,
  );
}

Widget buildNotificationBellShowcase({
  required GlobalKey key,
  required Widget child,
}) {
  return buildMainLayoutShowcaseTarget(
    index: 1,
    key: key,
    titleText: 'အသိပေးချက်များ',
    bodyText: MainLayoutShowcaseStepIds.notificationBellBody,
    tooltipPosition: TooltipPosition.bottom,
    child: child,
  );
}

Widget buildSummaryTabShowcase({
  required GlobalKey key,
  required Widget child,
}) {
  return buildMainLayoutShowcaseTarget(
    index: 2,
    key: key,
    titleText: 'စာရင်းချုပ်',
    bodyText: MainLayoutShowcaseStepIds.tabSummaryBody,
    tooltipPosition: TooltipPosition.top,
    child: child,
  );
}

Widget buildSettingsTabShowcase({
  required GlobalKey key,
  required Widget child,
}) {
  return buildMainLayoutShowcaseTarget(
    index: 3,
    key: key,
    titleText: 'ကျွန်ုပ်',
    bodyText: MainLayoutShowcaseStepIds.tabSettingsBody,
    tooltipPosition: TooltipPosition.top,
    child: child,
  );
}
