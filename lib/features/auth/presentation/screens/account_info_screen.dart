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
                Card(
                  elevation: 4,
                  color: Colors.white,
                  surfaceTintColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(defaultRadius),
                  ),
                  margin: const EdgeInsets.only(
                    left: 4,
                    top: 78 / 2 + 8,
                    right: 4,
                    bottom: 4,
                  ),
                  shadowColor: purpleBackgroundColor,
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
                            children: [
                              normalText("Balance:"),
                              headerText(
                                authCubit.profileData?.gem.toCurrencyFormat(),
                                textColor: currencyGreen,
                                fontSize: 20,
                              ).withDia(size: 18),
                            ],
                          ),
                        ),

                        SizedBox(
                          width: itemWidth,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              normalText("Name:"),
                              headerText(authCubit.profileData?.name),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              normalText("Phone:"),
                              headerText(authCubit.profileData?.phone),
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
                            width: itemWidth,
                            label: "ပြောင်းမည်",
                            onPressed: _onChangeName,
                          ),
                        verticalHeight16,
                      ],
                    ),
                  ),
                ),
                const CircularProfile(size: 78),
              ],
            );
          },
        ),
      ),
    );
  }
}
