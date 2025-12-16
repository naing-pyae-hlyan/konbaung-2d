import "package:flutter/gestures.dart";
import "package:flutter/services.dart";
import "package:shwebo2d_v2/core_exp.dart";
import "package:shwebo2d_v2/features/main_layout/main_layout_screen.dart";

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.phone, this.password});
  final String? phone;
  final String? password;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _pwdCtrl = TextEditingController();
  final _phoneFN = FocusNode();
  final _pwdFN = FocusNode();
  late AuthCubit _authCubit;

  void _submit(BuildContext context) {
    String phone = _phoneCtrl.text.trim();
    phone = CommonUtils.parsePhone(phone);
    final pwd = _pwdCtrl.text;
    _authCubit.login(phone, pwd);
  }

  Future<void> _callProfileApi() async {
    _authCubit.profile();
  }

  void _loginListener(BuildContext context, AuthState state) {
    if (state is LoginSuccess) {
      _callProfileApi();
      return;
    }
    if (state is ProfileDataSuccess) {
      context.pushAndRemoveUntil(const MainLayoutScreen(isRegistred: true));
      return;
    }
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _pwdCtrl.dispose();
    _phoneFN.dispose();
    _pwdFN.dispose();
    super.dispose();
  }

  @override
  void initState() {
    _authCubit = context.read<AuthCubit>();
    super.initState();
    if (widget.phone != null && widget.password != null) {
      _phoneCtrl.text = widget.phone!;
      _pwdCtrl.text = widget.password!;
    }
    if (widget.phone != null && widget.password == null) {
      _phoneCtrl.text = widget.phone!;
      _pwdFN.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 32, 16, 0),
        child: Column(
          children: [
            AppLogo(size: 128),
            verticalHeight8,
            versionText(color: Colors.white),
            verticalHeight32,
            BlocConsumer<AuthCubit, AuthState>(
              listener: _loginListener,
              buildWhen: (previous, current) =>
                  (current is LoginState || current is ProfileDataState),
              listenWhen: (previous, current) =>
                  (current is LoginState || current is ProfileDataState),
              builder: (context, state) {
                return Card(
                  margin: EdgeInsets.zero,
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(defaultRadius * 2),
                  ),
                  surfaceTintColor: Colors.white,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 32,
                      horizontal: 16,
                    ),
                    child: Form(
                      child: Column(
                        children: [
                          CommonInputWidget(
                            title: 'ဖုန်းနံပါတ်',
                            editingController: _phoneCtrl,
                            focusNode: _phoneFN,
                            hintText: '09123456789',
                            textInputType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            underLineInputColor: Colors.black,
                            description: (state is LoginFail)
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
                            title: 'လျှို့ဝှက်နံပါတ်',
                            hintText: '******',
                            controller: _pwdCtrl,
                            focusNode: _pwdFN,
                            underlineInputColor: Colors.black,
                            textInputAction: TextInputAction.done,
                            description:
                                (state is LoginFail || state is ProfileDataFail)
                                ? state.error?.code != -1
                                      ? state.error?.message
                                      : null
                                : null,

                            onFieldSubmitted: (str) => _submit(context),
                          ),
                          verticalHeight32,
                          if (state is LoginLoading ||
                              state is ProfileDataLoading)
                            MyCircularProgress()
                          else
                            ActionButton(
                              onPressed: () {
                                _submit(context);
                              },
                              label: "အကောင့်ဝင်မည်",
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            verticalHeight24,
            _richText(
              title: 'လျှို့ဝှက်နံပါတ် မမှတ်မိဘူးလား?  ',
              subjest: 'ဒီမှာနှိပ်ပါ။',
              onTap: () => context.push(const ForgotPwdScreen()),
            ),
            verticalHeight16,
            Divider(color: Colors.grey[300]),
            verticalHeight16,
            _richText(
              title: 'အကောင့်သစ်ဖွင့်ရန် ',
              subjest: 'ဒီမှာနှိပ်ပါ။',
              onTap: () => context.push(const RegisterScreen()),
            ),
            verticalHeight24,
          ],
        ),
      ),
    );
  }

  Widget _richText({
    required String title,
    required String subjest,
    required Function() onTap,
  }) => RichText(
    text: TextSpan(
      text: title,
      style: TextStyle(
        fontSize: 14,
        fontFamily: 'Pyidaungsu',
        color: Colors.white,
      ),
      recognizer: TapGestureRecognizer()..onTap = onTap,
      children: [
        TextSpan(
          text: subjest,
          style: const TextStyle(
            fontSize: 14,
            fontFamily: 'Pyidaungsu',
            color: Colors.white,
            decoration: TextDecoration.underline,
          ),
          recognizer: TapGestureRecognizer()..onTap = onTap,
        ),
      ],
    ),
  );
}
