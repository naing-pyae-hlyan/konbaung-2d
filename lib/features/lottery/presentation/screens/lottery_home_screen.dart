import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/widgets/balance_info.dart';

class LotteryHomeScreen extends StatelessWidget {
  const LotteryHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final balance = context.select<AuthCubit, String?>(
      (auth) => auth.can0Bet ? null : auth.gem,
    );
    final theme = AppTheme.mainTab;
    final scheme = theme.colorScheme;

    return Theme(
      data: theme,
      child: Scaffold(
        appBar: appPageBar(context, title: 'မဲများ'),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: appPagePadding,
            children: [
              if (balance != null) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(defaultPadding),
                    child: BalanceInfo(amount: balance, canToggle: false),
                  ),
                ),
                verticalHeight16,
              ],
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpacing.medium,
                    children: [
                      ExcludeSemantics(
                        child: CircleAvatar(
                          radius: kMinInteractiveDimension / 2,
                          backgroundColor: primaryTonalColor,
                          foregroundColor: scheme.primary,
                          child: const Icon(Icons.confirmation_number_outlined),
                        ),
                      ),
                      headerText(
                        'မဲများ လက်တလော မရှိသေးပါ။',
                        fontSize: AppFontSize.heading,
                        fontFamily: AppTheme.fontFamily,
                        textColor: scheme.onSurface,
                        textAlign: TextAlign.center,
                        maxLine: null,
                        textScaler: null,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
