import 'package:shwebo2d_v2/core_exp.dart';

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
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (previous, current) => current is ProfileDataState,
      builder: (_, state) {
        final profile = authCubit.profileData;
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            Card(
              margin: EdgeInsets.symmetric(horizontal: 16),
              elevation: 4,
              color: Colors.white,
              surfaceTintColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(defaultRadius),
              ),
              shadowColor: purpleBackgroundColor,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          headerText(profile?.name, fontSize: 15),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                LineAwesome.phone_solid,
                                color: descriptionColor,
                                size: 16,
                              ),
                              horizontalWidth4,
                              normalText(
                                profile?.phone,
                                textColor: descriptionColor,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(10, 4, 8, 4),
                      decoration: BoxDecoration(
                        border: Border.all(width: 1, color: disableColor),
                        borderRadius: BorderRadius.circular(defaultRadius),
                        color: successBackgroundColor,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          headerText(
                            "လက်ကျန်ငွေ  ",
                            fontSize: 12,
                            textColor: currencyGreen,
                          ),
                          headerText(
                            profile?.gem.toCurrencyFormat(),
                            fontSize: 20,
                            textColor: currencyGreen,
                          ).withDia(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
