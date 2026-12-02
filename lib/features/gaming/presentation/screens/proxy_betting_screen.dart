import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/game_repository.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/3d_game_screen.dart';

class ProxyBettingScreen extends StatefulWidget {
  const ProxyBettingScreen({super.key});

  @override
  State<ProxyBettingScreen> createState() => _ProxyBettingScreenState();
}

class _ProxyBettingScreenState extends State<ProxyBettingScreen> {
  Future<List<BetAgent>>? _agents;

  @override
  void initState() {
    super.initState();
    if (context.read<AuthCubit>().isAdmin) {
      _agents = context.read<GameRepository>().fetchAgents();
    }
  }

  Future<void> _chooseGame(BetAgent agent) async {
    final auth = context.read<AuthCubit>();
    if (!auth.isAdmin) return;
    final is2D = await AppDialog.show<bool>(
      context,
      builder: (context) => AppDialog(
        title: 'ကိုယ်စား ထိုးပေးခြင်း',
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.medium,
              children: [
                headerText(
                  agent.name,
                  fontSize: AppFontSize.heading,
                  fontFamily: AppTheme.fontFamily,
                  maxLine: null,
                  textScaler: null,
                ),
                normalText(
                  'ကိုယ်စား ထိုးပေးမည့် အမျိုးအစား ရွေးပါ။',
                  fontSize: AppFontSize.body,
                  fontFamily: AppTheme.fontFamily,
                  maxLine: null,
                  textScaler: null,
                ),
                for (final game in [true, false])
                  FilledButton.tonal(
                    style: appActionButtonStyle,
                    onPressed: () => Navigator.of(context).pop(game),
                    child: headerText(
                      game ? '2D ထိုးမည်' : '3D ထိုးမည်',
                      fontSize: AppFontSize.label,
                      textColor: primaryColor,
                      fontFamily: AppTheme.fontFamily,
                      maxLine: null,
                      textScaler: null,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted || is2D == null || !auth.isAdmin) return;

    final canBet = is2D ? auth.canBet2D : auth.canBet3D;
    if (!canBet) {
      DialogCloseDay.show(
        context,
        message: is2D
            ? auth.profileData?.reasonOfClosed2D
            : auth.profileData?.reasonOfClosed3D,
      );
      return;
    }

    if (!is2D) {
      context.push(GameScreen3D(agent: agent));
      return;
    }
    final termsAccepted = await SpServices.isTermsAccepted();
    if (!mounted || !auth.isAdmin) return;
    if (termsAccepted) {
      context.push(GameScreen2D(agent: agent));
      return;
    }
    DialogTerms.show(
      context,
      onAccepted: () async {
        await SpServices.setTermsAccepted(true);
        if (mounted && auth.isAdmin) context.push(GameScreen2D(agent: agent));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.select<AuthCubit, bool>((auth) => auth.isAdmin);
    return Theme(
      data: AppTheme.mainTab,
      child: Scaffold(
        appBar: const MyAppBar(
          title: 'ကိုယ်စား ထိုးပေးခြင်း',
          automaticallyImplyLeading: true,
        ),
        body: SafeArea(
          child: !isAdmin
              ? _status('ကိုယ်စား ထိုးပေးခွင့် မရှိပါ။')
              : FutureBuilder<List<BetAgent>>(
                  future: _agents,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      final error = snapshot.error;
                      final message = switch (error) {
                        ErrorResp(:final message) => message,
                        ApiException(:final message) => message,
                        _ => null,
                      };
                      return _status(
                        message?.isNotEmpty == true
                            ? message!
                            : 'Client စာရင်းကို ရယူ၍မရပါ။',
                        retry: true,
                      );
                    }
                    final agents = snapshot.data ?? [];
                    if (agents.isEmpty) {
                      return _status('Client အကောင့် မရှိသေးပါ။');
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: agents.length,
                      separatorBuilder: (_, _) => verticalHeight12,
                      itemBuilder: (context, index) {
                        final agent = agents[index];
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => _chooseGame(agent),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                spacing: 12,
                                children: [
                                  const CircleAvatar(
                                    backgroundColor: primaryTonalColor,
                                    foregroundColor: primaryColor,
                                    child: Icon(Icons.person_outline),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      spacing: 4,
                                      children: [
                                        headerText(
                                          agent.name,
                                          fontSize: AppFontSize.heading,
                                          fontFamily: AppTheme.fontFamily,
                                          maxLine: null,
                                          textScaler: null,
                                        ),
                                        if (agent.phone?.isNotEmpty == true)
                                          _details(agent.phone!),
                                        _details(
                                          'လက်ရှိငွေ ${agent.balance.toCurrencyFormat()} ကျပ်',
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: primaryColor,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ),
    );
  }

  Widget _status(String label, {bool retry = false}) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          _details(label),
          if (retry)
            OutlinedButton(
              onPressed: () {
                if (!context.read<AuthCubit>().isAdmin) return;
                setState(
                  () => _agents = context.read<GameRepository>().fetchAgents(),
                );
              },
              child: _details('ထပ်မံ စမ်းသပ်မည်'),
            ),
        ],
      ),
    ),
  );

  Widget _details(String label) => normalText(
    label,
    fontSize: AppFontSize.body,
    fontFamily: AppTheme.fontFamily,
    maxLine: null,
    textScaler: null,
  );
}
