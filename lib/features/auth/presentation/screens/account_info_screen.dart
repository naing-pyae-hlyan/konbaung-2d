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

  void _onChangeName() {
    final name = nameTxtCtrl.text.trim();
    final current = authCubit.profileData?.name;
    if (name == current || name.length < 2) return;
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
    if (base64 == null) return;
    Loading.show();
    await authCubit.changeProfilePhoto(
      request: ProfileRequest(photo: base64),
      onSuccess: () async {
        Loading.hide();
        authCubit.profile(showToast: true);
      },
      onFailure: (ErrorResp err) {
        Loading.hide();
        MyAlertDialog.showErrorDialog(context, err: err);
      },
    );
  }

  Future<void> _chooseImage() async {
    final data = [
      (Bootstrap.camera, "Take Photo"),
      (Bootstrap.image, "Choose Photo"),
    ];
    ChooserDialog.show(
      context,
      title: "Change Profile Picture",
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
    nameTxtCtrl.text = authCubit.profileData?.name ?? "";
  }

  @override
  void dispose() {
    nameTxtCtrl.dispose();
    nameFn.dispose();
    super.dispose();
  }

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
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            spacing: 8,
                            children: [
                              normalText(
                                "လက်ရှိငွေ:",
                                fontFamily: AppTheme.fontFamily,
                              ),
                              Flexible(
                                child: headerText(
                                  authCubit.gem.toCurrencyFormat(),
                                  fontSize: AppFontSize.balanceAmount,
                                  fontWeight: FontWeight.w800,
                                  textAlign: TextAlign.right,
                                  maxLine: null,
                                ),
                              ),
                            ],
                          ),
                        ),
                        verticalHeight8,
                        SizedBox(
                          width: itemWidth,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            spacing: 8,
                            children: [
                              normalText(
                                "အမည်:",
                                fontFamily: AppTheme.fontFamily,
                              ),
                              Flexible(
                                child: headerText(
                                  authCubit.profileData?.name,
                                  textAlign: TextAlign.right,
                                  maxLine: null,
                                ),
                              ),
                            ],
                          ),
                        ),
                        verticalHeight8,
                        SizedBox(
                          width: itemWidth,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            spacing: 8,
                            children: [
                              normalText(
                                "ဖုန်းနံပါတ်:",
                                fontFamily: AppTheme.fontFamily,
                              ),
                              Flexible(
                                child: headerText(
                                  authCubit.profileData?.phone,
                                  textAlign: TextAlign.right,
                                  maxLine: null,
                                ),
                              ),
                            ],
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
                            description: (state is ProfileDataFail)
                                ? (state.err?.code == -2)
                                      ? state.err?.message
                                      : null
                                : null,
                          ),
                        ),

                        verticalHeight24,
                        if (state is ChangeNameLoading)
                          MyCircularProgress()
                        else
                          ActionButton(
                            isMMText: true,
                            width: itemWidth,
                            label: "ပြောင်းမည်",
                            onPressed: _onChangeName,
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
                    InkWell(
                      borderRadius: BorderRadius.circular(32),
                      onTap: _chooseImage,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey[500]!.withValues(alpha: 0.4),
                        ),
                        padding: const EdgeInsets.all(4),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 16,
                          color: primaryColor,
                        ),
                      ),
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
