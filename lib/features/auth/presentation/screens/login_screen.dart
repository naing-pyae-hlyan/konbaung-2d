import "package:flutter/services.dart";
import "package:shwebo2d_v2/core_exp.dart";
import "package:shwebo2d_v2/features/auth/presentation/widgets/auth_form_page.dart";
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

  void _submit() {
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
      context.pushAndRemoveUntil(const MainLayoutScreen());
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
    super.initState();
    _authCubit = context.read<AuthCubit>();
    if (widget.phone != null) {
      _phoneCtrl.text = widget.phone!;
      _pwdCtrl.text = widget.password ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = AppTheme.mainTab.colorScheme;
    final canExitApp =
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        ModalRoute.isFirstOf(context) == true;
    final page = AuthFormPage(
      title: appName,
      leading: canExitApp
          ? IconButton(
              style: appPageActionStyle,
              tooltip: 'အက်ပ်မှ ထွက်မည်',
              icon: const Icon(Icons.arrow_back),
              onPressed: SystemNavigator.pop,
            )
          : null,
      header: const Center(child: AppLogo()),
      form: BlocConsumer<AuthCubit, AuthState>(
        listener: _loginListener,
        buildWhen: (_, state) =>
            state is LoginState || state is ProfileDataState,
        listenWhen: (_, state) =>
            state is LoginState || state is ProfileDataState,
        builder: (context, state) {
          final error = switch (state) {
            LoginFail(:final err) => err,
            ProfileDataFail(:final err) => err,
            _ => null,
          };
          final loading = state is LoginLoading || state is ProfileDataLoading;
          return Form(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.large,
              children: [
                Semantics(
                  header: true,
                  child: headerText(
                    'အကောင့်ဝင်ရန်',
                    fontSize: AppFontSize.heading,
                    fontFamily: AppTheme.fontFamily,
                    textColor: scheme.onSurface,
                    maxLine: null,
                    textScaler: null,
                  ),
                ),
                CommonInputWidget(
                  title: 'ဖုန်းနံပါတ်',
                  controller: _phoneCtrl,
                  focusNode: _phoneFN,
                  hintText: '09123456789',
                  textInputType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  description: error?.code == -1 && state is LoginFail
                      ? error?.message
                      : null,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExpUtils.allowPhone),
                  ],
                  prefixText: '+95 ',
                ),
                CommonPasswordInputWidget(
                  title: 'လျှို့ဝှက်နံပါတ်',
                  hintText: '******',
                  controller: _pwdCtrl,
                  focusNode: _pwdFN,
                  textInputAction: TextInputAction.done,
                  description: error?.code != -1 ? error?.message : null,
                  onFieldSubmitted: (_) => _submit(),
                ),
                AppFormSubmitButton(
                  label: 'အကောင့်ဝင်မည်',
                  loading: loading,
                  onPressed: _submit,
                ),
              ],
            ),
          );
        },
      ),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.medium,
        children: [
          _accountAction(
            'လျှို့ဝှက်နံပါတ် မေ့နေပါသလား',
            onPressed: () => context.push(const ForgotPwdScreen()),
          ),
          _accountAction(
            'အကောင့်သစ် ဖွင့်မည်',
            onPressed: () => context.push(const RegisterScreen()),
          ),
          Center(
            child: versionText(
              color: scheme.onSurfaceVariant,
              maxLine: null,
              textScaler: null,
            ),
          ),
        ],
      ),
    );
    if (!canExitApp) return page;

    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) SystemNavigator.pop();
      },
      child: page,
    );
  }

  Widget _accountAction(String label, {required VoidCallback onPressed}) =>
      OutlinedButton(
        style: appActionButtonStyle,
        onPressed: onPressed,
        child: Row(
          spacing: AppSpacing.small,
          children: [
            Expanded(
              child: headerText(
                label,
                fontSize: AppFontSize.label,
                fontFamily: AppTheme.fontFamily,
                textColor: primaryColor,
                maxLine: null,
                textScaler: null,
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      );
}
