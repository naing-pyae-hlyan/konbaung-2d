import "package:flutter/services.dart";
import "package:shwebo2d_v2/core_exp.dart";
import "package:shwebo2d_v2/features/auth/data/models/register_request.dart";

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

  @override
  void initState() {
    super.initState();
    authCubit = context.read<AuthCubit>();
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
    await authCubit.registerRequestOtp(
      request: RegisterRequest(
        name: name,
        phone: phone,
        password: password,
        deviceId: deviceInfo.udid,
        otp: null,
      ),
    );
  }

  void _registerListener(BuildContext context, AuthState state) {
    if (state is RegisterSuccess) {
      switch (state.otpType) {
        case OtpType.requested:
          DialogOtp.show(
            context,
            desc: state.success?.message,
            onTapResend: () async {
              await _doRegisterRequestOtp(context);
            },
            onTapProceed: (otp) async {
              await authCubit.registerActivate(
                request: state.request.copyWith(otp: otp),
              );
            },
          );
          break;
        case OtpType.activated:
          context.pushAndRemoveUntil(LoginScreen(phone: state.request.phone));
          break;
      }
      return;
    }
    if (state is RegisterFail) {
      if (state.error.code == -1) {
        _nameFN.requestFocus();
      } else if (state.error.code == -2) {
        _phoneFN.requestFocus();
      } else if (state.error.code == -3) {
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
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: _registerListener,
          builder: (context, state) {
            return Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: headerText("အကောင့်သစ်ဖွင့်မည်"),
                ),
                verticalHeight32,
                Form(
                  child: Column(
                    children: [
                      CommonInputWidget(
                        title: 'အမည်',
                        editingController: _nameCtrl,
                        focusNode: _nameFN,
                        hintText: 'သင့်အမည်ကိုထည့်ပါ',
                        textInputType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        description: (state is RegisterFail)
                            ? state.error.code == -1
                                  ? state.error.message
                                  : null
                            : null,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[ a-zA-Z0-9]'),
                          ),
                        ],
                      ),
                      verticalHeight12,
                      CommonInputWidget(
                        title: 'ဖုန်းနံပါတ်',
                        editingController: _phoneCtrl,
                        focusNode: _phoneFN,
                        hintText: '09123456789',
                        textInputType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        description: (state is RegisterFail)
                            ? state.error.code == -2
                                  ? state.error.message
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
                        title: 'လျှို့ဝှက်နံပါတ်',
                        hintText: '******',
                        controller: _pwdCtrl,
                        focusNode: _pwdFn,

                        textInputAction: TextInputAction.done,
                        description: (state is RegisterFail)
                            ? (state.error.code != -1 &&
                                      state.error.code != -2 &&
                                      state.error.code != -4)
                                  ? state.error.message
                                  : null
                            : null,

                        onFieldSubmitted: (str) =>
                            _doRegisterRequestOtp(context),
                      ),
                      verticalHeight32,
                      if (state is RegisterLoading)
                        MyCircularProgress()
                      else
                        ActionButton(
                          onPressed: () {
                            _doRegisterRequestOtp(context);
                          },
                          label: "အကောင့်ဝင်မည်",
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
