import "dart:math";

import "package:flutter/services.dart";
import "package:shwebo2d_v2/core_exp.dart";
import "package:shwebo2d_v2/features/auth/data/models/register_request.dart";
import "package:shwebo2d_v2/features/auth/presentation/widgets/auth_form_page.dart";

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _pwdCtrl = TextEditingController();
  final _nameFN = FocusNode();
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
      _nameFN.requestFocus();
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _pwdCtrl.dispose();
    _nameFN.dispose();
    _phoneFN.dispose();
    _pwdFn.dispose();
    super.dispose();
  }

  Future<void> _doRegisterRequestOtp(BuildContext context) async {
    final name = _nameCtrl.text.trim();
    String phone = _phoneCtrl.text.trim();
    phone = CommonUtils.parsePhone(phone);
    final password = _pwdCtrl.text;
    deviceInfo = await DeviceInfoUtils.getDeviceInfo();

    await authCubit.register(
      isActivate: false,
      request: AuthRequestParam(
        name: name,
        phone: phone,
        password: password,
        deviceId: deviceInfo.udid,
        otp: null,
      ),
    );
  }

  void _registerListener(BuildContext context, AuthState state) {
    if (state is RegisterRequestSuccess) {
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
      OtpDialog.show<RegisterFail, RegisterState>(
        context,
        desc: state.response?.message,
        onTapResend: () async {
          await _doRegisterRequestOtp(context);
        },
        onTapProceed: (context, otp) async {
          await authCubit.register(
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
    if (state is RegisterActivateSuccess) {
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
    if (state is RegisterFail) {
      if (state.err?.code == -1) {
        _nameFN.requestFocus();
      } else if (state.err?.code == -2) {
        _phoneFN.requestFocus();
      } else if (state.err?.code == -3) {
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
      title: 'အကောင့်သစ် ဖွင့်ရန်',
      introduction:
          'အမည်ကို အင်္ဂလိပ်လို ထည့်ပါ။ အတည်ပြုရန် OTP ကုဒ် လိုအပ်ပါသည်။',
      form: BlocConsumer<AuthCubit, AuthState>(
        listener: _registerListener,
        buildWhen: (_, state) => state is RegisterState,
        listenWhen: (_, state) => state is RegisterState,
        builder: (context, state) => Form(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.large,
            children: [
              CommonInputWidget(
                title: 'အမည်',
                controller: _nameCtrl,
                focusNode: _nameFN,
                hintText: 'သင့်အမည်ကိုထည့်ပါ',
                textInputType: TextInputType.name,
                textInputAction: TextInputAction.next,
                description: (state is RegisterFail)
                    ? state.err?.code == -1
                          ? state.err?.message
                          : null
                    : null,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[ a-zA-Z0-9]')),
                ],
              ),
              CommonInputWidget(
                title: 'ဖုန်းနံပါတ်',
                controller: _phoneCtrl,
                focusNode: _phoneFN,
                hintText: '09123456789',
                textInputType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                description: (state is RegisterFail)
                    ? state.err?.code == -2
                          ? state.err?.message
                          : null
                    : null,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExpUtils.allowPhone),
                ],
                prefixText: "+95 ",
              ),
              CommonPasswordInputWidget(
                title: 'လျှို့ဝှက်နံပါတ်',
                hintText: '******',
                controller: _pwdCtrl,
                focusNode: _pwdFn,

                textInputAction: TextInputAction.done,
                description: (state is RegisterFail)
                    ? (state.err?.code != -1 &&
                              state.err?.code != -2 &&
                              state.err?.code != -4)
                          ? state.err?.message
                          : null
                    : null,
              ),
              AppFormSubmitButton(
                label: 'OTP ကုဒ် ရယူမည်',
                loading: state is RegisterLoading,
                onPressed: () {
                  _isShowingOtpDialog = false;
                  _doRegisterRequestOtp(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
