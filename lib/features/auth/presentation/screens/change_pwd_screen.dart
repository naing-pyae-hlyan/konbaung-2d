import "dart:math";

import "package:flutter/services.dart";
import "package:shwebo2d_v2/core_exp.dart";
import "package:shwebo2d_v2/features/auth/data/models/profile_request.dart";
import "package:shwebo2d_v2/features/auth/data/models/register_request.dart";

class ChangePwdScreen extends StatefulWidget {
  const ChangePwdScreen({super.key});

  @override
  State<ChangePwdScreen> createState() => _ChangePwdScreenState();
}

class _ChangePwdScreenState extends State<ChangePwdScreen> {
  final _oldPwdTxtCtrl = TextEditingController();
  final _newPwdTxtCtrl = TextEditingController();
  final _confirmPwdTxtCtrl = TextEditingController();
  final _oldFN = FocusNode();
  final _newFn = FocusNode();
  final _confirmFn = FocusNode();
  late AuthCubit authCubit;

  @override
  void initState() {
    super.initState();
    authCubit = context.read<AuthCubit>();
  }

  @override
  void dispose() {
    _oldPwdTxtCtrl.dispose();
    _newPwdTxtCtrl.dispose();
    _confirmPwdTxtCtrl.dispose();
    _oldFN.dispose();
    _newFn.dispose();
    _confirmFn.dispose();
    super.dispose();
  }

  Future<void> _changePassword(BuildContext context) async {
    final oldPwd = _oldPwdTxtCtrl.text;
    final newPwd = _newPwdTxtCtrl.text;
    final confirmPwd = _confirmPwdTxtCtrl.text;
    await authCubit.updateProfile(
      confirmPwd: confirmPwd,
      request: ProfileRequest(currentPassaword: oldPwd, newPassword: newPwd),
    );
  }

  void _changePwdListener(BuildContext context, AuthState state) {
    if (state is ChangePwdSuccess) {
      MyAlertDialog.show(
        context,
        type: AlertType.success,
        title: "Success",
        description: state.success.message,
        subDescription:
            "အကောင့်လုံခြုံရေးအတွက် စကားဝှက်အသစ်ဖြင့် Login ပြန်လည်ဝင်ရောက်ပေးပါ။",
        actionButtonLabel: "Login ပြန်ဝင်မည်",
        onTapActionButton: () {
          UiUxUtils.logOut(context, savePhone: true);
        },
      );
      return;
    }

    if (state is ChangePwdFail) {
      if (state.err?.code == -1) {
        _oldFN.requestFocus();
      } else if (state.err?.code == -2) {
        _newFn.requestFocus();
      } else if (state.err?.code == -3) {
        _confirmFn.requestFocus();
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
          listener: _changePwdListener,
          buildWhen: (previous, current) => (current is ChangePwdState),
          listenWhen: (previous, current) => (current is ChangePwdState),
          builder: (context, state) {
            return Column(
              children: [
                verticalHeight16,
                Icon(Bootstrap.shield_lock, size: defaultHeaderIconSize),
                verticalHeight16,
                headerText("လျှို့ဝှက်နံပါတ်ပြောင်းရန်"),
                verticalHeight4,
                normalText(
                  "သင့်အကောင့်လုံခြုံရေးအတွက် နံပါတ်အသစ်ကို\nသေချာစွာ ထည့်သွင်းပေးပါ။",
                  textAlign: TextAlign.center,
                  textColor: descriptionColor,
                  fontSize: 13,
                ),
                verticalHeight8,
                Card(
                  elevation: 4,
                  color: Colors.white,
                  surfaceTintColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(defaultRadius),
                  ),
                  shadowColor: purpleBackgroundColor,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Form(
                      child: Column(
                        children: [
                          verticalHeight12,
                          CommonPasswordInputWidget(
                            title: 'လက်ရှိလျှို့ဝှက်နံပါတ်',
                            hintText: "လက်ရှိ လျှို့ဝှက်နံပါတ် ထည့်ပါ",
                            controller: _oldPwdTxtCtrl,
                            focusNode: _oldFN,

                            textInputAction: TextInputAction.next,
                            description: (state is ChangePwdFail)
                                ? (state.err?.code == -1)
                                      ? state.err?.message
                                      : null
                                : null,
                          ),
                          verticalHeight16,
                          CommonPasswordInputWidget(
                            title: 'လျှို့ဝှက်နံပါတ်အသစ်',
                            hintText: "အနည်းဆုံး ၆လုံးရှိရမည်",
                            controller: _newPwdTxtCtrl,
                            focusNode: _newFn,

                            textInputAction: TextInputAction.next,
                            description: (state is ChangePwdFail)
                                ? (state.err?.code == -2)
                                      ? state.err?.message
                                      : null
                                : null,
                          ),
                          verticalHeight2,
                          Align(
                            alignment: Alignment.centerLeft,
                            child: normalText(
                              "* အနည်းဆုံး ဂဏန်း (၆) လုံး ရှိရပါမည်။",
                              fontSize: 12,
                              textColor: descriptionColor,
                              fontFamily: "Pyidaungsu",
                            ),
                          ),
                          verticalHeight16,
                          CommonPasswordInputWidget(
                            title: 'နံပါတ်အသစ်ကိုအတည်ပြုပါ',
                            hintText: "နံပါတ်အသစ်ကို ထပ်မံရိုက်ထည့်ပါ",
                            controller: _confirmPwdTxtCtrl,
                            focusNode: _confirmFn,

                            textInputAction: TextInputAction.done,
                            description: (state is ChangePwdFail)
                                ? (state.err?.code == -3 &&
                                          state.err?.code != 201)
                                      ? state.err?.message
                                      : null
                                : null,
                          ),
                          verticalHeight32,
                          if (state is ForgotLoading)
                            MyCircularProgress()
                          else
                            ActionButton(
                              onPressed: () {
                                _changePassword(context);
                              },
                              label: "လျှို့ဝှက်နံပါတ်ပြောင်းရန်",
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                verticalHeight16,
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      width: 1,
                      color: const Color(0xffffeacf),
                    ),
                    color: const Color(0xfffff6ea),
                    borderRadius: BorderRadius.circular(defaultRadius),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildWarningTextRow(
                        icon: Bootstrap.info_circle,
                        label: "သတိပြုရန်အချက်များ",
                        color: const Color(0xffc03910),
                        isHeader: true,
                      ),
                      verticalHeight4,
                      _buildWarningTextRow(
                        icon: Bootstrap.dot,
                        label: "စကားဝှက်ကို ခန့်မှန်းရခက်သော ဂဏန်းများ သုံးပါ။",
                        color: const Color(0xfff37949),
                      ),
                      _buildWarningTextRow(
                        icon: Bootstrap.dot,
                        label: "အခြားသူများအား မိမိ၏ စကားဝှက်ကို မပြောပါနှင့်။",
                        color: const Color(0xfff37949),
                      ),
                      _buildWarningTextRow(
                        icon: Bootstrap.dot,
                        label:
                            "စကားဝှက်ကို မေ့လျော့ခြင်းမရှိစေရန် သေချာစွာ မှတ်သားထားပါ။",
                        color: const Color(0xfff37949),
                      ),
                    ],
                  ),
                ),
                verticalHeight24,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildWarningTextRow({
    required IconData icon,
    required String label,
    required Color color,
    bool isHeader = false,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: color, size: 18),
      horizontalWidth8,
      Flexible(
        child: normalText(
          label,
          textColor: color,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
          fontSize: isHeader ? 14 : 13,
          fontFamily: "Pyidaungsu",
        ),
      ),
    ],
  );
}
