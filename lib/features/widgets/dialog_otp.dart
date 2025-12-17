import 'dart:async';

import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';

const otpDuration = 5;

class OtpDialog {
  static Timer? _timer;
  static int _startSeconds = otpDuration;
  static late ValueNotifier<int> _secondCounter;

  static void show<FailState, BuildWhen>(
    BuildContext context, {
    String? desc,
    ValueNotifier<String?>? descriptionNotifier,
    required Function() onTapResend,
    required Function(BuildContext, String) onTapProceed,
  }) {
    startTimer();
    final otpCtrl = TextEditingController();
    BaseInputDialog.show(
      context,
      description: desc,
      descriptionNotifier: descriptionNotifier,
      title: "Verify OTP",
      onTapActionButtonNeedPop: false,
      onTapCloseButton: () {
        stopTimer();
      },
      actionButtonLabel: "Verify",
      onTapActionButton: () {
        onTapProceed(context, otpCtrl.text.trim());
      },
      headerLogo: Icon(Bootstrap.shield_lock, size: defaultIconSize),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          verticalHeight8,
          BlocBuilder<AuthCubit, AuthState>(
            buildWhen: (previous, current) => current is BuildWhen,
            builder: (context, state) {
              return CommonInputWidget(
                title: '',
                editingController: otpCtrl,
                textInputType: TextInputType.number,
                hintText: 'OTP ထည့်ပါ',
                underLineInputColor: primaryColor,
                description: (state is FailState)
                    ? (state as dynamic).error?.message
                    : null,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(6),
                  FilteringTextInputFormatter.allow(RegExpUtils.allowPhone),
                ],
                maxLines: 1,
              );
            },
          ),
          verticalHeight32,
          normalText("OTP မရရှိဘူးလား?"),
          verticalHeight8,
          ValueListenableBuilder(
            valueListenable: _secondCounter,
            builder: (_, sec, _) {
              if (sec < 1) {
                return InkWell(
                  borderRadius: BorderRadius.circular(defaultRadius),
                  onTap: () {
                    onTapResend();
                    startTimer();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 16,
                    ),
                    child: normalText(
                      "ပြန်ပို့ရန် နှိပ်ပါ",
                      textColor: primaryColor,
                    ),
                  ),
                );
              }

              return normalText(
                "နောက်တစ်ကြိမ်ပြန်ပို့ရန် %s စက္ကန့်".replaceFirst(
                  "%s",
                  "$sec",
                ),
                textAlign: TextAlign.center,
              );
            },
          ),
        ],
      ),
    );
  }

  static void stopTimer() {
    _timer?.cancel();
    _startSeconds = otpDuration;
    _secondCounter.value = _startSeconds;
  }

  // Timer စတင် ရေတွက်ခြင်း
  static void startTimer() {
    // အရင် Timer ရှိရင် ပယ်ဖျက်ပါ
    _timer?.cancel();
    _startSeconds = otpDuration; // စက္ကန့် ၆၀ ပြန်သတ်မှတ်

    // ပထမဆုံး Timer State ကို ထုတ်ပေးခြင်း

    try {
      _secondCounter.value = _startSeconds;
    } catch (e) {
      _secondCounter = ValueNotifier(_startSeconds);
    }

    // စက္ကန့်တိုင်း ခေါ်မယ့် Timer ကို စတင်ခြင်း
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_startSeconds < 1) {
        // 0 စက္ကန့်ရောက်ရင်
        timer.cancel(); // Timer ကို ရပ်ပါ
        _secondCounter.value = 0; // Resend Button ပေါ်ဖို့ State ကို ပြောင်းပါ
      } else {
        // စက္ကန့်လျှော့ပြီး State အသစ်ကို ထုတ်ပေးပါ
        _startSeconds--;
        _secondCounter.value = _startSeconds;
      }
    });
  }
}
