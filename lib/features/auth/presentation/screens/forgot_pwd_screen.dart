import "dart:math";

import "package:flutter/services.dart";
import "package:shwebo2d_v2/core_exp.dart";
import "package:shwebo2d_v2/features/auth/data/models/register_request.dart";
import "package:shwebo2d_v2/features/auth/presentation/widgets/auth_form_page.dart";

class ForgotPwdScreen extends StatefulWidget {
  const ForgotPwdScreen({super.key});

  @override
  State<ForgotPwdScreen> createState() => _ForgotPwdScreenState();
}

class _ForgotPwdScreenState extends State<ForgotPwdScreen> {
  final _phoneCtrl = TextEditingController();
  final _pwdCtrl = TextEditingController();
  final _phoneFN = FocusNode();
  final _pwdFn = FocusNode();
  late AuthCubit authCubit;
  late DeviceInfo deviceInfo;
  bool _isShowingOtpDialog = false;

  @override
  void initState() {
    super.initState();
    authCubit = context.read<AuthCubit>();
    _isShowingOtpDialog = false;
    doAfterBuild(() {
      _phoneFN.requestFocus();
    });
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _pwdCtrl.dispose();
    _phoneFN.dispose();
    _pwdFn.dispose();
    super.dispose();
  }

  Future<void> _doForgotRequestOtp(BuildContext context) async {
    String phone = _phoneCtrl.text.trim();
    phone = CommonUtils.parsePhone(phone);
    final password = _pwdCtrl.text;
    deviceInfo = await DeviceInfoUtils.getDeviceInfo();

    await authCubit.forgotPassword(
      isActivate: false,
      request: AuthRequestParam(
        name: null,
        phone: phone,
        password: password,
        deviceId: deviceInfo.udid,
        otp: null,
      ),
    );
  }

  void _forgotListener(BuildContext context, AuthState state) {
    if (state is ForgotRequestSuccess) {
      if (state.response?.otpCode?.isNotEmpty == true) {
        // awaitSecond will 1 >= and < 4.
        final awaitSecond = Random().nextInt(3);
        MyLocalNotificaton.show(
          context,
          title: appName,
          message: "Your OTP code is %s .".replaceFirst(
            "%s",
            state.response?.otpCode ?? "",
          ),
          notiDurationSecond: 7,
          awaitSecondBeforeShowNoti: awaitSecond,
        );
      }
      if (_isShowingOtpDialog) return;
      _isShowingOtpDialog = true;
      OtpDialog.show<ForgotFail, ForgotState>(
        context,
        desc: state.response?.message,
        onTapResend: () async {
          await _doForgotRequestOtp(context);
        },
        onTapProceed: (context, otp) async {
          await authCubit.forgotPassword(
            isActivate: true,
            request: state.request.copyWith(otp: otp),
            isActivatedSuccess: () {
              // Kill the OTP dialog after success the activated.
              _isShowingOtpDialog = false;
              context.pop(rootNavigator: true);
            },
          );
        },
      );
      return;
    }
    if (state is ForgotActivateSuccess) {
      _isShowingOtpDialog = false;
      doAfterBuild(() {
        MyAlertDialog.show(
          context,
          type: AlertType.success,
          title: "Success",
          description: state.response?.message,
          onTapActionButton: () {
            context.pushAndRemoveUntil(LoginScreen(phone: state.request.phone));
          },
        );
      });
      return;
    }
    if (state is ForgotFail) {
      if (state.err?.code == -1) {
        _phoneFN.requestFocus();
      } else if (state.err?.code == -2) {
        _pwdFn.requestFocus();
      } else {
        context.hideKeyboard();
      }
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormPage(
      title: 'လျှို့ဝှက်နံပါတ် ပြန်သတ်မှတ်ရန်',
      introduction:
          'အကောင့်ဖွင့်ထားသည့် ဖုန်းနံပါတ်နှင့် သုံးမည့် လျှို့ဝှက်နံပါတ်အသစ်ကို ထည့်ပါ။',
      form: BlocConsumer<AuthCubit, AuthState>(
        listener: _forgotListener,
        buildWhen: (_, state) => state is ForgotState,
        listenWhen: (_, state) => state is ForgotState,
        builder: (context, state) => Form(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.large,
            children: [
              CommonInputWidget(
                title: 'ဖုန်းနံပါတ်',
                controller: _phoneCtrl,
                focusNode: _phoneFN,
                hintText: '09123456789',
                textInputType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                description: (state is ForgotFail)
                    ? state.err?.code == -1
                          ? state.err?.message
                          : null
                    : null,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExpUtils.allowPhone),
                ],
                prefixText: "+95 ",
              ),
              CommonPasswordInputWidget(
                title: 'လျှို့ဝှက်နံပါတ်အသစ်',
                hintText: '******',
                controller: _pwdCtrl,
                focusNode: _pwdFn,

                textInputAction: TextInputAction.done,
                description: (state is ForgotFail)
                    ? (state.err?.code != -1 && state.err?.code != 202)
                          ? state.err?.message
                          : null
                    : null,
              ),
              normalText(
                'အက္ခရာ၊ ဂဏန်းနှင့် အထူးသင်္ကေတများ ထည့်သုံးနိုင်ပါသည်။',
                fontSize: AppFontSize.caption,
                fontFamily: AppTheme.fontFamily,
                textColor: Theme.of(context).colorScheme.onSurfaceVariant,
                maxLine: null,
                textScaler: null,
              ),
              AppFormSubmitButton(
                label: 'OTP ကုဒ် ရယူမည်',
                loading: state is ForgotLoading,
                onPressed: () {
                  _isShowingOtpDialog = false;
                  _doForgotRequestOtp(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
