import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/decorative_circle.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/master_card_logo.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/sim_chip.dart';

class BankCard extends StatelessWidget {
  const BankCard({super.key});

  @override
  Widget build(BuildContext context) {
    final authCubit = context.read<AuthCubit>();
    return AspectRatio(
      aspectRatio: 1.786,
      child: Card(
        elevation: 4,
        color: Colors.white,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.white,
        shadowColor: purpleBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(defaultRadius),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(defaultRadius),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [primaryColor, lighterPrimaryColor, darkerPrimaryColor],
              stops: [0.0, 0.4, 1.0],
            ),
            // boxShadow: [
            //   BoxShadow(
            //     color: purpleBackgroundColor,
            //     // color: primaryColor.withValues(alpha: 0.3),
            //     blurRadius: 40,
            //     offset: const Offset(0, 20),
            //   ),
            // ],
          ),
          child: Stack(
            children: [
              // နောက်ခံ အလင်းဝိုင်းလေးများ (Decorative Circles)
              const DecorativeCircle(),

              // ကတ်အတွင်းမှ စာသားများနှင့် အချက်အလက်များ
              Padding(
                padding: const EdgeInsets.all(28.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            normalText(
                              "လက်ကျန်ငွေ",
                              letterSpacing: 2,
                              fontWeight: FontWeight.bold,
                              textColor: Colors.white.withValues(alpha: 0.7),
                              fontFamily: "Pyidaungsu",
                            ),
                            _buildAuthText(
                              child: headerText(
                                authCubit.loginData?.gem.toCurrencyFormat(),
                                textColor: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                shadows: [
                                  BoxShadow(
                                    color: descriptionColor,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ).withDia(),
                            ),
                          ],
                        ),
                        // SIM Chip ပုံစံ
                        const SimChip(),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              normalText(
                                "ပိုင်ရှင်အမည်",
                                letterSpacing: 1.5,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                textColor: Colors.white.withValues(alpha: 0.7),
                              ),
                              verticalHeight4,
                              _buildAuthText(
                                child: normalText(
                                  authCubit.loginData?.name,
                                  textColor: Colors.white,
                                  letterSpacing: 1.2,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Mastercard Logo ပုံစံ
                        const MasterCardLogo(),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAuthText({required Widget child}) =>
      BlocBuilder<AuthCubit, AuthState>(
        buildWhen: (previous, current) => current is ProfileDataState,
        builder: (_, state) {
          return child;
        },
      );
}
