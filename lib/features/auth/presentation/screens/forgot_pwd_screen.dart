import "dart:math";

import "package:flutter/services.dart";
import "package:shwebo2d_v2/core_exp.dart";
import "package:shwebo2d_v2/features/auth/data/models/register_request.dart";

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
      if (state.error?.code == -1) {
        _phoneFN.requestFocus();
      } else if (state.error?.code == -2) {
        _pwdFn.requestFocus();
      } else {
        context.hideKeyboard();
      }
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(title: appName, automaticallyImplyLeading: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: _forgotListener,
          buildWhen: (previous, current) => (current is ForgotState),
          listenWhen: (previous, current) => (current is ForgotState),
          builder: (context, state) {
            return Column(
              children: [
                verticalHeight16,
                Icon(Bootstrap.unlock, size: defaultHeaderIconSize),
                verticalHeight16,
                headerText("လျှို့ဝှက်နံပါတ်ပြောင်းရန်"),
                verticalHeight24,
                Form(
                  child: Column(
                    children: [
                      verticalHeight12,
                      CommonInputWidget(
                        title: 'ဖုန်းနံပါတ်',
                        editingController: _phoneCtrl,
                        focusNode: _phoneFN,
                        hintText: '09123456789',
                        textInputType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        description: (state is ForgotFail)
                            ? state.error?.code == -1
                                  ? state.error?.message
                                  : null
                            : null,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExpUtils.allowPhone,
                          ),
                        ],
                        prefixText: "+95 ",
                      ),
                      verticalHeight12,
                      CommonPasswordInputWidget(
                        title: 'လျှို့ဝှက်နံပါတ်အသစ်',
                        hintText: '******',
                        controller: _pwdCtrl,
                        focusNode: _pwdFn,

                        textInputAction: TextInputAction.done,
                        description: (state is ForgotFail)
                            ? (state.error?.code != -1 &&
                                      state.error?.code != 202)
                                  ? state.error?.message
                                  : null
                            : null,
                      ),
                      normalText(
                        "(အက္ခရာ၊ ဂဏန်းနှင့် အထူးသင်္ကေတများ ပါဝင်သင့်သည်။)",
                      ),
                      verticalHeight32,
                      if (state is ForgotLoading)
                        MyCircularProgress()
                      else
                        ActionButton(
                          onPressed: () {
                            _isShowingOtpDialog = false;
                            _doForgotRequestOtp(context);
                          },
                          label: "လျှို့ဝှက်နံပါတ်ပြောင်းရန်",
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
