import 'package:image_picker/image_picker.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_request.dart';
import 'package:shwebo2d_v2/features/widgets/balance_info.dart';

class AccountInfoScreen extends StatefulWidget {
  const AccountInfoScreen({super.key});

  @override
  State<AccountInfoScreen> createState() => _AccountInfoScreenState();
}

class _AccountInfoScreenState extends State<AccountInfoScreen> {
  final nameTxtCtrl = TextEditingController();
  final nameFn = FocusNode();
  late final AuthCubit authCubit;
  String? _nameError;

  String? get _accountName =>
      authCubit.profileData?.name ?? authCubit.loginData?.name;

  void _onChangeName() {
    final name = nameTxtCtrl.text.trim();
    if (name == _accountName || name.length < 2) {
      setState(() => _nameError = 'အမည်အသစ် ထည့်ပါ။');
      nameFn.requestFocus();
      return;
    }
    nameFn.unfocus();
    PasswordDialog.show(
      context,
      title: "အမည်ပြောင်းရန်",
      onEnteredPassword: (String password) {
        authCubit.changeUserName(request: ProfileRequest(name: name));
      },
    );
  }

  Future<void> _uploadProfilePhoto(ImageSource source) async {
    final base64 = await FileUtils.convertedXFileToBase64(source);
    if (base64 == null || !mounted) return;
    Loading.show();
    await authCubit.changeProfilePhoto(
      request: ProfileRequest(photo: base64),
      onSuccess: () async {
        Loading.hide();
        authCubit.profile(showToast: true);
      },
      onFailure: (ErrorResp err) {
        Loading.hide();
        if (mounted) MyAlertDialog.showErrorDialog(context, err: err);
      },
    );
  }

  Future<void> _chooseImage() async {
    final theme = AppTheme.mainTab;
    final scheme = theme.colorScheme;
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (context) => Theme(
        data: theme,
        child: AlertDialog(
          scrollable: true,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: defaultPadding,
            vertical: 24,
          ),
          title: headerText(
            'ပရိုဖိုင်ပုံ ပြောင်းရန်',
            fontSize: AppFontSize.heading,
            textColor: scheme.onSurface,
            fontFamily: AppTheme.fontFamily,
            maxLine: null,
            textScaler: null,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (source, icon, label) in const [
                (
                  ImageSource.camera,
                  Icons.camera_alt_outlined,
                  'ဓာတ်ပုံ ရိုက်မည်',
                ),
                (
                  ImageSource.gallery,
                  Icons.photo_library_outlined,
                  'ဓာတ်ပုံ ရွေးမည်',
                ),
              ])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  minTileHeight: 56,
                  leading: Icon(icon, color: scheme.primary),
                  title: normalText(
                    label,
                    fontSize: AppFontSize.label,
                    textColor: scheme.onSurface,
                    fontFamily: AppTheme.fontFamily,
                    maxLine: null,
                    textScaler: null,
                  ),
                  onTap: () => Navigator.of(context).pop(source),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: headerText(
                'ပိတ်မည်',
                fontSize: AppFontSize.label,
                textColor: scheme.primary,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
            ),
          ],
        ),
      ),
    );
    if (mounted && source != null) await _uploadProfilePhoto(source);
  }

  void _authStateListener(BuildContext context, AuthState state) {
    if (state is ChangeNameSuccess && mounted) {
      authCubit.profile(showToast: true);
    }
  }

  @override
  void initState() {
    super.initState();
    authCubit = context.read<AuthCubit>();
    nameTxtCtrl.text = _accountName ?? '';
  }

  @override
  void dispose() {
    nameTxtCtrl.dispose();
    nameFn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.mainTab;
    final scheme = theme.colorScheme;
    return Theme(
      data: theme,
      child: Scaffold(
        appBar: appPageBar(context, title: 'အကောင့်အချက်အလက်'),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: appPagePadding,
            child: BlocConsumer<AuthCubit, AuthState>(
              listener: _authStateListener,
              buildWhen: (_, state) =>
                  state is ChangeNameState || state is ProfileDataState,
              listenWhen: (_, state) => state is ChangeNameSuccess,
              builder: (context, state) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  _buildProfileCard(scheme),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(defaultPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CommonInputWidget(
                            title: 'အမည်အသစ်',
                            hintText: 'အမည် ရိုက်ထည့်ပါ',
                            controller: nameTxtCtrl,
                            focusNode: nameFn,
                            textInputAction: TextInputAction.done,
                            description:
                                _nameError ??
                                (state is ChangeNameFail
                                    ? state.err?.message
                                    : null),
                            onChanged: (_) {
                              if (_nameError != null) {
                                setState(() => _nameError = null);
                              }
                            },
                          ),
                          verticalHeight16,
                          AppFormSubmitButton(
                            label: 'အမည်ပြောင်းမည်',
                            onPressed: _onChangeName,
                            loading: state is ChangeNameLoading,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(ColorScheme scheme) {
    final profile = authCubit.profileData;
    final login = authCubit.loginData;
    final phone = profile?.phone ?? login?.phone;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                ExcludeSemantics(
                  child: CircularProfile(
                    size: 56,
                    url: profile?.profileUrl,
                    bgColor: primaryTonalColor,
                    borderColor: scheme.outlineVariant,
                    borderWidth: 1,
                    errorWidget: Icon(
                      Icons.person_outline,
                      color: scheme.primary,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      headerText(
                        _accountName ?? 'အကောင့်',
                        fontSize: AppFontSize.heading,
                        textColor: scheme.onSurface,
                        fontFamily: AppTheme.fontFamily,
                        maxLine: null,
                        textScaler: null,
                      ),
                      if (phone?.isNotEmpty == true)
                        normalText(
                          phone,
                          fontSize: AppFontSize.body,
                          textColor: scheme.onSurfaceVariant,
                          fontFamily: AppTheme.fontFamily,
                          maxLine: null,
                          textScaler: null,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            verticalHeight12,
            OutlinedButton.icon(
              onPressed: _chooseImage,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.camera_alt_outlined),
              label: headerText(
                'ပရိုဖိုင်ပုံ ပြောင်းမည်',
                fontSize: AppFontSize.label,
                textColor: scheme.primary,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
            ),
            verticalHeight12,
            Divider(height: 1, color: scheme.outlineVariant),
            verticalHeight12,
            BalanceInfo(amount: profile?.gem ?? login?.gem?.toString() ?? '0'),
          ],
        ),
      ),
    );
  }
}
