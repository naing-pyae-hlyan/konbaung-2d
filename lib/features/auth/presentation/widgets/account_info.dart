import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_resp.dart';

class AccountInfo extends StatefulWidget {
  const AccountInfo({super.key});

  @override
  State<AccountInfo> createState() => _AccountInfoState();
}

class _AccountInfoState extends State<AccountInfo> {
  late AuthCubit authCubit;
  @override
  void initState() {
    super.initState();
    authCubit = context.read<AuthCubit>();
  }

  @override
  Widget build(BuildContext context) {
    return MyCard(
      margin: EdgeInsets.zero,
      child: Clickable(
        onTap: () {
          if (!authCubit.alreadyLogin) {
            MyAlertDialog.showRquireLoginDialog(context);
            return;
          }
          context.push(const AccountInfoScreen());
        },
        child: Container(
          width: context.width,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: BlocBuilder<AuthCubit, AuthState>(
            buildWhen: (previous, current) => current is ProfileDataState,
            builder: (_, state) {
              final data = authCubit.profileData;
              if (data == null) {
                return Column(
                  children: [
                    verticalHeight16,
                    headerText("ကြိုဆိုပါတယ်!", fontFamily: "Pyidaungsu"),
                    verticalHeight16,
                    ActionButton(
                      label: "အကောင့်ဖွင့်ပါ (သို့) login ဝင်ပါ",
                      backgroundColor: darkBlue,
                      isMMText: true,
                      radius: defaultRadius * 2,
                      fitSize: true,
                      onPressed: () {
                        context.pushAndRemoveUntil(
                          const LoginScreen(),
                          rootNavigator: true,
                        );
                      },
                    ),
                    verticalHeight16,
                  ],
                );
              }
              return Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  CircularProfile(url: data.profileUrl),
                  horizontalWidth16,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      normalText(
                        data.name ?? "အကောင့်ဝင်မည်",
                        fontWeight: FontWeight.bold,
                      ),
                      normalText(
                        data.phone ?? "***********",
                        fontFamily: "Pyidaungsu",
                      ),
                      if (!authCubit.can0Bet)
                        normalText(
                          "လက်ကျန်ငွေ : ${(data.gem ?? "0").toCurrencyFormat()}",
                          fontFamily: "Pyidaungsu",
                        ).withDia(),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
