import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/widgets/balance_info.dart';

class AccountInfo extends StatelessWidget {
  const AccountInfo({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: BlocBuilder<AuthCubit, AuthState>(
          buildWhen: (previous, current) => current is ProfileDataState,
          builder: (context, state) {
            final data = context.read<AuthCubit>().profileData;
            return data == null
                ? _buildGuest(context, scheme)
                : BalanceInfo(amount: data.gem ?? "0");
          },
        ),
      ),
    );
  }

  Widget _buildGuest(BuildContext context, ColorScheme scheme) {
    const loginLabel = 'အကောင့်ဖွင့်ပါ (သို့) login ဝင်ပါ';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        verticalHeight16,
        headerText(
          'ကြိုဆိုပါတယ်!',
          fontSize: AppFontSize.heading,
          textColor: scheme.onSurface,
          textAlign: TextAlign.center,
          fontFamily: null,
          maxLine: null,
          textScaler: null,
        ),
        verticalHeight16,
        OutlinedButton.icon(
          onPressed: () {
            context.pushAndRemoveUntil(
              const LoginScreen(),
              rootNavigator: true,
            );
          },
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            iconColor: primaryColor,
          ),
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.chevron_right),
          label: normalText(
            loginLabel,
            fontSize: AppFontSize.label,
            textColor: scheme.primary,
            textAlign: TextAlign.center,
            fontFamily: null,
            maxLine: null,
            textScaler: null,
          ),
        ),
        verticalHeight16,
      ],
    );
  }
}
