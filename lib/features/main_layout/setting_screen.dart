import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/presentation/screens/change_pwd_screen.dart';
import 'package:shwebo2d_v2/features/information/presentation/screens/contact_screen.dart';

class MainSettingScreen extends StatefulWidget {
  const MainSettingScreen({super.key});

  @override
  State<MainSettingScreen> createState() => _MainSettingScreenState();
}

class _MainSettingScreenState extends State<MainSettingScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (previous, current) => current is ProfileDataState,
      builder: (_, auth) {
        final bool alreadyLogin = context.read<AuthCubit>().alreadyLogin;
        return Scaffold(
          backgroundColor: scaffoldBackgroundColor,
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: headerText(
                    "အကောင့်နှင့်လုံခြုံရေး",
                    fontFamily: "Pyidaungsu",
                  ),
                ),
                verticalHeight8,
                Card(
                  margin: EdgeInsets.symmetric(horizontal: 16),
                  elevation: 4,
                  color: Colors.white,
                  surfaceTintColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(defaultRadius),
                  ),
                  shadowColor: purpleBackgroundColor,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      verticalHeight8,
                      _buildListTile(
                        label: "အကောင့် အချက်အလက်",
                        icon: Bootstrap.shield_lock,
                        leadingColor: blueBackgroundColor,
                        onTap: () {
                          if (!alreadyLogin) {
                            MyAlertDialog.showRquireLoginDialog(context);
                            return;
                          }
                          context.push(const AccountInfoScreen());
                        },
                      ),
                      const MyDivider(color: hintColor),
                      _buildListTile(
                        label: "လျှို့ဝှက်နံပါတ်ပြောင်းလဲခြင်း",
                        icon: Bootstrap.key,
                        leadingColor: purpleBackgroundColor,
                        onTap: () {
                          if (!alreadyLogin) {
                            MyAlertDialog.showRquireLoginDialog(context);
                            return;
                          }
                          context.push(const ChangePwdScreen());
                        },
                      ),
                      const MyDivider(color: hintColor),
                      _buildListTile(
                        label: "အကူအညီနှင့်ပံ့ပိုးမှု",
                        icon: Bootstrap.question_circle,
                        leadingColor: successBackgroundColor,
                        onTap: () {
                          if (!alreadyLogin) {
                            MyAlertDialog.showRquireLoginDialog(context);
                            return;
                          }
                          context.push(const ContactScreen());
                        },
                      ),
                      const MyDivider(color: hintColor),
                      _buildListTile(
                        label: "App ဗားရှင်း",
                        icon: Bootstrap.android2,
                        trailing: versionText(fontWeight: FontWeight.w300),
                        leadingColor: disableColor,
                        onTap: () {
                          UiUxUtils.checkAndVersionUpdate(
                            context,
                            latestVersion: context
                                .read<AuthCubit>()
                                .loginData
                                ?.version,
                          );
                        },
                      ),
                      verticalHeight8,
                    ],
                  ),
                ),
                verticalHeight24,
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      if (!alreadyLogin) {
                        MyAlertDialog.showRquireLoginDialog(context);
                        return;
                      }
                      MyAlertDialog.show(
                        context,
                        type: AlertType.warning,
                        addCloseButton: true,
                        title: 'Warning',
                        description: 'ထွက်ခွာရန် သေချာပါသလား? ',
                        actionButtonLabel2: "Cancel",
                        actionButtonLabel: "Logout",
                        onTapActionButton2: () {
                          context.pop();
                        },
                        onTapActionButton: () => UiUxUtils.logOut(context),
                      );
                    },
                    label: normalText(
                      "Logout",
                      textColor: primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                    iconAlignment: IconAlignment.end,
                    icon: Icon(Bootstrap.escape, color: primaryColor),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildListTile({
    required String label,
    required IconData icon,
    required Color leadingColor,
    Widget? trailing,
    required Function()? onTap,
  }) => ListTile(
    contentPadding: EdgeInsets.symmetric(horizontal: 16),
    onTap: onTap,
    leading: CircleAvatar(
      backgroundColor: leadingColor,
      child: Icon(icon, size: 18, color: darkBlue),
    ),
    title: normalText(label),
    dense: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(defaultRadius),
    ),
    trailing:
        trailing ??
        Icon(Bootstrap.caret_right_fill, size: 16, color: primaryColor),
  );
}
