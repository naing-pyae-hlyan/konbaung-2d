import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/widgets/balance_info.dart';

class BankCard extends StatelessWidget {
  const BankCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: BlocBuilder<AuthCubit, AuthState>(
          buildWhen: (_, current) => current is ProfileDataState,
          builder: (context, state) {
            final auth = context.read<AuthCubit>();
            return BalanceInfo(amount: auth.gem, canToggle: auth.alreadyLogin);
          },
        ),
      ),
    );
  }
}
