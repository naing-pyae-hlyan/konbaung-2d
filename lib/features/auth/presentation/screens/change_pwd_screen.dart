import "package:shwebo2d_v2/core_exp.dart";
import "package:shwebo2d_v2/features/auth/data/models/profile_request.dart";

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
  late final AuthCubit authCubit;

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

  Future<void> _changePassword() async {
    final oldPwd = _oldPwdTxtCtrl.text;
    final newPwd = _newPwdTxtCtrl.text;
    final confirmPwd = _confirmPwdTxtCtrl.text;
    await authCubit.changePassword(
      confirmPwd: confirmPwd,
      request: ProfileRequest(currentPassaword: oldPwd, newPassword: newPwd),
    );
  }

  void _changePwdListener(BuildContext context, AuthState state) {
    if (state is ChangePwdSuccess && mounted) {
      MyAlertDialog.show(
        context,
        type: AlertType.success,
        title: 'လျှို့ဝှက်နံပါတ် ပြောင်းပြီးပါပြီ',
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
    final theme = AppTheme.mainTab;
    final scheme = theme.colorScheme;
    return Theme(
      data: theme,
      child: Scaffold(
        appBar: appPageBar(context, title: 'လျှို့ဝှက်နံပါတ် ပြောင်းရန်'),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: appPagePadding,
            child: BlocConsumer<AuthCubit, AuthState>(
              listener: _changePwdListener,
              buildWhen: (_, state) => state is ChangePwdState,
              listenWhen: (_, state) => state is ChangePwdState,
              builder: (context, state) {
                final error = state is ChangePwdFail ? state.err : null;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(defaultPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CommonPasswordInputWidget(
                          title: 'လက်ရှိ လျှို့ဝှက်နံပါတ်',
                          hintText: 'လက်ရှိနံပါတ် ထည့်ပါ',
                          controller: _oldPwdTxtCtrl,
                          focusNode: _oldFN,
                          textInputAction: TextInputAction.next,
                          description: error?.code == -1
                              ? error?.message
                              : null,
                        ),
                        verticalHeight16,
                        CommonPasswordInputWidget(
                          title: 'လျှို့ဝှက်နံပါတ်အသစ်',
                          hintText: 'အနည်းဆုံး ၆ လုံး',
                          controller: _newPwdTxtCtrl,
                          focusNode: _newFn,
                          textInputAction: TextInputAction.next,
                          description: error?.code == -2
                              ? error?.message
                              : null,
                        ),
                        verticalHeight16,
                        CommonPasswordInputWidget(
                          title: 'နံပါတ်အသစ် အတည်ပြုရန်',
                          hintText: 'နံပါတ်အသစ် ထပ်ထည့်ပါ',
                          controller: _confirmPwdTxtCtrl,
                          focusNode: _confirmFn,
                          textInputAction: TextInputAction.done,
                          description: error?.code == -3
                              ? error?.message
                              : null,
                        ),
                        verticalHeight12,
                        normalText(
                          'လျှို့ဝှက်နံပါတ်ကို အခြားသူများနှင့် မမျှဝေပါနှင့်။',
                          fontSize: AppFontSize.caption,
                          textColor: scheme.onSurfaceVariant,
                          fontFamily: AppTheme.fontFamily,
                          maxLine: null,
                          textScaler: null,
                        ),
                        verticalHeight16,
                        AppFormSubmitButton(
                          onPressed: _changePassword,
                          loading: state is ChangePwdLoading,
                          label: 'ပြောင်းမည်',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
