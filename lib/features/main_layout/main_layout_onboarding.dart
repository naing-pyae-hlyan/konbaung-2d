// import 'package:onboarding_overlay/onboarding_overlay.dart';
// import 'package:shwebo2d_v2/core_exp.dart';

// /// Step identifiers for main layout first-time onboarding.
// abstract final class MainLayoutOnboardingStepIds {
//   static const profileRefresh = 'profile_refresh';
//   static const notificationBell = 'notification_bell';
//   static const tabSummary = 'tab_summary';
//   static const tabSettings = 'tab_settings';

//   static const profileRefreshBody = '(ငွေသွင်းပြီး ငွေမရောက်ခဲ့ပါကနှိပ်ရန်)';
//   static const notificationBellBody = '(ကြေငြာချက်၊ထွက်ဂဏန်းများကြည့်ရန်)';
//   static const tabSummaryBody =
//       '(2D၊3Dထိုးပြီးတိုင်း ထိုးစာရင်းများပြန်ကြည့်ရန်)';
//   static const tabSettingsBody =
//       '(လျှို့ဝှက်နံပါတ်ပြောင်းရန်၊ Viber၊ Telegram များဆက်သွယ်ရန်)';

//   static const stepCount = 4;
//   static const lastStepIndex = stepCount - 1;
// }

// List<OnboardingStep> buildMainLayoutOnboardingSteps({
//   required List<FocusNode> focusNodes,
//   required BuildContext context,
// }) {
//   assert(
//     focusNodes.length == MainLayoutOnboardingStepIds.stepCount,
//     'Expected ${MainLayoutOnboardingStepIds.stepCount} focus nodes',
//   );

//   final titleStyle = TextStyle(
//     color: darkBlue,
//     fontFamily: 'Pyidaungsu',
//     fontWeight: FontWeight.bold,
//     fontSize: 16,
//   );
//   final bodyStyle = TextStyle(
//     color: Colors.black,
//     fontFamily: 'Pyidaungsu',
//     fontSize: 14,
//   );

//   OnboardingStep step({
//     required int index,
//     required FocusNode focusNode,
//     required String titleText,
//     required String bodyText,
//     bool showPulse = false,
//   }) {
//     IconData icon = Bootstrap.arrow_repeat;
//     if (index == 1) icon = Bootstrap.bell;
//     if (index == 2) icon = Bootstrap.file_earmark_text;
//     if (index == 3) icon = Bootstrap.gear;

//     return OnboardingStep(
//       focusNode: focusNode,
//       titleText: titleText,
//       titleTextStyle: titleStyle,
//       bodyText: bodyText,
//       bodyTextStyle: bodyStyle,
//       overlayColor: Colors.black45,
//       shape: const CircleBorder(),
//       overlayShape: const CircleBorder(),
//       hasLabelBox: true,
//       hasArrow: true,
//       fullscreen: true,
//       margin: const EdgeInsets.all(4),
//       arrowPosition: ArrowPosition.autoVertical,
//       labelBoxDecoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(defaultRadius),
//       ),
//       showPulseAnimation: showPulse,
//       stepBuilder: (context, renderInfo) => SizedBox(
//         width: context.width,
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               Icon(icon, size: 64, color: Colors.black),
//               verticalHeight16,
//               Text(
//                 renderInfo.titleText,
//                 style: renderInfo.titleStyle,
//                 textAlign: TextAlign.center,
//               ),
//               verticalHeight4,
//               Text(
//                 renderInfo.bodyText,
//                 style: renderInfo.bodyStyle,
//                 textAlign: TextAlign.center,
//               ),
//               verticalHeight24,
//               ActionButton(
//                 label: "ဆက်သွားမည်",
//                 onPressed: renderInfo.nextStep,
//                 backgroundColor: darkBlue,
//                 radius: defaultRadius * 2,
//                 fitSize: true,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   return [
//     step(
//       index: 0,
//       focusNode: focusNodes[0],
//       titleText: 'Refresh',
//       bodyText: MainLayoutOnboardingStepIds.profileRefreshBody,
//       // showPulse: true,
//     ),
//     step(
//       index: 1,
//       focusNode: focusNodes[1],
//       titleText: 'အသိပေးချက်များ',
//       bodyText: MainLayoutOnboardingStepIds.notificationBellBody,
//       // showPulse: true,
//     ),
//     step(
//       index: 2,
//       focusNode: focusNodes[2],
//       titleText: 'စာရင်းချုပ်',
//       bodyText: MainLayoutOnboardingStepIds.tabSummaryBody,
//     ),
//     step(
//       index: 3,
//       focusNode: focusNodes[3],
//       titleText: 'ကျွန်ုပ်',
//       bodyText: MainLayoutOnboardingStepIds.tabSettingsBody,
//     ),
//   ];
// }
