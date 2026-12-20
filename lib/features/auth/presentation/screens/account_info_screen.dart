import 'package:image_picker/image_picker.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_request.dart';

class AccountInfoScreen extends StatefulWidget {
  const AccountInfoScreen({super.key});

  @override
  State<AccountInfoScreen> createState() => _AccountInfoScreenState();
}

class _AccountInfoScreenState extends State<AccountInfoScreen> {
  final nameTxtCtrl = TextEditingController();
  final nameFn = FocusNode();
  late AuthCubit authCubit;
  String? _nameError;

  String? get _currentName =>
      authCubit.profileData?.name ?? authCubit.loginData?.name;

  void _onChangeName() {
    final name = nameTxtCtrl.text.trim();
    if (name == _currentName || name.length < 2) {
      setState(() => _nameError = 'အမည်အသစ် ထည့်ပါ။');
      nameFn.requestFocus();
      return;
    }
    if (_nameError != null) setState(() => _nameError = null);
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
    final data = [
      (Bootstrap.camera, 'ဓာတ်ပုံ ရိုက်မည်'),
      (Bootstrap.image, 'ဓာတ်ပုံ ရွေးမည်'),
    ];
    ChooserDialog.show(
      context,
      title: 'ပရိုဖိုင်ပုံ ပြောင်းရန်',
      itemCount: data.length,
      itemBuilder: (ctx, index) => ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(defaultRadius),
        ),
        leading: Icon(data[index].$1, size: 36),
        title: normalText(data[index].$2, fontSize: 14),
        dense: true,
        onTap: () {
          ctx.pop(rootNavigator: true);
          _uploadProfilePhoto(
            index == 0 ? ImageSource.camera : ImageSource.gallery,
          );
        },
      ),
    );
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
    nameTxtCtrl.text = _currentName ?? '';
  }

  @override
  void dispose() {
    nameTxtCtrl.dispose();
    nameFn.dispose();
    super.dispose();
  }

  Widget _profileDetail(String label, String? value, {bool balance = false}) =>
      OverflowBar(
        alignment: MainAxisAlignment.spaceBetween,
        overflowAlignment: OverflowBarAlignment.start,
        spacing: AppSpacing.small,
        overflowSpacing: AppSpacing.xSmall,
        children: [
          normalText(
            label,
            fontFamily: AppTheme.fontFamily,
            maxLine: null,
            textScaler: null,
          ),
          headerText(
            value,
            fontSize: balance ? AppFontSize.balanceAmount : AppFontSize.label,
            fontFamily: AppTheme.fontFamily,
            maxLine: null,
            textScaler: null,
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final itemWidth = context.width * 0.65;
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: MyBalanceAppBar(title: appName),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: _authStateListener,
          buildWhen: (previous, current) =>
              (current is ChangeNameState || current is ProfileDataState),
          listenWhen: (previous, current) =>
              (current is ChangeNameState || current is ProfileDataState),
          builder: (context, state) {
            final balance =
                authCubit.profileData?.gem ??
                authCubit.loginData?.gem?.toString() ??
                '0';
            return Stack(
              alignment: Alignment.topCenter,
              children: [
                MyCard(
                  margin: const EdgeInsets.only(
                    left: 4,
                    top: 78 / 2 + 8,
                    right: 4,
                    bottom: 4,
                  ),
                  child: Container(
                    width: double.maxFinite,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        verticalHeight48,
                        SizedBox(
                          width: itemWidth,
                          child: _profileDetail(
                            'လက်ရှိငွေ',
                            '${balance.toCurrencyFormat()} ကျပ်',
                            balance: true,
                          ),
                        ),
                        verticalHeight8,
                        SizedBox(
                          width: itemWidth,
                          child: _profileDetail('အမည်', _currentName),
                        ),
                        verticalHeight8,
                        SizedBox(
                          width: itemWidth,
                          child: _profileDetail(
                            'ဖုန်းနံပါတ်',
                            authCubit.profileData?.phone,
                          ),
                        ),
                        verticalHeight24,
                        SizedBox(
                          width: itemWidth,
                          child: CommonInputWidget(
                            title: "အမည်ပြောင်းရန်",
                            hintText: "",
                            controller: nameTxtCtrl,
                            focusNode: nameFn,
                            textInputAction: TextInputAction.done,
                            description:
                                _nameError ??
                                (state is ProfileDataFail &&
                                        state.err?.code == -2
                                    ? state.err?.message
                                    : null),
                          ),
                        ),

                        verticalHeight24,
                        SizedBox(
                          width: itemWidth,
                          child: AppFormSubmitButton(
                            label: 'အမည်ပြောင်းမည်',
                            loading: state is ChangeNameLoading,
                            onPressed: _onChangeName,
                          ),
                        ),
                        verticalHeight16,
                      ],
                    ),
                  ),
                ),
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircularProfile(size: 78, url: authCubit.profileUrl),
                    IconButton.filledTonal(
                      style: IconButton.styleFrom(
                        minimumSize: const Size.square(
                          kMinInteractiveDimension,
                        ),
                      ),
                      tooltip: 'ပရိုဖိုင်ပုံ ပြောင်းမည်',
                      onPressed: _chooseImage,
                      icon: const Icon(Icons.camera_alt_rounded),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
