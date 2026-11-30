import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/topup_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/transaction_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/withdraw_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/bank_card.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/important_card.dart';

class MainWalletScreen extends StatelessWidget {
  const MainWalletScreen({super.key});

  void _openWalletPage(
    BuildContext context,
    Widget page, {
    bool rootNavigator = false,
  }) {
    final auth = context.read<AuthCubit>();
    if (!auth.alreadyLogin) {
      MyAlertDialog.showRquireLoginDialog(context);
      return;
    }
    if (auth.can0Bet) {
      MyAlertDialog.show(
        context,
        type: AlertType.disable,
        onTapActionButton: () {},
        title: 'Info',
        description: 'အသုံးပြု၍မရပါ။',
      );
      return;
    }
    context.push(page, rootNavigator: rootNavigator);
  }

  @override
  Widget build(BuildContext context) {
    final topup = _WalletAction(
      label: 'ငွေဖြည့်မည်',
      cue: 'ငွေသွင်းရန်',
      icon: Icons.south_west_rounded,
      emphasized: true,
      onTap: () =>
          _openWalletPage(context, const TopupScreen(), rootNavigator: true),
    );
    final withdraw = _WalletAction(
      label: 'ငွေထုတ်မည်',
      cue: 'ငွေထုတ်ရန်',
      icon: Icons.north_east_rounded,
      onTap: () =>
          _openWalletPage(context, const WithdrawScreen(), rootNavigator: true),
    );

    return Theme(
      data: AppTheme.mainTab,
      child: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BankCard(),
              verticalHeight16,
              Row(
                spacing: 8,
                children: [
                  const Icon(
                    Icons.swap_horiz_rounded,
                    color: primaryColor,
                    size: 20,
                  ),
                  Expanded(
                    child: headerText(
                      'ငွေလွှဲလုပ်ဆောင်ချက်များ',
                      fontSize: AppFontSize.heading,
                      textColor: AppTheme.mainTabTextColor,
                      fontFamily: AppTheme.fontFamily,
                      maxLine: null,
                      textScaler: null,
                    ),
                  ),
                ],
              ),
              verticalHeight12,
              LayoutBuilder(
                builder: (context, constraints) {
                  const gap = 12.0;
                  final minTileWidth =
                      32 +
                      5 *
                          MediaQuery.textScalerOf(
                            context,
                          ).scale(AppFontSize.body);
                  if (constraints.maxWidth < 2 * minTileWidth + gap) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: gap,
                      children: [topup, withdraw],
                    );
                  }
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: gap,
                      children: [
                        Expanded(child: topup),
                        Expanded(child: withdraw),
                      ],
                    ),
                  );
                },
              ),
              verticalHeight16,
              _HistoryAction(
                onTap: () =>
                    _openWalletPage(context, const TransactionScreen()),
              ),
              verticalHeight16,
              const ImportantCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalletAction extends StatelessWidget {
  const _WalletAction({
    required this.label,
    required this.cue,
    required this.icon,
    required this.onTap,
    this.emphasized = false,
  });

  final String label;
  final String cue;
  final IconData icon;
  final VoidCallback onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = emphasized ? scheme.onPrimary : scheme.primary;

    return Semantics(
      button: true,
      child: Card(
        color: emphasized ? scheme.primary : cardColor,
        elevation: emphasized ? 4 : 0,
        shadowColor: scheme.primary.withValues(alpha: 0.3),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.primary, width: emphasized ? 1 : 1.5),
        ),
        child: InkWell(
          onTap: onTap,
          splashColor: foreground.withValues(alpha: 0.22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 140),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: emphasized ? cardColor : primaryTonalColor,
                    foregroundColor: scheme.primary,
                    child: Icon(icon, size: 22),
                  ),
                  verticalHeight12,
                  headerText(
                    label,
                    textColor: foreground,
                    fontSize: AppFontSize.heading,
                    fontFamily: null,
                    maxLine: null,
                    textScaler: null,
                  ),
                  Row(
                    children: [
                      Flexible(
                        child: normalText(
                          cue,
                          fontSize: AppFontSize.body,
                          textColor: emphasized
                              ? scheme.onPrimary
                              : scheme.onSurfaceVariant,
                          fontFamily: null,
                          maxLine: null,
                          textScaler: null,
                        ),
                      ),
                      Icon(Icons.chevron_right, color: foreground, size: 18),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryAction extends StatelessWidget {
  const _HistoryAction({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final description = Row(
      spacing: 12,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: primaryTonalColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: SizedBox.square(
            dimension: 48,
            child: Icon(Icons.history_rounded, color: scheme.primary),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              headerText(
                'ငွေဖြည့် / ငွေထုတ် မှတ်တမ်း',
                fontSize: AppFontSize.heading,
                textColor: scheme.onSurface,
                fontFamily: null,
                maxLine: null,
                textScaler: null,
              ),
              normalText(
                'ငွေသွင်း၊ ငွေထုတ် အခြေအနေများ ကြည့်ရန်',
                fontSize: AppFontSize.body,
                textColor: scheme.onSurfaceVariant,
                fontFamily: null,
                maxLine: null,
                textScaler: null,
              ),
            ],
          ),
        ),
      ],
    );
    final pill = ExcludeSemantics(
      child: DecoratedBox(
        decoration: const ShapeDecoration(
          color: primaryTonalColor,
          shape: StadiumBorder(),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 8, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: headerText(
                  'ကြည့်ရန်',
                  textColor: scheme.primary,
                  fontSize: AppFontSize.label,
                  fontFamily: null,
                  maxLine: null,
                  textScaler: null,
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.primary, size: 18),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final minRowWidth =
                    64 +
                    14 *
                        MediaQuery.textScalerOf(
                          context,
                        ).scale(AppFontSize.body);
                if (constraints.maxWidth < minRowWidth) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [description, pill],
                  );
                }
                return Row(
                  spacing: 12,
                  children: [
                    Expanded(child: description),
                    pill,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
